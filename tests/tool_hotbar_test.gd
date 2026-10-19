extends SceneTree
## Drives the shipped scene through normal Viewport key/GUI/mouse dispatch.

const ROOM = preload("res://scenes/prototype/tool_selection.tscn")
const Inventory = preload("res://scripts/model/inventory.gd")

var room: Node2D
var inventory: RefCounted
var hotbar: PanelContainer
var grid: Node2D
var checks: Array[Dictionary] = []
var confirmations: int = 0


func _init() -> void:
	call_deferred("_run")


func _check(name: String, passed: bool) -> void:
	checks.append({"name": name, "passed": passed})


func _frames(count: int = 3) -> void:
	for index in range(count):
		await physics_frame
		await process_frame


func _key(code: int, pressed: bool = true, echo: bool = false, ctrl: bool = false, shift: bool = false) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.unicode = code
	event.pressed = pressed
	event.echo = echo
	event.ctrl_pressed = ctrl
	event.shift_pressed = shift
	root.push_input(event, true)
	await _frames()


func _click(point: Vector2, button: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = point
	root.push_input(motion, true)
	await _frames()
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.button_index = button
		event.pressed = pressed
		root.push_input(event, true)
		await _frames()


func _button_center(index: int) -> Vector2:
	return hotbar.buttons[index].get_global_rect().get_center()


func _gold(index: int) -> bool:
	var style: StyleBoxFlat = hotbar.buttons[index].get_theme_stylebox("normal")
	return style.border_color.is_equal_approx(Color(0.98, 0.82, 0.36))


func _run() -> void:
	root.size = Vector2i(1280, 720)
	room = ROOM.instantiate()
	root.add_child(room)
	await _frames(5)
	inventory = room.get_node("ToolSelection").inventory
	hotbar = room.get_node("HUD/Hotbar")
	grid = room.get_node("GridSelection")
	grid.selection_confirmed.connect(func(_cell: Vector2i): confirmations += 1)
	var expected_main := "res://scenes/prototype/tool_selection.tscn"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--expected-main="):
			expected_main = argument.trim_prefix("--expected-main=")
	_check("main_scene_matches_expected_entry", ProjectSettings.get_setting("application/run/main_scene") == expected_main)
	_check("six_slots_from_shared_model", inventory.capacity() == 6 and hotbar.buttons.size() == 6)
	_check("approved_initial_loadout", inventory.get_slot(0) == {"item_id": &"prototype_hoe", "quantity": 1} and inventory.get_slot(1).item_id == &"prototype_watering_can" and inventory.get_slot(2) == {"item_id": &"prototype_seed", "quantity": 10})
	_check("approved_stack_limits", inventory.get_definition(&"prototype_hoe").max_stack == 1 and inventory.get_definition(&"prototype_watering_can").max_stack == 1 and inventory.get_definition(&"prototype_seed").max_stack == 99)
	_check("remaining_slots_empty", inventory.get_slot(3).quantity == 0 and inventory.get_slot(4).quantity == 0 and inventory.get_slot(5).quantity == 0)
	_check("startup_does_not_select", inventory.get_selection().slot_index == -1 and hotbar.current.text == "当前：未选择")
	_check("initial_names_and_count_visible", hotbar.buttons[0].text.contains("锄头") and hotbar.buttons[1].text.contains("水壶") and hotbar.buttons[2].text.contains("测试种子") and hotbar.buttons[2].text.contains("×10"))
	_check("hotbar_does_not_cover_grid", hotbar.get_global_rect().position.y > 648 and hotbar.get_global_rect().end.y <= 720)
	var initial: Array = inventory.get_slots()
	for index in range(6):
		await _key(KEY_1 + index)
		_check("number_selects_slot_%d" % (index + 1), inventory.get_selection().slot_index == index and _gold(index))
		await _key(KEY_1 + index, false)
	_check("empty_slot_has_no_tool", inventory.get_selected_action() == &"" and hotbar.current.text == "当前：空槽 6")
	await _key(KEY_1, true, true)
	_check("key_echo_does_not_select", inventory.get_selection().slot_index == 5)
	await _key(KEY_1, false)
	await _key(KEY_7)
	await _key(KEY_0)
	_check("unmapped_digits_do_not_select", inventory.get_selection().slot_index == 5)
	await _key(KEY_1, true, false, true)
	_check("ctrl_digit_does_not_select", inventory.get_selection().slot_index == 5)
	await _key(KEY_1, false)
	await _key(KEY_2, true, false, false, true)
	_check("shift_digit_allows_manual_switch", inventory.get_selection().slot_index == 1 and inventory.get_selected_action() == &"water")
	await _key(KEY_2, false)
	for index in range(6):
		await _click(_button_center(index))
		_check("mouse_selects_slot_%d" % (index + 1), inventory.get_selection().slot_index == index and _gold(index))
	_check("one_selected_style", not _gold(0) and not _gold(1) and not _gold(2) and not _gold(3) and not _gold(4) and _gold(5))
	await _click(_button_center(0), MOUSE_BUTTON_RIGHT)
	_check("right_click_does_not_switch", inventory.get_selection().slot_index == 5)
	await _click(_button_center(1))
	await _key(KEY_SPACE)
	await _key(KEY_ENTER)
	_check("mouse_click_does_not_capture_keyboard_focus", hotbar.buttons[1].focus_mode == Control.FOCUS_NONE and inventory.get_selection().slot_index == 1)
	var near: Vector2 = grid.cell_center_world(Vector2i(4, 4))
	await _click(grid.get_canvas_transform() * near)
	_check("map_confirmation_preserved", confirmations == 1 and grid.selected_cell == Vector2i(4, 4))
	_check("map_click_never_consumes_or_uses_items", inventory.get_slots() == initial and inventory.get_selection().slot_index == 1)
	await _click(grid.get_canvas_transform() * grid.cell_center_world(Vector2i(20, 7)))
	_check("far_click_does_not_switch_or_confirm", confirmations == 1 and inventory.get_selection().slot_index == 1)
	await _click(_button_center(2))
	inventory.try_remove(2, 4)
	_check("quantity_changes_update_both_views", hotbar.current.text == "当前：测试种子 ×6" and hotbar.buttons[2].text.contains("×6"))
	inventory.try_add(&"prototype_seed", 1)
	_check("addition_updates_live_view", hotbar.current.text == "当前：测试种子 ×7" and hotbar.buttons[2].text.contains("×7"))
	_check("failed_change_leaves_display_unchanged", not inventory.try_remove(2, 8).ok and hotbar.current.text == "当前：测试种子 ×7")
	inventory.try_remove(2, 7)
	_check("exhausted_slot_stays_selected", inventory.get_selection().slot_index == 2 and hotbar.current.text == "当前：空槽 3" and _gold(2) and inventory.get_selected_action() == &"")
	inventory.try_add(&"prototype_watering_can", 1)
	_check("selected_view_reads_refilled_slot", hotbar.current.text == "当前：水壶 ×1" and inventory.get_selected_action() == &"water")
	var original_position: Vector2 = hotbar.position
	hotbar.position = Vector2(40, 386)
	room.get_node("Player").position = Vector2(_button_center(0).x, 420)
	await _frames()
	var target: Vector2 = _button_center(0)
	_check("ui_test_covers_valid_map_target", grid.classify(target).state == "valid")
	var prior := confirmations
	await _click(target)
	_check("button_consumes_click_over_valid_map", inventory.get_selection().slot_index == 0 and confirmations == prior)
	room.get_node("Player").position = Vector2(200, 420)
	await _frames()
	await _click(Vector2(200, 414))
	_check("hotbar_background_consumes_click", confirmations == prior and inventory.get_selection().slot_index == 0)
	hotbar.position = original_position
	await _frames()
	var entry := LineEdit.new()
	entry.position = Vector2(40, 150)
	entry.size = Vector2(200, 30)
	room.get_node("HUD").add_child(entry)
	entry.grab_focus()
	await _frames()
	await _key(KEY_2)
	_check("focused_text_input_precedes_hotbar", entry.text == "2" and inventory.get_selection().slot_index == 0)
	entry.queue_free()
	await _frames()
	await _key(KEY_3)
	_check("keyboard_switch_resumes_after_ui_focus", inventory.get_selection().slot_index == 2)
	room.get_node("Player").notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check("focus_loss_does_not_auto_select", inventory.get_selection().slot_index == 2)
	root.canvas_transform = Transform2D(Vector2(0.75, 0), Vector2(0, 0.75), Vector2(20, 10))
	await _click(_button_center(4))
	_check("ui_uses_canvas_layer_coordinates", inventory.get_selection().slot_index == 4)
	root.canvas_transform = Transform2D.IDENTITY
	var invalid := Inventory.new()
	_check("invalid_rebind_does_not_replace_view", hotbar.bind_inventory(invalid) == &"invalid_inventory" and inventory.get_selection().slot_index == 4)
	var alternate := Inventory.new()
	alternate.configure(room.get_node("ToolSelection").definitions, 6)
	_check("rebind_uses_new_model", hotbar.bind_inventory(alternate) == &"" and hotbar.current.text == "当前：未选择")
	inventory.select_slot(0)
	_check("old_model_signal_disconnected", hotbar.current.text == "当前：未选择")
	alternate.select_slot(5)
	_check("new_model_drives_view", hotbar.current.text == "当前：空槽 6")
	await _frames()
	_check("rebind_does_not_duplicate_buttons", hotbar.slots.get_child_count() == 6 and hotbar.buttons.size() == 6)
	room.queue_free()
	await _frames()
	alternate.try_add(&"prototype_seed", 1)
	_check("view_can_exit_without_stale_callback", alternate.get_slot(0).quantity == 1)
	var failures := 0
	for check in checks:
		if not check.passed:
			failures += 1
	print("P1_06_RESULT=", JSON.stringify({"result": "PASS" if failures == 0 else "FAIL", "checks": checks, "count": checks.size(), "failures": failures}))
	quit(0 if failures == 0 else 1)
