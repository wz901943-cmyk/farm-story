extends SceneTree
## Business invariants, detached decoding, actual writes and injected I/O faults.

const World = preload("res://scripts/demo/loop_world.gd")
const Store = preload("res://scripts/demo/loop_store.gd")
const FaultStore = preload("res://tests/fixtures/loop_fault_store.gd")
const Rules = preload("res://scripts/demo/loop_rules.gd")
const CELL := Vector2i(0, 0)
const SECOND := Vector2i(1, 0)
var checks: Array[Dictionary] = []
var test_root: String
var watched: RefCounted
var reentry: Dictionary
var observed_consistent: bool = false


func _init() -> void:
	call_deferred("_run")


func _check(name: String, passed: bool) -> void:
	checks.append({"name":name, "passed":passed})


func _store(label: String, faulty: bool = false) -> RefCounted:
	var instance: RefCounted = FaultStore.new() if faulty else Store.new()
	instance.configure(test_root.path_join(label), World.from_snapshot)
	return instance


func _feet(cell: Vector2i) -> Vector2:
	return Rules.ORIGIN + (Vector2(cell) + Vector2.ONE * 0.5) * Rules.CELL_SIZE


func _plant(world: RefCounted, cell: Vector2i, slot: int, watered: bool = true, water_first: bool = false) -> void:
	world.inventory.select_slot(0)
	world.apply_farm(cell, _feet(cell))
	if water_first and watered:
		world.inventory.select_slot(1)
		world.apply_farm(cell, _feet(cell))
	world.inventory.select_slot(slot)
	world.apply_farm(cell, _feet(cell))
	if watered and not water_first:
		world.inventory.select_slot(1)
		world.apply_farm(cell, _feet(cell))


func _total(world: RefCounted, item_id: StringName) -> int:
	var total := 0
	for slot in world.inventory.get_slots():
		if slot.item_id == item_id:
			total += int(slot.quantity)
	return total


func _on_change() -> void:
	observed_consistent = watched.farm.get_plot(Rules.MAP, CELL).seed_id == &"" and _total(watched, &"chives") == 1
	reentry = watched.apply_farm(CELL, _feet(CELL))


func _text(path: String, contents: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(contents)
	file.close()


func _run() -> void:
	test_root = "D:/farm/artifacts/DEMO-LOOP-01-IMPL-20261020-01/model-" + str(Time.get_ticks_usec())
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--test-root="):
			test_root = argument.trim_prefix("--test-root=")
	var disk := _store("normal")
	var world: RefCounted = World.new_game("a")
	_check("explicit_six_slots_and_only_two_seed_types", world.inventory.capacity() == 6 and _total(world,&"chives_seed") == 2 and _total(world,&"carrot_seed") == 2 and world.inventory.get_definition(&"prototype_seed").is_empty())
	_check("new_world_does_not_create_formal_save", not disk.inspect_slot("a").exists)
	_plant(world, CELL, 2, true, true)
	_plant(world, SECOND, 3)
	_plant(world, Vector2i(2,0), 2, false)
	world.inventory.select_slot(0)
	world.apply_farm(Vector2i(3,0), _feet(Vector2i(3,0)))
	world.inventory.select_slot(1)
	world.apply_farm(Vector2i(3,0), _feet(Vector2i(3,0)))
	var before: Dictionary = world.capture()
	_check("water_before_sowing_is_preserved", world.farm.get_plot(Rules.MAP,CELL).watered)
	_check("far_sleep_does_not_change_any_state", not world.sleep(disk,Rules.START).ok and before == world.capture())
	var slept: Dictionary = world.sleep(disk,Rules.WAKE)
	_check("first_sleep_commits_day_two", slept.ok and world.day == 2 and world.player_position == Rules.WAKE and disk.load_world("a").ok)
	_check("both_watered_crops_mature_once", world.farm.is_mature(world.farm.get_plot(Rules.MAP,CELL)) and world.farm.is_mature(world.farm.get_plot(Rules.MAP,SECOND)))
	_check("unwatered_crop_does_not_grow", world.farm.get_plot(Rules.MAP,Vector2i(2,0)).growth == 0)
	_check("empty_watered_plot_does_not_grow", world.farm.get_plot(Rules.MAP,Vector2i(3,0)).seed_id == &"" and world.farm.get_plot(Rules.MAP,Vector2i(3,0)).growth == 0)
	var dry := true
	for plot in world.farm.get_plots(Rules.MAP).values():
		dry = dry and not plot.watered
	_check("water_cleared_after_growth", dry)
	before = world.capture()
	_check("repeated_sleep_cannot_enter_day_three", world.sleep(disk,Rules.WAKE).reason == &"slice_complete" and world.capture() == before)
	_check("distant_harvest_keeps_crop_and_inventory", not world.apply_farm(CELL,Rules.WAKE).ok and world.capture() == before)
	watched = world
	world.changed.connect(_on_change)
	var harvest: Dictionary = world.apply_farm(CELL,_feet(CELL))
	world.changed.disconnect(_on_change)
	_check("mature_crop_overrides_selected_watering_tool", harvest.ok and harvest.reason == &"harvest" and _total(world,&"chives") == 1 and world.inventory.get_selection().slot_index == 1)
	_check("harvest_observers_see_both_changes_and_reentry_is_blocked", observed_consistent and reentry.reason == &"busy")
	world.apply_farm(CELL,_feet(CELL))
	_check("repeated_click_does_not_duplicate_harvest", _total(world,&"chives") == 1)
	_check("harvest_keeps_tilled_plot_and_clears_growth", world.farm.get_plot(Rules.MAP,CELL).tilled and world.farm.get_plot(Rules.MAP,CELL).seed_id == &"" and world.farm.get_plot(Rules.MAP,CELL).growth == 0)
	world.apply_farm(SECOND,_feet(SECOND))
	_check("carrot_harvest_yields_one", _total(world,&"carrot") == 1)
	var loaded: Dictionary = disk.load_world("a")
	var resumed: RefCounted = World.from_snapshot(loaded.world).world
	_check("restarting_returns_to_saved_morning_not_unsaved_harvest", resumed.day == 2 and _total(resumed,&"chives") == 0 and resumed.farm.is_mature(resumed.farm.get_plot(Rules.MAP,CELL)))
	_check("selection_and_world_position_round_trip", resumed.inventory.get_selection().slot_index == 1 and resumed.player_position == Rules.WAKE)
	resumed.inventory.try_add(&"chives",99)
	resumed.inventory.try_add(&"carrot",99)
	# Chives seed stack is empty after planting twice: occupy that empty slot too.
	resumed.inventory.try_add(&"chives_seed",1)
	before = resumed.capture()
	_check("full_inventory_leaves_entire_mature_crop", resumed.apply_farm(CELL,_feet(CELL)).reason == &"insufficient_space" and resumed.capture() == before)
	# Find the chives stack rather than relying on a newly filled slot's index.
	for index in range(6):
		if resumed.inventory.get_slot(index).item_id == &"chives" and resumed.inventory.get_slot(index).quantity == 99:
			resumed.inventory.try_remove(index,1)
	_check("freeing_capacity_allows_exactly_one_harvest", resumed.apply_farm(CELL,_feet(CELL)).ok and _total(resumed,&"chives") == 99)
	var copy: Dictionary = loaded.world.duplicate(true)
	copy.inventory.slots[0].quantity = 99
	_check("snapshot_read_is_detached_from_live_world", world.inventory.get_slot(0).quantity == 1)
	var valid: Dictionary = loaded.world.duplicate(true)
	_invalid_worlds(valid)
	var pickup_world: RefCounted = World.new_game("b")
	pickup_world.pickups.register_item(&"demo_pile",Rules.MAP,&"carrot_seed",1,Rules.START)
	pickup_world.pickup(Rules.START)
	var ground_state: Dictionary = pickup_world.capture()
	var ground_copy: RefCounted = World.from_snapshot(ground_state).world
	_check("collected_ground_items_and_used_ids_restore_without_respawn", ground_copy.pickups.get_items(Rules.MAP).is_empty() and ground_copy.pickups.register_item(&"demo_pile",Rules.MAP,&"carrot_seed",1,Rules.START) == &"duplicate_id" and _total(ground_copy,&"carrot_seed") == 3)
	var b_sleep: Dictionary = pickup_world.sleep(disk,Rules.WAKE)
	_check("two_slots_are_independent", b_sleep.ok and disk.load_world("a").world.inventory != disk.load_world("b").world.inventory and disk.load_world("a").world.slot == "a")
	_fault_cases()
	_backup_cases(valid)
	var failures := 0
	for check in checks:
		if not check.passed:
			failures += 1
	print("DAILY_LOOP_MODEL=",JSON.stringify({"result":"PASS" if failures == 0 else "FAIL", "count":checks.size(), "failures":failures, "checks":checks, "test_root":test_root}))
	quit(0 if failures == 0 else 1)


func _invalid_worlds(valid: Dictionary) -> void:
	var cases: Dictionary = {}
	var state := valid.duplicate(true)
	state.day = 3
	cases.day_three = state
	state = valid.duplicate(true)
	state.day = 1
	cases.mature_on_day_one = state
	state = valid.duplicate(true)
	state.plots.append(state.plots[0].duplicate(true))
	cases.duplicate_plot = state
	state = valid.duplicate(true)
	state.plots[0].cell = [0.5,0]
	cases.fractional_cell = state
	state = valid.duplicate(true)
	state.plots[0].seed_id = "other_seed"
	cases.unknown_crop = state
	state = valid.duplicate(true)
	state.plots[0].growth = -1
	cases.negative_growth = state
	state = valid.duplicate(true)
	state.plots[0].watered = 1
	cases.non_boolean_water = state
	state = valid.duplicate(true)
	state.player = [NAN,0]
	cases.non_finite_player = state
	state = valid.duplicate(true)
	state.player = [940,320]
	cases.player_inside_bed = state
	state = valid.duplicate(true)
	state.inventory.slots[0].quantity = -1
	cases.negative_inventory = state
	state = valid.duplicate(true)
	state.inventory.slots[0].quantity = 2
	cases.over_stack = state
	state = valid.duplicate(true)
	state.inventory.slots[0].item_id = "unknown_item"
	cases.unknown_item = state
	state = valid.duplicate(true)
	state.inventory.selected = 6
	cases.invalid_selection = state
	state = valid.duplicate(true)
	state.inventory.capacity = 7
	cases.capacity_mismatch = state
	state = valid.duplicate(true)
	state.ground.used_ids = ["same", "same"]
	cases.duplicate_used_id = state
	state = valid.duplicate(true)
	state.ground.items = [{"world_id":"not_registered","map_id":"courtyard","item_id":"carrot","quantity":1,"position":[360,550]}]
	cases.ground_missing_used_id = state
	for name in cases:
		_check("reject_" + name, not World.from_snapshot(cases[name]).ok)


func _fault_cases() -> void:
	for fault in ["write", "partial", "close", "readback", "replace"]:
		var disk := _store("first_"+fault,true)
		disk.fault = fault
		var world: RefCounted = World.new_game("a")
		_plant(world,CELL,2)
		var before: Dictionary = world.capture()
		var result: Dictionary = world.sleep(disk,Rules.WAKE)
		_check("first_save_"+fault+"_failure_keeps_day_and_world", not result.ok and world.capture() == before and world.can_act() and not disk.load_world("a").ok)
		disk.fault = ""
		_check("retry_"+fault+"_settles_only_once", world.sleep(disk,Rules.WAKE).ok and world.day == 2 and world.farm.get_plot(Rules.MAP,CELL).growth == 1)
	for fault in ["backup", "backup_replace", "replace"]:
		var disk := _store("existing_"+fault,true)
		var original: RefCounted = World.new_game("a")
		original.sleep(disk,Rules.WAKE)
		var token: String = original.file_token
		var replacement: RefCounted = World.new_game("a")
		replacement.file_token = token
		_plant(replacement,CELL,2)
		disk.fault = fault
		var result: Dictionary = replacement.sleep(disk,Rules.WAKE)
		_check("existing_save_"+fault+"_retains_old_valid_primary", not result.ok and replacement.day == 1 and disk.load_world("a").token == token)
	var disk := _store("ambiguous",true)
	var world: RefCounted = World.new_game("a")
	_plant(world,CELL,2)
	disk.fault = "uncertain"
	var result: Dictionary = world.sleep(disk,Rules.WAKE)
	_check("uncertain_commit_blocks_retry_and_actions", result.get("uncertain",false) and not world.can_act() and world.day == 1 and world.sleep(disk,Rules.WAKE).reason == &"busy" and world.apply_farm(CELL,_feet(CELL)).reason == &"busy")
	_check("resolve_same_persisted_commit_publishes_once", world.resolve_sleep(disk).ok and world.day == 2 and world.can_act() and world.farm.get_plot(Rules.MAP,CELL).growth == 1)
	disk = _store("ambiguous_old",true)
	world = World.new_game("a")
	disk.fault = "uncertain_before"
	result = world.sleep(disk,Rules.WAKE)
	_check("uncommitted_ambiguity_resolves_to_original_world", result.get("uncertain",false) and world.resolve_sleep(disk).reason == &"not_committed" and world.day == 1 and world.can_act())
	disk = _store("reported_error",true)
	world = World.new_game("a")
	disk.fault = "replace_report_error"
	_check("replacement_error_is_reconciled_by_commit_id", world.sleep(disk,Rules.WAKE).ok and world.day == 2)
	disk = _store("publish_order",true)
	world = World.new_game("a")
	var observation: Array = []
	disk.before_publish = func(): observation.append(world.day == 1 and disk.load_world("a").world.day == 2)
	world.sleep(disk,Rules.WAKE)
	_check("disk_commits_before_live_date_changes", observation == [true] and world.day == 2)
	disk.before_publish = Callable()
	var blocked_path := test_root.path_join("directory_is_file")
	_text(blocked_path,"not a directory")
	disk = Store.new()
	disk.configure(blocked_path,World.from_snapshot)
	world = World.new_game("a")
	_check("unavailable_directory_does_not_advance", not world.sleep(disk,Rules.WAKE).ok and world.day == 1)


func _backup_cases(valid: Dictionary) -> void:
	var disk := _store("backup_roundtrip")
	var first: Dictionary = disk.save_world(valid,"a","")
	var second := valid.duplicate(true)
	second.inventory.selected = 0
	var next: Dictionary = disk.save_world(second,"a",first.token)
	var info: Dictionary = disk.inspect_slot("a")
	_check("same_directory_replacement_and_verified_previous_backup", next.ok and info.primary.ok and info.backup.ok and info.backup.token == first.token)
	_check("changed_primary_token_rejects_stale_writer", not disk.save_world(valid,"a",first.token).ok and disk.load_world("a").token == next.token)
	var original_text: String = FileAccess.get_file_as_string(disk.path_for("a"))
	var envelope: Dictionary = JSON.parse_string(original_text)
	envelope.schema = 99
	_text(disk.path_for("a"),JSON.stringify(envelope))
	_check("unknown_schema_is_rejected_without_replacing_backup", not disk.load_world("a").ok and disk.inspect_slot("a").backup.token == first.token)
	envelope = JSON.parse_string(original_text)
	envelope.checksum = "invalid"
	_text(disk.path_for("a"),JSON.stringify(envelope))
	_check("checksum_mismatch_is_rejected", not disk.load_world("a").ok)
	envelope = JSON.parse_string(original_text)
	envelope.slot = "b"
	_text(disk.path_for("a"),JSON.stringify(envelope))
	_check("copied_other_slot_envelope_is_rejected", not disk.load_world("a").ok)
	_text(disk.path_for("a"),original_text)
	var corrupted := "{broken primary"
	_text(disk.path_for("a"),corrupted)
	info = disk.inspect_slot("a")
	_check("invalid_primary_never_silently_loads_backup", not disk.load_world("a").ok and info.backup.ok)
	var recovered: Dictionary = disk.recover_backup("a",info.token,info.backup.token)
	_check("explicit_recovery_restores_previous_complete_world", recovered.ok and disk.load_world("a").world.inventory.selected == valid.inventory.selected)
	var preserved := false
	for name in DirAccess.get_files_at(disk.root_path):
		if name.contains(".corrupt-"):
			preserved = FileAccess.get_file_as_string(disk.root_path.path_join(name)) == corrupted
	_check("corrupt_primary_evidence_retained", preserved)
	var faulty := FaultStore.new()
	faulty.configure(disk.root_path,World.from_snapshot)
	_text(disk.path_for("a"),"broken again")
	info = disk.inspect_slot("a")
	faulty.fault = "write"
	var failed_recovery: Dictionary = faulty.recover_backup("a",info.token,info.backup.token)
	_check("recovery_write_failure_retains_corrupt_primary_and_valid_backup", not failed_recovery.ok and FileAccess.get_file_as_string(disk.path_for("a")) == "broken again" and disk.inspect_slot("a").backup.ok)
	_text(disk.path_for("a"),"broken")
	_text(disk.path_for("a",".bak.json"),"also broken")
	info = disk.inspect_slot("a")
	_check("both_corrupt_stop_without_new_world_or_overwrite", not info.primary.ok and not info.backup.ok and not disk.recover_backup("a",info.token,info.backup.token).ok and FileAccess.get_file_as_string(disk.path_for("a")) == "broken")
	var no_backup := _store("no_backup")
	_check("missing_backup_does_not_restore", not no_backup.recover_backup("a","","").ok)
	var unsafe := Store.new()
	_check("storage_never_falls_back_to_c_or_escapes_root", not unsafe.configure("C:/other",World.from_snapshot) and not unsafe.configure("D:/farm/../../other",World.from_snapshot))
