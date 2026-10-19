extends RefCounted
## Single-main-thread farm operations. State is independent of scene/UI nodes.

signal changed(map_id: StringName, cell: Vector2i)

const Inventory = preload("res://scripts/model/inventory.gd")

var _inventory: RefCounted
var _maps: Dictionary = {}
var _busy: bool = false


func configure(inventory: RefCounted) -> StringName:
	if _inventory != null:
		return &"already_configured"
	if not inventory is Inventory or inventory.capacity() <= 0:
		return &"invalid_inventory"
	_inventory = inventory
	return &""


func register_map(map_id: StringName, origin: Vector2, cell_size: int, dimensions: Vector2i,
		blocked_cells: Array[Vector2i], max_distance: float, map_to_world: Transform2D = Transform2D.IDENTITY) -> StringName:
	if _busy:
		return &"busy"
	if _inventory == null:
		return &"not_configured"
	if map_id == &"" or not origin.is_finite() or cell_size <= 0 or dimensions.x <= 0 or dimensions.y <= 0:
		return &"invalid_map"
	if not is_finite(max_distance) or max_distance <= 0 or not map_to_world.is_finite() or is_zero_approx(map_to_world.determinant()):
		return &"invalid_map"
	if _maps.has(map_id):
		return &"duplicate_map"
	var blocked: Dictionary = {}
	for cell in blocked_cells:
		if cell.x < 0 or cell.y < 0 or cell.x >= dimensions.x or cell.y >= dimensions.y:
			return &"invalid_map"
		blocked[cell] = true
	_maps[map_id] = {"origin":origin, "cell_size":cell_size, "dimensions":dimensions,
		"blocked":blocked, "max_distance":max_distance, "transform":map_to_world, "plots":{}}
	return &""


func get_plot(map_id: StringName, cell: Vector2i) -> Dictionary:
	if not _maps.has(map_id) or not _inside(_maps[map_id], cell):
		return {}
	return _maps[map_id].plots.get(cell, _empty_plot()).duplicate(true)


func get_plots(map_id: StringName) -> Dictionary:
	return _maps[map_id].plots.duplicate(true) if _maps.has(map_id) else {}


func try_apply(map_id: StringName, cell: Vector2i, feet: Vector2) -> Dictionary:
	if _busy:
		return _result(false, &"busy")
	_busy = true
	var result := _apply(map_id, cell, feet)
	_busy = false
	return result


func _apply(map_id: StringName, cell: Vector2i, feet: Vector2) -> Dictionary:
	if _inventory == null:
		return _result(false, &"not_configured")
	if not _maps.has(map_id):
		return _result(false, &"unknown_map")
	var map: Dictionary = _maps[map_id]
	if not _inside(map, cell):
		return _result(false, &"outside")
	if map.blocked.has(cell):
		return _result(false, &"blocked")
	var center: Vector2 = map.transform * (map.origin + (Vector2(cell) + Vector2.ONE * 0.5) * map.cell_size)
	if not feet.is_finite() or feet.distance_to(center) > map.max_distance:
		return _result(false, &"too_far")
	var selection: Dictionary = _inventory.get_selection()
	if selection.slot_index < 0:
		return _result(false, &"no_selection")
	if selection.quantity <= 0:
		return _result(false, &"empty_slot")
	var definition: Dictionary = _inventory.get_definition(selection.item_id)
	var action: StringName = &"plant" if definition.kind == "seed" else definition.tool_action
	var plot := get_plot(map_id, cell)
	match action:
		&"till":
			if plot.tilled:
				return _result(false, &"already_tilled")
			plot.tilled = true
		&"plant":
			if not plot.tilled:
				return _result(false, &"not_tilled")
			if plot.seed_id != &"":
				return _result(false, &"already_seeded")
			plot.seed_id = selection.item_id
		&"water":
			if not plot.tilled:
				return _result(false, &"not_tilled")
			if plot.watered:
				return _result(false, &"already_watered")
			plot.watered = true
		_:
			return _result(false, &"unsupported_item")
	# No awaits or callbacks until BOTH authoritative states have been committed.
	if _inventory.begin_batch() != &"":
		return _result(false, &"inventory_busy")
	if action == &"plant":
		var removed: Dictionary = _inventory.try_remove(selection.slot_index, 1)
		if not removed.ok:
			_inventory.end_batch()
			return _result(false, removed.reason)
	map.plots[cell] = plot
	_inventory.end_batch()
	changed.emit(map_id, cell)
	return _result(true, action)


func _inside(map: Dictionary, cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < map.dimensions.x and cell.y < map.dimensions.y


func _empty_plot() -> Dictionary:
	return {"tilled":false, "seed_id":&"", "watered":false}


func _result(ok: bool, reason: StringName) -> Dictionary:
	return {"ok":ok, "reason":reason}
