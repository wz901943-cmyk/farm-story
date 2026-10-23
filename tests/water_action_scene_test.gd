extends SceneTree
const ROOM = preload("res://scenes/demo/color_courtyard.tscn")
const PREVIEW = preload("res://scenes/demo/water_action_preview.tscn")
const FIELD = preload("res://scenes/demo/water_action_field.tscn")
var room: Node2D
var checks: Array[Dictionary] = []
var folder := ""
func _init() -> void: call_deferred("_run")
func _frames(count: int = 3) -> void:
	for i in range(count):
		await physics_frame
		await process_frame
func _check(name: String, condition: bool) -> void: checks.append({"name":name,"passed":condition})
func _point(cell: Vector2i) -> Vector2: return room.ruleset.ORIGIN+(Vector2(cell)+Vector2.ONE*0.5)*48.0
func _wait_action(visual: Node2D) -> void:
	for i in range(100):
		if not visual.water.playing: return
		await _frames(1)
	_check("action_finishes_within_bound",false)
func _click(point: Vector2) -> void:
	for pressed in [true,false]:
		var event := InputEventMouseButton.new()
		event.position=point;event.button_index=MOUSE_BUTTON_LEFT;event.pressed=pressed
		root.push_input(event,true);await _frames(1)
func _prepare(cell: Vector2i, axis: Vector2) -> void:
	room.player.position = _point(cell)-axis*48.0
	room.world.inventory.select_slot(0)
	room.world.apply_farm(cell,room.player.position)
	room.world.inventory.select_slot(1)
func _run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--test-root="): folder=arg.trim_prefix("--test-root=")
	room=ROOM.instantiate();root.add_child(room);await _frames(6)
	var visual: Node2D = room.player.get_node("CharacterVisual")
	_check("menu_has_no_water_action",not visual.water.playing)
	room.menu_buttons.a_new.pressed.emit();await _frames()
	var facings := ["down","left","right","up"]
	var axes := [Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP]
	for i in range(4):
		var cell := Vector2i(i,0)
		_prepare(cell,axes[i]);await _frames()
		var feet: Vector2 = room.player.position
		var inventory: Dictionary = room.world.capture().inventory
		await _click(room.get_canvas_transform()*_point(cell))
		_check("starts_"+facings[i],visual.water.playing and visual.facing==facings[i] and visual.water.direction==facings[i] and not visual.hoe.playing and not visual.body.visible)
		_check("commits_once_"+facings[i],room.world.farm.get_plot(room.ruleset.MAP,cell).watered and room.world.capture().inventory==inventory)
		_check("locked_inputs_"+facings[i],room._water_locked and not room.player.is_physics_processing() and not room.grid.is_processing_unhandled_input() and room.hotbar.buttons.all(func(b: Button)->bool:return b.disabled))
		_check("dry_until_pour_"+facings[i],room.tiles._held_water.has(cell) and float(room.tiles.materials[cell].get_shader_parameter("water_progress"))==0.0)
		room._on_cell(Vector2i(5,5))
		Input.action_press("move_right");Input.action_press("sprint");await _frames(5)
		Input.action_release("move_right");Input.action_release("sprint")
		_check("no_move_or_queued_click_"+facings[i],visual.water.playing and room.player.position==feet and not room.world.farm.get_plot(room.ruleset.MAP,Vector2i(5,5)).watered)
		await _click(room.hotbar.buttons[0].get_global_rect().get_center())
		_check("tool_stays_water_"+facings[i],room.world.inventory.get_selected_action()==&"water")
		while visual.water.age<0.44: await _frames(1)
		_check("pour_releases_water_fade_"+facings[i],not room.tiles._held_water.has(cell) and float(room.tiles.materials[cell].get_shader_parameter("water_progress"))>0.0)
		await _wait_action(visual)
		_check("complete_unlocks_"+facings[i],not room._water_locked and room.player.is_physics_processing() and room.grid.is_processing_unhandled_input() and visual.body.visible and room.player.position==feet and float(room.tiles.materials[cell].get_shader_parameter("water_progress"))==1.0)
		room._on_cell(cell);await _frames()
		_check("repeat_water_animation_only_"+facings[i],visual.water.playing and not room.tiles.water_animations.has(cell))
		await _wait_action(visual)
	var cell := Vector2i(0,1)
	_prepare(cell,Vector2.DOWN)
	room.player.position.y-=0.01;await _frames();room._on_cell(cell)
	_check("front_cell_ignores_old_circle_edge",visual.water.playing and room.world.farm.get_plot(room.ruleset.MAP,cell).watered)
	await _wait_action(visual)
	cell=Vector2i(2,1);_prepare(cell,Vector2.DOWN);await _frames();room._on_cell(cell);await _frames()
	_check("one_cell_boundary_works",visual.water.playing)
	var age: float = visual.water.age
	visual._notification(NOTIFICATION_APPLICATION_FOCUS_OUT);await _frames(30)
	_check("focus_pauses_before_pour",visual.water.age==age and room._water_locked and room.tiles._held_water.has(cell))
	visual._notification(NOTIFICATION_APPLICATION_FOCUS_IN);await _frames(1)
	room._request_menu();await _frames();age=visual.water.age;await _frames(30)
	_check("menu_pauses_before_pour",visual.water.age==age and room._water_locked and room.tiles._held_water.has(cell))
	await _click(room.cancel_button.get_global_rect().get_center());await _wait_action(visual)
	_check("menu_return_finishes",not room._water_locked and room.player.is_physics_processing())
	cell=Vector2i(1,1);_prepare(cell,Vector2.DOWN);await _frames();room._on_cell(cell)
	room._leave_world();await _frames()
	_check("leave_cleans_locks_and_wait",not visual.water.playing and not room._water_locked and room.tiles._held_water.is_empty() and not room.player.is_physics_processing())
	room.queue_free();await _frames()
	var preview: Node2D = PREVIEW.instantiate();root.add_child(preview);await _frames()
	_check("preview_controls",preview.buttons.has_all(["切换浇水方向","暂停／继续","慢放／正常速度","体验一格浇水"]))
	preview.buttons["暂停／继续"].pressed.emit();var clock: float=preview.clock;await _frames(5)
	_check("preview_pause",preview.clock==clock)
	preview.buttons["慢放／正常速度"].pressed.emit();_check("preview_half_rate",preview.rate==0.5)
	for direction in ["left","right","up","down"]:
		preview.buttons["切换浇水方向"].pressed.emit()
		_check("preview_direction_"+direction,preview.large.direction==direction and preview.small.direction==direction)
	var layout: Dictionary = {}
	for text in preview.buttons:
		var rect: Rect2 = preview.buttons[text].get_global_rect()
		layout[text]=[rect.position.x,rect.position.y,rect.size.x,rect.size.y]
	if folder.begins_with("D:/farm/artifacts/"):
		DirAccess.make_dir_recursive_absolute(folder)
		var f := FileAccess.open(folder.path_join("preview-layout.json"),FileAccess.WRITE)
		f.store_string(JSON.stringify(layout));f.close()
	preview.queue_free();await _frames()
	var study: Node2D = FIELD.instantiate();root.add_child(study);await _frames(6)
	_check("study_seeded_dry_and_isolated",study.world.farm.get_plot(study.ruleset.MAP,Vector2i.ZERO).seed_id==&"chives_seed" and not study.world.farm.get_plot(study.ruleset.MAP,Vector2i.ZERO).watered and study.store.root_path.begins_with("D:/farm/artifacts/DEMO-FACING-TOOLS-01"))
	study._on_cell(Vector2i.ZERO);await _frames()
	_check("study_uses_real_water_lock",study._water_locked and study.player.get_node("CharacterVisual").water.playing)
	study._restart_study();await _frames()
	_check("study_reset_cleans_action",not study._water_locked and not study.player.get_node("CharacterVisual").water.playing and not study.world.farm.get_plot(study.ruleset.MAP,Vector2i.ZERO).watered)
	study._commit_sleep();await _frames()
	_check("study_never_saves_or_advances",study.world.day==1 and not study.store.inspect_slot("a").exists)
	study.queue_free();await _frames()
	var failed := checks.filter(func(c: Dictionary)->bool:return not c.passed)
	print("WATER_ACTION="+JSON.stringify({"result":"PASS" if failed.is_empty() else "FAIL","count":checks.size(),"failed":failed,"checks":checks}))
	quit(0 if failed.is_empty() else 1)
