extends Node2D
## 只替换当前添色场景的角色外观，移动、脚底碰撞和农事仍由原节点处理。

signal hoe_finished
signal water_finished
const WaterVisual = preload("res://scripts/demo/water_action_visual.gd")
const HoeVisual = preload("res://scripts/demo/hoe_front_visual.gd")
const Frames = preload("res://resources/demo/character/character_frames_flat.gd")
const PALETTE = preload("res://resources/demo/hoe_front/fixed_palette.gdshader")
const TEXTURES = {
	"res://resources/demo/character/女主角-四方向平涂-v1.png": preload("res://resources/demo/character/女主角-四方向平涂-v1.png"),
	"res://resources/demo/character/女主角-正面行走平涂-v1.png": preload("res://resources/demo/character/女主角-正面行走平涂-v1.png"),
}

@export_range(32.0, 128.0) var visual_height: float = 72.0
@export_range(1.0, 12.0) var cadence: float = 5.0
var facing: String = "down"
var animation_frame: int = 0
var moving: bool = false
var _phase: float = 0.0
var water: Node2D
var hoe: Node2D
var body: Sprite2D
@onready var actor: CharacterBody2D = get_parent() as CharacterBody2D


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	for name in ["Body", "Head", "Face", "Shadow"]:
		actor.get_node(name).hide()
	# 调色只作用于身体纹理，脚下柔影不进入色板材质。
	body = Sprite2D.new()
	body.centered = false
	body.region_enabled = true
	body.region_filter_clip_enabled = true
	var paint := ShaderMaterial.new()
	paint.shader = PALETTE
	body.material = paint
	add_child(body)
	hoe = HoeVisual.new()
	add_child(hoe)
	hoe.finished.connect(_on_hoe_finished)
	water = WaterVisual.new()
	add_child(water)
	water.finished.connect(_on_water_finished)
	refresh_body()
	queue_redraw()


func _process(delta: float) -> void:
	var previous_facing := facing
	var previous_frame := animation_frame
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var enabled := actor.is_physics_processing() and actor.is_visible_in_tree()
	if hoe.playing or water.playing:
		if not actor.is_visible_in_tree():
			hoe.cancel()
			water.cancel()
		else:
			moving = false
			return
	if enabled and direction != Vector2.ZERO:
		# 四个斜方向优先复用左右；松开后保留最后朝向。
		if not is_zero_approx(direction.x):
			facing = "right" if direction.x > 0.0 else "left"
		else:
			facing = "down" if direction.y > 0.0 else "up"
	var actual_speed := actor.get_real_velocity().length()
	moving = enabled and direction != Vector2.ZERO and actual_speed > 1.0
	if moving:
		# 跟随真实速度；场景可调整移动值，被墙挡住时不原地滑步。
		_phase += delta * cadence * (actual_speed / 105.0) * (72.0 / visual_height)
		animation_frame = 1 + int(floor(_phase)) % 4
	else:
		_phase = 0.0
		animation_frame = 0
	if previous_facing != facing or previous_frame != animation_frame:
		refresh_body()
		queue_redraw()


func current_frame() -> Dictionary:
	return Frames.DATA.frames[facing][animation_frame]


func _draw() -> void:
	if (hoe != null and hoe.playing) or (water != null and water.playing):
		return
	draw_set_transform(Vector2(0, 1), 0.0, Vector2(1.0, 0.22))
	draw_circle(Vector2.ZERO, visual_height * 0.15, Color(0.36, 0.29, 0.25, 0.16))


func refresh_body() -> void:
	if body == null:
		return
	body.visible = (hoe == null or not hoe.playing) and (water == null or not water.playing)
	var frame := current_frame()
	var factor := visual_height / float(frame.get("referenceHeight", Frames.DATA.nominalHeight))
	body.texture = TEXTURES[frame.get("image", Frames.DATA.image)]
	body.region_rect = Rect2(frame.x, frame.y, frame.w, frame.h)
	body.scale = Vector2.ONE * factor
	body.position = -Vector2(frame.anchorX, frame.anchorY) * factor


func play_hoe(world_point: Vector2) -> bool:
	var offset := world_point-actor.global_position
	if hoe.playing or water.playing or not actor.is_physics_processing() or offset.length() > 48.0:
		return false
	if absf(offset.x) > absf(offset.y):
		facing = "right" if offset.x > 0.0 else "left"
	else:
		facing = "down" if offset.y >= 0.0 else "up"
	animation_frame = 0
	moving = false
	_phase = 0.0
	hoe.visual_height = visual_height
	hoe.direction = facing
	hoe.play(offset)
	refresh_body()
	queue_redraw()
	return true


func play_water(world_point: Vector2) -> bool:
	var offset := world_point-actor.global_position
	if hoe.playing or water.playing or not actor.is_physics_processing() or offset.length() > 48.0:
		return false
	if absf(offset.x) > absf(offset.y):
		facing = "right" if offset.x > 0.0 else "left"
	else:
		facing = "down" if offset.y >= 0.0 else "up"
	animation_frame = 0
	moving = false
	_phase = 0.0
	water.visual_height = visual_height
	water.direction = facing
	water.play(offset)
	refresh_body()
	queue_redraw()
	return true


func _on_hoe_finished() -> void:
	refresh_body()
	queue_redraw()
	hoe_finished.emit()


func play_facing_tool(action: StringName, direction: String, world_point: Vector2) -> bool:
	if action not in [&"till",&"water"] or direction not in ["up","down","left","right"]:
		return false
	if hoe.playing or water.playing or not actor.is_physics_processing():
		return false
	facing = direction
	animation_frame = 0
	moving = false
	_phase = 0.0
	var rig: Node2D = hoe if action==&"till" else water
	rig.visual_height = visual_height
	rig.direction = facing
	rig.play(world_point-actor.global_position)
	refresh_body()
	queue_redraw()
	return true


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(hoe):
		hoe.focus_paused = true
		water.focus_paused = true
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN and is_instance_valid(hoe):
		hoe.focus_paused = false
		water.focus_paused = false


func _on_water_finished() -> void:
	refresh_body()
	queue_redraw()
	water_finished.emit()
