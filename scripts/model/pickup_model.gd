extends RefCounted
## One synchronous transfer between ground state and the shared inventory.

signal changed(map_id: StringName, world_id: StringName)

const Inventory = preload("res://scripts/model/inventory.gd")

var _inventory: RefCounted
var _radius: float = 0.0
var _items: Dictionary = {}
var _used_ids: Dictionary = {}
var _busy: bool = false


func configure(inventory: RefCounted, radius: float) -> StringName:
	if _inventory != null:
		return &"already_configured"
	if not inventory is Inventory or inventory.capacity() <= 0:
		return &"invalid_inventory"
	if not is_finite(radius) or radius <= 0:
		return &"invalid_radius"
	_inventory = inventory
	_radius = radius
	return &""


func register_item(world_id: StringName, map_id: StringName, item_id: StringName, quantity: int, world_position: Vector2) -> StringName:
	if _busy:
		return &"busy"
	if _inventory == null:
		return &"not_configured"
	if world_id == &"" or map_id == &"" or not world_position.is_finite() or quantity <= 0:
		return &"invalid_item"
	if _used_ids.has(world_id):
		return &"duplicate_id"
	if _inventory.get_definition(item_id).is_empty():
		return &"unknown_item"
	_items[world_id] = {"world_id":world_id, "map_id":map_id, "item_id":item_id,
		"quantity":quantity, "position":world_position}
	_used_ids[world_id] = true
	changed.emit(map_id, world_id)
	return &""


func get_item(world_id: StringName) -> Dictionary:
	return _items.get(world_id, {}).duplicate(true)


func get_items(map_id: StringName) -> Dictionary:
	var result: Dictionary = {}
	for world_id in _items:
		if _items[world_id].map_id == map_id:
			result[world_id] = _items[world_id].duplicate(true)
	return result


func nearest(map_id: StringName, feet: Vector2) -> Dictionary:
	if _inventory == null or map_id == &"" or not feet.is_finite():
		return {}
	var closest: Dictionary = {}
	var best := _radius
	# Equal distances keep registration order, including an exact-radius target.
	for item in _items.values():
		if item.map_id != map_id:
			continue
		var distance: float = feet.distance_to(item.position)
		if distance <= _radius and (closest.is_empty() or distance < best):
			closest = item
			best = distance
	return closest.duplicate(true)


func try_pickup(map_id: StringName, feet: Vector2) -> Dictionary:
	if _busy:
		return _result(false, &"busy")
	_busy = true
	var result := _pickup(map_id, feet)
	_busy = false
	return result


func _pickup(map_id: StringName, feet: Vector2) -> Dictionary:
	if _inventory == null:
		return _result(false, &"not_configured")
	var target := nearest(map_id, feet)
	if target.is_empty():
		return _result(false, &"no_nearby")
	if _inventory.begin_batch() != &"":
		return _result(false, &"inventory_busy")
	# try_add is all-or-nothing. No callback/await occurs before both writes.
	var added: Dictionary = _inventory.try_add(target.item_id, target.quantity)
	if not added.ok:
		_inventory.end_batch()
		return _result(false, added.reason)
	_items.erase(target.world_id)
	_inventory.end_batch()
	changed.emit(map_id, target.world_id)
	return {"ok":true, "reason":&"picked_up", "world_id":target.world_id,
		"item_id":target.item_id, "quantity":target.quantity}


func _result(ok: bool, reason: StringName) -> Dictionary:
	return {"ok":ok, "reason":reason}


func export_state() -> Dictionary:
	var items: Array = []
	for item in _items.values():
		items.append({"world_id":String(item.world_id), "map_id":String(item.map_id),
			"item_id":String(item.item_id), "quantity":item.quantity, "position":[item.position.x,item.position.y]})
	var used: Array = []
	for world_id in _used_ids:
		used.append(String(world_id))
	return {"items":items, "used_ids":used}


func restore_state(state: Dictionary, map_id: StringName) -> StringName:
	if _inventory == null or _busy or not state.has_all(["items", "used_ids"]):
		return &"invalid_pickup_state"
	if not state.items is Array or not state.used_ids is Array or state.items.size() > 64 or state.used_ids.size() > 256:
		return &"invalid_pickup_state"
	var used: Dictionary = {}
	var items: Dictionary = {}
	for world_id in state.used_ids:
		if not world_id is String or world_id.is_empty() or world_id.length() > 80 or used.has(world_id):
			return &"invalid_pickup_state"
		used[StringName(world_id)] = true
	for row in state.items:
		if not row is Dictionary or not row.has_all(["world_id", "map_id", "item_id", "quantity", "position"]):
			return &"invalid_pickup_state"
		if not row.world_id is String or not row.map_id is String or row.map_id != String(map_id) or not row.item_id is String:
			return &"invalid_pickup_state"
		if not used.has(StringName(row.world_id)) or items.has(StringName(row.world_id)) or _inventory.get_definition(row.item_id).is_empty():
			return &"invalid_pickup_state"
		if not _integer(row.quantity) or row.quantity <= 0 or row.quantity > 1000000:
			return &"invalid_pickup_state"
		if not row.position is Array or row.position.size() != 2 or not _number(row.position[0]) or not _number(row.position[1]):
			return &"invalid_pickup_state"
		items[StringName(row.world_id)] = {"world_id":StringName(row.world_id), "map_id":map_id,
			"item_id":StringName(row.item_id), "quantity":int(row.quantity), "position":Vector2(row.position[0],row.position[1])}
	_items = items
	_used_ids = used
	return &""


func _integer(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) == floor(float(value)) and absf(float(value)) < 2147483647


func _number(value: Variant) -> bool:
	return (value is float or value is int) and is_finite(float(value))
