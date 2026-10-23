extends Node2D
## 只替换当前添色场景的角色外观，移动、脚底碰撞和农事仍由原节点处理。

const Frames = preload("res://resources/demo/character/character_frames.gd")
const TEXTURES = {
	"res://resources/demo/character/女主角-四方向图集-v2.png": preload("res://resources/demo/character/女主角-四方向图集-v2.png"),
	"res://resources/demo/character/女主角-向下走修订-v1.png": preload("res://resources/demo/character/女主角-向下走修订-v1.png"),
}

@export_range(32.0, 128.0) var visual_height: float = 72.0
@export_range(1.0, 12.0) var cadence: float = 5.0
var facing: String = "down"
var animation_frame: int = 0
var moving: bool = false
var _phase: float = 0.0
@onready var actor: CharacterBody2D = get_parent() as CharacterBody2D


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	for name in ["Body", "Head", "Face", "Shadow"]:
		actor.get_node(name).hide()
	queue_redraw()


func _process(delta: float) -> void:
	var previous_facing := facing
	var previous_frame := animation_frame
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var enabled := actor.is_physics_processing() and actor.is_visible_in_tree()
	if enabled and direction != Vector2.ZERO:
		# 四个斜方向优先复用左右；松开后保留最后朝向。
		if not is_zero_approx(direction.x):
			facing = "right" if direction.x > 0.0 else "left"
		else:
			facing = "down" if direction.y > 0.0 else "up"
	var actual_speed := actor.get_real_velocity().length()
	moving = enabled and direction != Vector2.ZERO and actual_speed > 1.0
	if moving:
		# 跟随真实速度，不改变原有180/300移动值；被墙挡住时不原地滑步。
		_phase += delta * cadence * (actual_speed / 105.0) * (72.0 / visual_height)
		animation_frame = 1 + int(floor(_phase)) % 4
	else:
		_phase = 0.0
		animation_frame = 0
	if previous_facing != facing or previous_frame != animation_frame:
		queue_redraw()


func current_frame() -> Dictionary:
	return Frames.DATA.frames[facing][animation_frame]


func _draw() -> void:
	var frame := current_frame()
	var factor := visual_height / float(frame.get("referenceHeight", Frames.DATA.nominalHeight))
	var source := Rect2(frame.x, frame.y, frame.w, frame.h)
	var target := Rect2(-float(frame.anchorX) * factor, -float(frame.anchorY) * factor, float(frame.w) * factor, float(frame.h) * factor)
	var texture: Texture2D = TEXTURES[frame.get("image", Frames.DATA.image)]
	draw_set_transform(Vector2(0, 1), 0.0, Vector2(1.0, 0.22))
	draw_circle(Vector2.ZERO, visual_height * 0.15, Color(0.36, 0.29, 0.25, 0.16))
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect_region(texture, target, source)
