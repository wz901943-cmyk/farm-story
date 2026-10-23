extends SceneTree
## 真正鼠标事件、模型防越权、九宫格边界和纯动作无副作用回归。
const ROOM = preload("res://scenes/demo/color_courtyard.tscn")
const Aim = preload("res://scripts/demo/tool_aim.gd")
var room: Node2D
var checks: Array[Dictionary] = []
func _init() -> void: call_deferred("_run")
func _check(name: String, ok: bool) -> void: checks.append({"name":name,"passed":ok})
func _frames(n: int=3) -> void:
	for i in range(n):
		await physics_frame
		await process_frame
func _cell(cell: Vector2i) -> Vector2: return Vector2(816,336)+(Vector2(cell)+Vector2.ONE*0.5)*48.0
func _click(point: Vector2) -> void:
	for pressed in [true,false]:
		var event := InputEventMouseButton.new()
		event.position=point;event.button_index=MOUSE_BUTTON_LEFT;event.pressed=pressed
		root.push_input(event,true);await _frames(1)
func _reset(feet: Vector2, slot: int, facing: String, target: Vector2i = Vector2i(-1,-1)) -> void:
	var visual: Node2D=room.player.get_node("CharacterVisual")
	visual.hoe.cancel();visual.water.cancel()
	var w: RefCounted=room.world_script.new_game("a",room.ruleset)
	w.player_position=feet
	if slot==1 and target.x>=0:
		w.inventory.select_slot(0);w.apply_farm(target,_cell(target))
	w.inventory.select_slot(slot)
	room._enter_world(w)
	visual.facing=facing;visual.refresh_body()
	await _frames()
func _wait() -> void:
	for i in range(100):
		if not room._hoe_locked and not room._water_locked: return
		await _frames(1)
	_check("action_finishes",false)
func _state() -> Dictionary:
	var w: Dictionary=room.world.capture()
	return {"plots":w.plots,"inventory":w.inventory,"color":w.color,"day":w.day}
func _run() -> void:
	var feet := _cell(Vector2i(2,2))
	for row in [
		[Vector2(0,-48),"up"],[Vector2(0,48),"down"],[Vector2(-48,0),"left"],[Vector2(48,0),"right"],
		[Vector2(-24,24),"right"],[Vector2(24,-24),"right"],[Vector2(24.01,0),"right"],
		[Vector2(-60,-45),"left"],[Vector2(45,-60),"up"],[Vector2(60,45),"right"],[Vector2(-45,60),"down"],
		[Vector2(-60,-60),"up"],[Vector2(60,60),"down"],[Vector2(-72,0),"left"],
		[Vector2(0,-72),"up"],[Vector2(-72.01,0),"right"],[Vector2(0,-72.01),"right"],
		[Vector2(-200,0),"right"],[Vector2(-71,-73),"right"]]:
		var aim := Aim.resolve(feet,feet+row[0],"right")
		_check("resolve_"+str(row[0]),aim.facing==row[1] and aim.point==feet+Aim.AXES[row[1]]*48.0)
	room=ROOM.instantiate();root.add_child(room);await _frames(6)
	room.menu_buttons.a_new.pressed.emit();await _frames()
	for slot in [0,1]:
		for direction in ["up","down","left","right"]:
			var axis: Vector2=Aim.AXES[direction]
			var target:=Vector2i(2,2)+Vector2i(axis)
			await _reset(feet,slot,"right",target)
			var inventory: Dictionary=room.world.capture().inventory
			await _click(room.get_canvas_transform()*(feet+axis*60.0))
			var visual: Node2D=room.player.get_node("CharacterVisual")
			var rig: Node2D=visual.hoe if slot==0 else visual.water
			var tag: String=str(slot)+"_"+direction
			_check("inside_turns_and_plays_"+tag,visual.facing==direction and rig.playing and rig.direction==direction)
			var plot: Dictionary=room.world.farm.get_plot(room.ruleset.MAP,target)
			_check("only_front_commits_"+tag,(plot.tilled if slot==0 else plot.watered) and room.world.capture().inventory==inventory and room.world.farm.get_plots(room.ruleset.MAP).size()==1)
			_check("full_action_locks_"+tag,not room.player.is_physics_processing() and room.hotbar.buttons.all(func(b: Button)->bool:return b.disabled))
			var state := _state()
			Input.action_press("move_left");await _frames(4);Input.action_release("move_left")
			await _click(room.get_canvas_transform()*(feet-axis*120.0))
			_check("busy_ignores_new_command_"+tag,room.player.position==feet and _state()==state and visual.facing==direction)
			await _wait()
			_check("unlock_after_complete_"+tag,room.player.is_physics_processing() and visual.body.visible)
			await _click(room.get_canvas_transform()*(feet-axis*120.0))
			_check("outside_opposite_keeps_facing_"+tag,visual.facing==direction and rig.playing and _state()==state)
			await _wait()
			_check("repeat_does_not_replay_effect_"+tag,room.tiles._held_water.is_empty() and room.tiles._held_reveals.is_empty() and _state()==state)
	# 九宫格内点斜角：操作轴向前方，而不是点到的斜角田。
	await _reset(feet,0,"down")
	await _click(room.get_canvas_transform()*(feet+Vector2(70,-45)))
	_check("diagonal_click_targets_cardinal_front",room.world.farm.get_plot(room.ruleset.MAP,Vector2i(3,2)).tilled and not room.world.farm.get_plot(room.ruleset.MAP,Vector2i(3,1)).tilled)
	await _wait()
	# 在格边站立时面前田中心可超过旧48圆；新入口按真实脚底推导，旧点格接口仍拒绝。
	feet=Vector2(790,350)
	await _reset(feet,0,"right")
	var target:=Vector2i(0,0)
	_check("legacy_distance_stays_strict",not room.world.apply_farm(target,feet).ok)
	await _click(room.get_canvas_transform()*(feet+Vector2(200,0)))
	_check("front_cell_works_from_unsnapped_feet",room.world.farm.get_plot(room.ruleset.MAP,target).tilled and room.player.position==feet)
	await _wait()
	# 面前无田，以及未开垦田浇水，都只播放动作。
	for slot in [0,1]:
		await _reset(Vector2(744,432),slot,"left")
		var state := _state()
		await _click(room.get_canvas_transform()*Vector2(944,432))
		var visual: Node2D=room.player.get_node("CharacterVisual")
		_check("no_farm_still_plays_"+str(slot),(visual.hoe.playing if slot==0 else visual.water.playing) and _state()==state and visual.facing=="left")
		await _wait()
	await _reset(_cell(Vector2i(2,2)),1,"right")
	var state := _state()
	await _click(room.get_canvas_transform()*(_cell(Vector2i(2,2))+Vector2(200,0)))
	_check("untilled_water_is_animation_only",room.player.get_node("CharacterVisual").water.playing and _state()==state)
	var age: float=room.player.get_node("CharacterVisual").water.age
	room._request_menu();await _frames(35)
	_check("empty_action_menu_pause",room._water_locked and room.player.get_node("CharacterVisual").water.age==age)
	await _click(room.cancel_button.get_global_rect().get_center());await _wait()
	_check("empty_action_menu_resumes",not room._water_locked)
	# 模型再次验证方向、目标与物品，不能靠伪造鼠标直接改远田或播种。
	await _reset(_cell(Vector2i(2,2)),0,"right")
	state=_state()
	_check("model_rejects_wrong_front_target",not room.world.apply_farm(Vector2i(5,5),room.player.position,Vector2.RIGHT).ok and _state()==state)
	_check("model_rejects_diagonal_axis",not room.world.apply_farm(Vector2i(3,3),room.player.position,Vector2(1,1)).ok and _state()==state)
	room.world.inventory.select_slot(2);state=_state()
	_check("directional_api_rejects_seed",not room.world.apply_farm(Vector2i(3,2),room.player.position,Vector2.RIGHT).ok and _state()==state)
	# 成熟田也不因空挥工具而被误收获；普通空槽点击仍可真实收获。
	await _reset(_cell(Vector2i(2,2)),0,"right")
	var snap: Dictionary=room.world.capture()
	snap.day=2;snap.plots=[{"cell":[3,2],"tilled":true,"seed_id":"chives_seed","watered":true,"growth":1}]
	snap.color.restored=[[3,2]]
	room._enter_world(room.world_script.from_snapshot(snap,room.ruleset).world);await _frames()
	for slot in [0,1]:
		room.world.inventory.select_slot(slot);state=_state()
		await _click(room.get_canvas_transform()*(room.player.position+Vector2(200,0)))
		_check("mature_not_harvested_by_tool_"+str(slot),_state()==state and not room.world.first_harvest)
		await _wait()
	room.world.inventory.select_slot(5)
	await _click(room.get_canvas_transform()*_cell(Vector2i(3,2)))
	_check("empty_slot_click_still_harvests",room.world.first_harvest and room.world.farm.get_plot(room.ruleset.MAP,Vector2i(3,2)).seed_id==&"")
	state=_state();room._request_menu();await _frames()
	await _click(Vector2(10,300))
	_check("modal_blocks_tool_input",_state()==state and not room._hoe_locked and not room._water_locked)
	room._cancel();await _frames()
	room.world.inventory.select_slot(0);state=_state()
	await _click(Vector2(20,25))
	_check("hud_does_not_trigger_tool",_state()==state and not room._hoe_locked)
	room._leave_world();await _frames()
	_check("leave_has_no_locks",not room._hoe_locked and not room._water_locked)
	room.queue_free();await _frames()
	var failed:=checks.filter(func(c: Dictionary)->bool:return not c.passed)
	print("FACING_TOOLS="+JSON.stringify({"result":"PASS" if failed.is_empty() else "FAIL","count":checks.size(),"failed":failed,"checks":checks}))
	quit(0 if failed.is_empty() else 1)
