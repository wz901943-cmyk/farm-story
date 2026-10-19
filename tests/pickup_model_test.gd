extends SceneTree
## Ground/inventory conservation, identity and synchronous observer consistency.

const Pickup = preload("res://scripts/model/pickup_model.gd")
const Inventory = preload("res://scripts/model/inventory.gd")
const DEFINITIONS = [preload("res://resources/prototype/hoe.tres"),preload("res://resources/prototype/watering_can.tres"),preload("res://resources/prototype/test_seed.tres")]
var checks: Array[Dictionary] = []
var inventory: RefCounted
var model: RefCounted
var observations: Array[bool] = []
var reentry: Dictionary = {}
var inventory_events: int = 0
var ground_events: int = 0


func _init() -> void:
	call_deferred("_run")


func _check(name: String, passed: bool) -> void:
	checks.append({"name":name,"passed":passed})


func _inventory_changed() -> void:
	inventory_events += 1
	observations.append(inventory.get_slot(2).quantity == 15 and model.get_item(&"a").is_empty())
	reentry = model.try_pickup(&"farm",Vector2(520,420))


func _ground_changed(_map: StringName, _id: StringName) -> void:
	ground_events += 1
	observations.append(inventory.get_slot(2).quantity == 15 and model.get_item(&"a").is_empty())


func _total() -> int:
	var count := 0
	for slot in inventory.get_slots():
		if slot.item_id == &"prototype_seed":
			count += slot.quantity
	return count


func _run() -> void:
	var probe := Pickup.new()
	_check("unconfigured_transfer_rejected",probe.try_pickup(&"farm",Vector2.ZERO).reason == &"not_configured")
	_check("unconfigured_registration_rejected",probe.register_item(&"x",&"farm",&"prototype_seed",1,Vector2.ZERO) == &"not_configured")
	_check("unconfigured_query_empty",probe.nearest(&"farm",Vector2.ZERO).is_empty())
	_check("unconfigured_inventory_rejected",probe.configure(Inventory.new(),96) == &"invalid_inventory")
	inventory = Inventory.new()
	inventory.configure(DEFINITIONS,6)
	inventory.try_add(&"prototype_hoe",1)
	inventory.try_add(&"prototype_watering_can",1)
	inventory.try_add(&"prototype_seed",10)
	_check("nonpositive_radius_rejected",probe.configure(inventory,0) == &"invalid_radius")
	_check("nonfinite_radius_rejected",probe.configure(inventory,NAN) == &"invalid_radius" and probe.configure(inventory,INF) == &"invalid_radius")
	_check("configuration_succeeds",probe.configure(inventory,96) == &"")
	_check("cannot_replace_configuration",probe.configure(inventory,48) == &"already_configured")
	_check("empty_world_id_rejected",probe.register_item(&"",&"farm",&"prototype_seed",1,Vector2.ZERO) == &"invalid_item")
	_check("empty_map_id_rejected",probe.register_item(&"x",&"",&"prototype_seed",1,Vector2.ZERO) == &"invalid_item")
	_check("nonpositive_quantity_rejected",probe.register_item(&"x",&"farm",&"prototype_seed",0,Vector2.ZERO) == &"invalid_item" and probe.register_item(&"x",&"farm",&"prototype_seed",-1,Vector2.ZERO) == &"invalid_item")
	_check("nonfinite_position_rejected",probe.register_item(&"x",&"farm",&"prototype_seed",1,Vector2(INF,0)) == &"invalid_item")
	_check("unknown_definition_rejected",probe.register_item(&"x",&"farm",&"missing",1,Vector2.ZERO) == &"unknown_item")
	_check("invalid_registration_does_not_reserve_id",probe.register_item(&"x",&"farm",&"prototype_seed",1,Vector2(97,0)) == &"")
	_check("duplicate_live_id_rejected",probe.register_item(&"x",&"farm",&"prototype_seed",2,Vector2.ZERO) == &"duplicate_id")
	_check("slightly_outside_range_not_nearest",probe.nearest(&"farm",Vector2.ZERO).is_empty())
	probe.register_item(&"edge",&"farm",&"prototype_seed",1,Vector2(96,0))
	_check("exact_range_boundary_inclusive",probe.nearest(&"farm",Vector2.ZERO).world_id == &"edge")
	probe.register_item(&"diagonal",&"farm",&"prototype_seed",1,Vector2(70,70))
	_check("range_uses_euclidean_distance",probe.nearest(&"farm",Vector2.ZERO).world_id == &"edge")
	probe.register_item(&"first",&"farm",&"prototype_seed",1,Vector2(48,0))
	probe.register_item(&"second",&"farm",&"prototype_seed",1,Vector2(-48,0))
	_check("nearest_and_stable_tie_order",probe.nearest(&"farm",Vector2.ZERO).world_id == &"first")
	probe.register_item(&"other_map",&"town",&"prototype_seed",1,Vector2.ZERO)
	_check("map_ids_isolate_same_world_positions",probe.nearest(&"town",Vector2.ZERO).world_id == &"other_map" and probe.nearest(&"farm",Vector2.ZERO).world_id == &"first")
	_check("invalid_feet_or_map_cannot_transfer",probe.try_pickup(&"farm",Vector2(NAN,0)).reason == &"no_nearby" and probe.try_pickup(&"missing",Vector2.ZERO).reason == &"no_nearby")
	var copy: Dictionary = probe.nearest(&"farm",Vector2.ZERO)
	copy.quantity = 999
	var all_copy: Dictionary = probe.get_items(&"farm")
	all_copy[&"first"].quantity = 0
	all_copy.clear()
	_check("read_views_cannot_modify_ground",probe.get_item(&"first").quantity == 1 and probe.get_items(&"farm").size() == 5)
	model = Pickup.new()
	model.configure(inventory,96)
	model.register_item(&"a",&"farm",&"prototype_seed",5,Vector2(420,420))
	model.register_item(&"b",&"farm",&"prototype_seed",380,Vector2(520,420))
	model.register_item(&"c",&"farm",&"prototype_seed",5,Vector2(520,540))
	_check("large_ground_stack_can_span_inventory_slots",model.get_item(&"b").quantity == 380)
	var before: Array = inventory.get_slots()
	_check("far_attempt_keeps_both_sides",model.try_pickup(&"farm",Vector2(300,420)).reason == &"no_nearby" and inventory.get_slots() == before and model.get_items(&"farm").size() == 3)
	inventory.select_slot(2)
	inventory.changed.connect(_inventory_changed)
	model.changed.connect(_ground_changed)
	_check("whole_nearest_stack_transferred",model.try_pickup(&"farm",Vector2(420,420)).ok and inventory.get_slot(2).quantity == 15 and model.get_item(&"a").is_empty())
	_check("observers_see_both_states_committed",observations == [true,true] and inventory_events == 1 and ground_events == 1)
	_check("notification_reentry_cannot_duplicate_or_chain",reentry.reason == &"busy" and not model.get_item(&"b").is_empty())
	inventory.changed.disconnect(_inventory_changed)
	model.changed.disconnect(_ground_changed)
	_check("pickup_does_not_auto_switch_selection",inventory.get_selection().slot_index == 2)
	_check("consumed_identity_cannot_respawn",model.register_item(&"a",&"farm",&"prototype_seed",5,Vector2(420,420)) == &"duplicate_id")
	_check("repeat_without_nearby_stack_cannot_duplicate",model.try_pickup(&"farm",Vector2(420,420)).reason == &"no_nearby" and _total() == 15)
	_check("large_stack_fills_existing_before_empty",model.try_pickup(&"farm",Vector2(520,420)).ok and inventory.get_slot(2).quantity == 99 and inventory.get_slot(3).quantity == 99 and inventory.get_slot(4).quantity == 99 and inventory.get_slot(5).quantity == 98)
	_check("seed_conservation_before_space_failure",_total()+model.get_item(&"c").quantity == 400)
	before = inventory.get_slots()
	_check("insufficient_space_has_no_partial_pickup",model.try_pickup(&"farm",Vector2(520,540)).reason == &"insufficient_space" and inventory.get_slots() == before and model.get_item(&"c").quantity == 5)
	inventory.try_remove(2,4)
	_check("space_released_then_retry_succeeds",model.try_pickup(&"farm",Vector2(520,540)).ok and _total() == 396 and model.get_items(&"farm").is_empty())
	_check("tools_preserved_at_full_capacity",inventory.get_slot(0).quantity == 1 and inventory.get_slot(1).quantity == 1)
	_check("repeat_after_success_keeps_total",not model.try_pickup(&"farm",Vector2(520,540)).ok and _total() == 396)
	model.register_item(&"d",&"farm",&"prototype_seed",1,Vector2(520,540))
	inventory.try_remove(2,1)
	inventory.begin_batch()
	_check("external_batch_rejects_whole_transfer",model.try_pickup(&"farm",Vector2(520,540)).reason == &"inventory_busy" and _total() == 395 and model.get_item(&"d").quantity == 1)
	inventory.end_batch()
	_check("retry_after_batch_ends_succeeds",model.try_pickup(&"farm",Vector2(520,540)).ok and _total() == 396 and model.get_item(&"d").is_empty())
	var failures := 0
	for check in checks:
		if not check.passed:
			failures += 1
	print("P1_08_MODEL=",JSON.stringify({"result":"PASS" if failures == 0 else "FAIL","count":checks.size(),"failures":failures,"checks":checks}))
	quit(0 if failures == 0 else 1)
