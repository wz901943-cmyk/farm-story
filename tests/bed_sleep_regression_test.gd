extends SceneTree
## 竹床边角回归：实际物理形状、鼠标确认、换日读档与真正写盘故障分开验证。

const ROOM = preload("res://scenes/demo/daily_loop.tscn")
const Rules = preload("res://scripts/demo/loop_rules.gd")
const World = preload("res://scripts/demo/loop_world.gd")
const FaultStore = preload("res://tests/fixtures/loop_fault_store.gd")
var room: Node2D
var test_root: String
var checks: Array[Dictionary] = []


func _init() -> void:
	call_deferred("_run")


func _check(label: String, passed: bool) -> void:
	checks.append({"name":label, "passed":passed})


func _frames(count: int = 3) -> void:
	for i in range(count):
		await physics_frame
		await process_frame


func _click(point: Vector2) -> void:
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event, true)
		await _frames()


func _button(button: Button) -> void:
	await _click(button.get_global_rect().get_center())


func _new_world(label: String) -> void:
	if room != null:
		room.queue_free()
		await _frames()
	room = ROOM.instantiate()
	root.add_child(room)
	await _frames(7)
	var store := FaultStore.new()
	assert(store.configure(test_root.path_join(label), World.from_snapshot))
	room.store = store
	room._show_menu()
	# 菜单刚重建，需等容器完成布局后再根据按钮矩形发送鼠标事件。
	await _frames()
	await _button(room.menu_buttons.a_new)


func _collision_count(point: Vector2) -> int:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = room.player.get_node("Feet").shape
	query.transform = Transform2D(0, point)
	query.exclude = [room.player.get_rid()]
	return room.player.get_world_2d().direct_space_state.intersect_shape(query).size()


func _run() -> void:
	test_root = "D:/farm/artifacts/bed-sleep-" + str(Time.get_ticks_usec())
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--test-root="):
			test_root = argument.trim_prefix("--test-root=")
	root.size = Vector2i(1280, 720)
	var points := {
		"top_left":Vector2(872,276), "top_right":Vector2(1008,276),
		"bottom_left":Vector2(872,356), "bottom_right":Vector2(1008,356),
		"top":Vector2(940,273), "right":Vector2(1011,320),
		"bottom":Vector2(940,359), "left":Vector2(869,320),
	}
	for label in points:
		await _new_world(label)
		var point: Vector2 = points[label]
		_check(label+"_real_feet_radius_matches_rule", is_equal_approx(room.player.get_node("Feet").shape.radius, Rules.FEET_RADIUS))
		_check(label+"_physically_free_and_within_reach", _collision_count(point) == 0 and point.distance_to(Rules.BED) <= Rules.DISTANCE)
		room.player.position = point
		await _frames()
		var before: Dictionary = room.world.capture()
		_check(label+"_world_position_tracks_walkable_point", Rules.valid_position(point) and room.world.player_position == point)
		# 角落位置必须同样支持纯快照读回，不能只绕过睡觉入口的检查。
		_check(label+"_snapshot_decodes_at_corner", World.from_snapshot(before).ok)
		await _click(Rules.BED)
		_check(label+"_normal_click_opens_sleep", room.modal_kind == "sleep")
		if room.modal_kind != "sleep":
			continue
		await _button(room.cancel_button)
		_check(label+"_cancel_keeps_day_and_disk", room.world.capture() == before and not room.store.inspect_slot("a").exists)
		await _click(Rules.BED)
		await _button(room.primary_button)
		var loaded: Dictionary = room.store.load_world("a")
		_check(label+"_confirm_saves_and_wakes", room.modal_kind == "" and room.world.day == 2 and room.player.position == Rules.WAKE and loaded.ok)
		_check(label+"_reload_is_valid_day_two", loaded.ok and World.from_snapshot(loaded.world).ok and loaded.world.day == 2)
	# 真正碰撞/越界的位置仍要拒绝；不是把所有靠近竹床的位置都放行。
	await _new_world("rejections")
	for point in [Vector2(940,320), Vector2(874,278), Vector2(940,280), Vector2(55,300), Vector2.INF]:
		var before: Dictionary = room.world.capture()
		var result: Dictionary = room.world.sleep(room.store, point)
		_check("invalid_"+str(point), not Rules.valid_position(point) and result.reason == &"invalid_position" and room.world.capture() == before and not room.store.inspect_slot("a").exists)
	_check("corner_overlap_detected_by_physics", _collision_count(Vector2(874,278)) > 0)
	# 有效位置但太远：只提示走近，不弹保存失败，也不写盘。
	room.player.position = Rules.START
	await _frames()
	await _click(Rules.BED)
	_check("far_click_is_distance_feedback", room.modal_kind == "" and room.message.text.contains("走近") and not room.store.inspect_slot("a").exists)
	# 模拟确认弹出后外部改变位置，验证提交阶段仍复核，并正确区分提示。
	for point in [Rules.START, Rules.BED]:
		room.player.position = Rules.WAKE
		await _frames()
		await _click(Rules.BED)
		var before: Dictionary = room.world.capture()
		room.player.position = point
		await _button(room.primary_button)
		_check("changed_position_"+str(point), room.modal_kind == "sleep_unavailable" and room.world.day == 1 and room.world.capture() == before and not room.store.inspect_slot("a").exists)
		await _button(room.primary_button)
	room.player.position = Rules.BED
	await _frames()
	await _click(Rules.BED)
	_check("invalid_click_is_position_feedback", room.modal_kind == "" and room.message.text.contains("站稳") and not room.store.inspect_slot("a").exists)
	# 写盘失败保持原语义：不换日、不清空世界，解除故障后原地可重试。
	room.player.position = Vector2(872,276)
	await _frames()
	var before: Dictionary = room.world.capture()
	room.store.fault = "write"
	await _click(Rules.BED)
	await _button(room.primary_button)
	_check("actual_write_failure_remains_save_error", room.modal_kind == "save_error" and room.world.capture() == before and not room.store.load_world("a").ok)
	room.store.fault = ""
	await _button(room.primary_button)
	await _click(Rules.BED)
	await _button(room.primary_button)
	_check("corner_retry_saves_once", room.modal_kind == "" and room.world.day == 2 and room.store.load_world("a").world.day == 2)
	room.queue_free()
	await _frames()
	var failures := 0
	for check in checks:
		if not check.passed:
			failures += 1
	print("BED_SLEEP_REGRESSION=", JSON.stringify({"result":"PASS" if failures == 0 else "FAIL", "count":checks.size(), "failures":failures, "checks":checks}))
	quit(0 if failures == 0 else 1)
