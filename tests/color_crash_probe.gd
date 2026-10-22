extends SceneTree
## 只终止隔离子进程，在真实文件提交边界前后重启生产Store解码。
const World=preload("res://scripts/demo/color_world.gd")
const Store=preload("res://scripts/demo/color_store.gd")
const Crash=preload("res://tests/fixtures/color_crash_store.gd")
const Rules=preload("res://scripts/demo/color_rules.gd")
func _init() -> void:
	call_deferred("_run")
func _run() -> void:
	var folder:="";var boundary:="";var verify:=false;var existing:=false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--test-root="):folder=arg.trim_prefix("--test-root=")
		elif arg.begins_with("--boundary="):boundary=arg.trim_prefix("--boundary=")
		elif arg=="--verify":verify=true
		elif arg=="--existing":existing=true
	if not folder.begins_with("D:/farm/artifacts/") or boundary not in ["before","after"]:
		quit(2);return
	var store:=Store.new();store.configure(folder,World.from_snapshot)
	if verify:
		var value: Dictionary=store.load_world("a")
		var expected: bool=existing or boundary=="after"
		var passed: bool=value.ok==expected
		if expected and value.ok:
			var w: RefCounted=World.from_snapshot(value.world).world
			passed=passed and w.day==(3 if existing and boundary=="after" else 2)
			passed=passed and (w.restored==[Vector2i.ZERO] if existing and boundary=="after" else w.restored.is_empty())
		print("COLOR_CRASH=",JSON.stringify({"result":"PASS" if passed else "FAIL","existing":existing,"boundary":boundary,"loaded":value.ok,"day":value.world.day if value.ok else -1}))
		quit(0 if passed else 1);return
	var w: RefCounted=World.new_game("a")
	var feet:=Rules.ORIGIN+Vector2(24,24)
	for tool in [0,2,1]:
		w.inventory.select_slot(tool);assert(w.apply_farm(Vector2i.ZERO,feet).ok)
	if existing:
		assert(w.sleep(store,Rules.WAKE).ok)
		assert(w.apply_farm(Vector2i.ZERO,feet).ok)
	var io:=Crash.new();io.configure(folder,World.from_snapshot)
	io.boundary=boundary;io.marker=folder.path_join("killed.json");io.watched=w
	w.sleep(io,Rules.WAKE)
	quit(4)
