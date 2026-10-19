extends SceneTree
## GUI/viewport integration of the shipped agriculture scene.

const ROOM = preload("res://scenes/prototype/farming.tscn")
var room: Node2D
var grid: Node2D
var actor: Node
var inventory: RefCounted
var hotbar: PanelContainer
var checks: Array[Dictionary] = []
const NEAR := Vector2i(4,4)


func _init() -> void:
	call_deferred("_run")


func _frames(count: int = 3) -> void:
	for index in range(count):
		await physics_frame
		await process_frame


func _check(name: String, passed: bool) -> void:
	checks.append({"name":name,"passed":passed})


func _key(code: int) -> void:
	for pressed in [true,false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.keycode = code
		event.pressed = pressed
		root.push_input(event,true)
		await _frames()


func _mouse(point: Vector2, pressed: bool, button: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	var event := InputEventMouseButton.new()
	event.position = point
	event.button_index = button
	event.pressed = pressed
	root.push_input(event,true)
	await _frames()


func _click(cell: Vector2i, button: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	var point: Vector2 = grid.get_canvas_transform() * grid.cell_center_world(cell)
	await _mouse(point,true,button)
	await _mouse(point,false,button)


func _plot(cell: Vector2i = NEAR) -> Dictionary:
	return actor.farm.get_plot(actor.map_id,cell)


func _run() -> void:
	root.size = Vector2i(1280,720)
	room = ROOM.instantiate()
	root.add_child(room)
	await _frames(5)
	grid = room.get_node("GridSelection")
	actor = room.get_node("Farming")
	inventory = room.get_node("ToolSelection").inventory
	hotbar = room.get_node("HUD/Hotbar")
	var expected_main := "res://scenes/prototype/farming.tscn"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--expected-main="):
			expected_main = argument.trim_prefix("--expected-main=")
	_check("main_entry_matches_expected",ProjectSettings.get_setting("application/run/main_scene") == expected_main)
	_check("farm_ready_after_collision_snapshot",actor.ready_for_actions and grid.blocked_cells.size() == 24)
	_check("initial_inventory_and_plots",inventory.get_slot(2).quantity == 10 and actor.farm.get_plots(actor.map_id).is_empty() and inventory.get_selection().slot_index == -1)
	await _click(NEAR)
	_check("unselected_click_has_feedback_no_state",not _plot().tilled and grid.last_feedback.contains("先选择"))
	await _key(KEY_3)
	await _click(NEAR)
	_check("unprepared_seed_click_does_not_consume",not _plot().tilled and inventory.get_slot(2).quantity == 10 and grid.last_feedback.contains("开垦"))
	await _key(KEY_2)
	await _click(NEAR)
	_check("unprepared_water_click_has_no_state",not _plot().watered and grid.last_feedback.contains("开垦"))
	await _key(KEY_1)
	await _click(NEAR,MOUSE_BUTTON_RIGHT)
	_check("right_click_never_uses_tool",not _plot().tilled)
	await _click(NEAR)
	_check("hoe_click_tills",_plot().tilled and grid.last_feedback == "已开垦" and inventory.get_slot(0).quantity == 1)
	await _click(NEAR)
	_check("repeat_till_preserves_state",_plot().tilled and grid.last_feedback.contains("无需重复"))
	await _key(KEY_3)
	var point: Vector2 = grid.get_canvas_transform() * grid.cell_center_world(NEAR)
	await _mouse(point,true)
	await _frames(20)
	_check("press_once_plants_one_seed",_plot().seed_id == &"prototype_seed" and inventory.get_slot(2).quantity == 9)
	_check("hotbar_quantity_updates_on_real_operation",hotbar.current.text == "当前：测试种子 ×9" and hotbar.buttons[2].text.contains("×9"))
	await _mouse(point,false)
	_check("release_does_not_consume_again",inventory.get_slot(2).quantity == 9)
	await _click(NEAR)
	_check("duplicate_seed_click_fails_without_consumption",inventory.get_slot(2).quantity == 9 and grid.last_feedback.contains("已有种子"))
	await _key(KEY_2)
	await _click(NEAR)
	_check("water_keeps_tilled_and_seeded",_plot().tilled and _plot().watered and _plot().seed_id == &"prototype_seed")
	await _click(NEAR)
	_check("duplicate_water_feedback",grid.last_feedback.contains("无需重复") and inventory.get_slot(2).quantity == 9)
	await _key(KEY_1)
	await _click(NEAR)
	_check("hoe_cannot_erase_seed_or_water",_plot().watered and _plot().seed_id == &"prototype_seed" and grid.last_feedback.contains("无需重复"))
	var other := Vector2i(5,4)
	await _click(other)
	await _key(KEY_2)
	await _click(other)
	await _key(KEY_3)
	await _click(other)
	_check("water_then_plant_retains_combined_state",_plot(other).tilled and _plot(other).watered and _plot(other).seed_id == &"prototype_seed" and inventory.get_slot(2).quantity == 8)
	var plots: Dictionary = actor.farm.get_plots(actor.map_id)
	await _click(Vector2i(20,2))
	_check("far_click_preserves_plot_and_seed",actor.farm.get_plots(actor.map_id) == plots and inventory.get_slot(2).quantity == 8 and grid.last_feedback.contains("距离"))
	await _click(Vector2i(13,3))
	_check("obstacle_click_preserves_state",actor.farm.get_plots(actor.map_id) == plots and inventory.get_slot(2).quantity == 8 and grid.last_feedback.contains("障碍"))
	await _mouse(Vector2(20,420),true)
	await _mouse(Vector2(20,420),false)
	_check("outside_click_preserves_state",actor.farm.get_plots(actor.map_id) == plots and inventory.get_slot(2).quantity == 8)
	await _key(KEY_6)
	await _click(Vector2i(4,5))
	_check("empty_slot_cannot_auto_choose_tool",not _plot(Vector2i(4,5)).tilled and inventory.get_selection().slot_index == 5 and grid.last_feedback.contains("为空"))
	await _key(KEY_1)
	var previous: Vector2 = hotbar.position
	hotbar.position = Vector2(40,386)
	await _frames()
	var button_point: Vector2 = hotbar.buttons[0].get_global_rect().get_center()
	room.get_node("Player").position = Vector2(button_point.x,420)
	await _frames()
	_check("ui_isolation_target_is_cultivable",grid.classify(button_point).state == "valid")
	await _mouse(button_point,true)
	await _mouse(button_point,false)
	_check("hotbar_button_cannot_till_underlying_land",actor.farm.get_plots(actor.map_id) == plots)
	room.get_node("Player").position = Vector2(200,420)
	await _frames()
	await _mouse(Vector2(200,414),true)
	await _mouse(Vector2(200,414),false)
	_check("hotbar_background_cannot_till_land",actor.farm.get_plots(actor.map_id) == plots)
	hotbar.position = previous
	room.get_node("Player").position = Vector2(300,420)
	await _frames()
	root.canvas_transform = Transform2D(Vector2(0.75,0),Vector2(0,0.75),Vector2(20,10))
	var transformed := Vector2i(4,5)
	await _click(transformed)
	_check("transformed_view_uses_same_world_cell",_plot(transformed).tilled)
	await _key(KEY_3)
	await _click(transformed)
	_check("transformed_view_plant_consumes_once",_plot(transformed).seed_id == &"prototype_seed" and inventory.get_slot(2).quantity == 7)
	root.canvas_transform = Transform2D.IDENTITY
	inventory.try_remove(2,7)
	await _click(Vector2i(5,5))
	_check("depleted_seed_does_not_auto_switch",inventory.get_selection().slot_index == 2 and inventory.get_slot(2).quantity == 0 and not _plot(Vector2i(5,5)).tilled)
	_check("depletion_is_visible",hotbar.current.text == "当前：空槽 3" and hotbar.buttons[2].text.contains("空"))
	plots = actor.farm.get_plots(actor.map_id)
	await _frames(90)
	_check("idle_does_not_grow_or_dry_plots",actor.farm.get_plots(actor.map_id) == plots and inventory.get_slot(2).quantity == 0)
	room.queue_free()
	await _frames()
	var fresh: Node2D = ROOM.instantiate()
	root.add_child(fresh)
	await _frames(5)
	_check("new_session_starts_without_saved_state",fresh.get_node("Farming").farm.get_plots(&"prototype_farm").is_empty() and fresh.get_node("ToolSelection").inventory.get_slot(2).quantity == 10)
	fresh.queue_free()
	await _frames()
	var failures := 0
	for check in checks:
		if not check.passed:
			failures += 1
	print("P1_07_SCENE=",JSON.stringify({"result":"PASS" if failures == 0 else "FAIL","checks":checks,"count":checks.size(),"failures":failures}))
	quit(0 if failures == 0 else 1)
