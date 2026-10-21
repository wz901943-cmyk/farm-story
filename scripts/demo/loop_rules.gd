extends RefCounted
## 两日切片共用规则；这些是当前试玩参数，不是最终游戏平衡。
## ID/MAP 标识规则和地图；ORIGIN/DIMENSIONS/CELL_SIZE 定义农田网格。

const ID := "demo_loop_01"
const MAP := &"courtyard"
const ORIGIN := Vector2(360, 264)
const DIMENSIONS := Vector2i(8, 5)
const CELL_SIZE := 48
const DISTANCE := 96.0
# START 是出生点；BED/BED_RECT 是休息点与占用范围；WAKE 是睡醒位置。
const START := Vector2(360, 550)
const BED := Vector2(940, 320)
const BED_RECT := Rect2(880, 284, 120, 64)
# 与角色 Feet 圆形碰撞体半径一致；边角要按圆形到矩形的距离判断，不能扩成方角。
const FEET_RADIUS := 10.0
const WAKE := Vector2(940, 395)
const SAVE_ROOT := "D:/farm/userdata/demo-loop-01"
# Resource 保存物品静态定义，背包只记录物品 ID 和实际数量。
const DEFINITIONS := [preload("res://resources/prototype/hoe.tres"), preload("res://resources/prototype/watering_can.tres"),
	preload("res://resources/demo/chives_seed.tres"), preload("res://resources/demo/carrot_seed.tres"),
	preload("res://resources/demo/chives.tres"), preload("res://resources/demo/carrot.tres")]
# CROPS 对应“种子 → 收获物/有效过夜次数”；STARTING 仅用于新游戏配给。
const CROPS := {&"chives_seed": {"produce":&"chives", "nights":1}, &"carrot_seed": {"produce":&"carrot", "nights":1}}
const STARTING := {&"prototype_hoe":1, &"prototype_watering_can":1, &"chives_seed":2, &"carrot_seed":2}


# 拒绝地图外和竹床内部的位置，避免读档后角色卡在障碍里。
static func valid_position(point: Vector2) -> bool:
	if not point.is_finite() or not Rect2(57.9, 177.9, 1164.2, 460.2).has_point(point):
		return false
	# 最近点在床内时距离为零；床角外则是圆角距离，与脚底圆形碰撞相容。
	var closest := point.clamp(BED_RECT.position, BED_RECT.end)
	return point.distance_squared_to(closest) >= FEET_RADIUS * FEET_RADIUS
