extends Node2D
## 单格材质与Tween相互隔离；只读已提交的世界，动画不参与存档或发物。

const Rules = preload("res://scripts/demo/color_rules.gd")
const INK = preload("res://resources/demo/color/field_ink.gdshader")
const LINE = preload("res://resources/demo/color/farm_feedback/7-未开垦线稿.png")
const FILL = preload("res://resources/demo/color/farm_feedback/1-锄地后色块.png")
const DRY = preload("res://resources/demo/color/farm_feedback/11-已播种未浇水色块.png")
const WET = preload("res://resources/demo/color/farm_feedback/10-已播种已浇水色块.png")
const STATES := {
	&"untilled":[LINE,FILL],
	&"tilled":[preload("res://resources/demo/color/farm_feedback/4-锄地后线稿.png"),FILL],
	&"tilled_wet":[preload("res://resources/demo/color/farm_feedback/4-锄地后线稿.png"),FILL],
	&"seeded":[preload("res://resources/demo/color/farm_feedback/3-已播种未浇水线稿.png"),DRY],
	&"watered":[preload("res://resources/demo/color/farm_feedback/8-已播种已浇水线稿.png"),WET],
	&"chives":[preload("res://resources/demo/color/farm_feedback/9-韭菜成熟线稿.png"),preload("res://resources/demo/color/farm_feedback/2-韭菜成熟色块.png")],
	&"carrot":[preload("res://resources/demo/color/farm_feedback/5-胡萝卜成熟线稿.png"),preload("res://resources/demo/color/farm_feedback/6-胡萝卜成熟色块.png")],
}
# 共同取景仅用于纹理定位；真正的上色范围由闭合线稿内部决定。
const SOURCE_RECT := Rect2i(130, 164, 182, 182)
# 轻量显示过渡的可调起点，不延迟业务中的浇水成功。
const WATER_FADE_SECONDS := 0.5
var _world: RefCounted
var _farm: RefCounted
var _map_id: StringName
var _known: Array[Vector2i] = []
var _day: int = -1
var materials: Dictionary = {}
var animations: Dictionary = {}
var _rectangles: Dictionary = {}
var boundary_texture: ImageTexture
var visual_states: Dictionary = {}
var water_animations: Dictionary = {}
var _wet_cells: Dictionary = {}
var _held_reveals: Dictionary = {}
var _held_water: Dictionary = {}


func _ready() -> void:
	boundary_texture = _make_boundary_texture()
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
			paint.set_shader_parameter("wet_fill_tex",WET)
			paint.set_shader_parameter("dry_seed_tex",DRY)
			paint.set_shader_parameter("source_rect",Vector4(SOURCE_RECT.position.x,SOURCE_RECT.position.y,SOURCE_RECT.size.x,SOURCE_RECT.size.y))
			paint.set_shader_parameter("boundary_mask",boundary_texture)
			paint.set_shader_parameter("world_cell",Vector2(cell))
			paint.set_shader_parameter("water_progress",0.0)
			rectangle.material = paint
			materials[cell] = paint
			visual_states[cell] = &"untilled"
			_rectangles[cell] = rectangle
			add_child(rectangle)


func _make_boundary_texture() -> ImageTexture:
	# 从取景四边漫洪透明区域；闭合描边把内部与外部隔开，内部细线仍原样显示。
	# 原始PNG保持原字节，遮罩只在内存生成一次并供36格共享。
	var source: Image = LINE.get_image()
	if source.is_compressed():
		source.decompress()
	source = source.get_region(SOURCE_RECT)
	var width := source.get_width()
	var height := source.get_height()
	var walls := PackedByteArray()
	walls.resize(width*height)
	var outside := PackedByteArray()
	outside.resize(width*height)
	var queue := PackedInt32Array()
	for y in range(height):
		for x in range(width):
			var index := y*width+x
			walls[index] = 1 if source.get_pixel(x,y).a >= 0.5 else 0
			if walls[index] == 0 and (x == 0 or y == 0 or x == width-1 or y == height-1):
				outside[index] = 1
				queue.append(index)
	var cursor := 0
	while cursor < queue.size():
		var index := queue[cursor]
		cursor += 1
		var x := index%width
		var y := index/width
		for direction: Vector2i in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var nx := x+direction.x
			var ny := y+direction.y
			if nx < 0 or ny < 0 or nx >= width or ny >= height:
				continue
			var next := ny*width+nx
			if walls[next] == 0 and outside[next] == 0:
				outside[next] = 1
				queue.append(next)
	var pixels := PackedByteArray()
	pixels.resize(width*height)
	var enclosed := 0
	for index in range(pixels.size()):
		if outside[index] == 0:
			# 包含描边本身，让颜色在线下衔接；内部细线不挖出纸色光圈。
			pixels[index] = 255
			if walls[index] == 0:
				enclosed += 1
	if enclosed == 0:
		# 开口线稿不能回退成矩形涂满；保持不显色并明确报错。
		pixels.fill(0)
		push_error("田地线稿没有闭合内部区域，已停止上色以避免溢色。")
	return ImageTexture.create_from_image(Image.create_from_data(width,height,false,Image.FORMAT_R8,pixels))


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
		var state := state_for(cell)
		if state != visual_states[cell]:
			materials[cell].set_shader_parameter("line_tex",STATES[state][0])
			materials[cell].set_shader_parameter("fill_tex",STATES[state][1])
			materials[cell].set_shader_parameter("water_only",state == &"tilled_wet")
			materials[cell].set_shader_parameter("show_water",state == &"watered")
			visual_states[cell] = state
		var watered: bool = _farm.get_plot(_map_id,cell).watered
		if reset:
			materials[cell].set_shader_parameter("water_progress",1.0 if watered else 0.0)
		elif watered and not _wet_cells.get(cell,false):
			_start_water_fade(cell)
		elif not watered:
			if water_animations.has(cell):
				water_animations[cell].kill()
				water_animations.erase(cell)
			materials[cell].set_shader_parameter("water_progress",0.0)
		_wet_cells[cell] = watered
	if reset:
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
	_held_water.clear()
	for delay in _held_reveals.values():
		if delay != null:
			delay.kill()
	_held_reveals.clear()
	for tween: Tween in animations.values():
		tween.kill()
	animations.clear()
	for tween: Tween in water_animations.values():
		tween.kill()
	water_animations.clear()


func hold_reveal_until_contact(cell: Vector2i, seconds: float) -> void:
	if not animations.has(cell):
		return
	release_held_reveal(cell)
	animations[cell].pause()
	if seconds < 0.0:
		_held_reveals[cell] = null
		return
	var delay := create_tween()
	_held_reveals[cell] = delay
	delay.tween_interval(seconds)
	delay.tween_callback(release_held_reveal.bind(cell))


func release_held_reveal(cell: Vector2i) -> void:
	if not _held_reveals.has(cell):
		return
	if _held_reveals[cell] != null:
		_held_reveals[cell].kill()
	_held_reveals.erase(cell)
	if animations.has(cell):
		animations[cell].play()


func _start_water_fade(cell: Vector2i) -> void:
	if water_animations.has(cell):
		return
	materials[cell].set_shader_parameter("water_progress",0.0)
	var tween := create_tween()
	water_animations[cell] = tween
	tween.tween_method(_set_water_progress.bind(cell),0.0,1.0,WATER_FADE_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(_finish_water_fade.bind(cell))


func _set_water_progress(value: float, cell: Vector2i) -> void:
	materials[cell].set_shader_parameter("water_progress",value)


func _finish_water_fade(cell: Vector2i) -> void:
	materials[cell].set_shader_parameter("water_progress",1.0)
	water_animations.erase(cell)


func state_for(cell: Vector2i) -> StringName:
	if _farm == null:
		return &"untilled"
	var plot: Dictionary = _farm.get_plot(_map_id,cell)
	if not plot.tilled:
		return &"untilled"
	if _farm.is_mature(plot):
		return &"chives" if plot.seed_id == &"chives_seed" else &"carrot"
	if plot.seed_id != &"":
		return &"watered" if plot.watered else &"seeded"
	return &"tilled_wet" if plot.watered else &"tilled"


func _exit_tree() -> void:
	clear_animations()


func hold_water_until_contact(cell: Vector2i) -> void:
	if water_animations.has(cell):
		water_animations[cell].pause()
		materials[cell].set_shader_parameter("water_progress",0.0)
		_held_water[cell] = true


func release_held_water(cell: Vector2i) -> void:
	if not _held_water.has(cell): return
	_held_water.erase(cell)
	if water_animations.has(cell): water_animations[cell].play()
