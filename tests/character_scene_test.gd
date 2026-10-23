extends SceneTree
## 当前真实农事场景中的角色显示、输入、暂停和碰撞衔接。

const ROOM = preload("res://scenes/demo/color_courtyard.tscn")
var room: Node2D
var checks: Array[Dictionary] = []


func _init() -> void:
	call_deferred("_run")


func _frames(count: int = 3) -> void:
	for i in range(count):
		await physics_frame
		await process_frame


func _check(label: String, passed: bool) -> void:
	checks.append({"name": label, "passed": passed})


func _release() -> void:
	for action in ["move_left", "move_right", "move_up", "move_down", "sprint"]:
		Input.action_release(action)


func _run() -> void:
	room = ROOM.instantiate()
	root.add_child(room)
	await _frames(6)
	var visual: Node2D = room.player.get_node("CharacterVisual")
	_check("menu_keeps_character_idle", not visual.moving and visual.animation_frame == 0)
	room.menu_buttons.a_new.pressed.emit()
	await _frames(4)
	_check("real_farming_scene_has_character_visual", room.world != null and visual.is_visible_in_tree())
	_check("original_body_hidden_only_in_current_scene", not room.player.get_node("Body").visible and not room.player.get_node("Head").visible)
	_check("user_selected_speed_keeps_original_feet_collision", room.player.walk_speed == 150.0 and room.player.run_speed == 250.0 and room.player.get_node("Feet").shape.radius == 10.0)
	_check("two_flat_original_textures_loaded", visual.TEXTURES.size() == 2 and visual.visual_height == 72.0 and visual.Frames.DATA.version == 3)
	var original: Dictionary = room.world.capture()
	var cases := [
		["down", "move_down", ""], ["up", "move_up", ""],
		["left", "move_left", ""], ["right", "move_right", ""],
		["right", "move_right", "move_up"], ["right", "move_right", "move_down"],
		["left", "move_left", "move_down"], ["left", "move_left", "move_up"],
	]
	for item in cases:
		_release()
		room.player.position = Vector2(768, 432)
		await _frames(3)
		var start: Vector2 = room.player.position
		Input.action_press(item[1])
		if item[2] != "":
			Input.action_press(item[2])
		await _frames(10)
		var phase: float = visual._phase
		await _frames(10)
		var label: String = item[1] + "+" + item[2]
		_check("move_and_animate_" + label, visual.moving and visual.facing == item[0] and visual.animation_frame in [1, 2, 3, 4] and visual._phase > phase and room.player.position.distance_to(start) > 30.0)
		_release()
		await _frames(4)
		_check("release_keeps_facing_" + label, not visual.moving and visual.animation_frame == 0 and visual.facing == item[0])
	# 碰撞按真实脚底处理，被挡住时不能继续走路循环。
	room.player.position = Vector2(768, 302)
	await _frames(3)
	Input.action_press("move_up")
	await _frames(80)
	_check("solid_collision_stops_walk_animation", room.player.get_real_velocity().length() < 1.0 and not visual.moving and visual.animation_frame == 0)
	_release()
	room.player.position = Vector2(768, 432)
	await _frames(3)
	Input.action_press("move_right")
	Input.action_press("sprint")
	await _frames(10)
	_check("user_selected_sprint_still_has_animated_stride", room.player.get_real_velocity().length() > 240.0 and visual.moving)
	# 原菜单会关闭父节点物理处理；显示节点也应立即回站姿。
	room._dialog("character_test", "暂停测试", "", "返回", "")
	await _frames(4)
	_check("modal_stops_character_animation", not room.player.is_physics_processing() and not visual.moving and visual.animation_frame == 0)
	_release()
	room._clear_modal()
	await _frames(3)
	room._set_input_enabled(true)
	room.player.position = Vector2(768, 432)
	Input.action_press("move_left")
	await _frames(8)
	room.player._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	await _frames(4)
	_check("focus_loss_releases_keys_and_idles", not Input.is_action_pressed("move_left") and not visual.moving and visual.animation_frame == 0)
	_release()
	var after: Dictionary = room.world.capture()
	_check("movement_does_not_change_inventory_or_farm", original.inventory == after.inventory and original.plots == after.plots and original.color == after.color and original.day == after.day)
	var data: Dictionary = visual.Frames.DATA
	_check("down_uses_corrected_left_neutral_right_neutral", data.frames.down[1].pose == "screen-left-lead" and data.frames.down[2].pose == "neutral" and data.frames.down[3].pose == "screen-right-lead" and data.frames.down[4].pose == "neutral")
	_check("walk_and_hoe_share_same_fixed_palette", visual.body.material.shader == visual.hoe.material.shader and visual.material == null)
	_check("idle_body_visible_after_cancel", visual.body.visible and not visual.hoe.playing)
	room.player.position = Vector2(768, 432)
	_check("front_hoe_hides_walk_body", visual.play_hoe(room.player.global_position + Vector2(0,48)) and not visual.body.visible)
	visual.hoe.cancel()
	_check("cancel_restores_flat_idle_body", visual.body.visible and visual.animation_frame == 0)
	var failed: Array = checks.filter(func(c: Dictionary) -> bool: return not c.passed)
	print("CHARACTER_SCENE=" + JSON.stringify({"result": "PASS" if failed.is_empty() else "FAIL", "count": checks.size(), "failures": failed, "checks": checks}))
	room.queue_free()
	await _frames(3)
	quit(0 if failed.is_empty() else 1)
