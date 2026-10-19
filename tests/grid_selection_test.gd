extends SceneTree
## Exercises the shipped scene with viewport mouse events, UI routing and physics.

const ROOM = preload("res://scenes/prototype/grid_selection.tscn")
var room: Node2D
var grid: Node2D
var player: CharacterBody2D
var checks: Array[Dictionary] = []
var confirmations: Array[Vector2i] = []
var ui_presses: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _frames(count: int = 2) -> void:
	for index in range(count):
		await physics_frame
		await process_frame


func _check(label: String, passed: bool, detail: Dictionary = {}) -> void:
	checks.append({"name": label, "passed": passed, "detail": detail})
	if not passed:
		printerr("FAIL: ", label, " ", detail)


func _viewport_point(world_point: Vector2) -> Vector2:
	return grid.get_canvas_transform() * world_point


func _motion(world_point: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = _viewport_point(world_point)
	event.global_position = event.position
	root.push_input(event, true)
	await _frames()


func _button(world_point: Vector2, button: int = MOUSE_BUTTON_LEFT, pressed: bool = true) -> void:
	var event := InputEventMouseButton.new()
	event.position = _viewport_point(world_point)
	event.global_position = event.position
	event.button_index = button
	event.pressed = pressed
	root.push_input(event, true)
	await _frames()


func _click(world_point: Vector2, button: int = MOUSE_BUTTON_LEFT) -> void:
	await _button(world_point, button, true)
	await _button(world_point, button, false)


func _place(feet: Vector2) -> void:
	Input.action_release("move_right")
	player.position = feet
	player.velocity = Vector2.ZERO
	player.reset_physics_interpolation()
	await _frames()


func _run() -> void:
	room = ROOM.instantiate()
	root.add_child(room)
	current_scene = room
	grid = room.get_node("GridSelection")
	player = room.get_node("Player")
	grid.selection_confirmed.connect(func(cell: Vector2i): confirmations.append(cell))
	_check("startup_waits_for_physics", grid.classify(Vector2(280,400)).state == "pending")
	await _frames(4)
	_check("approved_playtest_parameters", grid.cell_size == 48 and grid.interaction_distance == 96.0)
	_check("half_open_origin", grid.cell_at_world(Vector2(64,184)) == Vector2i(0,0))
	_check("floor_negative_x", grid.cell_at_world(Vector2(63.9,208)) == Vector2i(-1,0))
	_check("floor_negative_y", grid.cell_at_world(Vector2(88,183.9)) == Vector2i(0,-1))
	_check("last_interior_point", grid.cell_at_world(Vector2(1215.9,615.9)) == Vector2i(23,8))
	_check("right_edge_excluded", grid.classify(Vector2(1216,400)).state == "outside")
	_check("bottom_edge_excluded", grid.classify(Vector2(300,616)).state == "outside")
	var roundtrip := true
	for row in range(9):
		for column in range(24):
			var cell := Vector2i(column,row)
			roundtrip = roundtrip and grid.cell_at_world(grid.cell_center_world(cell)) == cell
	_check("all_216_center_coordinate_roundtrips", roundtrip)
	_check("static_obstacle_intersections", grid.blocked_cells.size() == 24, {"blocked_count":grid.blocked_cells.size()})
	_check("partial_block_overlap_is_blocked", grid.classify(grid.cell_center_world(Vector2i(11,2))).state == "blocked")
	_check("small_obstacle_blocked", grid.classify(grid.cell_center_world(Vector2i(18,6))).state == "blocked")
	var near: Vector2 = grid.cell_center_world(Vector2i(4,4))
	_check("player_not_a_blocker", grid.classify(near).state == "valid")
	var target: Vector2 = grid.cell_center_world(Vector2i(6,4))
	await _place(target - Vector2(96,0))
	_check("distance_exactly_96_inclusive", grid.classify(target).state == "valid")
	await _place(target - Vector2(96.01,0))
	_check("distance_just_over_96_rejected", grid.classify(target).state == "too_far")
	await _place(target - Vector2(95.99,0))
	_check("distance_just_inside_96_allowed", grid.classify(target).state == "valid")
	await _place(target - Vector2(80,80))
	_check("diagonal_uses_euclidean_distance", grid.classify(target).state == "too_far")
	await _place(target - Vector2(60,60))
	_check("near_diagonal_allowed", grid.classify(target).state == "valid")
	await _place(Vector2(300,420))
	await _motion(near)
	_check("near_hover_valid", grid.hover_cell == Vector2i(4,4) and grid.hover_state == "valid")
	await _click(near)
	_check("left_click_confirms_once", grid.selected_cell == Vector2i(4,4) and confirmations.size() == 1)
	await _button(near, MOUSE_BUTTON_LEFT, true)
	var held_count := confirmations.size()
	await _frames(10)
	_check("held_mouse_does_not_repeat", confirmations.size() == held_count)
	await _button(near, MOUSE_BUTTON_LEFT, false)
	_check("release_does_not_confirm", confirmations.size() == held_count)
	var far: Vector2 = grid.cell_center_world(Vector2i(20,2))
	await _motion(far)
	_check("far_hover_identified", grid.hover_state == "too_far" and grid.hover_cell == Vector2i(20,2))
	await _click(far)
	_check("far_click_preserves_selection", grid.selected_cell == Vector2i(4,4) and confirmations.size() == held_count)
	await _click(grid.cell_center_world(Vector2i(13,3)))
	_check("blocked_click_preserves_selection", grid.selected_cell == Vector2i(4,4) and confirmations.size() == held_count)
	for point in [Vector2(50,420),Vector2(1220,420),Vector2(300,175),Vector2(300,640)]:
		await _click(point)
	_check("four_outside_clicks_preserve_selection", confirmations.size() == held_count and grid.selected_cell == Vector2i(4,4))
	_check("outside_hides_hover", grid.hover_cell == Vector2i(-1,-1))
	await _click(near, MOUSE_BUTTON_RIGHT)
	await _click(near, MOUSE_BUTTON_WHEEL_UP)
	_check("right_and_wheel_do_not_confirm", confirmations.size() == held_count)
	await _motion(near)
	await _click(grid.cell_center_world(Vector2i(5,4)))
	_check("click_uses_event_position_not_cached_hover", grid.selected_cell == Vector2i(5,4) and confirmations.size() == held_count + 1)
	await _place(Vector2(300,420))
	await _motion(near)
	await _place(Vector2(520,420))
	await _click(near)
	_check("click_rechecks_current_distance", grid.selected_cell == Vector2i(5,4) and confirmations.size() == held_count + 1)
	await _place(Vector2(300,420))
	var reachable: Vector2 = grid.cell_center_world(Vector2i(7,4))
	await _motion(reachable)
	_check("stationary_pointer_starts_far", grid.hover_state == "too_far")
	Input.action_press("move_right")
	await _frames(24)
	Input.action_release("move_right")
	await _frames()
	_check("stationary_pointer_updates_as_player_moves", grid.hover_state == "valid" and grid.hover_cell == Vector2i(7,4), {"feet":str(player.position)})
	await _place(Vector2(300,420))
	var panel := Panel.new()
	panel.position = near - Vector2(24,24)
	panel.size = Vector2(48,48)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			ui_presses += 1
			panel.accept_event())
	room.get_node("HUD").add_child(panel)
	await _frames()
	var before_ui := confirmations.size()
	await _motion(near)
	await _click(near)
	_check("ui_over_valid_cell_consumes_click", ui_presses == 1 and confirmations.size() == before_ui)
	panel.queue_free()
	await _frames()
	await _click(Vector2(200,90))
	_check("header_ui_does_not_confirm", confirmations.size() == before_ui)
	await _motion(near)
	root.mouse_exited.emit()
	await _frames()
	_check("window_exit_clears_hover", grid.hover_cell == Vector2i(-1,-1))
	await _motion(near)
	grid.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await _frames()
	_check("focus_loss_clears_hover", grid.hover_cell == Vector2i(-1,-1))
	root.canvas_transform = Transform2D(0, Vector2(80,30))
	await _motion(near)
	await _click(near)
	_check("translated_canvas_mouse_mapping", grid.hover_cell == Vector2i(4,4) and grid.selected_cell == Vector2i(4,4))
	root.canvas_transform = Transform2D(Vector2(0.75,0),Vector2(0,0.75),Vector2(20,10))
	await _motion(target)
	await _click(target)
	_check("scaled_canvas_mouse_mapping", grid.hover_cell == Vector2i(6,4) and grid.selected_cell == Vector2i(6,4))
	root.canvas_transform = Transform2D.IDENTITY
	var failures := 0
	for check in checks:
		if not check.passed:
			failures += 1
	print("P1_04_RESULT=", JSON.stringify({"result":"PASS" if failures == 0 else "FAIL", "checks":checks,"count":checks.size(),"failures":failures}))
	quit(0 if failures == 0 else 1)
