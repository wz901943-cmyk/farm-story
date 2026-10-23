extends SceneTree
const ROOM = preload("res://scenes/demo/color_courtyard.tscn")
const PREVIEW = preload("res://scenes/demo/hoe_front_preview.tscn")
const FIELD = preload("res://scenes/demo/hoe_front_field.tscn")
var room: Node2D
var checks: Array[Dictionary] = []

func _init() -> void:
	call_deferred("_run")

func _frames(count: int = 3) -> void:
	for i in range(count):
		await physics_frame
		await process_frame

func _check(name: String, condition: bool) -> void:
	checks.append({"name":name,"passed":condition})

func _position(cell: Vector2i, north: bool = true) -> void:
	room.player.position = room.ruleset.ORIGIN+(Vector2(cell)+Vector2(0.5,0.5))*48.0+Vector2(0,-48 if north else 48)
	room.world.inventory.select_slot(0)

func _run() -> void:
	room = ROOM.instantiate()
	root.add_child(room)
	await _frames()
	var visual: Node2D = room.player.get_node("CharacterVisual")
	_check("menu_has_no_hoe_action",not visual.hoe.playing)
	room.menu_buttons.a_new.pressed.emit()
	await _frames()
	_position(Vector2i.ZERO)
	await _frames()
	var inventory: Dictionary = room.world.capture().inventory
	room._on_cell(Vector2i.ZERO)
	_check("successful_front_till_starts_action",visual.hoe.playing and visual.facing=="down")
	_check("business_commits_immediately",room.world.farm.get_plot(room.ruleset.MAP,Vector2i.ZERO).tilled and Vector2i.ZERO in room.world.restored)
	_check("display_does_not_consume_inventory",room.world.capture().inventory==inventory)
	_check("front_till_holds_only_visual_ink",room.tiles._held_reveals.has(Vector2i.ZERO) and room.tiles.materials[Vector2i.ZERO].get_shader_parameter("progress")==0.0)
	_check("movement_not_locked_by_action",room.player.is_physics_processing() and room.world.can_act())
	await _frames(10)
	_check("ink_waits_before_contact",room.tiles.materials[Vector2i.ZERO].get_shader_parameter("progress")==0.0)
	var age: float = visual.hoe.age
	room._on_cell(Vector2i.ZERO)
	await _frames(2)
	_check("repeat_failure_does_not_restart_action",visual.hoe.age>age)
	while visual.hoe.age<0.58 and visual.hoe.playing:
		await _frames(1)
	_check("contact_releases_ink",not room.tiles._held_reveals.has(Vector2i.ZERO) and room.tiles.materials[Vector2i.ZERO].get_shader_parameter("progress")>0.0)
	var rig: Node2D = visual.hoe
	var rendered_contact: Vector2 = rig.tool_transform()*(rig.HOE_CONTACT-rig.HOE_GRIP)
	_check("rendered_blade_contact_matches_real_cell",rig.pose_index()==4 and rendered_contact.distance_to(Vector2(0,48))<0.01)
	await _frames(35)
	_check("action_returns_to_standing",not rig.playing and visual.animation_frame==0)
	_position(Vector2i(1,0));await _frames();room._on_cell(Vector2i(1,0))
	Input.action_press("move_left");await _frames(5);Input.action_release("move_left")
	_check("movement_cancels_action_without_undoing_till",not rig.playing and room.world.farm.get_plot(room.ruleset.MAP,Vector2i(1,0)).tilled)
	_check("cancel_releases_waiting_ink",not room.tiles._held_reveals.has(Vector2i(1,0)))
	_position(Vector2i(2,0));await _frames();room._on_cell(Vector2i(2,0))
	room.world.inventory.select_slot(2);await _frames()
	_check("changing_tool_cancels_action",not rig.playing and not room.tiles._held_reveals.has(Vector2i(2,0)))
	_position(Vector2i(3,0));await _frames();room._on_cell(Vector2i(3,0))
	room._dialog("hoe_test","暂停","","返回","");await _frames()
	_check("modal_cancels_action",not rig.playing and room.tiles._held_reveals.is_empty())
	room._close_modal()
	_position(Vector2i(4,0));await _frames();room._on_cell(Vector2i(4,0))
	_check("focus_case_starts_a_real_action",rig.playing and room.tiles._held_reveals.has(Vector2i(4,0)))
	room.player._notification(NOTIFICATION_APPLICATION_FOCUS_OUT);visual._notification(NOTIFICATION_APPLICATION_FOCUS_OUT);await _frames()
	_check("focus_loss_cancels_action_and_releases_ink",not rig.playing and not Input.is_action_pressed("move_left") and room.tiles._held_reveals.is_empty())
	rig.cancel()
	_position(Vector2i(0,1),false);await _frames();room._on_cell(Vector2i(0,1))
	_check("other_direction_business_still_works_without_fake_animation",room.world.farm.get_plot(room.ruleset.MAP,Vector2i(0,1)).tilled and not rig.playing)
	_position(Vector2i(1,1));room.world.inventory.select_slot(1);await _frames();room._on_cell(Vector2i(1,1))
	_check("failed_water_on_untilled_does_not_play",not rig.playing and not room.world.farm.get_plot(room.ruleset.MAP,Vector2i(1,1)).tilled)
	_position(Vector2i(2,1));await _frames();room._on_cell(Vector2i(2,1))
	room._leave_world();await _frames()
	_check("leaving_world_clears_action_and_delays",not rig.playing and room.tiles._held_reveals.is_empty())
	room.queue_free();await _frames()
	var preview: Node2D = PREVIEW.instantiate()
	root.add_child(preview);await _frames()
	_check("preview_has_two_sizes_and_separate_textures",preview.large.visual_height==210.0 and preview.small.visual_height==72.0 and preview.large.BODY!=preview.large.HOE)
	_check("preview_has_pause_slow_and_real_field_buttons",preview.buttons.has_all(["暂停／继续","慢放／正常速度","体验一格锄地"]))
	preview.buttons["暂停／继续"].pressed.emit();var old_clock: float=preview.clock;await _frames(5)
	_check("preview_pause_holds_pose",preview.clock==old_clock)
	preview.buttons["慢放／正常速度"].pressed.emit()
	_check("preview_slow_rate_is_half",preview.rate==0.5)
	var layout: Dictionary = {}
	for key in preview.buttons:
		var rect: Rect2 = preview.buttons[key].get_global_rect()
		layout[key]=[rect.position.x,rect.position.y,rect.size.x,rect.size.y]
	var folder := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--test-root="):folder=arg.trim_prefix("--test-root=")
	if folder.begins_with("D:/farm/artifacts/"):
		DirAccess.make_dir_recursive_absolute(folder)
		var f:=FileAccess.open(folder.path_join("preview-layout.json"),FileAccess.WRITE);f.store_string(JSON.stringify(layout));f.close()
	preview.queue_free();await _frames()
	var study: Node2D=FIELD.instantiate();root.add_child(study);await _frames()
	_check("one_field_uses_real_world_and_original_speed",study.world!=null and study.player.walk_speed==150.0 and study.player.position.distance_to(Vector2(840,312))<0.1)
	if study.world==null:
		print("HOE_FRONT="+JSON.stringify({"result":"FAIL","count":checks.size(),"failed":checks.filter(func(c: Dictionary)->bool:return not c.passed)}))
		study.queue_free();await _frames();quit(1);return
	_check("one_field_store_is_isolated_from_formal_saves",study.store.root_path=="D:/farm/artifacts/DEMO-HOE-FRONT-01-20261023-01/study-session")
	study._on_cell(Vector2i(1,0))
	_check("one_field_limits_only_study_entry",not study.world.farm.get_plot(study.ruleset.MAP,Vector2i(1,0)).tilled)
	study._on_cell(Vector2i.ZERO)
	_check("one_field_click_runs_real_farm_and_new_action",study.world.farm.get_plot(study.ruleset.MAP,Vector2i.ZERO).tilled and study.player.get_node("CharacterVisual").hoe.playing)
	study._commit_sleep()
	_check("one_field_does_not_advance_or_save",study.world.day==1 and study.world.can_act())
	study.queue_free();await _frames()
	var failed:=checks.filter(func(c: Dictionary)->bool:return not c.passed)
	print("HOE_FRONT="+JSON.stringify({"result":"PASS" if failed.is_empty() else "FAIL","count":checks.size(),"failed":failed,"checks":checks}))
	quit(0 if failed.is_empty() else 1)
