extends RefCounted
## 占位院落的唯一几何来源：表现、实体碰撞和读档站位校验共用。
## 尺寸/坐标为本次可调试玩起点，经营设施仅占位。

const Legacy = preload("res://scripts/demo/loop_rules.gd")
const ID := "demo_map_01"
const MAP := &"courtyard"
const SIZE := Vector2(1728, 864)
const ORIGIN := Vector2(816, 288)
const DIMENSIONS := Vector2i(6, 6)
const CELL_SIZE := 48
const DISTANCE := 96.0
const FEET_RADIUS := 10.0
const START := Vector2(768, 432)
const BED_RECT := Rect2(336, 240, 120, 64)
const BED := Vector2(396, 272)
const WAKE := Vector2(396, 348)
const SAVE_ROOT := "D:/farm/userdata/demo-map-01"
const DEFINITIONS := Legacy.DEFINITIONS
const CROPS := Legacy.CROPS
const STARTING := Legacy.STARTING
const WORLD_VIEW := Rect2(0, 112, 1280, 512)
const CAMERA_BIAS := Vector2(192, -80)
const DOCK := Rect2(1488, 672, 192, 48)
const HERBS := Rect2(144, 504, 96, 48)
const GATHERING := Rect2(144, 312, 336, 168)
# 菜地向下移半格，屋前留48像素横向通道，菜地下缘到南墙仍留48像素。
const SERVING_LANE := Rect2(456, 240, 648, 48)

# 门洞是矩形之间的真实缺口；码头从水域中扣除，不放不可见水墙。
const SOLIDS := {
	"house":Rect2(480, 72, 432, 168), "bed":BED_RECT,
	"kitchen":Rect2(1008, 72, 144, 96), "sale":Rect2(912, 648, 96, 48),
	"pigpen":Rect2(1200, 72, 192, 120), "chicken_coop":Rect2(144, 96, 192, 120),
	"tree":Rect2(216, 336, 48, 48), "table":Rect2(336, 384, 72, 48),
	"lotus":Rect2(1200, 384, 192, 144),
	"wall_north":Rect2(96, 48, 1328, 16), "wall_west":Rect2(96, 64, 16, 560),
	"wall_south_left":Rect2(96, 624, 576, 16), "wall_south_right":Rect2(864, 624, 560, 16),
	"wall_east_top":Rect2(1408, 64, 16, 200), "wall_east_bottom":Rect2(1408, 360, 16, 264),
	"river_front":Rect2(0, 768, 1728, 96), "river_right_top":Rect2(1536, 0, 192, 672),
	"river_right_end":Rect2(1680, 672, 48, 48), "river_right_bottom":Rect2(1536, 720, 192, 48),
	"bridge_rail":Rect2(1520, 168, 8, 72),
}
const APPROACHES := {
	"house":Vector2(696, 288), "bed":WAKE, "farm":Vector2(768, 408),
	"kitchen":Vector2(1080, 216), "sale":Vector2(864, 672),
	"pigpen":Vector2(1296, 240), "chicken_coop":Vector2(240, 264),
	"gathering":Vector2(288, 432), "herbs":Vector2(288, 528),
	"lotus":Vector2(1152, 456), "bridge":Vector2(1488, 240),
	"dock":Vector2(1632, 696), "peddler":Vector2(1080, 672),
}


static func valid_position(point: Vector2) -> bool:
	if not point.is_finite() or point.x < FEET_RADIUS or point.y < FEET_RADIUS or point.x > SIZE.x - FEET_RADIUS or point.y > SIZE.y - FEET_RADIUS:
		return false
	for rect: Rect2 in SOLIDS.values():
		var closest := point.clamp(rect.position, rect.end)
		if point.distance_squared_to(closest) < FEET_RADIUS * FEET_RADIUS - 0.001:
			return false
	return true
