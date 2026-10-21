extends RefCounted
## Explicit, adjustable values approved for the two-day slice only.

const ID := "demo_loop_01"
const MAP := &"courtyard"
const ORIGIN := Vector2(360, 264)
const DIMENSIONS := Vector2i(8, 5)
const CELL_SIZE := 48
const DISTANCE := 96.0
const START := Vector2(360, 550)
const BED := Vector2(940, 320)
const BED_RECT := Rect2(880, 284, 120, 64)
const WAKE := Vector2(940, 395)
const SAVE_ROOT := "D:/farm/userdata/demo-loop-01"
const DEFINITIONS := [preload("res://resources/prototype/hoe.tres"), preload("res://resources/prototype/watering_can.tres"),
	preload("res://resources/demo/chives_seed.tres"), preload("res://resources/demo/carrot_seed.tres"),
	preload("res://resources/demo/chives.tres"), preload("res://resources/demo/carrot.tres")]
const CROPS := {&"chives_seed": {"produce":&"chives", "nights":1}, &"carrot_seed": {"produce":&"carrot", "nights":1}}
const STARTING := {&"prototype_hoe":1, &"prototype_watering_can":1, &"chives_seed":2, &"carrot_seed":2}


static func valid_position(point: Vector2) -> bool:
	return point.is_finite() and Rect2(57.9, 177.9, 1164.2, 460.2).has_point(point) and not BED_RECT.grow(10).has_point(point)
