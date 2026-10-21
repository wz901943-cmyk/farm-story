extends Node2D
## 可读的色块占位。它不发放物品、金币或添色贡献。
## 每个碰撞体直接来自MapRules，避免画面、物理和读档各写一套坐标。

const Rules = preload("res://scripts/demo/courtyard_rules.gd")
const INK := Color("34483e")
const WATER := Color("487d8a")
const WALL := Color("718279")


func _ready() -> void:
	for id: String in Rules.SOLIDS:
		_add_solid(id, Rules.SOLIDS[id])
	# 四周外边界，脚底圆不能走出世界矩形。
	for rect in [Rect2(-16, -16, Rules.SIZE.x + 32, 16), Rect2(-16, Rules.SIZE.y, Rules.SIZE.x + 32, 16), Rect2(-16, 0, 16, Rules.SIZE.y), Rect2(Rules.SIZE.x, 0, 16, Rules.SIZE.y)]:
		_add_solid("boundary", rect)


func _add_solid(id: String, rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.name = id
	body.position = rect.get_center()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	var collider := CollisionShape2D.new()
	collider.shape = shape
	body.add_child(collider)
	add_child(body)


func _text(point: Vector2, text: String, size: int = 18, color: Color = INK) -> void:
	draw_string(ThemeDB.fallback_font, point, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Rules.SIZE), Color("81977a"))
	draw_rect(Rect2(112, 64, 1296, 656), Color("a5b596"))
	draw_rect(Rules.GATHERING, Color("bfcaad"))
	# 主路、门外岸路及侧门接路。色块只区分地面，均可正常走动。
	for road in [Rect2(696, 240, 120, 624), Rules.SERVING_LANE, Rect2(528, 396, 168, 96), Rect2(112, 552, 1088, 72), Rect2(1104, 264, 432, 96), Rect2(112, 792, 1424, 72), Rect2(1424, 0, 112, 864)]:
		draw_rect(road, Color("c5c9af"))
	for y in range(260, 864, 32):
		draw_line(Vector2(704, y), Vector2(808, y), Color("b3bca0"), 1)
	for id: String in Rules.SOLIDS:
		var rect: Rect2 = Rules.SOLIDS[id]
		var fill := Color("b6ad8c")
		if id.begins_with("river") or id == "lotus":
			fill = WATER
		elif id.begins_with("wall"):
			fill = WALL
		elif id == "house":
			fill = Color("d3c9ad")
		elif id.begins_with("chair"):
			fill = Color("99865e")
		elif id.begins_with("flowerpot"):
			fill = Color("b88768")
		draw_rect(rect, fill)
		draw_rect(rect, Color(INK, 0.65), false, 2)
	# 门洞没有碰撞；颜色提示入口，避免装饰挡住通路。
	_text(Vector2(712, 713), "院门", 17)
	_text(Vector2(1428, 302), "侧门", 15)
	var house: Rect2 = Rules.SOLIDS.house
	draw_rect(Rect2(house.position, Vector2(house.size.x, 50)), Color("65736b"))
	for x in range(488, 912, 24):
		draw_line(Vector2(x, 76), Vector2(x, 118), Color("89958a"), 2)
	draw_rect(Rect2(672, 176, 48, 64), Color("877a60"))
	_text(Vector2(638, 157), "主屋 · 占位", 20)
	for x in range(342, 456, 10):
		draw_line(Vector2(x, 245), Vector2(x, 299), Color("ddd6a6"), 2)
	draw_rect(Rect2(340, 246, 22, 49), Color("e1d9b6"))
	_text(Vector2(326, 226), "竹床 · 近处点击休息", 17)
	draw_rect(Rect2(Rules.ORIGIN, Vector2(Rules.DIMENSIONS) * Rules.CELL_SIZE), Color("a89570"))
	_text(Rules.ORIGIN + Vector2(0, -10), "菜地 · 韭菜 / 胡萝卜", 18)
	_text(Vector2(1025, 128), "灶台 · 占位", 17)
	_text(Vector2(1236, 138), "猪圈 · 占位", 17)
	_text(Vector2(174, 163), "鸡圈 · 预留", 17)
	# 树冠和荷叶只是画面；真正阻挡的是树干/池水矩形。
	draw_circle(Vector2(240, 320), 64, Color("718e68"))
	draw_circle(Vector2(212, 303), 38, Color("819b73"))
	draw_rect(Rules.SOLIDS.tree, Color("8b795b"))
	_text(Vector2(154, 566), "树下小聚区 · 桌椅/村民占位", 17)
	# 桌东侧为玩家上菜位置；标记不触发料理、招待或收入。
	draw_arc(Rules.SERVING_APPROACH, 16, 0, TAU, 24, Color("e3d7a6"), 2)
	for id in ["flowerpot_west", "flowerpot_east"]:
		draw_circle(Rules.SOLIDS[id].get_center() - Vector2(0, 6), 11, Color("789a70"))
	draw_rect(Rules.HERBS, Color("6e946c"))
	_text(Vector2(144, 670), "荠菜采集区 · 占位", 15)
	for point in [Vector2(1236, 468), Vector2(1296, 516), Vector2(1360, 474)]:
		draw_circle(point, 14, Color("94b897"))
	_text(Vector2(1212, 557), "院内荷塘 · 占位", 17, Color("e0e9d3"))
	draw_rect(Rect2(1504, 168, 224, 72), Color("b9bba5"))
	for x in range(1536, 1728, 24):
		draw_line(Vector2(x, 173), Vector2(x, 236), WALL, 1)
	draw_rect(Rules.SOLIDS.bridge_rail, Color("745c43"))
	_text(Vector2(1538, 153), "小桥 · 景观", 16, Color("eff1dc"))
	draw_rect(Rules.DOCK, Color("b49a70"))
	draw_rect(Rules.DOCK, INK, false, 2)
	for x in range(1496, 1680, 16):
		draw_line(Vector2(x, 771), Vector2(x, 813), Color("8a7656"), 1)
	_text(Vector2(1512, 752), "小码头", 17)
	_text(Vector2(914, 735), "收购箱 · 占位", 15)
	for point in Rules.VILLAGERS + [Rules.APPROACHES.peddler]:
		draw_circle(point, 9, Color("c7a17b"))
		draw_rect(Rect2(point + Vector2(-8, -25), Vector2(16, 20)), Color("8b7d98"))
	_text(Vector2(438, 350), "村民 · 布局占位", 14)
	_text(Vector2(1058, 733), "货郎 · 占位", 16)
