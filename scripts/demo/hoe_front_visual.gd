extends Node2D
## 单独的正面动作绘制层；人物原图和锄头原图独立，数据/库存不在此处提交。

signal finished
const BODY = preload("res://resources/demo/hoe_front/女主角-正面锄地人物-平涂-v2.png")
const HOE = preload("res://resources/demo/hoe_front/锄头-简笔画-v3.png")
const PALETTE = preload("res://resources/demo/hoe_front/fixed_palette.gdshader")
const DURATION := 0.98
const CONTACT_TIME := 0.52
const TIMES := [0.0, 0.10, 0.24, 0.40, 0.52, 0.74]
const LABELS := ["准备", "抬锄", "举高", "下挥", "触地", "收回"]
const RECTS := [Rect2(60,30,365,550),Rect2(480,30,380,550),Rect2(935,30,380,550),Rect2(55,600,380,530),Rect2(490,620,380,510),Rect2(940,600,375,530)]
const FEET := [Vector2(241,564),Vector2(671,564),Vector2(1124,564),Vector2(245,1108),Vector2(683,1108),Vector2(1125,1108)]
const GRIPS := [Vector2(245,355),Vector2(811,162),Vector2(1267,138),Vector2(307,958),Vector2(724,990),Vector2(1135,918)]
const HANDS := [Rect2(192,326,95,60),Rect2(769,107,77,112),Rect2(1235,78,66,112),Rect2(275,917,65,80),Rect2(686,952,68,80),Rect2(1077,882,113,80)]
const ANGLES := [-0.90,2.50,2.70,-0.35,0.0,-0.90]
const HOE_GRIP := Vector2(483,170)
const HOE_CONTACT := Vector2(625,1410)

var playing := false
var age := 0.0
var visual_height := 72.0
var target := Vector2(0,48)
var auto_advance := true


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var paint := ShaderMaterial.new()
	paint.shader = PALETTE
	material = paint
	hide()


func play(point: Vector2) -> void:
	if playing:
		cancel()
	target = point
	age = 0.0
	playing = true
	show()
	queue_redraw()


func cancel() -> void:
	if not playing:
		return
	playing = false
	hide()
	finished.emit()


func pose_index() -> int:
	var index := 0
	for i in range(TIMES.size()):
		if age >= TIMES[i]:
			index = i
	return index


func set_age(value: float) -> void:
	age = clampf(value,0.0,DURATION)
	queue_redraw()


func _process(delta: float) -> void:
	if playing and auto_advance:
		age += delta
		if age >= DURATION:
			cancel()
		else:
			queue_redraw()


func tool_transform() -> Transform2D:
	var i := pose_index()
	var factor := visual_height/530.0
	var grip: Vector2 = (GRIPS[i]-FEET[i])*factor
	var angle: float = ANGLES[i]
	var tool_scale := 0.050*visual_height/72.0
	if i == 4:
		var difference := target-grip
		tool_scale = difference.length()/(HOE_CONTACT-HOE_GRIP).length()
		angle = difference.angle()-(HOE_CONTACT-HOE_GRIP).angle()
	return Transform2D(angle,Vector2.ONE*tool_scale,0.0,grip)


func _draw() -> void:
	if not playing:
		return
	var i := pose_index()
	var factor := visual_height / 530.0
	var source: Rect2 = RECTS[i]
	var anchor: Vector2 = FEET[i]
	draw_texture_rect_region(BODY,Rect2((source.position-anchor)*factor,source.size*factor),source)
	draw_set_transform_matrix(tool_transform())
	draw_texture(HOE,-HOE_GRIP)
	draw_set_transform(Vector2.ZERO)
	# 用同一原图的手部区域覆盖工具柄，避免把木柄画在手背上。
	var hands: Rect2 = HANDS[i]
	draw_texture_rect_region(BODY,Rect2((hands.position-anchor)*factor,hands.size*factor),hands)
