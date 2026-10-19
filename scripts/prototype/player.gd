extends CharacterBody2D
## Temporary P1-03 playtest values approved by the user, not final game tuning.

@export_range(1.0, 1000.0) var walk_speed: float = 180.0
@export_range(1.0, 1000.0) var run_speed: float = 300.0


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var speed := run_speed if Input.is_action_pressed("sprint") else walk_speed
	velocity = direction * speed
	move_and_slide()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		for action in [&"move_left", &"move_right", &"move_up", &"move_down", &"sprint"]:
			Input.action_release(action)
		velocity = Vector2.ZERO
