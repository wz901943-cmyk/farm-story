extends Node2D
## 农田表现层：读模型，画耕地、种子、水分占位图，不负责成长或碰撞。
## Demo 的 loop_tiles 继承本脚本，再叠加成熟作物标记。

var _farm: RefCounted
var _map_id: StringName


# 改绑先断开旧信号；数据变化时只请求重绘，不反过来修改农田。
func bind_farm(model: RefCounted, map_id: StringName) -> void:
	if _farm != null and _farm.changed.is_connected(_on_changed):
		_farm.changed.disconnect(_on_changed)
	_farm = model
	_map_id = map_id
	_farm.changed.connect(_on_changed)
	queue_redraw()


func _on_changed(map_id: StringName, _cell: Vector2i) -> void:
	if map_id == _map_id:
		queue_redraw()


func _draw() -> void:
	if _farm == null:
		return
	var grid: Node2D = get_parent()
	for cell in _farm.get_plots(_map_id):
		var plot: Dictionary = _farm.get_plot(_map_id, cell)
		var rect := Rect2(grid.grid_origin + Vector2(cell) * grid.cell_size, Vector2.ONE * grid.cell_size).grow(-3)
		draw_rect(rect, Color(0.24, 0.17, 0.10) if plot.watered else Color(0.44, 0.30, 0.17))
		for row in [0.25, 0.5, 0.75]:
			var y: float = rect.position.y + rect.size.y * row
			draw_line(Vector2(rect.position.x + 4, y), Vector2(rect.end.x - 4, y), Color(0.60, 0.42, 0.25), 2.0)
		if plot.seed_id != &"":
			for offset in [Vector2(-7, 3), Vector2(0, -3), Vector2(7, 3)]:
				draw_circle(rect.get_center() + offset, 2.5, Color(0.96, 0.76, 0.31))
		if plot.watered:
			draw_circle(rect.position + Vector2(7, 7), 3.0, Color(0.25, 0.55, 0.86))


func _exit_tree() -> void:
	if _farm != null and _farm.changed.is_connected(_on_changed):
		_farm.changed.disconnect(_on_changed)
