extends "res://scripts/demo/courtyard_controller.gd"
## 添色规则独立入口；菜单、终点和睡觉提示只影响新切片。

const ToolAim = preload("res://scripts/demo/tool_aim.gd")
const ColorWorld = preload("res://scripts/demo/color_world.gd")
const ColorRules = preload("res://scripts/demo/color_rules.gd")
var _hoe_cell := Vector2i(-1,-1)
var _hoe_locked := false
var _water_locked := false
var _water_cell := Vector2i(-1,-1)
var _hoe_effect := false
var _water_effect := false


func _ready() -> void:
	world_script = ColorWorld
	await super._ready()
	player.get_node("CharacterVisual").hoe_finished.connect(_finish_hoe_reveal)
	player.get_node("CharacterVisual").hoe.contacted.connect(_contact_hoe)
	player.get_node("CharacterVisual").water_finished.connect(_finish_water)
	player.get_node("CharacterVisual").water.contacted.connect(_contact_water)
	if "--water-preview" in OS.get_cmdline_user_args() and not get_tree().get_meta("water_preview_opened",false):
		get_tree().set_meta("water_preview_opened",true)
		get_tree().call_deferred("change_scene_to_file","res://scenes/demo/water_action_preview.tscn")
	# 标准导出模板不允许命令行换主场景；用显式小样参数进入预览。
	# 标记留在本进程，返回完整院落时不再跳回预览。
	if "--hoe-preview" in OS.get_cmdline_user_args() and not get_tree().get_meta("hoe_preview_opened",false):
		get_tree().set_meta("hoe_preview_opened",true)
		get_tree().call_deferred("change_scene_to_file","res://scenes/demo/hoe_front_preview.tscn")


func _show_menu() -> void:
	_clear_modal()
	modal_kind = "menu"
	_label(menu_title,27)
	_label("锄地让田格慢慢上色 → 播种看种子 → 浇水看水痕。\n睡觉后作物成熟；收获回彩色空田。仅睡觉保存，至第三天早晨。",18)
	for slot in ["a","b"]:
		var info: Dictionary = store.inspect_slot(slot)
		var detail := "尚未保存"
		if info.primary.ok:
			detail = "第%d天 · %s" % [int(info.primary.world.day),"已到切片终点" if int(info.primary.world.day)==3 else "春分早晨"]
		elif info.backup.ok:
			detail = "原档不可读，可显式恢复备份"
		elif info.exists:
			detail = "原文件已保留，无法继续或覆盖"
		_label("存档 %s：%s" % [slot.to_upper(),detail],18)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation",8)
		_content.add_child(row)
		menu_buttons[slot+"_new"] = _button(row,"新游戏",_choose_new.bind(slot))
		var continued := _button(row,"继续游戏",_choose_continue.bind(slot))
		continued.disabled = not info.primary.ok
		menu_buttons[slot+"_continue"] = continued
		var recovery := _button(row,"恢复备份",_request_recovery.bind(slot))
		recovery.disabled = info.primary.ok or not info.backup.ok or store.has_foreign_save(slot)
		menu_buttons[slot+"_recover"] = recovery
	_button(_content,"退出",_request_quit)


func _choose_new(slot: String) -> void:
	if store.has_foreign_save(slot):
		_dialog("menu_error","这个存档不属于当前切片","原文件已保留，请使用空槽。","返回存档菜单","")
		return
	var info: Dictionary = store.inspect_slot(slot)
	if info.exists and not info.primary.ok:
		_dialog("menu_error","原存档需要检查","请先保留原文件。有有效备份时，可在菜单显式恢复。","返回存档菜单","")
		return
	super._choose_new(slot)


func _refresh_world() -> void:
	super._refresh_world()
	if world == null or _view_error:
		return
	tiles.bind_world(world)
	summary.text = "存档 %s · 第%d天 · %s    金币 — / 体力 —" % [world.slot.to_upper(),world.day,"夏至早晨（切片终点）" if world.day==3 else "春分"]
	guide.text = first_day_guide if world.day==1 else ("第二天：辨认成熟作物并收获；田色保留，再到竹床睡觉保存。" if world.day==2 else "已保存收获与颜色 · 可以欣赏院落；夏季经营后续开放。")


func _input(event: InputEvent) -> void:
	if _hoe_locked or _water_locked:
		if modal_kind == "" and event is InputEventMouseButton and world_input_allowed(event.position):
			get_viewport().set_input_as_handled()
		return
	if not _ready_for_world or world == null or modal_kind != "":
		return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed and world_input_allowed(event.position):
		var point: Vector2 = get_canvas_transform().affine_inverse()*event.position
		if ColorRules.BED_RECT.grow(8).has_point(point):
			get_viewport().set_input_as_handled()
			if not ColorRules.can_reach_bed(player.global_position):
				message.text = "请走近竹床，在空地站稳后休息。"
			elif world.day>=3:
				_dialog("complete","已到添色切片终点","第三天早晨的颜色与收获已经保存。可以回看院落，夏季经营后续开放。","回看院落","")
			else:
				_dialog("sleep","睡到明天并保存？","会保存当前农田、背包和已恢复的颜色。"+("明早到达本切片终点。" if world.day==2 else "浇过水的作物会成熟。"),"睡觉并保存")


func _on_cell(cell: Vector2i) -> void:
	if _hoe_locked or _water_locked:
		message.text = "正在浇水，请等动作完成。" if _water_locked else "正在锄地，请等动作完成。"
		return
	if world != null and world.day>=3 and modal_kind=="":
		message.text = "已到切片终点；当前只回看已保存的院落。"
		return
	if world != null and world.inventory.get_selected_action() in [&"till",&"water"]:
		_on_tool_point(grid.cell_center_world(cell))
		return
	super._on_cell(cell)


func _tool_cell_allowed(_cell: Vector2i) -> bool:
	return true


func _on_tool_point(point: Vector2) -> void:
	if _hoe_locked or _water_locked or world==null or modal_kind!="" or not world.can_act():
		return
	if world.day>=ruleset.LAST_DAY:
		message.text = "已到切片终点；当前只回看已保存的院落。"
		return
	var action: StringName = world.inventory.get_selected_action()
	if action not in [&"till",&"water"]: return
	var visual: Node2D = player.get_node("CharacterVisual")
	if not player.is_physics_processing() or visual.hoe.playing or visual.water.playing: return
	var aim := ToolAim.resolve(player.global_position,point,visual.facing,float(ColorRules.CELL_SIZE))
	var cell: Vector2i = grid.cell_at_world(aim.point)
	var result := {"ok":false,"reason":&"outside"}
	if _tool_cell_allowed(cell) and not grid.blocked_cells.has(cell):
		result = world.apply_farm(cell,player.global_position,aim.axis)
	var contact: Vector2 = grid.cell_center_world(cell) if result.ok else aim.point
	if not visual.play_facing_tool(action,aim.facing,contact): return
	grid.selected_cell = cell if not world.farm.get_plot(ruleset.MAP,cell).is_empty() else grid.NONE
	if action==&"till":
		_hoe_effect = result.ok
		_hoe_locked = true
		if result.ok:
			_hoe_cell = cell
			tiles.hold_reveal_until_contact(cell,-1.0)
	else:
		_water_effect = result.ok
		_water_locked = true
		if result.ok:
			_water_cell = cell
			tiles.hold_water_until_contact(cell)
	_set_input_enabled(true)
	message.text = ("正在锄地" if action==&"till" else "正在浇水")+("，请等动作完成。" if result.ok else "；面前田格保持不变。")


func _contact_hoe() -> void:
	if _hoe_cell != Vector2i(-1,-1):
		tiles.release_held_reveal(_hoe_cell)


func _finish_hoe_reveal() -> void:
	if _hoe_cell != Vector2i(-1,-1):
		tiles.release_held_reveal(_hoe_cell)
		_hoe_cell = Vector2i(-1,-1)
	if _hoe_locked:
		_hoe_locked = false
		_set_input_enabled(world != null and modal_kind == "" and world.can_act())
		if world != null and modal_kind == "":
			message.text = "已开垦，可以移动或继续操作下一格。" if _hoe_effect else "锄地动作完成，田格保持不变。"


func _process(delta: float) -> void:
	super._process(delta)


func _set_input_enabled(enabled: bool) -> void:
	super._set_input_enabled(enabled and not _hoe_locked and not _water_locked)
	if player != null and player.has_node("CharacterVisual"):
		var rig: Node2D = player.get_node("CharacterVisual").hoe
		if is_instance_valid(rig):
			rig.paused = _hoe_locked and not enabled
		var watering: Node2D = player.get_node("CharacterVisual").water
		if is_instance_valid(watering):
			watering.paused = _water_locked and not enabled


func _unhandled_key_input(event: InputEvent) -> void:
	if (_hoe_locked or _water_locked) and event is InputEventKey and event.keycode != KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		return
	super._unhandled_key_input(event)


func _commit_sleep() -> void:
	if _hoe_locked or _water_locked:
		return
	super._commit_sleep()
	if world != null and world.day==3 and modal_kind=="":
		message.text = "第3天早晨：已保存收获与颜色，退出重进仍会保留。"


func _resolve_sleep() -> void:
	super._resolve_sleep()
	if world != null and modal_kind=="":
		message.text = "保存已确认，已进入第%d天；读档不会重复成长或上色。" % world.day


func _leave_world() -> void:
	player.get_node("CharacterVisual").hoe.cancel()
	player.get_node("CharacterVisual").water.cancel()
	tiles.clear_animations()
	super._leave_world()


func _draw() -> void:
	if world != null:
		for pile in world.pickups.get_items(ruleset.MAP).values():
			draw_circle(pile.position,10,Color("8d877d"))


func _contact_water() -> void:
	if _water_cell != Vector2i(-1,-1):
		tiles.release_held_water(_water_cell)


func _finish_water() -> void:
	if _water_cell != Vector2i(-1,-1):
		tiles.release_held_water(_water_cell)
		_water_cell = Vector2i(-1,-1)
	if _water_locked:
		_water_locked = false
		_set_input_enabled(world != null and modal_kind == "" and world.can_act())
		if world != null and modal_kind == "":
			message.text = "已浇水，可以移动或继续操作下一格。" if _water_effect else "浇水动作完成，田格保持不变。"
