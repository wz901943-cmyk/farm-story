extends "res://scripts/demo/color_controller.gd"
## 真实院落/农事模型的一格浇水体验入口；数据只留内存，不保存到正式玩家档。


func _ready() -> void:
	await super._ready()
	# 体验页的菜单/恢复入口也使用隔离目录，不接触完整院落的正式档。
	store = store_script.new()
	if not store.configure("D:/farm/artifacts/DEMO-FACING-TOOLS-01-20261023-01/water-study-session",world_script.from_snapshot.bind(ruleset)):
		get_tree().call_deferred("change_scene_to_file","res://scenes/demo/water_action_preview.tscn")
		return
	_restart_study()
	var layer := CanvasLayer.new()
	add_child(layer)
	var row := HBoxContainer.new()
	row.position = Vector2(850,118)
	layer.add_child(row)
	for text in ["重新试浇水","返回动作预览"]:
		var button := Button.new()
		button.text = text
		button.custom_minimum_size = Vector2(185,42)
		button.add_theme_font_size_override("font_size",19)
		row.add_child(button)
		if text == "重新试浇水":
			button.pressed.connect(_restart_study)
		else:
			button.pressed.connect(func():get_tree().change_scene_to_file("res://scenes/demo/water_action_preview.tscn"))


func _restart_study() -> void:
	player.get_node("CharacterVisual").hoe.cancel()
	player.get_node("CharacterVisual").water.cancel()
	var candidate: RefCounted = world_script.new_game("a",ruleset)
	candidate.inventory.select_slot(0)
	candidate.apply_farm(Vector2i.ZERO,Vector2(840,312))
	candidate.inventory.select_slot(2)
	candidate.apply_farm(Vector2i.ZERO,Vector2(840,312))
	candidate.inventory.select_slot(1)
	_enter_world(candidate)
	player.position = Vector2(840,312)
	world.player_position = player.position
	player.get_node("CharacterVisual").facing = "down"
	player.get_node("CharacterVisual").refresh_body()
	world.inventory.select_slot(1)
	message.text = "第一格已播种；九宫格内点击选方向，外侧点击保持朝向。已浇水或面前无田也能浇水。此页不保存。"


func _on_cell(cell: Vector2i) -> void:
	if cell != Vector2i.ZERO:
		message.text = "本页先体验脚前这一格；其他田格在完整院落中操作。"
		return
	super._on_cell(cell)


func _commit_sleep() -> void:
	_close_modal()
	message.text = "此页为不保存的一格体验，返回完整院落后再经营和睡觉。"


func _tool_cell_allowed(cell: Vector2i) -> bool:
	return cell == Vector2i.ZERO
