extends "res://scripts/demo/color_store.gd"
## Isolated fault injection only; excluded from exported builds.

var fault: String = ""
var before_publish: Callable


func _write_verified(path: String, text: String) -> StringName:
	if fault == "write" or (fault == "backup" and path.ends_with(".bak.tmp.json")):
		return &"write_failed"
	if fault == "partial" and path.ends_with(".tmp.json"):
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_string("{")
		file.close()
		return &""
	var result := super._write_verified(path, text)
	if fault in ["close", "readback"]:
		return &"verification_failed"
	return result


func _replace(from: String, to: String) -> Error:
	if (fault in ["replace", "uncertain_before"] and not to.ends_with(".bak.json")) or (fault == "backup_replace" and to.ends_with(".bak.json")):
		return ERR_CANT_CREATE
	var result := super._replace(from, to)
	if fault == "replace_report_error" and not to.ends_with(".bak.json"):
		return ERR_CANT_CREATE
	return result


func _read_committed(path: String, slot: String) -> Dictionary:
	if fault in ["uncertain", "uncertain_before"]:
		fault = ""
		return {"ok":false, "reason":&"unreadable"}
	return super._read_committed(path, slot)


func save_world(state: Dictionary, slot: String, token: String) -> Dictionary:
	var result := super.save_world(state, slot, token)
	if result.ok and before_publish.is_valid():
		before_publish.call()
	return result
