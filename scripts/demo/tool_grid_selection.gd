extends "res://scripts/prototype/grid_selection.gd"
## 工具使用九宫格朝向；种子／空槽保留原有鼠标点格路径。
const Aim = preload("res://scripts/demo/tool_aim.gd")

func _tool_mode() -> bool:
	var room: Node2D = get_parent()
	return room.world!=null and room.world.inventory.get_selected_action() in [&"till",&"water"]

func _unhandled_input(event: InputEvent) -> void:
	if _tool_mode() and event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		_pointer_viewport = event.position
		_pointer_active = _accept_pointer(event.position)
		if not _pointer_active: return
		get_parent()._on_tool_point(get_canvas_transform().affine_inverse()*event.position)
		get_viewport().set_input_as_handled()
		_redraw()
		return
	super._unhandled_input(event)

func _process(delta: float) -> void:
	if not _tool_mode():
		super._process(delta)
		return
	var visual: Node2D = player.get_node("CharacterVisual")
	var point := get_canvas_transform().affine_inverse()*_pointer_viewport
	var aim := Aim.resolve(player.global_position,point,visual.facing,float(cell_size))
	var cell := cell_at_world(aim.point)
	var inside_farm := cell.x>=0 and cell.y>=0 and cell.x<grid_dimensions.x and cell.y<grid_dimensions.y
	hover_cell = cell if _pointer_active and inside_farm else NONE
	hover_state = "valid" if inside_farm and not blocked_cells.has(cell) else "blocked"
	var names := {"up":"上","down":"下","left":"左","right":"右"}
	status.text = ("九宫格内选方向" if aim.inside else "九宫格外保持朝向")+" · 向"+names[aim.facing]+"操作面前一格"
	if not inside_farm: status.text += " · 此处只播放动作"
	_redraw()

func _draw() -> void:
	if not is_node_ready() or not _tool_mode():
		super._draw()
		return
	var origin := to_local(player.global_position)-Vector2.ONE*float(cell_size)*1.5
	var length := float(cell_size)*3.0
	var color := Color(0.7,0.85,0.66,0.46)
	for i in range(4):
		var offset := float(i*cell_size)
		draw_line(origin+Vector2(offset,0),origin+Vector2(offset,length),color,1.0,true)
		draw_line(origin+Vector2(0,offset),origin+Vector2(length,offset),color,1.0,true)
