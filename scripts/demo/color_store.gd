extends "res://scripts/demo/loop_store.gd"
## 新规则的schema 3与目录边界；两种旧Store继续使用原版本与目录。

const Rules = preload("res://scripts/demo/color_rules.gd")


func _schema_version() -> int:
	return 3


func configure(directory: String, validator: Callable) -> bool:
	var clean := directory.replace("\\", "/").simplify_path().to_lower()
	var own := Rules.SAVE_ROOT.to_lower()
	if clean != own and not clean.begins_with(own + "/") and not clean.begins_with("d:/farm/artifacts/"):
		return false
	return super.configure(directory, validator)


func _read(path: String, slot: String) -> Dictionary:
	var result := super._read(path, slot)
	if not result.has("text"):
		return result
	var parser := JSON.new()
	if parser.parse(result.text) != OK or not parser.data is Dictionary:
		return result
	var data: Dictionary = parser.data
	if data.get("schema") != 3:
		result.ok = false
		result.reason = &"unsupported_schema"
	elif data.get("world") is Dictionary and data.world.get("rules") != Rules.ID:
		result.ok = false
		result.reason = &"foreign_rules"
	return result


func has_foreign_save(slot: String) -> bool:
	var info := inspect_slot(slot)
	for entry in [info.primary, info.backup]:
		if entry.reason in [&"foreign_rules", &"unsupported_schema", &"unreadable"]:
			return true
	return false


func save_world(state: Dictionary, slot: String, expected_token: String) -> Dictionary:
	if has_foreign_save(slot):
		return _failure(&"foreign_rules")
	return super.save_world(state, slot, expected_token)
