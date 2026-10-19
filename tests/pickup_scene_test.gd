extends SceneTree
## Actual pickup entry, normal GUI input and shared agricultural inventory.

const ROOM = preload("res://scenes/prototype/pickup.tscn")
var scene: PackedScene = ROOM
var room: Node2D
var pickups: Node2D
var inventory: RefCounted
var hotbar: PanelContainer
var player: CharacterBody2D
var checks: Array[Dictionary] = []


func _init() -> void:
	call_deferred("_run")


func _frames(count: int = 3) -> void:
	for index in range(count):
		await physics_frame
		await process_frame


func _check(name: String, passed: bool) -> void:
	checks.append({"name":name,"passed":passed})


func _key(code: int, pressed: bool = true, echo: bool = false, ctrl: bool = false, alt: bool = false, meta: bool = false) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.unicode = 101 if code == KEY_E else code
	event.pressed = pressed
	event.echo = echo
	event.ctrl_pressed = ctrl
	event.alt_pressed = alt
	event.meta_pressed = meta
	root.push_input(event,true)
	await _frames()


func _press(code: int) -> void:
	await _key(code)
	await _key(code,false)


func _click(point: Vector2) -> void:
	for pressed in [true,false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event,true)
		await _frames()


func _total() -> int:
	var value := 0
	for slot in inventory.get_slots():
		if slot.item_id == &"prototype_seed":
			value += slot.quantity
	return value


func _run() -> void:
	var expected_main := "res://scenes/prototype/pickup.tscn"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--expected-main="):
			expected_main = argument.trim_prefix("--expected-main=")
		elif argument.begins_with("--scene="):
			scene = load(argument.trim_prefix("--scene=")) as PackedScene
	if scene == null:
		push_error("Integration scene could not be loaded")
		quit(1)
		return
	root.size = Vector2i(1280,720)
	room = scene.instantiate()
	root.add_child(room)
	await _frames(5)
	pickups = room.get_node("Pickups")
	inventory = room.get_node("ToolSelection").inventory
	hotbar = room.get_node("HUD/Hotbar")
	player = room.get_node("Player")
	_check("main_entry_matches_expected",ProjectSettings.get_setting("application/run/main_scene") == expected_main)
	_check("pickup_input_action_present",InputMap.has_action(&"pickup_item"))
	_check("approved_three_piles_ready",pickups.ready_for_pickup and pickups.model.get_items(&"prototype_farm").size() == 3 and pickups.model.get_item(&"seed_pile_b").quantity == 380)
	_check("initial_shared_inventory_unchanged",_total() == 10 and inventory.get_selection().slot_index == -1)
	await _press(KEY_E)
	_check("far_key_keeps_ground_and_inventory",_total() == 10 and pickups.model.get_items(&"prototype_farm").size() == 3 and pickups.last_feedback.contains("附近没有"))
	player.position = Vector2(350,420)
	await _frames()
	_check("nearest_prompt_and_identity",pickups._nearest_id == &"seed_pile_a" and pickups.status.text.contains("E 拾取 测试种子 ×5"))
	await _key(KEY_E,true,true)
	await _key(KEY_E,true,false,true)
	await _key(KEY_E,true,false,false,true)
	await _key(KEY_E,true,false,false,false,true)
	await _key(KEY_E,false)
	_check("echo_modifiers_release_cannot_pickup",_total() == 10 and not pickups.model.get_item(&"seed_pile_a").is_empty())
	var input := LineEdit.new()
	input.position = Vector2(800,220)
	input.size = Vector2(200,40)
	room.get_node("HUD").add_child(input)
	input.grab_focus()
	await _frames()
	await _press(KEY_E)
	_check("text_input_consumes_pickup_key",input.text == "e" and _total() == 10 and not pickups.model.get_item(&"seed_pile_a").is_empty())
	input.release_focus()
	input.queue_free()
	await _frames()
	await _click(hotbar.buttons[2].get_global_rect().get_center())
	_check("hotbar_click_does_not_pick_ground_item",inventory.get_selection().slot_index == 2 and _total() == 10)
	await _key(KEY_E)
	_check("press_transfers_whole_nearest_pile",_total() == 15 and pickups.model.get_item(&"seed_pile_a").is_empty())
	_check("pickup_updates_same_hotbar_quantity",hotbar.current.text == "当前：测试种子 ×15" and hotbar.buttons[2].text.contains("×15"))
	_check("pickup_preserves_manual_selection",inventory.get_selection().slot_index == 2)
	player.position = Vector2(500,420)
	await _frames(30)
	await _key(KEY_E,true,true)
	_check("hold_move_and_echo_do_not_chain_pickups",_total() == 15 and not pickups.model.get_item(&"seed_pile_b").is_empty())
	await _key(KEY_E,false)
	_check("release_does_not_pickup",_total() == 15)
	await _press(KEY_6)
	await _press(KEY_E)
	_check("new_press_splits_large_stack",_total() == 395 and inventory.get_slot(2).quantity == 99 and inventory.get_slot(3).quantity == 99 and inventory.get_slot(4).quantity == 99 and inventory.get_slot(5).quantity == 98)
	_check("selected_empty_slot_stays_selected_when_filled",inventory.get_selection().slot_index == 5 and hotbar.current.text == "当前：测试种子 ×98")
	_check("all_six_slots_show_shared_counts",hotbar.buttons[2].text.contains("×99") and hotbar.buttons[3].text.contains("×99") and hotbar.buttons[4].text.contains("×99") and hotbar.buttons[5].text.contains("×98"))
	player.position = Vector2(520,540)
	await _frames()
	var before: Array = inventory.get_slots()
	await _press(KEY_E)
	_check("full_inventory_keeps_whole_pile",inventory.get_slots() == before and pickups.model.get_item(&"seed_pile_c").quantity == 5 and pickups.last_feedback.contains("空间不足"))
	await _press(KEY_E)
	_check("repeated_full_attempt_cannot_duplicate",inventory.get_slots() == before and pickups.model.get_item(&"seed_pile_c").quantity == 5)
	var grid: Node2D = room.get_node("GridSelection")
	var farm: Node = room.get_node("Farming")
	var cells: Array[Vector2i] = [Vector2i(8,6),Vector2i(9,6),Vector2i(8,7),Vector2i(9,7)]
	await _press(KEY_1)
	for cell in cells:
		await _click(grid.cell_center_world(cell))
	await _press(KEY_3)
	for cell in cells:
		await _click(grid.cell_center_world(cell))
	_check("agriculture_consumes_from_picked_up_inventory",_total() == 391 and inventory.get_slot(2).quantity == 95 and farm.farm.get_plots(farm.map_id).size() == 4)
	var plots: Dictionary = farm.farm.get_plots(farm.map_id)
	await _press(KEY_E)
	_check("retry_after_planting_fills_exact_capacity",_total() == 396 and pickups.model.get_items(farm.map_id).is_empty() and inventory.get_slot(5).quantity == 99)
	_check("pickup_does_not_change_agricultural_state",farm.farm.get_plots(farm.map_id) == plots and inventory.get_selection().slot_index == 2)
	await _press(KEY_E)
	_check("empty_ground_feedback_keeps_total",_total() == 396 and pickups.last_feedback.contains("附近没有"))
	root.canvas_transform = Transform2D(Vector2(0.75,0),Vector2(0,0.75),Vector2(20,10))
	inventory.try_remove(2,1)
	pickups.model.register_item(&"transform_test",farm.map_id,&"prototype_seed",1,Vector2(800,420))
	player.position = Vector2(800,420)
	await _press(KEY_E)
	_check("canvas_transform_does_not_change_world_pickup_range",_total() == 396 and pickups.model.get_item(&"transform_test").is_empty())
	root.canvas_transform = Transform2D.IDENTITY
	room.queue_free()
	await _frames()
	var fresh: Node2D = scene.instantiate()
	root.add_child(fresh)
	await _frames(5)
	_check("restart_recreates_ground_without_save",fresh.get_node("Pickups").model.get_items(&"prototype_farm").size() == 3 and fresh.get_node("ToolSelection").inventory.get_slot(2).quantity == 10 and fresh.get_node("ToolSelection").inventory.get_selection().slot_index == -1)
	fresh.queue_free()
	await _frames()
	var failures := 0
	for check in checks:
		if not check.passed:
			failures += 1
	print("P1_08_SCENE=",JSON.stringify({"result":"PASS" if failures == 0 else "FAIL","count":checks.size(),"failures":failures,"checks":checks}))
	quit(0 if failures == 0 else 1)
