extends Node2D
## 鼠标近距离选格：检查越界、障碍和距离，成功后发 selection_confirmed 信号。
## 这里只选目标，具体农事由监听信号的流程处理。

signal selection_confirmed(cell: Vector2i)

@export_range(1, 256) var cell_size: int = 48
@export var grid_origin: Vector2 = Vector2(64, 184)
@export var grid_dimensions: Vector2i = Vector2i(24, 9)
@export_range(1.0, 512.0) var interaction_distance: float = 96.0

# 非空时仅该屏幕安全区接受地图鼠标；原型默认全视口。
@export var pointer_screen_rect: Rect2 = Rect2()

const NONE := Vector2i(-1, -1)
const COLORS := {
	"valid": Color(0.35, 0.94, 0.58),
	"too_far": Color(1.0, 0.38, 0.36),
	"blocked": Color(0.64, 0.68, 0.72),
}
const REASONS := {"valid": "可选", "too_far": "超出距离，请靠近", "blocked": "障碍占用", "outside": "网格外", "pending": "正在准备网格"}

var selected_cell: Vector2i = NONE
var hover_cell: Vector2i = NONE
var hover_state: String = "outside"
var last_feedback: String = "尚未确认目标"
var blocked_cells: Dictionary = {}
var _cache_ready: bool = false
var _pointer_active: bool = false
var _pointer_viewport: Vector2 = Vector2.ZERO
var _previous_feet: Vector2 = Vector2.INF

@onready var player: CharacterBody2D = get_node("../Player")
@onready var status: Label = get_node("../HUD/SelectionStatus")
@onready var overlay: Node2D = $Overlay


func _ready() -> void:
	overlay.draw.connect(_draw_overlay)
	get_window().mouse_exited.connect(_clear_pointer)
	get_window().mouse_entered.connect(_refresh_pointer)
	get_viewport().size_changed.connect(_refresh_pointer)


func _physics_process(_delta: float) -> void:
	# 静态障碍进入物理世界后扫描一次并缓存；排除玩家，不把自身当障碍。
	var shape := RectangleShape2D.new()
	shape.size = Vector2.ONE * (cell_size - 0.2)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.exclude = [player.get_rid()]
	for row in range(grid_dimensions.y):
		for column in range(grid_dimensions.x):
			var cell := Vector2i(column, row)
			var placement := global_transform
			placement.origin = cell_center_world(cell)
			query.transform = placement
			if not get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty():
				blocked_cells[cell] = true
	_cache_ready = true
	set_physics_process(false)
	_redraw()


# 世界坐标先转本地坐标再换算行列，支持场景整体移动/变换。
func cell_at_world(world_point: Vector2) -> Vector2i:
	var offset := (to_local(world_point) - grid_origin) / cell_size
	return Vector2i(floori(offset.x), floori(offset.y))


func cell_center_world(cell: Vector2i) -> Vector2:
	return to_global(grid_origin + (Vector2(cell) + Vector2.ONE * 0.5) * cell_size)


func classify(world_point: Vector2) -> Dictionary:
	var cell := cell_at_world(world_point)
	var state := "valid"
	var distance := player.global_position.distance_to(cell_center_world(cell))
	if not _cache_ready:
		state = "pending"
	elif cell.x < 0 or cell.y < 0 or cell.x >= grid_dimensions.x or cell.y >= grid_dimensions.y:
		state = "outside"
	elif blocked_cells.has(cell):
		state = "blocked"
	elif distance > interaction_distance:
		state = "too_far"
	return {"cell": cell, "state": state, "distance": distance}


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_pointer_viewport = event.position
		_pointer_active = _accept_pointer(_pointer_viewport)


# 按钮/弹窗先消费点击，剩余事件才操作地图，避免穿透。
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_pointer_viewport = event.position
		_pointer_active = _accept_pointer(_pointer_viewport)
		if not _pointer_active:
			return
		# 点击当下重新校验，不沿用旧悬停结果；视口坐标先转世界坐标。
		var result := classify(get_canvas_transform().affine_inverse() * event.position)
		if result.state == "valid":
			selected_cell = result.cell
			last_feedback = "已确认 (%d, %d)" % [selected_cell.x, selected_cell.y]
			selection_confirmed.emit(selected_cell)
		else:
			last_feedback = "未确认：" + REASONS[result.state]
		get_viewport().set_input_as_handled()
		_redraw()


# 玩家移动时，即使鼠标不动，可操作距离也会变化，所以每帧更新提示。
func _process(_delta: float) -> void:
	var next_cell := NONE
	var next_state := "outside"
	var distance := 0.0
	if _pointer_active:
		var result := classify(get_canvas_transform().affine_inverse() * _pointer_viewport)
		next_state = result.state
		distance = result.distance
		if next_state != "outside" and next_state != "pending":
			next_cell = result.cell
	if next_cell != hover_cell or next_state != hover_state or _previous_feet != player.global_position:
		hover_cell = next_cell
		hover_state = next_state
		_previous_feet = player.global_position
		_redraw()
	var target := "目标：网格外"
	if hover_cell != NONE:
		target = "目标 (%d, %d)：%s  距离 %.0f / %.0f" % [hover_cell.x, hover_cell.y, REASONS[hover_state], distance, interaction_distance]
	status.text = target + "    |    " + last_feedback


func _accept_pointer(point: Vector2) -> bool:
	return pointer_screen_rect.size == Vector2.ZERO or pointer_screen_rect.has_point(point)


func _clear_pointer() -> void:
	_pointer_active = false
	hover_cell = NONE
	hover_state = "outside"
	_redraw()


func _refresh_pointer() -> void:
	_pointer_viewport = get_viewport().get_mouse_position()
	_pointer_active = _accept_pointer(_pointer_viewport)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		_clear_pointer()


func _redraw() -> void:
	queue_redraw()
	if is_node_ready():
		overlay.queue_redraw()


func _cell_rect(cell: Vector2i) -> Rect2:
	return Rect2(grid_origin + Vector2(cell) * cell_size, Vector2.ONE * cell_size)


func _draw() -> void:
	var end := grid_origin + Vector2(grid_dimensions) * cell_size
	for column in range(grid_dimensions.x + 1):
		var x := grid_origin.x + column * cell_size
		draw_line(Vector2(x, grid_origin.y), Vector2(x, end.y), Color(0.53, 0.68, 0.53, 0.28))
	for row in range(grid_dimensions.y + 1):
		var y := grid_origin.y + row * cell_size
		draw_line(Vector2(grid_origin.x, y), Vector2(end.x, y), Color(0.53, 0.68, 0.53, 0.28))
	if is_node_ready():
		draw_arc(to_local(player.global_position), interaction_distance, 0, TAU, 96, Color(0.7, 0.85, 0.66, 0.4), 1.0, true)


func _draw_overlay() -> void:
	if hover_cell != NONE and COLORS.has(hover_state):
		var color: Color = COLORS[hover_state]
		var rect := _cell_rect(hover_cell)
		overlay.draw_rect(rect.grow(-1), Color(color, 0.22))
		overlay.draw_rect(rect.grow(-1), color, false, 2.0)
	if selected_cell != NONE:
		overlay.draw_rect(_cell_rect(selected_cell).grow(-5), Color(0.98, 0.82, 0.36), false, 3.0)
