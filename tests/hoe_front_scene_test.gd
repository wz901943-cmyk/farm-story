extends SceneTree
const ROOM=preload("res://scenes/demo/color_courtyard.tscn")
const PREVIEW=preload("res://scenes/demo/hoe_front_preview.tscn")
const FIELD=preload("res://scenes/demo/hoe_front_field.tscn")
var room: Node2D
var checks: Array[Dictionary]=[]
var folder:=""
func _init() -> void: call_deferred("_run")
func _frames(count: int=3) -> void:
	for i in range(count):
		await physics_frame
		await process_frame
func _check(name: String,condition: bool) -> void: checks.append({"name":name,"passed":condition})
func _point(cell: Vector2i) -> Vector2: return room.ruleset.ORIGIN+(Vector2(cell)+Vector2.ONE*.5)*48.0
func _wait_action(visual: Node2D) -> void:
	for i in range(90):
		if not visual.hoe.playing: return
		await _frames(1)
	_check("action_finishes_within_bound",false)
func _click(point: Vector2) -> void:
	for pressed in [true,false]:
		var event:=InputEventMouseButton.new()
		event.position=point;event.button_index=MOUSE_BUTTON_LEFT;event.pressed=pressed
		root.push_input(event,true);await _frames(1)
func _run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--test-root="): folder=arg.trim_prefix("--test-root=")
	room=ROOM.instantiate();root.add_child(room);await _frames(6)
	var visual: Node2D=room.player.get_node("CharacterVisual")
	_check("menu_has_no_hoe_action",not visual.hoe.playing)
	room.menu_buttons.a_new.pressed.emit();await _frames()
	_check("farm_pointer_uses_one_cell_distance",room.grid.interaction_distance==48.0)
	var facings:=["down","left","right","up"]
	var offsets:=[Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP]
	for index in range(4):
		var cell:=Vector2i(index,0)
		room.player.position=_point(cell)-offsets[index]*48.0
		room.world.inventory.select_slot(0);await _frames()
		var feet: Vector2=room.player.position
		var inventory: Dictionary=room.world.capture().inventory
		await _click(room.get_canvas_transform()*_point(cell))
		_check("starts_"+facings[index],visual.hoe.playing and visual.facing==facings[index] and visual.hoe.direction==facings[index])
		_check("committed_once_"+facings[index],room.world.farm.get_plot(room.ruleset.MAP,cell).tilled and room.world.capture().inventory==inventory)
		_check("locked_inputs_"+facings[index],room._hoe_locked and not room.player.is_physics_processing() and not room.grid.is_processing_unhandled_input() and room.hotbar.buttons.all(func(b: Button)->bool:return b.disabled))
		var age: float=visual.hoe.age
		room._on_cell(Vector2i(5,5))
		Input.action_press("move_right");Input.action_press("sprint");await _frames(6)
		Input.action_release("move_right");Input.action_release("sprint")
		_check("move_does_not_cancel_or_drift_"+facings[index],visual.hoe.playing and visual.hoe.age>age and room.player.position==feet and not room.world.farm.get_plot(room.ruleset.MAP,Vector2i(5,5)).tilled)
		await _click(room.hotbar.buttons[1].get_global_rect().get_center())
		for pressed in [true,false]:
			var key:=InputEventKey.new();key.keycode=KEY_2;key.pressed=pressed;root.push_input(key,true);await _frames(1)
		_check("tool_change_blocked_"+facings[index],room.world.inventory.get_selected_action()==&"till" and visual.hoe.playing)
		while visual.hoe.playing and visual.hoe.age<0.55: await _frames(1)
		var contact: Vector2=visual.hoe.tool_transform()*(visual.hoe.HOE_CONTACT-visual.hoe.HOE_GRIP)
		_check("contact_matches_actual_cell_"+facings[index],visual.hoe.pose_index()==4 and contact.distance_to(offsets[index]*48.0)<0.01 and not room.tiles._held_reveals.has(cell))
		await _wait_action(visual)
		_check("complete_then_unlock_"+facings[index],not room._hoe_locked and room.player.is_physics_processing() and room.grid.is_processing_unhandled_input() and visual.body.visible and room.player.position==feet)
	var cell:=Vector2i(0,1)
	room.player.position=_point(cell)+Vector2(0,-48.01);await _frames()
	_check("legacy_point_classify_keeps_old_distance",room.grid.classify(_point(cell)).state=="too_far")
	room._on_cell(cell)
	_check("front_business_works_beyond_old_circle",visual.hoe.playing and room._hoe_locked and room.world.farm.get_plot(room.ruleset.MAP,cell).tilled)
	await _wait_action(visual)
	cell=Vector2i(2,1);room.player.position=_point(cell)+Vector2(0,-48);await _frames();room._on_cell(cell)
	_check("boundary_48_starts_action",visual.hoe.playing)
	var age: float=visual.hoe.age
	visual._notification(NOTIFICATION_APPLICATION_FOCUS_OUT);await _frames(38)
	_check("focus_pauses_action_and_contact",visual.hoe.playing and visual.hoe.age==age and room._hoe_locked and room.tiles._held_reveals.has(cell))
	visual._notification(NOTIFICATION_APPLICATION_FOCUS_IN);await _frames(2)
	_check("focus_return_resumes",visual.hoe.age>age)
	room._request_menu();await _frames();age=visual.hoe.age;await _frames(35)
	_check("menu_pauses_without_unlock_or_early_contact",visual.hoe.age==age and room._hoe_locked and room.tiles._held_reveals.has(cell))
	await _click(room.cancel_button.get_global_rect().get_center());await _wait_action(visual)
	_check("menu_return_finishes_and_unlocks",not room._hoe_locked and room.player.is_physics_processing())
	cell=Vector2i(1,1);room.player.position=_point(cell)+Vector2(0,-48);await _frames();room._on_cell(cell)
	_check("next_fresh_click_starts_after_completion",visual.hoe.playing)
	room._leave_world();await _frames()
	_check("leaving_cleans_lock_and_wait",not visual.hoe.playing and not room._hoe_locked and room.tiles._held_reveals.is_empty() and not room.player.is_physics_processing())
	room.queue_free();await _frames()
	var preview: Node2D=PREVIEW.instantiate();root.add_child(preview);await _frames()
	_check("preview_has_direction_pause_slow_field",preview.buttons.has_all(["切换锄地方向","暂停／继续","慢放／正常速度","体验一格锄地"]))
	preview.buttons["暂停／继续"].pressed.emit();var clock: float=preview.clock;await _frames(5)
	_check("preview_pause_holds_pose",preview.clock==clock)
	preview.buttons["慢放／正常速度"].pressed.emit();_check("preview_half_rate",preview.rate==0.5)
	for direction in ["left","right","up","down"]:
		preview.buttons["切换锄地方向"].pressed.emit()
		_check("preview_direction_"+direction,preview.large.direction==direction and preview.small.direction==direction)
	var layout: Dictionary={}
	for name in preview.buttons:
		var r: Rect2=preview.buttons[name].get_global_rect();layout[name]=[r.position.x,r.position.y,r.size.x,r.size.y]
	if folder.begins_with("D:/farm/artifacts/"):
		DirAccess.make_dir_recursive_absolute(folder)
		var f:=FileAccess.open(folder.path_join("preview-layout.json"),FileAccess.WRITE);f.store_string(JSON.stringify(layout));f.close()
	preview.queue_free();await _frames()
	var study: Node2D=FIELD.instantiate();root.add_child(study);await _frames()
	_check("one_field_isolated",study.world!=null and study.store.root_path.begins_with("D:/farm/artifacts/") and study.grid.interaction_distance==48.0)
	study._on_cell(Vector2i.ZERO);_check("one_field_uses_action_lock",study._hoe_locked and study.player.get_node("CharacterVisual").hoe.playing)
	study.queue_free();await _frames()
	var failed:=checks.filter(func(c: Dictionary)->bool:return not c.passed)
	print("HOE_FRONT="+JSON.stringify({"result":"PASS" if failed.is_empty() else "FAIL","count":checks.size(),"failed":failed,"checks":checks}))
	quit(0 if failed.is_empty() else 1)
