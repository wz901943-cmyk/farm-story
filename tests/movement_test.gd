extends SceneTree
## Runs the shipped scene/controller through real input events and physics ticks.
## No third-party framework and no test-only hooks in the game.

const ROOM = preload("res://scenes/prototype/movement.tscn")
const KEYS := [KEY_A, KEY_D, KEY_W, KEY_S, KEY_SHIFT]
var room: Node2D
var player: CharacterBody2D
var checks: Array[Dictionary] = []
var tick_rate: int = 60


func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--tick-rate="):
			tick_rate = int(argument.get_slice("=", 1))
	Engine.physics_ticks_per_second = tick_rate
	call_deferred("_run")


func _frames(count: int) -> void:
	for index in range(count):
		await physics_frame
		await process_frame


func _key(code: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _press(codes: Array) -> void:
	for code in codes:
		_key(code, true)


func _reset(at: Vector2 = Vector2(300, 420)) -> void:
	for code in KEYS:
		_key(code, false)
	await _frames(2)
	player.position = at
	player.velocity = Vector2.ZERO
	player.reset_physics_interpolation()
	await _frames(2)


func _check(label: String, passed: bool, detail: Dictionary = {}) -> void:
	checks.append({"name": label, "passed": passed, "detail": detail})
	if not passed:
		printerr("FAIL: ", label, " ", detail)


func _motion(label: String, codes: Array, direction: Vector2, speed: float) -> void:
	await _reset()
	var start := player.position
	_press(codes)
	var frames := tick_rate / 2
	await _frames(frames)
	var actual := player.position - start
	var expected := direction.normalized() * speed * float(frames) / tick_rate
	_check(label, actual.distance_to(expected) < 0.5, {
		"dx": actual.x, "dy": actual.y, "distance": actual.length(),
		"expected_distance": expected.length(), "tolerance_px": 0.5})


func _not_penetrating() -> bool:
	var probe := CircleShape2D.new()
	probe.radius = 9.7 # Ignore the engine's contact margin, catch actual penetration.
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = probe
	query.transform = player.global_transform
	query.exclude = [player.get_rid()]
	return player.get_world_2d().direct_space_state.intersect_shape(query).is_empty()


func _blocked(label: String, at: Vector2, codes: Array, expected: Vector2) -> void:
	await _reset(at)
	_press(codes)
	var clear := true
	for index in range(tick_rate):
		await _frames(1)
		clear = clear and _not_penetrating()
	_check(label, clear and player.position.distance_to(expected) < 0.4, {
		"x": player.position.x, "y": player.position.y,
		"expected_x": expected.x, "expected_y": expected.y, "no_penetration": clear})


func _run() -> void:
	room = ROOM.instantiate()
	root.add_child(room)
	current_scene = room
	player = room.get_node("Player")
	await _frames(3)
	var feet: CollisionShape2D = player.get_node("Feet")
	_check("approved_playtest_parameters", player.walk_speed == 180.0
		and player.run_speed == 300.0 and feet.shape is CircleShape2D
		and feet.shape.radius == 10.0)
	await _motion("idle", [], Vector2.ZERO, 0.0)
	await _motion("walk_A", [KEY_A], Vector2.LEFT, 180.0)
	await _motion("walk_D", [KEY_D], Vector2.RIGHT, 180.0)
	await _motion("walk_W", [KEY_W], Vector2.UP, 180.0)
	await _motion("walk_S", [KEY_S], Vector2.DOWN, 180.0)
	await _motion("walk_WD", [KEY_W, KEY_D], Vector2(1, -1), 180.0)
	await _motion("walk_WA", [KEY_W, KEY_A], Vector2(-1, -1), 180.0)
	await _motion("walk_SD", [KEY_S, KEY_D], Vector2(1, 1), 180.0)
	await _motion("walk_SA", [KEY_S, KEY_A], Vector2(-1, 1), 180.0)
	await _motion("run_A", [KEY_A, KEY_SHIFT], Vector2.LEFT, 300.0)
	await _motion("run_D", [KEY_D, KEY_SHIFT], Vector2.RIGHT, 300.0)
	await _motion("run_W", [KEY_W, KEY_SHIFT], Vector2.UP, 300.0)
	await _motion("run_S", [KEY_S, KEY_SHIFT], Vector2.DOWN, 300.0)
	await _motion("run_WD", [KEY_W, KEY_D, KEY_SHIFT], Vector2(1, -1), 300.0)
	await _motion("run_WA", [KEY_W, KEY_A, KEY_SHIFT], Vector2(-1, -1), 300.0)
	await _motion("run_SD", [KEY_S, KEY_D, KEY_SHIFT], Vector2(1, 1), 300.0)
	await _motion("run_SA", [KEY_S, KEY_A, KEY_SHIFT], Vector2(-1, 1), 300.0)
	await _motion("opposed_AD", [KEY_A, KEY_D], Vector2.ZERO, 0.0)
	await _motion("opposed_WS", [KEY_W, KEY_S], Vector2.ZERO, 0.0)
	await _motion("opposed_all", [KEY_A, KEY_D, KEY_W, KEY_S], Vector2.ZERO, 0.0)
	await _motion("cancel_WS_keep_D", [KEY_W, KEY_S, KEY_D], Vector2.RIGHT, 180.0)
	await _motion("shift_only", [KEY_SHIFT], Vector2.ZERO, 0.0)
	_key(KEY_D, true)
	await _frames(5)
	_key(KEY_D, false)
	await _frames(1)
	var stopped := player.position
	await _frames(5)
	_check("release_stops_without_drift", player.position.is_equal_approx(stopped)
		and player.velocity.is_zero_approx())
	await _reset()
	_press([KEY_D, KEY_SHIFT])
	await _frames(5)
	_key(KEY_SHIFT, false)
	await _frames(1)
	_check("release_shift_returns_to_walk", absf(player.velocity.length() - 180.0) < 0.01)
	player.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await _frames(1)
	var unfocused := player.position
	await _frames(5)
	_check("focus_loss_clears_movement", player.position.is_equal_approx(unfocused)
		and player.velocity.is_zero_approx() and not Input.is_action_pressed("move_right"))
	await _blocked("room_left_running", Vector2(100, 420), [KEY_A, KEY_SHIFT], Vector2(58.08, 420))
	await _blocked("room_right_running", Vector2(1180, 420), [KEY_D, KEY_SHIFT], Vector2(1221.92, 420))
	await _blocked("room_top_running", Vector2(300, 210), [KEY_W, KEY_SHIFT], Vector2(300, 178.08))
	await _blocked("room_bottom_running", Vector2(300, 600), [KEY_S, KEY_SHIFT], Vector2(300, 637.92))
	await _blocked("block_left_running", Vector2(570, 340), [KEY_D, KEY_SHIFT], Vector2(609.92, 340))
	await _blocked("block_right_running", Vector2(830, 340), [KEY_A, KEY_SHIFT], Vector2(790.08, 340))
	await _blocked("block_top_running", Vector2(700, 240), [KEY_S, KEY_SHIFT], Vector2(700, 279.92))
	await _blocked("block_bottom_running", Vector2(700, 440), [KEY_W, KEY_SHIFT], Vector2(700, 400.08))
	await _reset(Vector2(600, 310))
	_press([KEY_D, KEY_S])
	await _frames(tick_rate / 3)
	_check("wall_slide_continues_tangential_motion", _not_penetrating()
		and player.position.x > 609.5 and player.position.x < 610.2
		and player.position.y > 345.0 and player.position.y < 385.0,
		{"x": player.position.x, "y": player.position.y})
	await _reset()
	var failures := 0
	for check in checks:
		if not check.passed:
			failures += 1
	print("P1_03_RESULT=", JSON.stringify({"result": "PASS" if failures == 0 else "FAIL",
		"tick_rate": tick_rate, "checks": checks, "count": checks.size(), "failures": failures}))
	quit(0 if failures == 0 else 1)
