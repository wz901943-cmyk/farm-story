extends RefCounted
## In-memory slot model only; no scene/UI, pickup, terrain, or persistence.

signal changed

const Catalog = preload("res://scripts/model/item_catalog.gd")

var _catalog: RefCounted
var _slots: Array[Dictionary] = []
var _selected_slot: int = -1
var _batch_open: bool = false
var _pending_change: bool = false


func configure(definitions: Array, slot_count: int) -> Dictionary:
	if _catalog != null:
		return _result(false, &"already_configured")
	if slot_count <= 0:
		return _result(false, &"invalid_capacity")
	var catalog := Catalog.new()
	var error: StringName = catalog.configure(definitions)
	if error != &"":
		return _result(false, error)
	var slots: Array[Dictionary] = []
	for index in range(slot_count):
		slots.append(_empty_slot())
	_catalog = catalog
	_slots = slots
	return _result(true)


func capacity() -> int:
	return _slots.size()


func get_slots() -> Array[Dictionary]:
	return _slots.duplicate(true)


func get_slot(index: int) -> Dictionary:
	if not _valid_slot(index):
		return {}
	return _slots[index].duplicate(true)


func get_definition(item_id: StringName) -> Dictionary:
	if _catalog == null:
		return {}
	return _catalog.get_definition(item_id)


func try_add(item_id: StringName, quantity: int) -> Dictionary:
	if _catalog == null:
		return _result(false, &"not_configured")
	if quantity <= 0:
		return _result(false, &"invalid_quantity")
	var definition := get_definition(item_id)
	if definition.is_empty():
		return _result(false, &"unknown_item")
	var maximum: int = definition.max_stack
	var remaining := quantity
	var candidate: Array[Dictionary] = _slots.duplicate(true)
	# Fill existing stacks before empty slots; never expose a partial result.
	for slot in candidate:
		if slot.item_id == item_id:
			var added: int = mini(remaining, maximum - int(slot.quantity))
			slot.quantity += added
			remaining -= added
	for slot in candidate:
		if remaining > 0 and slot.quantity == 0:
			var added: int = mini(remaining, maximum)
			slot.item_id = item_id
			slot.quantity = added
			remaining -= added
	if remaining > 0:
		return _result(false, &"insufficient_space")
	_slots = candidate
	_notify_changed()
	return _result(true)


func try_remove(index: int, quantity: int) -> Dictionary:
	if _catalog == null:
		return _result(false, &"not_configured")
	if not _valid_slot(index):
		return _result(false, &"invalid_slot")
	if quantity <= 0:
		return _result(false, &"invalid_quantity")
	if _slots[index].quantity < quantity:
		return _result(false, &"insufficient_quantity")
	var candidate: Array[Dictionary] = _slots.duplicate(true)
	candidate[index].quantity -= quantity
	if candidate[index].quantity == 0:
		candidate[index] = _empty_slot()
	_slots = candidate
	_notify_changed()
	return _result(true)


func select_slot(index: int) -> Dictionary:
	if _catalog == null:
		return _result(false, &"not_configured")
	if not _valid_slot(index):
		return _result(false, &"invalid_slot")
	if index != _selected_slot:
		_selected_slot = index
		_notify_changed()
	return _result(true)


func get_selection() -> Dictionary:
	var selection: Dictionary = get_slot(_selected_slot)
	selection["slot_index"] = _selected_slot
	return selection


func get_selected_action() -> StringName:
	var slot := get_slot(_selected_slot)
	if slot.is_empty() or slot.quantity == 0:
		return &""
	var definition := get_definition(slot.item_id)
	return definition.tool_action if definition.kind == "tool" else &""


func _valid_slot(index: int) -> bool:
	return index >= 0 and index < _slots.size()


func begin_batch() -> StringName:
	# Notification batching only. The caller validates and commits related state
	# synchronously before end_batch; this is not a general rollback mechanism.
	if _catalog == null:
		return &"not_configured"
	if _batch_open:
		return &"batch_already_open"
	_batch_open = true
	_pending_change = false
	return &""


func end_batch() -> StringName:
	if not _batch_open:
		return &"no_open_batch"
	_batch_open = false
	var notify := _pending_change
	_pending_change = false
	if notify:
		changed.emit()
	return &""


func _notify_changed() -> void:
	if _batch_open:
		_pending_change = true
	else:
		changed.emit()


func _empty_slot() -> Dictionary:
	return {"item_id": &"", "quantity": 0}


func _result(ok: bool, reason: StringName = &"ok") -> Dictionary:
	return {"ok": ok, "reason": reason}
