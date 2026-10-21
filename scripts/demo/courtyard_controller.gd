extends "res://scripts/demo/loop_controller.gd"
## 只接入地图与镜头；两日玩法和保存流程复用原控制器。

const MapRules = preload("res://scripts/demo/courtyard_rules.gd")
@onready var camera: Camera2D = $Camera2D


func _process(delta: float) -> void:
	super._process(delta)
	# HUD遮住上112/下96像素，安全区中心在屏幕y=368，比整屏中心低8。
	# 镜头只改变取景，不改变角色坐标、移动速度或交互距离。
	var center := (player.global_position + MapRules.CAMERA_BIAS).clamp(Vector2(640, 256), MapRules.SIZE - Vector2(640, 256))
	camera.global_position = center - Vector2(0, 8)
	camera.force_update_scroll()


func world_input_allowed(point: Vector2) -> bool:
	return MapRules.WORLD_VIEW.has_point(point)


func _choose_new(slot: String) -> void:
	if store.has_foreign_save(slot):
		_dialog("menu_error", "这个存档属于其他试玩", "原文件已保留。请使用另一个空存档，或先把误放的文件保留到别处后再开始。", "返回存档菜单", "")
		return
	super._choose_new(slot)


func _draw() -> void:
	# 院落/床由独立表现节点绘制；这里只保留原有地面物品反馈。
	if world != null:
		for pile in world.pickups.get_items(ruleset.MAP).values():
			draw_circle(pile.position, 10, Color(0.75, 0.61, 0.81))
