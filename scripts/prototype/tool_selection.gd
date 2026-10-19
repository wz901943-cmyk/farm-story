extends Node
## P1-06 setup only. No tool execution or terrain/inventory consumption.

const Inventory = preload("res://scripts/model/inventory.gd")

@export var definitions: Array[Resource] = []
@export var slot_count: int = 0
@export var starting_items: Dictionary = {}

var inventory: RefCounted

@onready var hotbar: PanelContainer = get_node("../HUD/Hotbar")


func _ready() -> void:
	var candidate := Inventory.new()
	var result: Dictionary = candidate.configure(definitions, slot_count)
	if not result.ok:
		_fail(result.reason)
		return
	for item_id in starting_items:
		if not starting_items[item_id] is int:
			_fail(&"invalid_initial_quantity")
			return
		result = candidate.try_add(item_id, starting_items[item_id])
		if not result.ok:
			_fail(result.reason)
			return
	var error: StringName = hotbar.bind_inventory(candidate)
	if error != &"":
		_fail(error)
		return
	inventory = candidate


func _fail(reason: StringName) -> void:
	hotbar.show_configuration_error()
	push_error("P1-06 inventory configuration: " + String(reason))
