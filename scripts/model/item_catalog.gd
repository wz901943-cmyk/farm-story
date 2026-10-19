extends RefCounted
## Capture validated definitions once. Shared Resource edits cannot alter live rules.

const Definition = preload("res://scripts/model/item_definition.gd")

var _definitions: Dictionary = {}
var _configured: bool = false


func configure(definitions: Array) -> StringName:
	if _configured:
		return &"already_configured"
	if definitions.is_empty():
		return &"empty_catalog"
	var candidate: Dictionary = {}
	for definition in definitions:
		if not definition is Definition:
			return &"invalid_definition"
		var error: StringName = definition.validation_error()
		if error != &"":
			return error
		if candidate.has(definition.item_id):
			return &"duplicate_item_id"
		candidate[definition.item_id] = definition.snapshot()
	_definitions = candidate
	_configured = true
	return &""


func get_definition(item_id: StringName) -> Dictionary:
	return _definitions.get(item_id, {}).duplicate(true)
