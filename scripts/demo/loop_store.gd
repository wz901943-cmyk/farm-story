extends RefCounted
## 快照文件的读写与恢复，不计算成长或修改界面。
## 保存顺序：临时档写入/校验 → 保留有效旧档为备份 → 同目录替换主档 → 核对结果。
## 当前不支持多进程同时写同一槽，也不保证断电时的数据耐久性。

const MAX_BYTES := 1048576
var root_path: String = ""
var _validator: Callable
var _busy: bool = false


# validator 由世界模块传入，用于检查快照中的日期、背包、农田等业务数据。
func configure(directory: String, validator: Callable) -> bool:
	if not root_path.is_empty() or not directory.is_absolute_path() or not directory.replace("\\", "/").to_lower().begins_with("d:/farm/") or not validator.is_valid():
		return false
	root_path = directory.simplify_path()
	# 化简路径后再次检查，避免含 ../ 的输入绕出 D:/farm。
	if not root_path.to_lower().begins_with("d:/farm/"):
		root_path = ""
		return false
	_validator = validator
	return true


func path_for(slot: String, suffix: String = ".json") -> String:
	return root_path.path_join("slot_" + slot + suffix) if slot in ["a", "b"] and not root_path.is_empty() else ""


# 分别检查主档/备份供菜单展示，不自动恢复或改写文件。
func inspect_slot(slot: String) -> Dictionary:
	var primary := _read(path_for(slot), slot)
	var backup := _read(path_for(slot, ".bak.json"), slot)
	return {"primary":primary, "backup":backup, "token":primary.get("token", ""),
		"exists":primary.reason != &"missing" or backup.reason != &"missing"}


func load_world(slot: String) -> Dictionary:
	return _read(path_for(slot), slot)


func save_world(state: Dictionary, slot: String, expected_token: String) -> Dictionary:
	if _busy or path_for(slot).is_empty() or not _validator.is_valid():
		return _failure(&"store_busy")
	if state.get("slot", "") != slot or not _validator.call(state).get("ok", false):
		return _failure(&"invalid_world")
	_busy = true
	var result := _save(state, slot, expected_token)
	_busy = false
	return result


# token 是文件内容摘要，核对旧档有无变化；commit 是本次写入的唯一编号。
# 两者都不是游戏日期，也不是防作弊凭据。
func _save(state: Dictionary, slot: String, expected_token: String) -> Dictionary:
	if DirAccess.make_dir_recursive_absolute(root_path) != OK:
		return _failure(&"directory_unavailable")
	var previous := _read(path_for(slot), slot)
	if previous.reason == &"unreadable" or previous.get("token", "") != expected_token:
		return _failure(&"save_conflict")
	var commit := Crypto.new().generate_random_bytes(16).hex_encode()
	var body := JSON.stringify(_canonical(state), "", true, true)
	var text := JSON.stringify({"schema":_schema_version(), "slot":slot, "commit":commit,
		"checksum":body.sha256_text(), "world":state}, "", true, true)
	var temporary := path_for(slot, ".tmp.json")
	var error := _write_verified(temporary, text)
	if error != &"":
		return _failure(error)
	var staged := _read(temporary, slot)
	if not staged.ok or staged.commit != commit:
		return _failure(&"verification_failed")
	if previous.ok:
		# 先确认有效旧主档完整装入备份，再替换主档，避免丢掉唯一有效记录。
		error = _write_verified(path_for(slot, ".bak.tmp.json"), previous.text)
		if error != &"" or _replace(path_for(slot, ".bak.tmp.json"), path_for(slot, ".bak.json")) != OK:
			return _failure(&"backup_failed")
		var backup := _read(path_for(slot, ".bak.json"), slot)
		if not backup.ok or backup.token != previous.token:
			return _failure(&"backup_failed")
	elif previous.reason != &"missing":
		# 玩家确认覆盖或恢复时，仍先保留损坏原档的字节供追溯。
		error = _copy_verified(path_for(slot), path_for(slot, ".corrupt-" + commit + ".json"), previous.token)
		if error != &"":
			return _failure(&"archive_failed")
	var replacement_error := _replace(temporary, path_for(slot))
	# 替换报错也可能已写入成功，必须读回核对本次 commit，不能盲目重试。
	var current := _read_committed(path_for(slot), slot)
	if current.ok and current.commit == commit:
		return {"ok":true, "reason":&"saved", "token":current.token, "commit":commit}
	if current.get("token", "") == expected_token and current.reason != &"unreadable":
		return _failure(&"replace_failed" if replacement_error != OK else &"verification_failed")
	return {"ok":false, "reason":&"commit_uncertain", "uncertain":true, "commit":commit}


# 区分本次已写入、旧档仍在、仍不明确，让世界模块决定是否发布候选。
func resolve_commit(slot: String, commit: String, previous_token: String) -> Dictionary:
	var current := _read_committed(path_for(slot), slot)
	if current.ok and current.commit == commit:
		return {"ok":true, "reason":&"saved", "token":current.token}
	if current.reason != &"unreadable" and current.get("token", "") == previous_token:
		return _failure(&"not_committed")
	return _failure(&"commit_uncertain")


func recover_backup(slot: String, expected_token: String, expected_backup_token: String) -> Dictionary:
	var backup := _read(path_for(slot, ".bak.json"), slot)
	if not backup.ok or backup.token != expected_backup_token:
		return _failure(&"invalid_backup")
	return save_world(backup.world, slot, expected_token)


# 依次检查大小、JSON、版本/槽位、内容摘要和世界规则，通过后才允许加载。
func _read(path: String, slot: String) -> Dictionary:
	if path.is_empty():
		return _failure(&"invalid_slot")
	if not FileAccess.file_exists(path):
		return _failure(&"missing")
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return _failure(&"unreadable")
	if file.get_length() > MAX_BYTES:
		file.close()
		return _failure(&"unreadable")
	var text := file.get_as_text()
	file.close()
	var result := {"ok":false, "reason":&"invalid_save", "text":text, "token":FileAccess.get_sha256(path)}
	var json := JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary:
		return result
	var data: Dictionary = json.data
	if not data.has_all(["schema", "slot", "commit", "checksum", "world"]) or (not data.schema is float and not data.schema is int) or data.schema != _schema_version() or data.slot != slot:
		return result
	if not data.commit is String or data.commit.length() != 32 or not data.checksum is String or not data.world is Dictionary:
		return result
	if JSON.stringify(_canonical(data.world), "", true, true).sha256_text() != data.checksum or data.world.get("slot", "") != slot:
		return result
	if not _validator.is_valid() or not _validator.call(data.world).get("ok", false):
		return result
	result.ok = true
	result.reason = &"loaded"
	result["commit"] = data.commit
	result["world"] = data.world
	return result


func _write_verified(path: String, text: String) -> StringName:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return &"write_failed"
	file.store_string(text)
	file.flush()
	var error := file.get_error()
	file.close()
	if error != OK:
		return &"write_failed"
	# close 没返回码；重新打开比对内容，以发现截断或关闭时的写入问题。
	var check := FileAccess.open(path, FileAccess.READ)
	if check == null:
		return &"verification_failed"
	var matches := check.get_as_text() == text
	check.close()
	return &"" if matches else &"verification_failed"


func _replace(from: String, to: String) -> Error:
	return DirAccess.rename_absolute(from, to)


func _copy_verified(from: String, to: String, expected_hash: String) -> StringName:
	if DirAccess.copy_absolute(from, to) != OK or FileAccess.get_sha256(to) != expected_hash:
		return &"archive_failed"
	return &""


func _canonical(value: Variant) -> Variant:
	# JSON 读回可能将数字变为浮点数，先统一整数表示，避免 1 和 1.0 导致摘要不同。
	if value is Dictionary:
		var result: Dictionary = {}
		for key in value:
			result[key] = _canonical(value[key])
		return result
	if value is Array:
		var result: Array = []
		for entry in value:
			result.append(_canonical(entry))
		return result
	if value is float and is_finite(value) and value == floor(value) and absf(value) < 2147483647:
		return int(value)
	return value


func _read_committed(path: String, slot: String) -> Dictionary:
	return _read(path, slot)


func _failure(reason: StringName) -> Dictionary:
	return {"ok":false, "reason":reason}


# 子规则可显式选择自己的文件版本；旧Store默认仍为schema 1。
func _schema_version() -> int:
	return 1
