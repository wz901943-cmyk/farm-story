extends SceneTree
## Normal Viewport input against the actual main scene, using isolated storage.

const ROOM = preload("res://scenes/demo/daily_loop.tscn")
const Rules = preload("res://scripts/demo/loop_rules.gd")
const Store = preload("res://scripts/demo/loop_store.gd")
const World = preload("res://scripts/demo/loop_world.gd")
const FaultStore = preload("res://tests/fixtures/loop_fault_store.gd")
const CELL := Vector2i(0,4)
const SECOND := Vector2i(1,4)
var room: Node2D
var checks: Array[Dictionary] = []
var test_root: String


func _init() -> void:
	call_deferred("_run")


func _frames(count: int = 3) -> void:
	for i in range(count):
		await physics_frame
		await process_frame


func _check(name: String, passed: bool) -> void:
	checks.append({"name":name,"passed":passed})


func _click(point: Vector2) -> void:
	for pressed in [true,false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event,true)
		await _frames()


func _button(button: Button) -> void:
	await _click(button.get_global_rect().get_center())


func _key(code: int, pressed: bool = true) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	root.push_input(event,true)
	await _frames()


func _press(code: int) -> void:
	await _key(code)
	await _key(code,false)


func _feet(cell: Vector2i) -> Vector2:
	return Rules.ORIGIN + (Vector2(cell) + Vector2.ONE * 0.5) * Rules.CELL_SIZE


func _new_room() -> void:
	room = ROOM.instantiate()
	root.add_child(room)
	await _frames(7)
	var disk := FaultStore.new()
	disk.configure(test_root,World.from_snapshot)
	room.store = disk
	room._show_menu()
	await _frames()


func _run() -> void:
	test_root = "D:/farm/artifacts/DEMO-LOOP-01-IMPL-20261020-01/scene-" + str(Time.get_ticks_usec())
	var expected_main := "res://scenes/demo/daily_loop.tscn"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--test-root="):
			test_root = argument.trim_prefix("--test-root=")
		if argument.begins_with("--expected-main="):
			expected_main = argument.trim_prefix("--expected-main=")
	root.size = Vector2i(1280,720)
	await _new_room()
	_check("main_scene_matches_explicit_expected_entry", ProjectSettings.get_setting("application/run/main_scene") == expected_main)
	_check("menu_requires_explicit_slot_and_disables_world", room.modal_kind == "menu" and room.world == null and not room.player.is_physics_processing())
	await _button(room.menu_buttons.a_new)
	_check("new_game_has_no_formal_save_and_manual_selection", room.modal_kind == "" and room.world.day == 1 and room.world.inventory.get_selection().slot_index == -1 and not room.store.inspect_slot("a").exists)
	room.player.position = _feet(CELL) + Vector2(0,50)
	await _press(KEY_1)
	await _click(_feet(CELL))
	await _press(KEY_3)
	await _click(_feet(CELL))
	await _press(KEY_2)
	await _click(_feet(CELL))
	_check("normal_mouse_keyboard_till_sow_water_chives", room.world.farm.get_plot(Rules.MAP,CELL).watered and room.world.farm.get_plot(Rules.MAP,CELL).seed_id == &"chives_seed" and room.world.inventory.get_slot(2).quantity == 1)
	room.player.position = _feet(SECOND) + Vector2(0,50)
	await _press(KEY_1)
	await _click(_feet(SECOND))
	await _press(KEY_4)
	await _click(_feet(SECOND))
	await _press(KEY_2)
	await _click(_feet(SECOND))
	_check("second_crop_uses_its_own_seed", room.world.farm.get_plot(Rules.MAP,SECOND).seed_id == &"carrot_seed" and room.world.inventory.get_slot(3).quantity == 1)
	var before: Dictionary = room.world.capture()
	await _button(room.hotbar.buttons[3])
	_check("hotbar_click_does_not_reach_farmland", before.plots == room.world.capture().plots and room.world.inventory.get_selection().slot_index == 3)
	room.world.pickups.register_item(&"scene_pile",Rules.MAP,&"carrot_seed",1,room.player.position)
	await _press(KEY_E)
	_check("normal_e_pickup_uses_shared_inventory", room.world.pickups.get_items(Rules.MAP).is_empty() and room.world.inventory.get_slot(3).quantity == 2)
	await _click(Rules.BED)
	_check("far_bed_click_does_not_sleep", room.modal_kind == "" and room.world.day == 1 and room.message.text.contains("走近"))
	room.player.position = Rules.WAKE
	await _frames()
	before = room.world.capture()
	await _click(Rules.BED)
	var position: Vector2 = room.player.position
	var prior_feedback: String = room.grid.last_feedback
	await _key(KEY_D)
	await _press(KEY_1)
	# This field coordinate lies under non-button modal content, not Cancel.
	await _click(Vector2(720,280))
	_check("sleep_modal_blocks_movement_hotbar_and_field_input", room.modal_kind == "sleep" and room.player.position == position and room.world.capture() == before and room.grid.last_feedback == prior_feedback)
	await _button(room.cancel_button)
	await _key(KEY_D,false)
	_check("cancel_sleep_preserves_world_and_requires_fresh_input", room.modal_kind == "" and room.world.capture() == before and room.player.position == position)
	await _click(Rules.BED)
	await _button(room.primary_button)
	_check("confirm_sleep_updates_date_and_persists_same_world", room.world.day == 2 and room.modal_kind == "" and room.player.position == Rules.WAKE and room.store.load_world("a").world.day == 2 and room.summary.text.contains("第2天"))
	_check("both_crops_mature_after_sleep_and_views_rebind", room.world.farm.is_mature(room.world.farm.get_plot(Rules.MAP,CELL)) and room.world.farm.is_mature(room.world.farm.get_plot(Rules.MAP,SECOND)) and room.hotbar._inventory == room.world.inventory)
	await _click(Rules.BED)
	_check("day_two_bed_has_clear_slice_stop", room.world.day == 2 and room.modal_kind == "complete")
	await _button(room.primary_button)
	room.player.position = _feet(CELL) + Vector2(0,50)
	await _click(_feet(CELL))
	_check("normal_click_harvests_into_live_hotbar", room.world.farm.get_plot(Rules.MAP,CELL).seed_id == &"" and room.world.inventory.get_slot(4).item_id == &"chives" and room.hotbar.buttons[4].text.contains("韭菜"))
	room.player.position = _feet(SECOND) + Vector2(0,50)
	await _click(_feet(SECOND))
	_check("both_food_ingredients_are_harvestable", room.world.inventory.get_slot(5).item_id == &"carrot" and room.world.inventory.get_slot(5).quantity == 1)
	var disk_token: String = room.store.load_world("a").token
	room.queue_free()
	await _frames()
	await _new_room()
	await _button(room.menu_buttons.a_continue)
	_check("fresh_scene_continues_saved_morning_without_unsaved_harvest", room.world.day == 2 and room.world.inventory.get_slot(4).quantity == 0 and room.world.farm.is_mature(room.world.farm.get_plot(Rules.MAP,CELL)))
	_check("continue_does_not_respawn_picked_up_seed", room.world.pickups.get_items(Rules.MAP).is_empty() and room.world.inventory.get_slot(3).quantity == 2 and room.store.load_world("a").token == disk_token)
	await _button(room.get_node("HUD/MenuButton"))
	_check("leaving_world_warns_about_morning_rollback", room.modal_kind == "return_menu" and room._content.get_child(1).text.contains("最近一次睡觉后的早晨"))
	await _button(room.primary_button)
	await _button(room.menu_buttons.a_new)
	_check("new_game_in_existing_slot_requires_confirmation", room.modal_kind == "new" and room.store.load_world("a").token == disk_token)
	await _button(room.cancel_button)
	_check("cancel_overwrite_preserves_saved_primary", room.modal_kind == "menu" and room.store.load_world("a").token == disk_token)
	await _button(room.menu_buttons.b_new)
	_check("new_slot_b_starts_independently", room.world.slot == "b" and room.world.day == 1 and not room.store.inspect_slot("b").exists and room.store.load_world("a").token == disk_token)
	room.player.position = Rules.WAKE
	room.store.fault = "write"
	await _click(Rules.BED)
	await _button(room.primary_button)
	_check("write_failure_shows_error_without_waking_or_losing_state", room.world.day == 1 and room.modal_kind == "save_error" and not room.store.load_world("b").ok)
	room.store.fault = ""
	await _button(room.primary_button)
	await _click(Rules.BED)
	await _button(room.primary_button)
	_check("retry_after_error_advances_and_saves_once", room.world.day == 2 and room.store.load_world("b").ok and room.store.load_world("a").token == disk_token)
	await _button(room.get_node("HUD/QuitButton"))
	_check("exit_does_not_silently_save_and_is_cancellable", room.modal_kind == "quit" and room.store.load_world("b").world.day == 2)
	await _button(room.cancel_button)
	_check("cancel_exit_returns_to_world", room.modal_kind == "")
	await _button(room.get_node("HUD/MenuButton"))
	await _button(room.primary_button)
	await _button(room.menu_buttons.b_new)
	await _button(room.primary_button)
	room.player.position = Rules.WAKE
	var actions: Array[StringName] = room.hotbar.slot_actions.duplicate()
	room.hotbar.slot_actions.clear()
	await _click(Rules.BED)
	await _button(room.primary_button)
	_check("view_rebind_failure_keeps_committed_world_and_blocks_input", room.modal_kind == "view_error" and room.world.day == 2 and room.store.load_world("b").world.day == 2 and not room.player.is_physics_processing())
	room.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	await _frames()
	await _button(room.cancel_button)
	_check("cancel_quit_during_view_error_returns_to_recovery_prompt", room.modal_kind == "view_error" and not room.player.is_physics_processing())
	room.hotbar.slot_actions = actions
	await _button(room.primary_button)
	_check("view_retry_loads_committed_snapshot_without_another_settlement", room.modal_kind == "" and room.world.day == 2 and room.hotbar._inventory == room.world.inventory)
	room.queue_free()
	await _frames()
	var failures := 0
	for check in checks:
		if not check.passed:
			failures += 1
	print("DAILY_LOOP_SCENE=",JSON.stringify({"result":"PASS" if failures == 0 else "FAIL", "checks":checks, "count":checks.size(), "failures":failures, "test_root":test_root}))
	quit(0 if failures == 0 else 1)
