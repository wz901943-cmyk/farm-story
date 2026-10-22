extends "res://scripts/demo/color_store.gd"
## Kill only this isolated test child, immediately around its commit boundary.

var boundary: String
var marker: String
var watched: RefCounted


func _stop() -> void:
	var file := FileAccess.open(marker,FileAccess.WRITE)
	file.store_string(JSON.stringify({"boundary":boundary,"live_day":watched.day,"pid":OS.get_process_id()}))
	file.flush()
	file.close()
	OS.kill(OS.get_process_id())


func _replace(from: String, to: String) -> Error:
	if boundary == "before" and to.ends_with("slot_a.json"):
		_stop()
	return super._replace(from,to)


func _read_committed(path: String, slot: String) -> Dictionary:
	var result := super._read_committed(path,slot)
	if boundary == "after" and result.ok:
		_stop()
	return result
