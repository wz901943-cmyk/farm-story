extends SceneTree

const World = preload("res://scripts/demo/loop_world.gd")
const Store = preload("res://scripts/demo/loop_store.gd")
const CrashStore = preload("res://tests/fixtures/loop_crash_store.gd")
const Rules = preload("res://scripts/demo/loop_rules.gd")


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var folder := ""
	var boundary := ""
	var verify := false
	var existing := false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--test-root="):
			folder = arg.trim_prefix("--test-root=")
		elif arg.begins_with("--boundary="):
			boundary = arg.trim_prefix("--boundary=")
		elif arg == "--verify":
			verify = true
		elif arg == "--existing":
			existing = true
	if not folder.begins_with("D:/farm/artifacts/") or boundary not in ["before","after"]:
		quit(2)
		return
	var reader := Store.new()
	reader.configure(folder,World.from_snapshot)
	if verify:
		var loaded: Dictionary = reader.load_world("a")
		var expected_present := existing or boundary == "after"
		var passed: bool = loaded.ok == expected_present
		var plots := -1
		if loaded.ok:
			var restored: RefCounted = World.from_snapshot(loaded.world).world
			plots = restored.farm.get_plots(Rules.MAP).size()
			passed = passed and restored.day == 2 and plots == (1 if boundary == "after" else 0)
			if boundary == "after":
				passed = passed and restored.farm.get_plot(Rules.MAP,Vector2i.ZERO).growth == 1
		print("DAILY_LOOP_CRASH=",JSON.stringify({"result":"PASS" if passed else "FAIL","boundary":boundary,"existing":existing,"loaded":loaded.ok,"plots":plots}))
		quit(0 if passed else 1)
		return
	var world: RefCounted = World.new_game("a")
	if existing:
		var old: RefCounted = World.new_game("a")
		var result: Dictionary = old.sleep(reader,Rules.WAKE)
		if not result.ok:
			quit(3)
			return
		world.file_token = old.file_token
	world.inventory.select_slot(0)
	world.apply_farm(Vector2i.ZERO,Rules.ORIGIN+Vector2(24,24))
	world.inventory.select_slot(2)
	world.apply_farm(Vector2i.ZERO,Rules.ORIGIN+Vector2(24,24))
	world.inventory.select_slot(1)
	world.apply_farm(Vector2i.ZERO,Rules.ORIGIN+Vector2(24,24))
	var crashing := CrashStore.new()
	crashing.configure(folder,World.from_snapshot)
	crashing.boundary = boundary
	crashing.marker = folder.path_join("crash_marker.json")
	crashing.watched = world
	world.sleep(crashing,Rules.WAKE)
	# Reaching this line means the intended crash boundary was not reached.
	quit(4)
