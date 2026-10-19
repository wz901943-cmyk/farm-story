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
