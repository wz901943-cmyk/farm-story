extends SceneTree
## 实际场景的正常菜单/鼠标农事/睡觉/继续流程与独立动画检查。

const ROOM=preload("res://scenes/demo/color_courtyard.tscn")
const Rules=preload("res://scripts/demo/color_rules.gd")
var room: Node2D
var checks: Array[Dictionary]=[]
var folder: String
var layout: Dictionary={"menu":{}}

func _init() -> void:
	call_deferred("_run")

func _check(name: String,passed: bool) -> void:
	checks.append({"name":name,"passed":passed})

func _frames(count: int=3) -> void:
	for i in range(count):
		await physics_frame
		await process_frame

func _click(point: Vector2) -> void:
	for pressed in [true,false]:
		var event:=InputEventMouseButton.new()
		event.position=point;event.button_index=MOUSE_BUTTON_LEFT;event.pressed=pressed
		root.push_input(event,true)
		await _frames(2)

func _screen(world_point: Vector2) -> Vector2:
	return room.get_canvas_transform()*world_point

func _cell(cell: Vector2i) -> Vector2:
	return Rules.ORIGIN+(Vector2(cell)+Vector2.ONE*.5)*Rules.CELL_SIZE

func _plant(cell: Vector2i,seed: int) -> void:
	for tool in [0,seed,1]:
		room.hotbar.buttons[tool].pressed.emit()
		await _click(_screen(_cell(cell)))
		await _wait_hoe()


func _wait_hoe() -> void:
	for i in range(90):
		if not room._hoe_locked and not room._water_locked:
			return
		await _frames(1)
	assert(false,"farm action did not complete")

func _sleep() -> void:
	room.player.position=Rules.WAKE
	await _frames()
	await _click(_screen(Rules.BED))
	_check("bed_opens_real_sleep_confirmation_day"+str(room.world.day),room.modal_kind=="sleep")
	var rect: Rect2=room.primary_button.get_global_rect()
	layout["sleep"+str(room.world.day)]=[rect.position.x,rect.position.y,rect.size.x,rect.size.y]
	await _click(room.primary_button.get_global_rect().get_center())

func _run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--test-root="):folder=arg.trim_prefix("--test-root=")
	assert(folder.begins_with("D:/farm/artifacts/"))
	room=ROOM.instantiate();root.add_child(room);await _frames(6)
	for key in room.menu_buttons:
		var rect: Rect2=room.menu_buttons[key].get_global_rect()
		layout.menu[key]=[rect.position.x,rect.position.y,rect.size.x,rect.size.y]
	_check("new_scene_uses_feedback_world_and_schema3",room.world_script.resource_path.ends_with("color_world.gd") and room.store._schema_version()==3)
	await _click(room.menu_buttons.a_new.get_global_rect().get_center())
	_check("normal_new_button_enters_day1",room.world!=null and room.world.day==1 and room.modal_kind=="")
	_check("all_36_materials_are_independent",room.tiles.materials.size()==36 and room.tiles.materials[Vector2i.ZERO]!=room.tiles.materials[Vector2i(1,0)])
	room.player.position=_cell(Vector2i.ZERO)+Vector2(0,45);await _frames()
	_check("new_cells_use_untilled_lineart",room.tiles.visual_states[Vector2i.ZERO]==&"untilled" and room.world.restored.is_empty())
	room.hotbar.buttons[1].pressed.emit()
	await _click(_screen(_cell(Vector2i.ZERO)))
	_check("failed_water_has_no_color_or_animation",room.world.restored.is_empty() and room.tiles.animations.is_empty() and room.tiles.water_animations.is_empty())
	await _wait_hoe()
	room.hotbar.buttons[0].pressed.emit()
	await _click(_screen(_cell(Vector2i.ZERO)))
	_check("successful_till_starts_ink_and_furrow_art",room.world.restored==[Vector2i.ZERO] and room.tiles.animations.has(Vector2i.ZERO) and room.tiles.visual_states[Vector2i.ZERO]==&"tilled" and not room.world.first_harvest)
	_check("hoe_locks_movement_until_complete",not room.player.is_physics_processing() and room._hoe_locked)
	var handle: Tween=room.tiles.animations[Vector2i.ZERO]
	await _wait_hoe()
	room.hotbar.buttons[2].pressed.emit();await _click(_screen(_cell(Vector2i.ZERO)))
	_check("plant_switches_to_seeded_art_without_restarting_ink",room.tiles.visual_states[Vector2i.ZERO]==&"seeded" and room.tiles.animations[Vector2i.ZERO]==handle)
	room.hotbar.buttons[1].pressed.emit();await _click(_screen(_cell(Vector2i.ZERO)))
	_check("water_switches_to_water_marks_without_restarting_ink",room.tiles.visual_states[Vector2i.ZERO]==&"watered" and room.tiles.animations[Vector2i.ZERO]==handle)
	var water_handle: Tween=room.tiles.water_animations[Vector2i.ZERO]
	var water_progress: float=room.tiles.materials[Vector2i.ZERO].get_shader_parameter("water_progress")
	_check("water_commits_before_pour_while_visual_waits",room.world.farm.get_plot(Rules.MAP,Vector2i.ZERO).watered and water_progress==0.0 and room._water_locked and room.world.can_act())
	await _click(_screen(_cell(Vector2i.ZERO)))
	_check("repeat_water_does_not_restart_fade",room.tiles.water_animations.get(Vector2i.ZERO)==water_handle and room.tiles.materials[Vector2i.ZERO].get_shader_parameter("water_progress")>=water_progress)
	var start: Vector2=room.player.position
	Input.action_press("move_left");await _frames(5);Input.action_release("move_left")
	_check("movement_during_water_action_is_blocked",room.player.position==start and room._water_locked)
	await _wait_hoe()
	Input.action_press("move_left");await _frames(5);Input.action_release("move_left")
	_check("movement_after_water_action_is_enabled",room.player.position.x<start.x and room.player.is_physics_processing())
	var first: float=room.tiles.materials[Vector2i.ZERO].get_shader_parameter("progress")
	_check("intermediate_frame_not_instant_complete",first>0.0 and first<1.0)
	room.player.position=_cell(Vector2i(1,0))+Vector2(0,-48);await _frames()
	room.hotbar.buttons[0].pressed.emit();await _click(_screen(_cell(Vector2i(1,0))))
	var second: float=room.tiles.materials[Vector2i(1,0)].get_shader_parameter("progress")
	_check("continuous_tilling_animates_independently",room.tiles.animations.has(Vector2i(1,0)) and first>second)
	_check("neighbor_unrestored_progress_stays_zero",room.tiles.materials[Vector2i(2,0)].get_shader_parameter("progress")==0.0)
	await _wait_hoe()
	await _click(_screen(_cell(Vector2i.ZERO)))
	_check("ordinary_repeat_does_not_restart_ink",(not room.tiles.animations.has(Vector2i.ZERO) or room.tiles.animations[Vector2i.ZERO]==handle) and room.world.restored.size()==2)
	await _wait_hoe()
	room.hotbar.buttons[3].pressed.emit();await _click(_screen(_cell(Vector2i(1,0))))
	room.hotbar.buttons[1].pressed.emit();await _click(_screen(_cell(Vector2i(1,0))))
	_check("gui_two_crops_planted_and_watered",room.world.farm.get_plot(Rules.MAP,Vector2i.ZERO).watered and room.world.farm.get_plot(Rules.MAP,Vector2i(1,0)).watered)
	await _wait_hoe()
	# 相机离开农田、弹窗/重绑仍不回退恢复记录。
	room.player.position=Rules.WAKE;await _frames(18)
	_check("camera_motion_does_not_reset_tween",room.tiles.materials[Vector2i.ZERO].get_shader_parameter("progress")>first)
	await _sleep()
	_check("gui_sleep_saved_day2",room.world.day==2 and room.modal_kind=="")
	_check("mature_crops_use_distinct_user_art",room.tiles.visual_states[Vector2i.ZERO]==&"chives" and room.tiles.visual_states[Vector2i(1,0)]==&"carrot")
	_check("sleep_clears_water_fade_and_water_marks",room.tiles.water_animations.is_empty() and room.tiles.materials[Vector2i.ZERO].get_shader_parameter("water_progress")==0.0)
	room.player.position=(_cell(Vector2i.ZERO)+_cell(Vector2i(1,0)))*0.5;await _frames()
	room.world.inventory.select_slot(5)
	await _click(_screen(_cell(Vector2i.ZERO)))
	_check("harvest_returns_to_colored_empty_without_tween",room.tiles.visual_states[Vector2i.ZERO]==&"tilled" and room.world.first_harvest and room.tiles.animations.is_empty() and room.tiles.materials[Vector2i.ZERO].get_shader_parameter("progress")==1.0)
	await _click(_screen(_cell(Vector2i(1,0))))
	_check("carrot_harvest_also_returns_to_empty",room.tiles.visual_states[Vector2i(1,0)]==&"tilled" and room.world.restored.size()==2)
	await _sleep()
	_check("real_day2_sleep_enters_day3_and_finishes_display",room.world.day==3 and room.tiles.animations.is_empty() and room.tiles.materials[Vector2i.ZERO].get_shader_parameter("progress")==1.0)
	var state: Dictionary=room.world.capture()
	await _click(_screen(_cell(Vector2i.ZERO)))
	_check("endpoint_farming_does_not_mutate",room.world.capture()==state)
	await _click(_screen(Rules.BED))
	_check("endpoint_bed_is_not_another_save",room.modal_kind=="complete" and room.world.day==3)
	var confirm_rect: Rect2=room.primary_button.get_global_rect()
	layout.confirm=[confirm_rect.position.x,confirm_rect.position.y,confirm_rect.size.x,confirm_rect.size.y]
	await _click(room.primary_button.get_global_rect().get_center())
	room._leave_world();await _frames()
	await _click(room.menu_buttons.a_continue.get_global_rect().get_center())
	_check("normal_continue_preserves_day3_color_without_tween",room.world.day==3 and room.world.restored.size()==2 and room.tiles.animations.is_empty())
	_check("continue_does_not_replay_water",room.tiles.water_animations.is_empty())
	_check("ui_binds_same_atomic_inventory",room.hotbar._inventory==room.world.inventory)
	room._request_quit();await _frames()
	var quit_rect: Rect2=room.primary_button.get_global_rect()
	layout.quit=[quit_rect.position.x,quit_rect.position.y,quit_rect.size.x,quit_rect.size.y]
	room._cancel()
	var failed:=checks.filter(func(c: Dictionary)->bool:return not c.passed)
	DirAccess.make_dir_recursive_absolute(folder)
	var f:=FileAccess.open(folder.path_join("checks.json"),FileAccess.WRITE);f.store_string(JSON.stringify(checks,"\t"));f.close()
	f=FileAccess.open(folder.path_join("ui-layout.json"),FileAccess.WRITE);f.store_string(JSON.stringify(layout,"\t"));f.close()
	print("COLOR_SCENE=",JSON.stringify({"result":"PASS" if failed.is_empty() else "FAIL","count":checks.size(),"failures":failed.size(),"failed":failed}))
	room.queue_free();await _frames(2);quit(0 if failed.is_empty() else 1)
