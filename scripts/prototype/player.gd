extends CharacterBody2D
## 共用角色移动：WASD 行走、Shift 奔跑，由物理引擎处理碰撞。
## 速度为已确认的临时试玩值，可在检查器调整，并非最终平衡。

@export_range(1.0, 1000.0) var walk_speed: float = 180.0
@export_range(1.0, 1000.0) var run_speed: float = 300.0


# 物理帧更新速度；get_vector 限制方向向量长度，避免斜走更快。
func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var speed := run_speed if Input.is_action_pressed("sprint") else walk_speed
	velocity = direction * speed
	move_and_slide()


# 切换窗口时释放移动键，避免漏收松键事件而一直走。
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		for action in [&"move_left", &"move_right", &"move_up", &"move_down", &"sprint"]:
			Input.action_release(action)
		velocity = Vector2.ZERO
