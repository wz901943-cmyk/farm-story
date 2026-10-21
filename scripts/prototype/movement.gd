extends Node2D
## 最早的移动测试房间：这里只显示状态，实际移动在 player.gd。
## 场景矩形是碰撞障碍占位，不是农田地块。

@onready var player: CharacterBody2D = $Player
@onready var status: Label = $HUD/Status


func _process(_delta: float) -> void:
	var mode := "静止"
	if not player.velocity.is_zero_approx():
		mode = "奔跑" if Input.is_action_pressed("sprint") else "行走"
	status.text = "状态：%s    |    行走 180 / 奔跑 300 像素每秒    |    黄色方块为障碍" % mode
