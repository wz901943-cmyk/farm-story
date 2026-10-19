extends Resource
## Static authoring data. Zero/empty values are deliberately invalid, not gameplay defaults.

@export var item_id: StringName = &""
@export var display_name: String = ""
@export_enum("material", "seed", "tool") var kind: String = "material"
@export var max_stack: int = 0
@export var tool_action: StringName = &""


func validation_error() -> StringName:
	if not _valid_id(item_id):
		return &"invalid_item_id"
	if display_name.strip_edges().is_empty():
		return &"missing_display_name"
	if kind not in ["material", "seed", "tool"]:
		return &"invalid_kind"
	if max_stack <= 0:
		return &"invalid_max_stack"
	if kind == "tool" and not _valid_id(tool_action):
		return &"invalid_tool_action"
	if kind != "tool" and tool_action != &"":
		return &"unexpected_tool_action"
	return &""


func snapshot() -> Dictionary:
	return {"item_id": item_id, "display_name": display_name, "kind": kind,
		"max_stack": max_stack, "tool_action": tool_action}


func _valid_id(value: StringName) -> bool:
	var text := String(value)
	if text.is_empty() or text[0] < "a" or text[0] > "z":
		return false
	for character in text:
		if not ((character >= "a" and character <= "z") or (character >= "0" and character <= "9") or character == "_"):
			return false
	return true
