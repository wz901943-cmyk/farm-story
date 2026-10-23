extends Node2D
## 人物、水壶及短水滴共用一张原图；仅表现，不提交农事或存档。
signal finished
signal contacted
const Frames = preload("res://resources/demo/water_action/water_frames.gd")
const PALETTE = preload("res://resources/demo/hoe_front/fixed_palette.gdshader")
const TEXTURES = {
	"down": preload("res://resources/demo/water_action/女主角-正面浇水一体-v1.png"),
	"left": preload("res://resources/demo/water_action/女主角-向左浇水一体-v1.png"),
	"right": preload("res://resources/demo/water_action/女主角-向右浇水一体-v1.png"),
	"up": preload("res://resources/demo/water_action/女主角-背面浇水一体-v1.png"),
}
const DURATION := 1.08
const CONTACT_TIME := 0.36
const TIMES := [0.0, 0.12, 0.24, 0.36, 0.78, 0.92]
const LABELS := ["准备", "抬壶", "倾倒", "出水", "扶正", "收回"]
var playing := false
var age := 0.0
var visual_height := 72.0
var direction := "down"
var auto_advance := true
var paused := false
var focus_paused := false
var _contacted := false

func _ready() -> void:
 texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
 var paint := ShaderMaterial.new()
 paint.shader = PALETTE
 material = paint
 hide()

func play(_point: Vector2 = Vector2.ZERO) -> void:
 if playing: cancel()
 age = 0.0
 _contacted = false
 paused = false
 playing = true
 show()
 queue_redraw()

func cancel() -> void:
 if not playing: return
 playing = false
 hide()
 finished.emit()

func pose_index() -> int:
 var index := 0
 for i in range(TIMES.size()):
  if age >= TIMES[i]: index = i
 return index

func set_age(value: float) -> void:
 age = clampf(value, 0.0, DURATION)
 queue_redraw()

func _process(delta: float) -> void:
 if not playing or not auto_advance or paused or focus_paused: return
 age += delta
 if not _contacted and age >= CONTACT_TIME:
  _contacted = true
  contacted.emit()
 if age >= DURATION: cancel()
 else: queue_redraw()

func _draw() -> void:
 if not playing: return
 var frame: Dictionary = Frames.DATA[direction]
 var index := pose_index()
 var r: Array = frame.rects[index]
 var source := Rect2(r[0], r[1], r[2], r[3])
 var p: Array = frame.feet[index]
 var anchor := Vector2(p[0], p[1])
 var factor := visual_height / float(frame.height)
 draw_texture_rect_region(TEXTURES[direction], Rect2((source.position-anchor)*factor,source.size*factor),source)
