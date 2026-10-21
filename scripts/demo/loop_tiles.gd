extends "res://scripts/prototype/farm_tiles.gd"
## 作物占位画面：沿用原农田绘制，为成熟作物补图形和金色圆圈。
## 这里只读农业模型，不处理收获，也不是乡村添色系统。


func _draw() -> void:
	# 先画父脚本的耕地/种子/水分，再叠加成熟标记。
	super._draw()
	if _farm == null:
		return
	var grid: Node2D = get_parent()
	for cell in _farm.get_plots(_map_id):
		var plot: Dictionary = _farm.get_plot(_map_id, cell)
		if not _farm.is_mature(plot):
			continue
		var center: Vector2 = grid.grid_origin + (Vector2(cell) + Vector2.ONE * 0.5) * grid.cell_size
		if plot.seed_id == &"chives_seed":
			for offset in [-10, -5, 0, 5, 10]:
				draw_line(center + Vector2(offset, 12), center + Vector2(offset - 4, -12), Color(0.54, 0.88, 0.45), 3)
		else:
			draw_colored_polygon(PackedVector2Array([center + Vector2(-9, -4), center + Vector2(9, -4), center + Vector2(0, 15)]), Color(0.98, 0.58, 0.21))
			draw_line(center + Vector2(0, -4), center + Vector2(-5, -13), Color(0.54, 0.88, 0.45), 3)
		draw_arc(center, 20, 0, TAU, 32, Color(1.0, 0.88, 0.55), 1.5)
