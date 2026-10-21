extends SceneTree
## 新布局的状态边界/两日业务/新旧存档隔离；全部写入独立证据目录。

const Rules = preload("res://scripts/demo/courtyard_rules.gd")
const Legacy = preload("res://scripts/demo/loop_rules.gd")
const World = preload("res://scripts/demo/loop_world.gd")
const Store = preload("res://scripts/demo/courtyard_store.gd")
const OldStore = preload("res://scripts/demo/loop_store.gd")
const FaultStore = preload("res://tests/fixtures/loop_fault_store.gd")
var checks: Array[Dictionary] = []
var test_root: String


func _init() -> void:
	call_deferred("_run")


func _check(name: String, ok: bool) -> void:
	checks.append({"name":name, "passed":ok})


func _point(cell: Vector2i) -> Vector2:
	return Rules.ORIGIN + (Vector2(cell) + Vector2.ONE * 0.5) * Rules.CELL_SIZE


func _plant(w: RefCounted, cell: Vector2i, seed: int, watered: bool = true) -> void:
	w.inventory.select_slot(0)
	w.apply_farm(cell, _point(cell))
	w.inventory.select_slot(seed)
	w.apply_farm(cell, _point(cell))
	if watered:
		w.inventory.select_slot(1)
		w.apply_farm(cell, _point(cell))


func _text(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--test-root="):
			test_root = arg.trim_prefix("--test-root=")
	if not test_root.begins_with("D:/farm/artifacts/DEMO-MAP-01-IMPL-"):
		quit(2)
		return
	var w: RefCounted = World.new_game("a", Rules)
	_check("new_map_rules_start_inventory", w.capture().rules == Rules.ID and w.player_position == Rules.START and w.inventory.capacity() == 6 and w.inventory.get_slot(2).quantity == 2 and w.inventory.get_slot(3).quantity == 2 and w.inventory.get_selection().slot_index == -1)
	_check("legacy_default_still_legacy", World.new_game("a").capture().rules == Legacy.ID and World.new_game("a").player_position == Legacy.START)
	_check("cross_rules_snapshot_rejected_both_directions", not World.from_snapshot(w.capture()).ok and not World.from_snapshot(World.new_game("a").capture(), Rules).ok)
	for id in Rules.APPROACHES:
		_check("approach_valid_"+id, Rules.valid_position(Rules.APPROACHES[id]))
	for id in Rules.SOLIDS:
		_check("solid_center_rejected_"+id, not Rules.valid_position(Rules.SOLIDS[id].get_center()))
	for point in [Vector2(-1, 300), Vector2(1729, 300), Vector2(300, -1), Vector2(300, Rules.SIZE.y + 1), Vector2(INF, 200), Vector2(NAN, 200)]:
		_check("outside_or_nonfinite_"+str(point), not Rules.valid_position(point))
	_check("front_gate_and_side_gate_open", Rules.valid_position(Vector2(768, 728)) and Rules.valid_position(Vector2(1416, 312)))
	_check("dock_is_land_but_its_water_edges_block", Rules.valid_position(Vector2(1632, 792)) and not Rules.valid_position(Vector2(1632, 763)) and not Rules.valid_position(Vector2(1632, 821)) and not Rules.valid_position(Vector2(1685, 792)))
	_check("bridge_rail_and_bridge_water_block", not Rules.valid_position(Vector2(1524, 200)) and not Rules.valid_position(Vector2(1600, 200)))
	_check("inside_herbs_remain_walkable", Rules.valid_position(Rules.HERBS.get_center()))
	for cell in [Vector2i.ZERO, Vector2i(5, 5)]:
		var corner: RefCounted = World.new_game("a", Rules)
		_check("farm_corner_till_"+str(cell), not corner.apply_farm(cell, _point(cell)).ok)
		corner.inventory.select_slot(0)
		_check("farm_corner_with_tool_"+str(cell), corner.apply_farm(cell, _point(cell)).ok)
	for cell in [Vector2i(6, 0), Vector2i(7, 4), Vector2i(-1, 0), Vector2i(0, 6)]:
		var before: Dictionary = w.capture()
		w.inventory.select_slot(0)
		var result: Dictionary = w.apply_farm(cell, _point(cell))
		_check("outside_farm_no_plot_"+str(cell), not result.ok and w.farm.export_plots(Rules.MAP) == before.plots)
	w = World.new_game("a", Rules)
	_plant(w, Vector2i(0, 0), 2)
	_plant(w, Vector2i(1, 0), 3)
	var disk := Store.new()
	_check("storage_configured_new_rules", disk.configure(test_root.path_join("normal"), World.from_snapshot.bind(Rules)))
	_check("no_formal_save_before_sleep", not disk.inspect_slot("a").exists)
	var before: Dictionary = w.capture()
	_check("far_sleep_rejected_no_changes", not w.sleep(disk, Rules.START).ok and w.capture() == before and not disk.inspect_slot("a").exists)
	_check("sleep_persists_and_wakes_new_map", w.sleep(disk, Rules.WAKE).ok and w.day == 2 and w.player_position == Rules.WAKE and disk.load_world("a").world.rules == Rules.ID)
	_check("both_crops_mature_once", w.farm.is_mature(w.farm.get_plot(Rules.MAP, Vector2i(0, 0))) and w.farm.is_mature(w.farm.get_plot(Rules.MAP, Vector2i(1, 0))))
	var loaded: Dictionary = World.from_snapshot(disk.load_world("a").world, Rules)
	_check("detached_load_no_extra_growth", loaded.ok and loaded.world.capture() == w.capture())
	_check("mature_harvest_shared_inventory", w.apply_farm(Vector2i.ZERO, _point(Vector2i.ZERO)).ok and w.inventory.get_slot(4).item_id == &"chives" and w.inventory.get_slot(4).quantity == 1)
	_check("second_produce_shared_inventory", w.apply_farm(Vector2i(1, 0), _point(Vector2i(1, 0))).ok and w.inventory.get_slot(5).item_id == &"carrot")
	_check("unsaved_harvest_rolls_back_on_continue", World.from_snapshot(disk.load_world("a").world, Rules).world.inventory.get_slot(4).quantity == 0)
	_check("day_two_has_no_third_day", w.sleep(disk, Rules.WAKE).reason == &"slice_complete" and w.day == 2)
	var unwatered: RefCounted = World.new_game("b", Rules)
	_plant(unwatered, Vector2i.ZERO, 2, false)
	_check("unwatered_does_not_mature", unwatered.sleep(disk, Rules.WAKE).ok and not unwatered.farm.is_mature(unwatered.farm.get_plot(Rules.MAP, Vector2i.ZERO)))
	for point in [Rules.SOLIDS.house.get_center(), Rules.SOLIDS.lotus.get_center(), Vector2(1600, 200), Vector2(1632, 750)]:
		var invalid: Dictionary = loaded.world.capture()
		invalid.player = [point.x, point.y]
		_check("blocked_position_load_rejected_"+str(point), not World.from_snapshot(invalid, Rules).ok)
	var invalid: Dictionary = loaded.world.capture()
	invalid.plots[0].cell = [7, 4]
	_check("legacy_plot_outside_six_by_six_rejected", not World.from_snapshot(invalid, Rules).ok)
	var invalid_dir := Store.new()
	_check("cannot_configure_old_user_save_directory", not invalid_dir.configure(Legacy.SAVE_ROOT, World.from_snapshot.bind(Rules)))
	var old := OldStore.new()
	old.configure(test_root.path_join("foreign"), World.from_snapshot)
	var old_world: RefCounted = World.new_game("a")
	old_world.sleep(old, Legacy.WAKE)
	var original := FileAccess.get_file_as_string(old.path_for("a"))
	var foreign := Store.new()
	foreign.configure(old.root_path, World.from_snapshot.bind(Rules))
	_check("foreign_rule_file_cannot_continue", not foreign.load_world("a").ok and foreign.has_foreign_save("a"))
	_check("foreign_rule_file_cannot_be_overwritten", not foreign.save_world(loaded.world.capture(), "a", old.load_world("a").token).ok and FileAccess.get_file_as_string(old.path_for("a")) == original)
	_check("foreign_rule_file_does_not_create_temporary", not FileAccess.file_exists(foreign.path_for("a", ".tmp.json")))
	var primary_text := FileAccess.get_file_as_string(disk.path_for("a"))
	_text(disk.path_for("a", ".bak.json"), original)
	_check("foreign_backup_is_identified", disk.has_foreign_save("a") and disk.inspect_slot("a").backup.reason == &"foreign_rules")
	_check("foreign_backup_cannot_replace_valid_primary", not disk.recover_backup("a", disk.load_world("a").token, disk.inspect_slot("a").backup.token).ok and FileAccess.get_file_as_string(disk.path_for("a")) == primary_text)
	_check("foreign_backup_blocks_new_save_without_replacing_either", not disk.save_world(loaded.world.capture(), "a", disk.load_world("a").token).ok and FileAccess.get_file_as_string(disk.path_for("a")) == primary_text and FileAccess.get_file_as_string(disk.path_for("a", ".bak.json")) == original)
	var restore := Store.new()
	restore.configure(test_root.path_join("restore"), World.from_snapshot.bind(Rules))
	var initial: Dictionary = loaded.world.capture()
	var first: Dictionary = restore.save_world(initial, "a", "")
	var next := initial.duplicate(true)
	next.inventory.selected = 0
	_check("map_save_retains_verified_previous_backup", restore.save_world(next, "a", first.token).ok and restore.inspect_slot("a").backup.token == first.token)
	_text(restore.path_for("a"), "{broken primary")
	var info: Dictionary = restore.inspect_slot("a")
	_check("map_corrupt_primary_does_not_silently_use_backup", not restore.load_world("a").ok and info.backup.ok)
	_check("map_explicit_backup_recovery_restores_complete_world", restore.recover_backup("a", info.token, info.backup.token).ok and restore.load_world("a").world.inventory.selected == initial.inventory.selected)
	var archived := false
	for name in DirAccess.get_files_at(restore.root_path):
		if name.contains(".corrupt-"):
			archived = FileAccess.get_file_as_string(restore.root_path.path_join(name)) == "{broken primary"
	_check("map_corrupt_original_retained", archived)
	for fault in ["write", "partial", "replace", "uncertain"]:
		var failed := FaultStore.new()
		failed.configure(test_root.path_join("fault_"+fault), World.from_snapshot.bind(Rules))
		var candidate: RefCounted = World.new_game("a", Rules)
		_plant(candidate, Vector2i.ZERO, 2)
		before = candidate.capture()
		failed.fault = fault
		var result: Dictionary = candidate.sleep(failed, Rules.WAKE)
		_check("map_save_fault_keeps_candidate_unpublished_"+fault, not result.ok and candidate.capture() == before)
		failed.fault = ""
		if fault == "uncertain":
			_check("uncertain_reconciles_same_map_commit", candidate.resolve_sleep(failed).ok and candidate.day == 2)
		else:
			_check("retry_settles_map_once_"+fault, candidate.sleep(failed, Rules.WAKE).ok and candidate.farm.get_plot(Rules.MAP, Vector2i.ZERO).growth == 1)
	var failures := 0
	for check in checks:
		if not check.passed:
			failures += 1
	print("COURTYARD_MODEL=", JSON.stringify({"result":"PASS" if failures == 0 else "FAIL", "count":checks.size(), "failures":failures, "checks":checks}))
	quit(0 if failures == 0 else 1)
