extends Node2D
## 独立动作预览，不创建玩家存档；取景、握点和调色与实机场景共用。
const Rig = preload("res://scripts/demo/water_action_visual.gd")
const LINE = preload("res://resources/demo/color/farm_feedback/3-已播种未浇水线稿.png")
const FILL = preload("res://resources/demo/color/farm_feedback/11-已播种未浇水色块.png")
const WET = preload("res://resources/demo/color/farm_feedback/10-已播种已浇水色块.png")
var large: Node2D
var small: Node2D
var clock := 0.0
var paused := false
var rate := 1.0
var state_label: Label
var buttons: Dictionary = {}
var palette_colors := PackedColorArray()
var facing_index := 0
const FACINGS := ["down","left","right","up"]
const AXES := [Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP]


func _ready() -> void:
	get_tree().auto_accept_quit = true
	var palette: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://resources/demo/hoe_front/palette.json"))
	for group in ["base","accents","festival_accents"]:
		for entry in palette[group]:
			palette_colors.append(Color(entry.hex))
	large = Rig.new()
	add_child(large)
	large.position = Vector2(720,422)
	large.visual_height = 210.0
	large.auto_advance = false
	large.play(Vector2(0,132))
	small = Rig.new()
	add_child(small)
	small.position = Vector2(1080,422)
	small.auto_advance = false
	small.play(Vector2(0,48))
	var ui := CanvasLayer.new()
	add_child(ui)
	var column := VBoxContainer.new()
	column.position = Vector2(54,54)
	column.size = Vector2(430,600)
	column.add_theme_constant_override("separation",18)
	ui.add_child(column)
	_label(column,"四方向浇水 · 动作小样",30)
	_label(column,"准备 → 抬壶 → 倾倒\n出水 → 扶正 → 收回",22)
	_label(column,"人物和水壶画在同一张图里\n简笔平涂 · 固定17色色板\n左侧放大观察，右侧为游戏尺寸",18)
	state_label = _label(column,"",20)
	_button(column,"暂停／继续",func():paused = not paused)
	_button(column,"慢放／正常速度",func():rate = 0.5 if rate == 1.0 else 1.0)
	_button(column,"切换浇水方向",_next_direction)
	_button(column,"体验一格浇水",func():get_tree().change_scene_to_file("res://scenes/demo/water_action_field.tscn"))
	_button(column,"回到完整院落",func():get_tree().change_scene_to_file("res://scenes/demo/color_courtyard.tscn"))
	_button(column,"退出",func():get_tree().quit())


func _label(parent: Node, text: String, size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color",Color("5C4B40"))
	label.add_theme_font_size_override("font_size",size)
	parent.add_child(label)
	return label


func _button(parent: Node, text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(390,42)
	button.add_theme_font_size_override("font_size",19)
	button.pressed.connect(action)
	parent.add_child(button)
	buttons[text] = button


func _process(delta: float) -> void:
	if not paused:
		clock = fmod(clock+delta*rate,Rig.DURATION+1.0)
	if large == null:
		return
	large.set_age(minf(clock,Rig.DURATION))
	small.set_age(minf(clock,Rig.DURATION))
	state_label.text = "当前：%s / %s · %.1f倍速" % [["正面","向左","向右","背面"][facing_index],Rig.LABELS[large.pose_index()],rate]
	queue_redraw()


func _next_direction() -> void:
	facing_index = (facing_index+1)%FACINGS.size()
	clock = 0.0
	large.direction = FACINGS[facing_index]
	small.direction = FACINGS[facing_index]



func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("FFF7E8"))
	draw_rect(Rect2(514,58,718,590),Color("F0DFC1"))
	draw_string(ThemeDB.fallback_font,Vector2(532,102),"放大观察",HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color("5C4B40"))
	draw_string(ThemeDB.fallback_font,Vector2(1012,302),"游戏中72高",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("5C4B40"))
	var progress := sin(clampf((clock-Rig.CONTACT_TIME)/0.5,0.0,1.0)*PI/2.0)
	for rect in [Rect2(Vector2(720,422)+AXES[facing_index]*132.0-Vector2(70,70),Vector2(140,140)),Rect2(Vector2(1080,422)+AXES[facing_index]*48.0-Vector2(24,24),Vector2(48,48))]:
		draw_texture_rect_region(FILL,rect,Rect2(130,164,182,182))
		draw_texture_rect_region(WET,rect,Rect2(130,164,182,182),Color(1,1,1,progress))
		draw_texture_rect_region(LINE,rect,Rect2(130,164,182,182))
	for i in range(palette_colors.size()):
		draw_rect(Rect2(54+i*25,700,21,12),palette_colors[i])
