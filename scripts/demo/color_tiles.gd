extends Node2D
## 单格材质与Tween相互隔离；只读已提交的世界，动画不参与存档或发物。

const Rules = preload("res://scripts/demo/color_rules.gd")
const INK = preload("res://resources/demo/color/field_ink.gdshader")
const LINE = preload("res://resources/demo/color/插画 20261022.png")
const FILL = preload("res://resources/demo/color/田地色块.png")
var _world: RefCounted
var _farm: RefCounted
var _map_id: StringName
var _known: Array[Vector2i] = []
var _day: int = -1
var materials: Dictionary = {}
var animations: Dictionary = {}
var _rectangles: Dictionary = {}


func _ready() -> void:
	for y in range(Rules.DIMENSIONS.y):
		for x in range(Rules.DIMENSIONS.x):
			var cell := Vector2i(x,y)
			var rectangle := ColorRect.new()
			rectangle.position = Rules.ORIGIN + Vector2(cell) * Rules.CELL_SIZE
			rectangle.size = Vector2.ONE * Rules.CELL_SIZE
			rectangle.mouse_filter = Control.MOUSE_FILTER_IGNORE
			rectangle.z_index = -1
			var paint := ShaderMaterial.new()
			paint.shader = INK
			paint.set_shader_parameter("line_tex",LINE)
			paint.set_shader_parameter("fill_tex",FILL)
			paint.set_shader_parameter("world_cell",Vector2(cell))
			rectangle.material = paint
			materials[cell] = paint
			_rectangles[cell] = rectangle
			add_child(rectangle)


# 兼容控制器原有农田重绑；不会执行旧彩色父绘制。
func bind_farm(model: RefCounted, map_id: StringName) -> void:
	_farm = model
	_map_id = map_id
	queue_redraw()


func bind_world(value: RefCounted) -> void:
	var reset: bool = value != _world or value.day != _day
	_world = value
	_farm = value.farm
	_map_id = value.rules.MAP
	if reset:
		clear_animations()
		for cell: Vector2i in materials:
			materials[cell].set_shader_parameter("progress",1.0 if cell in value.restored else 0.0)
	else:
		for cell: Vector2i in value.restored:
			if cell not in _known:
				_start_reveal(cell)
	_known = value.restored.duplicate()
	_day = value.day
	queue_redraw()


func _start_reveal(cell: Vector2i) -> void:
	if animations.has(cell):
		return
	var paint: ShaderMaterial = materials[cell]
	paint.set_shader_parameter("progress",0.0)
	var tween := create_tween()
	animations[cell] = tween
	# SINE缓出保留整个3秒中的可见变化，避免前段瞬间铺满。
	tween.tween_method(_set_progress.bind(cell),0.0,1.0,Rules.INK_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_finish.bind(cell))


func _set_progress(value: float, cell: Vector2i) -> void:
	materials[cell].set_shader_parameter("progress",value)
	queue_redraw()


func _finish(cell: Vector2i) -> void:
	materials[cell].set_shader_parameter("progress",1.0)
	animations.erase(cell)
	queue_redraw()


func clear_animations() -> void:
	for tween: Tween in animations.values():
		tween.kill()
	animations.clear()


func _draw() -> void:
	if _farm == null:
		return
	for cell: Vector2i in _farm.get_plots(_map_id):
		var plot: Dictionary = _farm.get_plot(_map_id,cell)
		var center := Rules.ORIGIN + (Vector2(cell)+Vector2.ONE*0.5)*Rules.CELL_SIZE
		var colored: bool = cell in _known and not animations.has(cell)
		var ink := Color("65594e")
		if plot.seed_id != &"":
			if _farm.is_mature(plot):
				if plot.seed_id == &"chives_seed":
					for offset in [-7,0,7]:
						draw_line(center+Vector2(offset,11),center+Vector2(offset-3,-11),Color("83a45d") if colored else ink,2.5)
				else:
					var points := PackedVector2Array([center+Vector2(-7,-5),center+Vector2(7,-5),center+Vector2(0,12)])
					draw_colored_polygon(points,Color("d2c9b6"))
					draw_polyline(PackedVector2Array([points[0],points[1],points[2],points[0]]),Color("d39350") if colored else ink,2.0)
				draw_arc(center,17,0,TAU,24,Color("827866"),1)
			else:
				for offset in [-5,3]:
					draw_circle(center+Vector2(offset,0),2.0,Color("83a45d") if colored else ink)
		if plot.watered:
			draw_circle(center+Vector2(15,-14),2.5,Color("777b78"))


func _exit_tree() -> void:
	clear_animations()
