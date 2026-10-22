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
	_check("new_scene_uses_color_world_and_schema2",room.world_script.resource_path.ends_with("color_world.gd") and room.store._schema_version()==2)
	await _click(room.menu_buttons.a_new.get_global_rect().get_center())
	_check("normal_new_button_enters_day1",room.world!=null and room.world.day==1 and room.modal_kind=="")
	_check("all_36_materials_are_independent",room.tiles.materials.size()==36 and room.tiles.materials[Vector2i.ZERO]!=room.tiles.materials[Vector2i(1,0)])
	room.player.position=_cell(Vector2i.ZERO)+Vector2(0,45);await _frames()
	await _plant(Vector2i.ZERO,2);await _plant(Vector2i(1,0),3)
	_check("gui_two_crops_planted_and_watered",room.world.farm.get_plot(Rules.MAP,Vector2i.ZERO).watered and room.world.farm.get_plot(Rules.MAP,Vector2i(1,0)).watered)
	_check("planting_does_not_color_or_animate",room.world.restored.is_empty() and room.tiles.animations.is_empty())
	await _sleep()
	_check("gui_sleep_saved_day2",room.world.day==2 and room.modal_kind=="")
	room.player.position=_cell(Vector2i.ZERO)+Vector2(0,45);await _frames()
	await _click(_screen(_cell(Vector2i.ZERO)))
	_check("gui_harvest_starts_one_tween",room.world.restored==[Vector2i.ZERO] and room.tiles.animations.has(Vector2i.ZERO))
	_check("shader_animation_keeps_movement_enabled",room.player.is_physics_processing())
	var start: Vector2=room.player.position
	Input.action_press("move_left");await _frames(5);Input.action_release("move_left")
	_check("real_physics_movement_during_ink",room.player.position.x<start.x)
	await _frames(32)
	var first: float=room.tiles.materials[Vector2i.ZERO].get_shader_parameter("progress")
	_check("intermediate_frame_not_instant_complete",first>0.0 and first<1.0)
	await _click(_screen(_cell(Vector2i(1,0))))
	var second: float=room.tiles.materials[Vector2i(1,0)].get_shader_parameter("progress")
	_check("continuous_harvest_animates_independently",room.tiles.animations.size()==2 and first>second)
	_check("neighbor_unrestored_progress_stays_zero",room.tiles.materials[Vector2i(2,0)].get_shader_parameter("progress")==0.0)
	var handle: Tween=room.tiles.animations[Vector2i.ZERO]
	await _click(_screen(_cell(Vector2i.ZERO)))
	_check("ordinary_repeat_does_not_restart_ink",room.tiles.animations[Vector2i.ZERO]==handle and room.world.restored.size()==2)
	# 相机离开农田、弹窗/重绑仍不回退恢复记录。
	room.player.position=Rules.WAKE;await _frames(18)
	_check("camera_motion_does_not_reset_tween",room.tiles.materials[Vector2i.ZERO].get_shader_parameter("progress")>first)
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
