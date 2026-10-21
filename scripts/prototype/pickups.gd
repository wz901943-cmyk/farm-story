extends Node2D
## 历史拾取原型的输入与占位绘制，共用一个 PickupModel 和背包。
## 当前 Demo 拾取入口在 loop_controller；这里供旧拾取/HUD 场景使用。

const PickupModel = preload("res://scripts/model/pickup_model.gd")
const FEEDBACK := {
	&"no_nearby":"附近没有可拾取物品", &"insufficient_space":"背包空间不足，整堆留在地面",
	&"inventory_busy":"库存正在更新，本次未拾取", &"busy":"拾取正在完成",
	&"not_configured":"拾取不可用",
}

@export var pickup_distance: float = 0.0
@export var starting_piles: Array[Dictionary] = []

var model: RefCounted
var ready_for_pickup: bool = false
var last_feedback: String = "整堆入包，空间不足会留在地面"
var _nearest_id: StringName = &""

@onready var player: CharacterBody2D = get_node("../Player")
@onready var setup: Node = get_node("../ToolSelection")
@onready var farm: Node = get_node("../Farming")
@onready var status: Label = get_node("../HUD/PickupStatus")


func _ready() -> void:
	var candidate := PickupModel.new()
	var error: StringName = candidate.configure(setup.inventory, pickup_distance)
	if error != &"":
		_fail(error)
		return
	for pile in starting_piles:
		if not pile.has_all(["world_id", "item_id", "quantity", "position"]) or not pile.quantity is int or not pile.position is Vector2:
			_fail(&"invalid_pile_config")
			return
		error = candidate.register_item(pile.world_id, farm.map_id, pile.item_id, pile.quantity, to_global(pile.position))
		if error != &"":
			_fail(error)
			return
	model = candidate
	model.changed.connect(_on_changed)
	ready_for_pickup = true
	queue_redraw()


# E 键单次按下才拾取，忽略按住连发和组合键，避免重复触发。
func _unhandled_key_input(event: InputEvent) -> void:
	if not ready_for_pickup or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.ctrl_pressed or event.alt_pressed or event.meta_pressed:
		return
	if not event.is_action_pressed(&"pickup_item"):
		return
	var result: Dictionary = model.try_pickup(farm.map_id, player.global_position)
	if result.ok:
		var definition: Dictionary = setup.inventory.get_definition(result.item_id)
		last_feedback = "已拾取 %s ×%d" % [definition.display_name, result.quantity]
	else:
		last_feedback = FEEDBACK.get(result.reason, "本次未拾取")
	get_viewport().set_input_as_handled()


# 查询最近目标只用于提示/高亮；实际拾取时模型会再次校验距离和空间。
func _process(_delta: float) -> void:
	if not ready_for_pickup:
		return
	var nearest: Dictionary = model.nearest(farm.map_id, player.global_position)
	var next_id: StringName = nearest.get("world_id", &"")
	if next_id != _nearest_id:
		_nearest_id = next_id
		queue_redraw()
	var target := "附近没有物品（范围 %.0f）" % pickup_distance
	if not nearest.is_empty():
		var definition: Dictionary = setup.inventory.get_definition(nearest.item_id)
		target = "E 拾取 %s ×%d（%.0f / %.0f）" % [definition.display_name, nearest.quantity,
			player.global_position.distance_to(nearest.position), pickup_distance]
	status.text = "拾取：" + target + "    |    " + last_feedback


func _draw() -> void:
	if model == null:
		return
	for pile in model.get_items(farm.map_id).values():
		var point: Vector2 = to_local(pile.position)
		if pile.world_id == _nearest_id:
			draw_arc(point + Vector2(0,-8), 20, 0, TAU, 32, Color(0.76,0.56,0.94), 2.0)
		draw_rect(Rect2(point + Vector2(-12,-18),Vector2(24,18)),Color(0.65,0.36,0.73))
		draw_line(point + Vector2(-8,-13),point + Vector2(8,-13),Color(0.94,0.76,0.98),2)
		draw_string(ThemeDB.fallback_font,point + Vector2(-35,-28),"种子 ×%d" % pile.quantity,
			HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color(0.94,0.89,0.96))


func _on_changed(_map_id: StringName, _world_id: StringName) -> void:
	queue_redraw()


func _fail(reason: StringName) -> void:
	status.text = "拾取不可用：物品配置无效"
	push_error("P1-08 pickup configuration: " + String(reason))


func _exit_tree() -> void:
	if model != null and model.changed.is_connected(_on_changed):
		model.changed.disconnect(_on_changed)
