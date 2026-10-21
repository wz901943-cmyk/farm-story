extends "res://scripts/demo/loop_store.gd"
## 复用原安全写盘语义，额外保护旧试玩目录与误放的异规则档。

const MapRules = preload("res://scripts/demo/courtyard_rules.gd")


func configure(directory: String, validator: Callable) -> bool:
	var clean := directory.replace("\\", "/").simplify_path().to_lower()
	var own := MapRules.SAVE_ROOT.to_lower()
	if clean != own and not clean.begins_with(own + "/") and not clean.begins_with("d:/farm/artifacts/"):
		return false
	return super.configure(directory, validator)


func _read(path: String, slot: String) -> Dictionary:
	var result := super._read(path, slot)
	if result.has("text"):
		# 显式解析失败值；损坏档是可预期输入，不向引擎输出解析异常。
		var parser := JSON.new()
		if parser.parse(result.text) == OK:
			var data: Variant = parser.data
			if data is Dictionary and data.get("world") is Dictionary:
				if data.world.get("rules", "") != MapRules.ID:
					result.ok = false
					result.reason = &"foreign_rules"
	return result


func has_foreign_save(slot: String) -> bool:
	var info := inspect_slot(slot)
	return info.primary.reason == &"foreign_rules" or info.backup.reason == &"foreign_rules"


func save_world(state: Dictionary, slot: String, expected_token: String) -> Dictionary:
	# 即使绕过菜单直接调用，异规则主档/备份也不允许覆盖或归档替换。
	if has_foreign_save(slot):
		return _failure(&"foreign_rules")
	return super.save_world(state, slot, expected_token)
