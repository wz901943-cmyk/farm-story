extends SceneTree
## 在实际院落场景中走路、碰撞和投递普通鼠标/按键事件。
## 遥置位置仅用于边界布置；所有参考走线用真实角色物理移动。

const ROOM = preload("res://scenes/demo/courtyard_graybox.tscn")
const Rules = preload("res://scripts/demo/courtyard_rules.gd")
const World = preload("res://scripts/demo/loop_world.gd")
const Store = preload("res://scripts/demo/courtyard_store.gd")
const OldWorld = preload("res://scripts/demo/loop_world.gd")
const OldStore = preload("res://scripts/demo/loop_store.gd")
const OldRules = preload("res://scripts/demo/loop_rules.gd")
const FaultStore = preload("res://tests/fixtures/loop_fault_store.gd")
var room: Node2D
var checks: Array[Dictionary] = []
var routes: Array[Dictionary] = []
var test_root: String


func _init() -> void:
	call_deferred("_run")


func _frames(count: int = 3) -> void:
	for i in range(count):
		await physics_frame
		await process_frame


func _check(name: String, ok: bool) -> void:
	checks.append({"name":name, "passed":ok})


func _point(cell: Vector2i) -> Vector2:
	return Rules.ORIGIN + (Vector2(cell) + Vector2.ONE * 0.5) * Rules.CELL_SIZE


func _screen(point: Vector2) -> Vector2:
	return room.get_canvas_transform() * point


func _click(point: Vector2) -> void:
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event, true)
		await _frames()


func _key(key: int) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = pressed
		root.push_input(event, true)
		await _frames()


func _move(direction: Vector2) -> void:
	for action in ["move_left", "move_right", "move_up", "move_down"]:
		Input.action_release(action)
	if direction.x > 0.1: Input.action_press("move_right")
	if direction.x < -0.1: Input.action_press("move_left")
	if direction.y > 0.1: Input.action_press("move_down")
	if direction.y < -0.1: Input.action_press("move_up")


func _walk(target: Vector2) -> int:
	var ticks := 0
	var limit := ceili(room.player.position.distance_to(target) / 3.0) + 20
	while room.player.position.distance_to(target) > 0.9 and ticks < limit:
		_move(target - room.player.position)
		await _frames(1)
		ticks += 1
	_move(Vector2.ZERO)
	return ticks


func _new_room() -> void:
	room = ROOM.instantiate()
	root.add_child(room)
	await _frames(8)
	var disk := Store.new()
	disk.configure(test_root.path_join("normal"), World.from_snapshot.bind(Rules))
	room.store = disk
	room._show_menu()
	await _frames()


func _geometry() -> void:
	var query := PhysicsShapeQueryParameters2D.new()
	var circle := CircleShape2D.new()
	circle.radius = Rules.FEET_RADIUS - 0.01
	query.shape = circle
	query.exclude = [room.player.get_rid()]
	var points: Array[Vector2] = []
	for rect: Rect2 in Rules.SOLIDS.values():
		points.append(rect.get_center())
		for gap in [9.0, 11.0]:
			points.append(Vector2(rect.position.x - gap, rect.get_center().y))
			points.append(Vector2(rect.end.x + gap, rect.get_center().y))
			points.append(Vector2(rect.get_center().x, rect.position.y - gap))
			points.append(Vector2(rect.get_center().x, rect.end.y + gap))
	points.append_array([Vector2(10, 360), Vector2(9, 360), Vector2(1719, 696), Vector2(1632, 792), Vector2(328, 232)])
	var mismatch: Array = []
	for point in points:
		query.transform = Transform2D(0, point)
		var clear := room.get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()
		if clear != Rules.valid_position(point):
			mismatch.append([point, clear])
	_check("physics_matches_world_validator_%d_boundary_samples" % points.size(), mismatch.is_empty())
	if not mismatch.is_empty(): print("GEOMETRY_MISMATCH=", mismatch)


func _routes() -> void:
	var graph := AStarGrid2D.new()
	var grid_size := Vector2i(Rules.SIZE / 12) + Vector2i.ONE
	graph.region = Rect2i(Vector2i.ZERO, grid_size)
	graph.cell_size = Vector2(12, 12)
	graph.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	graph.update()
	for y in range(grid_size.y):
		for x in range(grid_size.x):
			graph.set_point_solid(Vector2i(x, y), not Rules.valid_position(Vector2(x, y) * 12))
	for id in Rules.APPROACHES:
		var target: Vector2 = Rules.APPROACHES[id]
		var path := graph.get_point_path(Vector2i((room.player.position / 12).round()), Vector2i((target / 12).round()))
		var ticks := 0
		var reached := not path.is_empty()
		for point in path:
			ticks += await _walk(point)
			if room.player.position.distance_to(point) > 0.9:
				reached = false
				break
		_check("physical_walk_reaches_"+id, reached and room.player.position.distance_to(target) < 1)
		routes.append({"name":id, "physics_ticks":ticks, "simulated_seconds":ticks / 60.0, "reached":reached})
	# 灶台出发到小聚区：沿田北侧横道、主路及竹床南侧走，不踏入菜地。
	room.player.position = Rules.APPROACHES.kitchen
	await _frames()
	var serving_ticks := 0
	var serving_clear := true
	for target in [Vector2(1080, 288), Vector2(768, 288), Vector2(768, 444), Rules.APPROACHES.gathering]:
		serving_ticks += await _walk(target)
		serving_clear = serving_clear and room.player.position.distance_to(target) < 1
	routes.append({"name":"kitchen_to_gathering_lane", "physics_ticks":serving_ticks, "simulated_seconds":serving_ticks / 60.0, "reached":serving_clear})
	_check("kitchen_to_gathering_lane_physically_walked", serving_clear)
	# 新南缘走道从荷塘西侧横穿到主路，不以农田本身可穿行掩盖窄路。
	room.player.position = Vector2(1152, 672)
	await _frames()
	await _walk(Vector2(768, 672))
	_check("farm_south_lane_physically_walked", room.player.position.distance_to(Vector2(768, 672)) < 1)
	# 桌椅/三名村民摆好后实际绕桌一圈，并从东侧靠近上菜口。
	room.player.position = Vector2(384, 348)
	await _frames()
	var around_clear := true
	for target in [Vector2(576, 348), Vector2(576, 552), Vector2(384, 552), Vector2(384, 348)]:
		await _walk(target)
		around_clear = around_clear and room.player.position.distance_to(target) < 1
	_check("gathering_table_chairs_allow_full_walk_around", around_clear)
	room.player.position = Vector2(768, 444)
	await _frames()
	await _walk(Rules.SERVING_APPROACH)
	_check("east_serving_approach_clear_with_furniture", room.player.position.distance_to(Rules.SERVING_APPROACH) < 1)
	# 两格横道同时检查靠北/靠南的两条真实步行线，不能仅中心线能过。
	var lane_clear := true
	for y in [252.0, 324.0]:
		room.player.position = Vector2(1080, y)
		await _frames()
		await _walk(Vector2(768, y))
		lane_clear = lane_clear and room.player.position.distance_to(Vector2(768, y)) < 1
	_check("north_lane_both_sides_physically_walkable", lane_clear)
	# 已公开的远端参考折线：用角色连续走，不把坐标长度当物理实走。
	room.player.position = Vector2(144, 264)
	await _frames()
	var ticks := 0
	var passed := true
	for target in [Vector2(144, 600), Vector2(768, 600), Vector2(768, 840), Vector2(1488, 840), Vector2(1488, 240)]:
		ticks += await _walk(target)
		passed = passed and room.player.position.distance_to(target) < 1
	routes.append({"name":"far_reference_walk", "physics_ticks":ticks, "simulated_seconds":ticks / 60.0, "reached":passed})
	_check("far_reference_physically_walked_under_20_simulated_seconds", passed and ticks / 60.0 < 20)
	# 尝试从码头走入两侧水域、从桥前越过栏杆以及穿过南墙。
	for sample in [[Vector2(1632, 792), Vector2.UP], [Vector2(1632, 792), Vector2.DOWN], [Vector2(1488, 204), Vector2.RIGHT], [Vector2(1008, 696), Vector2.DOWN]]:
		room.player.position = sample[0]
		_move(sample[1])
		await _frames(25)
		_move(Vector2.ZERO)
		_check("physical_water_wall_rail_stops_"+str(sample), Rules.valid_position(room.player.position) and room.player.position.distance_to(sample[0]) < 30)


func _ui_rect(control: Control) -> Array:
	var r := control.get_global_rect()
	return [r.position.x, r.position.y, r.size.x, r.size.y]


func _run() -> void:
	var expected_main := "res://scenes/demo/courtyard_graybox.tscn"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--test-root="):
			test_root = arg.trim_prefix("--test-root=")
		elif arg.begins_with("--expected-main="):
			expected_main = arg.trim_prefix("--expected-main=")
	if not test_root.begins_with("D:/farm/artifacts/"):
		quit(2)
		return
	root.size = Vector2i(1280, 720)
	await _new_room()
	_check("main_scene_matches_explicit_expected_entry", ProjectSettings.get_setting("application/run/main_scene") == expected_main)
	_check("map_menu_blocks_world", room.modal_kind == "menu" and room.world == null and not room.player.is_physics_processing())
	var layout := {"menu":{}}
	for key in room.menu_buttons:
		layout.menu[key] = _ui_rect(room.menu_buttons[key])
	await _click(room.menu_buttons.a_new.get_global_rect().get_center())
	_check("new_game_uses_map_and_no_formal_save", room.world.capture().rules == Rules.ID and room.player.position == Rules.START and not room.store.inspect_slot("a").exists)
	var view := room.get_canvas_transform()
	_check("spawn_view_sees_pond_and_river", Rules.WORLD_VIEW.has_point(view * Vector2(1296, 456)) and Rules.WORLD_VIEW.has_point(view * Vector2(1560, 400)))
	_check("farm_is_36_unblocked_cells", room.grid.grid_dimensions == Vector2i(6, 6) and room.grid.blocked_cells.is_empty())
	_geometry()
	await _routes()
	for size in [Vector2i(1280, 720), Vector2i(960, 540), Vector2i(1600, 900)]:
		root.size = size
		await _frames()
		for point in [Vector2(132, 84), Vector2(1488, 84), Vector2(132, 840), Vector2(1632, 792)]:
			room.player.position = point
			await _frames()
			_check("camera_roundtrip_"+str(size)+str(point), (room.get_canvas_transform().affine_inverse() * _screen(point)).distance_to(point) < 0.01 and Rules.WORLD_VIEW.has_point(_screen(point)))
		var cell := Vector2i(2 if size.x == 1280 else (3 if size.x == 960 else 4), 2)
		room.player.position = _point(cell) + Vector2(0, 45)
		await _frames()
		await _key(KEY_1)
		await _click(_screen(_point(cell)))
		_check("resized_camera_actual_mouse_tills_"+str(size), room.grid.selected_cell == cell and room.world.farm.get_plot(Rules.MAP, cell).tilled)
	root.size = Vector2i(1280, 720)
	room.player.position = _point(Vector2i.ZERO) + Vector2(0, 60)
	await _frames()
	await _key(KEY_1)
	await _click(_screen(_point(Vector2i.ZERO)))
	await _key(KEY_3)
	await _click(_screen(_point(Vector2i.ZERO)))
	await _key(KEY_2)
	await _click(_screen(_point(Vector2i.ZERO)))
	_check("camera_mouse_till_plant_water", room.world.farm.get_plot(Rules.MAP, Vector2i.ZERO).watered and room.world.inventory.get_slot(2).quantity == 1)
	room.player.position = _point(Vector2i(5, 5)) + Vector2(0, 40)
	await _frames()
	await _key(KEY_1)
	await _click(_screen(_point(Vector2i(5, 5))))
	await _key(KEY_4)
	await _click(_screen(_point(Vector2i(5, 5))))
	await _key(KEY_2)
	await _click(_screen(_point(Vector2i(5, 5))))
	_check("far_corner_camera_mouse_works", room.world.farm.get_plot(Rules.MAP, Vector2i(5, 5)).watered and room.world.inventory.get_slot(3).quantity == 1)
	var before: Dictionary = room.world.capture()
	await _click(room.hotbar.buttons[3].get_global_rect().get_center())
	_check("hotbar_never_clicks_through", room.world.capture().plots == before.plots and room.world.inventory.get_selection().slot_index == 3)
	# 让床的投影落在HUD下面，验证_input阶段也不会越过HUD命中床。
	room.player.position = Vector2(396, 612)
	await _frames()
	var under_hud := _screen(Rules.BED)
	_check("bed_projection_is_under_header_for_test", under_hud.y < 112)
	var prior_message: String = room.message.text
	await _click(under_hud)
	_check("header_bed_projection_does_not_open_dialog", room.modal_kind == "" and room.world.day == 1 and room.message.text == prior_message)
	# 修复过的圆角站位在新地图仍有效。
	room.player.position = Vector2(328, 232)
	await _frames()
	await _click(_screen(Rules.BED))
	_check("new_bed_corner_opens_sleep", room.modal_kind == "sleep")
	before = room.world.capture()
	layout.dialogs = {"confirm":_ui_rect(room.primary_button), "cancel":_ui_rect(room.cancel_button)}
	await _key(KEY_D)
	await _key(KEY_1)
	await _click(Vector2(720, 280))
	_check("sleep_modal_blocks_world_and_selection", room.world.capture() == before)
	await _click(room.cancel_button.get_global_rect().get_center())
	_check("sleep_cancel_no_disk_or_day_change", room.world.day == 1 and not room.store.inspect_slot("a").exists)
	await _click(_screen(Rules.BED))
	var normal: RefCounted = room.store
	var faulty := FaultStore.new()
	faulty.configure(test_root.path_join("fault"), World.from_snapshot.bind(Rules))
	faulty.fault = "write"
	room.store = faulty
	await _click(room.primary_button.get_global_rect().get_center())
	_check("map_save_failure_keeps_day_and_modal", room.world.day == 1 and room.modal_kind == "save_error")
	await _click(room.primary_button.get_global_rect().get_center())
	room.store = normal
	await _click(_screen(Rules.BED))
	await _click(room.primary_button.get_global_rect().get_center())
	_check("sleep_saves_map_wakes_and_rebinds", room.world.day == 2 and room.player.position == Rules.WAKE and room.hotbar._inventory == room.world.inventory and room.store.load_world("a").world.rules == Rules.ID)
	room.player.position = _point(Vector2i.ZERO) + Vector2(0, 60)
	await _frames()
	await _click(_screen(_point(Vector2i.ZERO)))
	_check("mature_camera_harvest_into_hotbar", room.world.inventory.get_slot(4).item_id == &"chives" and room.world.inventory.get_slot(4).quantity == 1)
	room._leave_world()
	await _frames()
	await _click(room.menu_buttons.a_continue.get_global_rect().get_center())
	_check("continue_restores_saved_morning_and_camera", room.world.day == 2 and room.player.position == Rules.WAKE and room.world.inventory.get_slot(4).quantity == 0 and room.world.farm.is_mature(room.world.farm.get_plot(Rules.MAP, Vector2i.ZERO)))
	await _click(_screen(Rules.BED))
	_check("day_two_does_not_open_day_three", room.modal_kind == "complete" and room.world.day == 2)
	await _click(room.primary_button.get_global_rect().get_center())
	before = room.world.capture()
	for id in ["kitchen", "pigpen", "chicken_coop", "lotus", "sale"]:
		room.player.position = Rules.APPROACHES[id]
		await _frames()
		await _click(_screen(Rules.SOLIDS[id].get_center()))
		_check("facility_only_placeholder_"+id, room.world.inventory.export_state() == before.inventory and room.world.day == 2 and room.modal_kind == "")
	# 把旧规则档放入另一个隔离槽，菜单与底层都拒绝覆盖。
	var old := OldStore.new()
	old.configure(test_root.path_join("foreign"), OldWorld.from_snapshot)
	OldWorld.new_game("b").sleep(old, OldRules.WAKE)
	var original := FileAccess.get_file_as_string(old.path_for("b"))
	var foreign := Store.new()
	foreign.configure(old.root_path, World.from_snapshot.bind(Rules))
	room.store = foreign
	room._leave_world()
	await _frames()
	await _click(room.menu_buttons.b_new.get_global_rect().get_center())
	_check("foreign_save_new_game_rejected_by_ui", room.modal_kind == "menu_error" and FileAccess.get_file_as_string(old.path_for("b")) == original)
	var f := FileAccess.open(test_root.get_base_dir().path_join("ui-layout.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(layout, "\t"))
	f.close()
	var failures := 0
	for check in checks:
		if not check.passed: failures += 1
	room.queue_free()
	await _frames()
	print("COURTYARD_SCENE=", JSON.stringify({"result":"PASS" if failures == 0 else "FAIL", "count":checks.size(), "failures":failures, "checks":checks, "routes":routes, "route_timing":"physics simulation at 60Hz, not real wall time"}))
	quit(0 if failures == 0 else 1)
