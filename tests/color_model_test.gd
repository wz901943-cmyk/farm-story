extends SceneTree
## 真实农事/序列化/写盘、重入和故障一致性；所有写入隔离在artifacts。

const World=preload("res://scripts/demo/color_world.gd")
const Rules=preload("res://scripts/demo/color_rules.gd")
const Store=preload("res://scripts/demo/color_store.gd")
const Fault=preload("res://tests/fixtures/color_fault_store.gd")
const OldWorld=preload("res://scripts/demo/loop_world.gd")
const OldRules=preload("res://scripts/demo/courtyard_rules.gd")
var checks: Array[Dictionary]=[]
var folder: String
var watched: RefCounted
var observed:=false
var reentry: Dictionary

func _init() -> void:
	call_deferred("_run")

func _check(name: String,passed: bool) -> void:
	checks.append({"name":name,"passed":passed})

func _feet(cell: Vector2i=Vector2i.ZERO) -> Vector2:
	return Rules.ORIGIN+(Vector2(cell)+Vector2.ONE*.5)*Rules.CELL_SIZE

func _store(name: String,faulty: bool=false) -> RefCounted:
	var value: RefCounted=Fault.new() if faulty else Store.new()
	_check("configure_"+name,value.configure(folder.path_join(name),World.from_snapshot))
	return value

func _plant(w: RefCounted,cell: Vector2i=Vector2i.ZERO,seed: int=2) -> void:
	w.inventory.select_slot(0)
	assert(w.apply_farm(cell,_feet(cell)).ok)
	w.inventory.select_slot(seed)
	assert(w.apply_farm(cell,_feet(cell)).ok)
	w.inventory.select_slot(1)
	assert(w.apply_farm(cell,_feet(cell)).ok)

func _total(w: RefCounted,id: StringName) -> int:
	var total:=0
	for slot in w.inventory.get_slots():
		if slot.item_id==id:total+=int(slot.quantity)
	return total

func _observed() -> void:
	observed=watched.restored==[Vector2i.ZERO,Vector2i(1,0)] and watched.first_harvest and _total(watched,&"chives")==1 and watched.farm.get_plot(Rules.MAP,Vector2i.ZERO).seed_id==&""
	reentry=watched.apply_farm(Vector2i.ZERO,_feet())

func _write(path: String,text: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f:=FileAccess.open(path,FileAccess.WRITE)
	f.store_string(text);f.close()

func _run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--test-root="):folder=arg.trim_prefix("--test-root=")
	assert(folder.begins_with("D:/farm/artifacts/"))
	var disk:=_store("normal")
	var boundary:=World.new_game("b")
	boundary.inventory.select_slot(0)
	var boundary_before: Dictionary=boundary.capture()
	_check("farm_over_one_cell_rejected",not boundary.apply_farm(Vector2i.ZERO,_feet()+Vector2(0,-48.01)).ok and boundary.capture()==boundary_before)
	_check("farm_exact_one_cell_accepted",boundary.apply_farm(Vector2i.ZERO,_feet()+Vector2(0,-48)).ok)
	_check("farm_diagonal_outside_circle_rejected",not boundary.apply_farm(Vector2i(1,0),_feet(Vector2i(1,0))+Vector2(34,34)).ok)
	_check("farm_diagonal_inside_circle_accepted",boundary.apply_farm(Vector2i(1,0),_feet(Vector2i(1,0))+Vector2(33,33)).ok)
	_check("bed_and_pickup_keep_original_distance",Rules.FARM_DISTANCE==48.0 and Rules.DISTANCE==96.0)
	var w: RefCounted=World.new_game("a")
	_check("new_has_six_slots_no_formal_save_no_color",w.inventory.capacity()==6 and w.restored.is_empty() and not disk.inspect_slot("a").exists)
	var untouched: Dictionary=w.capture()
	w.inventory.select_slot(1)
	untouched=w.capture()
	_check("watering_untilled_fails_without_color",not w.apply_farm(Vector2i.ZERO,_feet()).ok and w.capture()==untouched)
	_plant(w)
	_plant(w,Vector2i(1,0),3)
	_check("tilling_restores_both_without_harvest_goal",w.restored==[Vector2i.ZERO,Vector2i(1,0)] and not w.first_harvest and w.capture().color.goals.is_empty())
	_check("day1_colored_snapshot_is_valid",World.from_snapshot(w.capture()).ok)
	var before: Dictionary=w.capture()
	w.inventory.select_slot(0)
	before=w.capture()
	_check("repeat_till_fails_without_mutation",not w.apply_farm(Vector2i.ZERO,_feet()).ok and w.capture()==before)
	w.inventory.select_slot(1)
	before=w.capture()
	_check("far_failure_keeps_whole_world",not w.apply_farm(Vector2i.ZERO,Rules.WAKE).ok and w.capture()==before)
	_check("first_real_sleep_day2",w.sleep(disk,Rules.WAKE).ok and w.day==2 and w.restored.size()==2 and not w.first_harvest)
	var day2: Dictionary=disk.load_world("a")
	_check("day2_real_file_loaded",day2.ok and day2.world.day==2 and day2.world.color.restored.size()==2 and not day2.world.color.first_harvest)
	watched=w;w.changed.connect(_observed)
	var result: Dictionary=w.apply_farm(Vector2i.ZERO,_feet())
	w.changed.disconnect(_observed)
	_check("successful_harvest_atomic_observation",result.ok and result.reason==&"harvest" and observed)
	_check("changed_reentry_denied",not reentry.ok and reentry.reason==&"busy")
	_check("harvest_goal_does_not_write_until_sleep",not disk.load_world("a").world.color.first_harvest)
	_check("unsaved_reload_day2_rolls_back_both",World.from_snapshot(disk.load_world("a").world).world.restored.size()==2 and not World.from_snapshot(disk.load_world("a").world).world.first_harvest and _total(World.from_snapshot(disk.load_world("a").world).world,&"chives")==0)
	# 当前仍选水壶：收获后的第二次点击可以正常浇水，但不能再发物/恢复。
	w.apply_farm(Vector2i.ZERO,_feet())
	_check("repeat_click_no_extra_harvest_or_restore",w.restored==[Vector2i.ZERO,Vector2i(1,0)] and _total(w,&"chives")==1)
	_check("second_cell_independent",w.apply_farm(Vector2i(1,0),_feet(Vector2i(1,0))).ok and w.restored.size()==2)
	_check("new_day3_sleep_saves_colors",w.sleep(disk,Rules.WAKE).ok and w.day==3 and w.restored.size()==2)
	var loaded: Dictionary=disk.load_world("a")
	var restored: RefCounted=World.from_snapshot(loaded.world).world
	_check("real_day3_read_preserves_inventory_and_color",restored.day==3 and restored.restored.size()==2 and _total(restored,&"chives")==1 and _total(restored,&"carrot")==1)
	before=restored.capture()
	_check("endpoint_no_day4",not restored.sleep(disk,Rules.WAKE).ok and restored.capture()==before)
	_check("endpoint_no_farming_or_pickup",not restored.apply_farm(Vector2i.ZERO,_feet()).ok and not restored.pickup(_feet()).ok and restored.capture()==before)
	_check("independent_b_new_lineart",World.new_game("b").restored.is_empty() and not disk.inspect_slot("b").exists)
	_check("backup_contains_previous_valid_day2",disk.inspect_slot("a").backup.ok and disk.inspect_slot("a").backup.world.day==2)
	var missing_color: Dictionary=w.capture()
	missing_color.color.restored=[]
	_check("reject_tilled_plot_without_restoration",not World.from_snapshot(missing_color).ok)
	var invalids: Array=[]
	for kind in ["missing","duplicate","outside","float","first","goal","day1","untilled"]:
		var state: Dictionary=loaded.world.duplicate(true)
		match kind:
			"missing":state.erase("color")
			"duplicate":state.color.restored.append(state.color.restored[0])
			"outside":state.color.restored[0]=[6,0]
			"float":state.color.restored[0]=[0.5,0]
			"first":state.color.first_harvest=false
			"goal":state.color.goals=["CY-G06"]
			"day1":state.day=1
			"untilled":state.color.restored[0]=[5,5]
		invalids.append(kind)
		_check("reject_color_"+kind,not World.from_snapshot(state).ok)
	var full:=World.new_game("a")
	var full_disk:=_store("full")
	_plant(full);full.sleep(full_disk,Rules.WAKE)
	full.inventory.try_add(&"chives",99);full.inventory.try_add(&"carrot",99)
	before=full.capture()
	_check("full_inventory_harvest_keeps_plant_and_color",not full.apply_farm(Vector2i.ZERO,_feet()).ok and full.capture()==before and full.restored==[Vector2i.ZERO] and not full.first_harvest)
	for fault in ["write","partial","close","readback","backup","replace","backup_replace","uncertain","uncertain_before","replace_report_error"]:
		var io:=_store("fault_"+fault,true)
		var game:=World.new_game("a")
		_plant(game);assert(game.sleep(io,Rules.WAKE).ok);assert(game.apply_farm(Vector2i.ZERO,_feet()).ok)
		before=game.capture();io.fault=fault
		var saved: Dictionary=game.sleep(io,Rules.WAKE)
		if saved.get("uncertain",false):
			_check(fault+"_blocks_reentry",not game.can_act() and not game.apply_farm(Vector2i.ZERO,_feet()).ok)
			game.resolve_sleep(io)
		elif not saved.ok:
			_check(fault+"_failure_keeps_current_world",game.capture()==before)
		_check(fault+"_color_not_lost",game.restored==[Vector2i.ZERO] and game.day in [2,3])
		var primary: Dictionary=io.load_world("a")
		_check(fault+"_disk_consistent",primary.ok and primary.world.day==game.day and primary.world.color.restored.size()==1 and primary.world.color.first_harvest==(game.day==3))
		io.fault=""
		if game.day==2:
			_check(fault+"_retry_once_to_day3",game.sleep(io,Rules.WAKE).ok and game.day==3)
	for schema in [1,2,99]:
		var guarded:=_store("foreign_"+str(schema))
		var text:=JSON.stringify({"schema":schema,"world":{"rules":"demo_map_01"}})
		_write(guarded.path_for("a"),text)
		var digest:=FileAccess.get_sha256(guarded.path_for("a"))
		_check("foreign_direct_write_refused_"+str(schema),not guarded.save_world(World.new_game("a").capture(),"a",digest).ok and FileAccess.get_sha256(guarded.path_for("a"))==digest)
	var misplaced:=_store("bad_backup")
	_write(misplaced.path_for("a",".bak.json"),'{"schema":3,"world":{"rules":"demo_loop_01"}}')
	_check("foreign_backup_blocks_new_save",not misplaced.save_world(World.new_game("a").capture(),"a","").ok)
	_check("old_directory_rejected",not Store.new().configure(OldRules.SAVE_ROOT,World.from_snapshot))
	var old:=OldWorld.new_game("a",OldRules)
	_check("old_rules_still_reject_day3",not OldWorld.from_snapshot(loaded.world,OldRules).ok and not World.from_snapshot(old.capture()).ok)
	_check("normalized_old_directory_rejected",not Store.new().configure("D:/farm/artifacts/../userdata/demo-map-01",World.from_snapshot))
	# 主档故障只能显式恢复有效备份，保留损坏原件，不能静默重置颜色。
	_write(disk.path_for("a"),"{damaged color primary")
	var info: Dictionary=disk.inspect_slot("a")
	var recovered: Dictionary=disk.recover_backup("a",info.token,info.backup.token)
	_check("explicit_backup_recovery_restores_old_world",recovered.ok and disk.load_world("a").world.day==2 and disk.load_world("a").world.color.restored.size()==2 and not disk.load_world("a").world.color.first_harvest)
	var archived:=false
	for name in DirAccess.get_files_at(disk.root_path):
		if name.contains(".corrupt-"):
			archived=FileAccess.get_file_as_string(disk.root_path.path_join(name))=="{damaged color primary"
	_check("damaged_original_bytes_archived",archived)
	var conflict_disk:=_store("conflict")
	var game:=World.new_game("a");_plant(game);assert(game.sleep(conflict_disk,Rules.WAKE).ok)
	assert(game.apply_farm(Vector2i.ZERO,_feet()).ok)
	assert(conflict_disk.save_world(game.capture(),"a",game.file_token).ok)
	before=game.capture()
	var conflict: Dictionary=game.sleep(conflict_disk,Rules.WAKE)
	_check("stale_token_does_not_publish_day3",not conflict.ok and conflict.reason==&"save_conflict" and game.capture()==before)
	var failed:=checks.filter(func(c: Dictionary)->bool:return not c.passed)
	print("COLOR_MODEL=",JSON.stringify({"result":"PASS" if failed.is_empty() else "FAIL","count":checks.size(),"failures":failed.size(),"failed":failed}))
	_write(folder.path_join("checks.json"),JSON.stringify(checks,"\t"))
	quit(0 if failed.is_empty() else 1)
