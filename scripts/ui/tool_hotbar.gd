extends PanelContainer
## 快捷栏表现层：按钮/数字键选择同一库存，数量和选中状态不另存一份。
## 库存发 changed 后统一刷新，反映播种、收获和读档后的真实数据。

const Inventory = preload("res://scripts/model/inventory.gd")

@export var slot_actions: Array[StringName] = []

var buttons: Array[Button] = []
var _inventory: RefCounted
var _normal: StyleBoxFlat
var _hover: StyleBoxFlat
var _selected: StyleBoxFlat

@onready var current: Label = $Margin/Row/Details/Current
@onready var hint: Label = $Margin/Row/Details/Hint
@onready var slots: HBoxContainer = $Margin/Row/Slots


func _ready() -> void:
	_normal = _style(Color(0.14, 0.21, 0.18), Color(0.35, 0.46, 0.38))
	_hover = _style(Color(0.20, 0.29, 0.24), Color(0.64, 0.76, 0.59))
	_selected = _style(Color(0.28, 0.28, 0.16), Color(0.98, 0.82, 0.36))


# 断开旧库存、重建按钮，再监听新库存；睡觉/读档替换模型也走此入口。
func bind_inventory(model: RefCounted) -> StringName:
	if not model is Inventory or model.capacity() <= 0 or model.capacity() != slot_actions.size():
		return &"invalid_inventory"
	_disconnect_inventory()
	for button in buttons:
		slots.remove_child(button)
		button.queue_free()
	buttons.clear()
	_inventory = model
	for index in range(model.capacity()):
		var button := Button.new()
		button.name = "Slot%d" % (index + 1)
		button.custom_minimum_size = Vector2(112, 44)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_filter = Control.MOUSE_FILTER_STOP
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.add_theme_font_size_override("font_size", 15)
		button.pressed.connect(_choose.bind(index))
		slots.add_child(button)
		buttons.append(button)
	_inventory.changed.connect(_refresh)
	_refresh()
	return &""


func show_configuration_error() -> void:
	current.text = "快捷栏不可用"
	hint.text = "物品配置无效，无法选择"
	set_process_unhandled_key_input(false)


# 只请求模型选槽，不在界面扣物品或执行工具动作。
func _choose(index: int) -> void:
	_inventory.select_slot(index)


# 数字键与按钮共用 _choose，忽略按住连发和组合键。
func _unhandled_key_input(event: InputEvent) -> void:
	if _inventory == null or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.ctrl_pressed or event.alt_pressed or event.meta_pressed:
		return
	for index in range(slot_actions.size()):
		if event.is_action_pressed(slot_actions[index]):
			_choose(index)
			get_viewport().set_input_as_handled()
			return


# 每次从模型读取数量/选中索引，再更新文字和高亮，避免两份数据失步。
func _refresh() -> void:
	var selection: Dictionary = _inventory.get_selection()
	var selected_index: int = selection.slot_index
	current.text = "当前：未选择"
	if selected_index >= 0:
		if selection.quantity == 0:
			current.text = "当前：空槽 %d" % (selected_index + 1)
		else:
			var definition: Dictionary = _inventory.get_definition(selection.item_id)
			current.text = "当前：%s ×%d" % [definition.display_name, selection.quantity]
	for index in range(buttons.size()):
		var slot: Dictionary = _inventory.get_slot(index)
		var text := "%d · 空\n—" % (index + 1)
		if slot.quantity > 0:
			var definition: Dictionary = _inventory.get_definition(slot.item_id)
			text = "%d · %s\n×%d" % [index + 1, definition.display_name, slot.quantity]
		var chosen := index == selected_index
		buttons[index].text = text
		buttons[index].add_theme_stylebox_override("normal", _selected if chosen else _normal)
		buttons[index].add_theme_stylebox_override("hover", _selected if chosen else _hover)
		buttons[index].add_theme_stylebox_override("pressed", _selected)
		buttons[index].add_theme_color_override("font_color", Color(1.0, 0.90, 0.57) if chosen else Color(0.88, 0.93, 0.85))


func _style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(7)
	return style


func _disconnect_inventory() -> void:
	if _inventory != null and _inventory.changed.is_connected(_refresh):
		_inventory.changed.disconnect(_refresh)


func _exit_tree() -> void:
	_disconnect_inventory()
