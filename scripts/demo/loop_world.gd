extends RefCounted
## 统一世界状态：日期、位置、背包、农田、地面物品在此汇合。
## 普通操作委托给模型；睡觉先算出独立的次日候选，存档成功才替换当前状态。

signal changed

const Rules = preload("res://scripts/demo/loop_rules.gd")
const Inventory = preload("res://scripts/model/inventory.gd")
const Farm = preload("res://scripts/model/farm_model.gd")
const Pickups = preload("res://scripts/model/pickup_model.gd")

var rules: Script = Rules
var inventory: RefCounted
var farm: RefCounted
var pickups: RefCounted
var day: int = 1
var slot: String = "a"
var player_position: Vector2 = Rules.START
var file_token: String = ""
# 操作或核验提交期间禁止重入，避免重复结算；_pending 留存待核对的候选。
var _busy: bool = false
var _pending: Dictionary = {}


# 初始配给只在新游戏发放，读档不调用这个入口。
static func new_game(slot_id: String, configuration: Script = Rules) -> RefCounted:
	if slot_id not in ["a", "b"]:
		return null
	var world := new()
	world.slot = slot_id
	world.rules = configuration
	world.player_position = configuration.START
	world._initialize_models()
	for item_id in configuration.STARTING:
		world.inventory.try_add(item_id, configuration.STARTING[item_id])
	return world


func _initialize_models() -> void:
	inventory = Inventory.new()
	inventory.configure(rules.DEFINITIONS, 6)
	farm = Farm.new()
	farm.configure(inventory)
	farm.configure_growth(rules.CROPS)
	var blocked: Array[Vector2i] = []
	farm.register_map(rules.MAP, rules.ORIGIN, rules.CELL_SIZE, rules.DIMENSIONS, blocked, rules.DISTANCE)
	pickups = Pickups.new()
	pickups.configure(inventory, rules.DISTANCE)


# 导出纯数据快照，不把场景节点、Resource 或信号写入存档。
func capture() -> Dictionary:
	return {"rules":rules.ID, "slot":slot, "day":day, "map_id":String(rules.MAP),
		"player":[player_position.x, player_position.y], "inventory":inventory.export_state(),
		"plots":farm.export_plots(rules.MAP), "ground":pickups.export_state()}


# 在独立对象里校验完整快照，全部合法才返回候选，避免坏档污染当前游戏。
static func from_snapshot(state: Variant, configuration: Script = Rules) -> Dictionary:
	if not state is Dictionary or not state.has_all(["rules", "slot", "day", "map_id", "player", "inventory", "plots", "ground"]):
		return {"ok":false, "reason":&"invalid_world"}
	if state.rules != configuration.ID or state.slot not in ["a", "b"] or state.map_id != String(configuration.MAP):
		return {"ok":false, "reason":&"invalid_world"}
	if not _integer(state.day) or int(state.day) not in [1, 2] or not _point(state.player):
		return {"ok":false, "reason":&"invalid_world"}
	var point := Vector2(state.player[0], state.player[1])
	if not configuration.valid_position(point) or not state.inventory is Dictionary or not state.plots is Array or not state.ground is Dictionary:
		return {"ok":false, "reason":&"invalid_world"}
	var candidate := new()
	candidate.rules = configuration
	candidate._initialize_models()
	candidate.day = int(state.day)
	candidate.slot = state.slot
	candidate.player_position = point
	if candidate.inventory.restore_state(state.inventory) != &"" or candidate.farm.restore_plots(configuration.MAP, state.plots) != &"" or candidate.pickups.restore_state(state.ground, configuration.MAP) != &"":
		return {"ok":false, "reason":&"invalid_world"}
	for plot in candidate.farm.get_plots(configuration.MAP).values():
		if int(plot.growth) > candidate.day - 1:
			return {"ok":false, "reason":&"invalid_world"}
	for item in candidate.pickups.get_items(configuration.MAP).values():
		if not configuration.valid_position(item.position):
			return {"ok":false, "reason":&"invalid_world"}
	return {"ok":true, "world":candidate}


func can_act() -> bool:
	return not _busy


# 农事成功后发 changed，让界面读取最新数据；失败原因交给提示层。
func apply_farm(cell: Vector2i, feet: Vector2) -> Dictionary:
	if _busy:
		return {"ok":false, "reason":&"busy"}
	_busy = true
	var result: Dictionary = farm.try_apply(rules.MAP, cell, feet)
	if result.ok:
		changed.emit()
	_busy = false
	return result


func pickup(feet: Vector2) -> Dictionary:
	if _busy:
		return {"ok":false, "reason":&"busy"}
	_busy = true
	var result: Dictionary = pickups.try_pickup(rules.MAP, feet)
	if result.ok:
		changed.emit()
	_busy = false
	return result


# 检查距离/日期 → 候选中换日与成长 → 保存 → 发布候选。
# 当前只开放第1天到第2天；保存失败不会先改内存里的日期和作物。
func sleep(store: RefCounted, feet: Vector2) -> Dictionary:
	if _busy:
		return {"ok":false, "reason":&"busy"}
	if not rules.valid_position(feet):
		return {"ok":false, "reason":&"invalid_position"}
	if feet.distance_to(rules.BED) > rules.DISTANCE:
		return {"ok":false, "reason":&"too_far"}
	if day >= 2:
		return {"ok":false, "reason":&"slice_complete"}
	_busy = true
	var state := capture()
	state.day = day + 1
	state.player = [rules.WAKE.x, rules.WAKE.y]
	state.plots = farm.export_plots(rules.MAP, true)
	var prepared := from_snapshot(state, rules)
	if not prepared.ok:
		_busy = false
		return {"ok":false, "reason":&"invalid_world"}
	var result: Dictionary = store.save_world(state, slot, file_token)
	if result.ok:
		_publish(prepared.world, result.token)
	elif result.get("uncertain", false):
		_pending = {"world":prepared.world, "commit":result.commit}
		# 结果不明确就保留候选并锁住操作，后续只核对同一次提交。
		return result
	_busy = false
	return result


func resolve_sleep(store: RefCounted) -> Dictionary:
	if _pending.is_empty():
		return {"ok":false, "reason":&"no_pending_save"}
	var result: Dictionary = store.resolve_commit(slot, _pending.commit, file_token)
	if result.ok:
		_publish(_pending.world, result.token)
		_pending.clear()
		_busy = false
	elif result.reason == &"not_committed":
		_pending.clear()
		_busy = false
	return result


# 整套模型一起替换，再通知界面；token 标识文件内容，供下次保存核对旧档。
func _publish(candidate: RefCounted, token: String) -> void:
	inventory = candidate.inventory
	farm = candidate.farm
	pickups = candidate.pickups
	day = candidate.day
	player_position = candidate.player_position
	file_token = token
	changed.emit()


static func _integer(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) == floor(float(value)) and absf(float(value)) < 2147483647


static func _point(value: Variant) -> bool:
	return value is Array and value.size() == 2 and (value[0] is int or value[0] is float) and (value[1] is int or value[1] is float) and is_finite(float(value[0])) and is_finite(float(value[1]))
