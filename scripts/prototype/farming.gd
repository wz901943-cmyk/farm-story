extends Node
## 历史农业原型的连接脚本：选格信号 → FarmModel → 中文操作反馈。
## 当前 Demo 由 loop_controller/loop_world 接管连接，本脚本供旧场景保留使用。

const FarmModel = preload("res://scripts/model/farm_model.gd")
const FEEDBACK := {
	&"till":"已开垦", &"plant":"已播种，种子 -1", &"water":"已浇水",
	&"no_selection":"先选择工具或种子", &"empty_slot":"当前槽位为空",
	&"already_tilled":"已开垦，无需重复", &"not_tilled":"先用锄头开垦",
	&"already_seeded":"此格已有种子", &"already_watered":"已浇水，无需重复",
	&"blocked":"障碍占用", &"outside":"网格外", &"too_far":"请靠近目标",
	&"unsupported_item":"当前物品不能用于农田", &"inventory_busy":"库存正在更新",
	&"busy":"操作正在完成", &"unknown_map":"农田正在准备", &"not_configured":"农田不可用",
}

@export var map_id: StringName = &"prototype_farm"
var farm: RefCounted
var ready_for_actions: bool = false

@onready var grid: Node2D = get_node("../GridSelection")
@onready var player: CharacterBody2D = get_node("../Player")
@onready var setup: Node = get_node("../ToolSelection")
@onready var tiles: Node2D = get_node("../GridSelection/FarmTiles")


func _ready() -> void:
	farm = FarmModel.new()
	grid.selection_confirmed.connect(_on_confirmed)
	var error: StringName = farm.configure(setup.inventory)
	if error != &"":
		_fail(error)
		return
	# 等选格节点缓存障碍，再把同样的地图/距离规则交给农业模型。
	await get_tree().physics_frame
	await get_tree().process_frame
	var blocked: Array[Vector2i] = []
	for cell in grid.blocked_cells:
		blocked.append(cell)
	error = farm.register_map(map_id, grid.grid_origin, grid.cell_size, grid.grid_dimensions,
		blocked, grid.interaction_distance, grid.global_transform)
	if error != &"":
		_fail(error)
		return
	tiles.bind_farm(farm, map_id)
	ready_for_actions = true
	grid.last_feedback = "先选工具，再点击近处格子"


# 调用统一模型，不在此重复农业规则；失败原因转为操作提示。
func _on_confirmed(cell: Vector2i) -> void:
	if not ready_for_actions:
		grid.last_feedback = "农田正在准备"
		return
	var result: Dictionary = farm.try_apply(map_id, cell, player.global_position)
	grid.last_feedback = ("" if result.ok else "未操作：") + FEEDBACK.get(result.reason, "操作未完成")


func _fail(reason: StringName) -> void:
	grid.last_feedback = "农田不可用"
	push_error("P1-07 farm configuration: " + String(reason))
