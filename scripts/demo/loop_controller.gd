extends Node2D
## 两日试玩的流程入口：连接玩家输入、世界数据、存档和界面。
## 阅读顺序：_ready → 新游戏/继续 → _on_cell（农事）或 _commit_sleep（睡觉）。
## 这里只组合两日玩法，尚未接入料理、养猪、添色或完整日历。

const Rules = preload("res://scripts/demo/loop_rules.gd")
const World = preload("res://scripts/demo/loop_world.gd")
const Store = preload("res://scripts/demo/loop_store.gd")
const FEEDBACK := {
	&"till":"已开垦", &"plant":"已播种，种子 -1", &"water":"已浇水", &"harvest":"已收获，食材放入背包",
	&"insufficient_space":"背包空间不足，作物或物品仍在原处", &"no_selection":"先选择工具或种子",
	&"empty_slot":"当前槽位为空", &"already_tilled":"已开垦，无需重复", &"not_tilled":"先用锄头开垦",
	&"already_seeded":"此格已有作物", &"already_watered":"已浇水，无需重复", &"too_far":"请再靠近一些",
	&"unsupported_item":"当前物品不能用于农田", &"no_nearby":"附近没有可拾取物品", &"picked_up":"物品已放入背包",
	&"busy":"正在处理，请稍候", &"inventory_busy":"背包正在更新，请稍候",
}

# 默认仍为原两日场景；院落显式注入几何规则/存储，复用同一份业务流程。
@export var ruleset: Script = Rules
@export var store_script: Script = Store
@export var world_script: Script = World
@export var menu_title: String = "农场物语 · 两日闭环试玩"
@export var first_day_guide: String = "第一天：两种作物播种并浇水 → 走近右侧竹床睡觉保存"

# world 是当前游戏数据；store 负责文件；modal_kind 非空表示有菜单/弹窗。
var world: RefCounted
var store: RefCounted
var modal_kind: String = ""
var _selected_slot: String = "a"
var _slot_info: Dictionary = {}
var _recovery: Dictionary = {}
var _bound_inventory: RefCounted
var _ready_for_world: bool = false
var _view_error: bool = false
var _shade: ColorRect
var _panel: PanelContainer
var _content: VBoxContainer
var primary_button: Button
var cancel_button: Button
var menu_buttons: Dictionary = {}

@onready var player: CharacterBody2D = $Player
@onready var grid: Node2D = $GridSelection
@onready var hotbar: PanelContainer = $HUD/Hotbar
@onready var tiles: Node2D = $GridSelection/FarmTiles
@onready var summary: Label = $HUD/DaySummary
@onready var guide: Label = $HUD/Guide
@onready var message: Label = $HUD/Message


# 准备存档目录、连接按钮和格子信号，再显示存档菜单。
func _ready() -> void:
	get_tree().auto_accept_quit = false
	store = store_script.new()
	var directory: String = ruleset.SAVE_ROOT
	# 启动器/隔离测试可显式指定存档目录，但仍限制在 D:/farm 下。
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--save-root="):
			directory = argument.trim_prefix("--save-root=")
	var configured: bool = store.configure(directory, world_script.from_snapshot.bind(ruleset))
	_build_modal()
	grid.selection_confirmed.connect(_on_cell)
	$HUD/MenuButton.pressed.connect(_request_menu)
	$HUD/QuitButton.pressed.connect(_request_quit)
	_set_input_enabled(false)
	if not configured:
		_dialog("configuration_error", "存档目录不可用", "请使用D盘项目目录下的存储位置，当前没有改写或新建存档。", "退出", "")
		return
	await get_tree().physics_frame
	await get_tree().physics_frame
	_ready_for_world = true
	_show_menu()
	queue_redraw()


# 菜单与确认框共用遮罩面板；显示时暂停地图操作。
func _build_modal() -> void:
	_shade = ColorRect.new()
	_shade.name = "Modal"
	_shade.color = Color(0.02, 0.035, 0.025, 0.91)
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$HUD.add_child(_shade)
	_panel = PanelContainer.new()
	_panel.name = "Panel"
	_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_panel.offset_left = -310
	_panel.offset_right = 310
	_panel.offset_top = -225
	_panel.offset_bottom = 225
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.17, 0.14)
	style.border_color = Color(0.63, 0.68, 0.52)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	_panel.add_theme_stylebox_override("panel", style)
	_shade.add_child(_panel)
	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 12)
	_panel.add_child(_content)


func _clear_modal() -> void:
	for node in _content.get_children():
		_content.remove_child(node)
		node.queue_free()
	primary_button = null
	cancel_button = null
	menu_buttons.clear()
	_shade.show()
	_set_input_enabled(false)


func _label(text: String, size: int = 19) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", size)
	_content.add_child(label)
	return label


func _button(parent: Node, text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 42)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 18)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(action)
	parent.add_child(button)
	return button


func _show_menu() -> void:
	_clear_modal()
	modal_kind = "menu"
	_label(menu_title, 27)
	_label("第一天播种、浇水，在院内竹床睡觉保存。\n第二天收获；继续游戏会回到最近一次睡觉后的早晨。", 18)
	for slot in ["a", "b"]:
		var info: Dictionary = store.inspect_slot(slot)
		var detail := "尚未保存"
		if info.primary.ok:
			detail = "第%d天 · 春分（醒来时）" % int(info.primary.world.day)
		elif info.backup.ok:
			detail = "原存档无法读取，有可恢复的备份"
		elif info.exists:
			detail = "存档无法读取，请先保留原文件"
		_label("存档 %s：%s" % [slot.to_upper(), detail], 18)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		_content.add_child(row)
		menu_buttons[slot + "_new"] = _button(row, "新游戏", _choose_new.bind(slot))
		var continued := _button(row, "继续游戏", _choose_continue.bind(slot))
		continued.disabled = not info.primary.ok
		menu_buttons[slot + "_continue"] = continued
		var recovery := _button(row, "恢复备份", _request_recovery.bind(slot))
		recovery.disabled = info.primary.ok or not info.backup.ok
		menu_buttons[slot + "_recover"] = recovery
	_button(_content, "退出", _request_quit)


# 已有存档先确认；新游戏只创建内存状态，首次睡觉成功才替换旧档。
func _choose_new(slot: String) -> void:
	_selected_slot = slot
	_slot_info = store.inspect_slot(slot)
	if _slot_info.exists:
		_dialog("new", "使用这个存档开始新游戏？", "原进度会在本次首次睡觉成功保存时被替换。现在取消可保留原进度。", "开始新游戏")
	else:
		_start_new()


func _start_new() -> void:
	var candidate: RefCounted = world_script.new_game(_selected_slot, ruleset)
	candidate.file_token = _slot_info.get("token", "")
	_enter_world(candidate)
	message.text = "先用锄头开垦，再分别播种两种种子并浇水。"


# 校验完整快照再进入世界；读档不会再次发种子或结算成长。
func _choose_continue(slot: String) -> void:
	var loaded: Dictionary = store.load_world(slot)
	if not loaded.ok:
		_dialog("menu_error", "未能读取存档", "原文件已保留。返回存档菜单可检查是否有有效备份。", "返回存档菜单", "")
		return
	var decoded: Dictionary = world_script.from_snapshot(loaded.world, ruleset)
	if not decoded.ok:
		_dialog("menu_error", "未能读取存档", "这个存档的内容不适用于当前试玩。原文件已保留。", "返回存档菜单", "")
		return
	decoded.world.file_token = loaded.token
	_enter_world(decoded.world)
	message.text = "已回到最近一次成功睡觉后的早晨；没有再次结算成长。"


# 先断开旧世界信号，再绑定新数据，避免旧对象继续触发界面刷新。
func _enter_world(candidate: RefCounted) -> void:
	if world != null and world.changed.is_connected(_refresh_world):
		world.changed.disconnect(_refresh_world)
	world = candidate
	world.changed.connect(_refresh_world)
	player.position = world.player_position
	_refresh_world()
	if _view_error:
		_show_view_error()
	else:
		_close_modal()


# 界面展示真实数据；睡觉/读档替换模型后，快捷栏与农田要重新绑定。
func _refresh_world() -> void:
	if world == null:
		return
	if _bound_inventory != world.inventory:
		if hotbar.bind_inventory(world.inventory) != &"":
			_view_error = true
			_set_input_enabled(false)
			return
		_bound_inventory = world.inventory
		tiles.bind_farm(world.farm, ruleset.MAP)
	_view_error = false
	summary.text = "存档 %s  ·  第%d天 · 春分    金币 — / 体力 —" % [world.slot.to_upper(), world.day]
	guide.text = first_day_guide if world.day == 1 else "第二天：走近金圈作物左键收获；本阶段只开放两天"
	queue_redraw()


# 有效格子交给世界/农业模型处理，这里只把结果转为提示。
func _on_cell(cell: Vector2i) -> void:
	if world == null or modal_kind != "" or not world.can_act():
		return
	var result: Dictionary = world.apply_farm(cell, player.global_position)
	message.text = FEEDBACK.get(result.reason, "本次未操作，状态保持原样")


# 先接收竹床点击，防止同一次点击继续落到农田；靠近后才弹休息确认。
func _input(event: InputEvent) -> void:
	if not _ready_for_world or world == null or modal_kind != "":
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not world_input_allowed(event.position):
			return
		var point: Vector2 = get_canvas_transform().affine_inverse() * event.position
		if ruleset.BED_RECT.grow(8).has_point(point):
			get_viewport().set_input_as_handled()
			if player.global_position.distance_to(ruleset.BED) > ruleset.DISTANCE:
				message.text = "请走近竹床再休息。"
			elif not ruleset.valid_position(player.global_position):
				message.text = "请稍微挪开一点，站稳后再点击竹床。"
			elif world.day >= 2:
				_dialog("complete", "本阶段体验到此结束", "可以继续在第二天收获、种植。后续将接入夏至、料理和院落添色。", "继续活动", "")
			else:
				_dialog("sleep", "睡到明天并保存？", "浇过水的作物会在明天成熟。成功保存后从竹床旁醒来。", "睡觉并保存")


func world_input_allowed(_point: Vector2) -> bool:
	return true


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or event.ctrl_pressed or event.alt_pressed or event.meta_pressed:
		return
	if event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if modal_kind == "" and world != null:
			_request_menu()
		return
	if modal_kind == "" and world != null and event.is_action_pressed("pickup_item"):
		var result: Dictionary = world.pickup(player.global_position)
		message.text = FEEDBACK.get(result.reason, "本次未拾取，物品保持原样")
		get_viewport().set_input_as_handled()


func _dialog(kind: String, title: String, text: String, confirm: String, cancel: String = "取消") -> void:
	_clear_modal()
	modal_kind = kind
	_label(title, 27)
	_label(text)
	var space := Control.new()
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_child(space)
	primary_button = _button(_content, confirm, _confirm)
	primary_button.name = "Confirm"
	if not cancel.is_empty():
		cancel_button = _button(_content, cancel, _cancel)
		cancel_button.name = "Cancel"


# 共用确认按钮按弹窗类型分派；取消不会执行这些业务操作。
func _confirm() -> void:
	match modal_kind:
		"new": _start_new()
		"sleep": _commit_sleep()
		"resolve_sleep": _resolve_sleep()
		"restore": _recover()
		"resolve_restore": _resolve_recovery()
		"view_error": _choose_continue(world.slot)
		"return_menu", "menu_error": _leave_world()
		"quit", "configuration_error": get_tree().quit()
		_: _close_modal()


func _cancel() -> void:
	if modal_kind in ["new", "restore", "menu_error"] or world == null:
		_show_menu()
	elif modal_kind in ["resolve_sleep", "resolve_restore", "view_error"]:
		_leave_world()
	elif _view_error and world != null:
		_show_view_error()
	elif world != null and not world.can_act():
		_dialog("resolve_sleep", "保存状态待确认", "请先检查这次保存，避免重复推进日期。", "重新检查", "返回存档菜单")
	else:
		_close_modal()


# 禁用确认按钮，调用结算与保存；成功后才移动到醒来位置并关闭弹窗。
func _commit_sleep() -> void:
	primary_button.disabled = true
	var result: Dictionary = world.sleep(store, player.global_position)
	if result.ok:
		player.position = world.player_position
		if _view_error:
			_show_view_error()
			return
		_close_modal()
		message.text = "第2天 · 春分：已保存。浇过水的作物成熟了，可以收获。"
	elif result.get("uncertain", false):
		_dialog("resolve_sleep", "保存状态待确认", "先重新检查这次保存，避免重复推进日期。也可返回菜单，重新检查存档。", "重新检查", "返回存档菜单")
	elif result.reason in [&"too_far", &"invalid_position"]:
		# 站位可能在确认前后变化；这时没有尝试写盘，不应显示保存故障。
		_dialog("sleep_unavailable", "暂时无法休息", "请走近竹床，在空地上站稳后再试。日期没有推进。", "返回院子", "")
	else:
		print("DAILY_LOOP_SLEEP_FAILURE=", String(result.reason))
		_dialog("save_error", "保存未完成，日期没有推进", "当前作物和背包没有变化，原有效存档已保留。请检查D盘存储是否可用，稍后可重新休息。", "返回院子", "")


# 核对刚才那次保存，不能直接再睡一次，否则可能重复换日。
func _resolve_sleep() -> void:
	var result: Dictionary = world.resolve_sleep(store)
	if result.ok:
		player.position = world.player_position
		if _view_error:
			_show_view_error()
			return
		_close_modal()
		message.text = "保存已确认，已进入第2天。"
	elif result.reason == &"not_committed":
		_dialog("save_error", "保存未完成，日期没有推进", "可以返回院子后重新休息。", "返回院子", "")
	else:
		_dialog("resolve_sleep", "仍无法确认保存状态", "请检查存储后再次检查，或返回存档菜单。", "重新检查", "返回存档菜单")


func _request_recovery(slot: String) -> void:
	_selected_slot = slot
	_slot_info = store.inspect_slot(slot)
	_dialog("restore", "恢复这个存档的备份？", "将回到上一次有效的睡觉记录。无法读取的原文件会保留。", "恢复并继续")


func _show_view_error() -> void:
	var text := "睡觉记录已保存。请重新读取这份存档恢复画面，当前暂停操作。" if not world.file_token.is_empty() else "画面暂时无法恢复，请返回存档菜单重新开始。当前没有保存进度。"
	_dialog("view_error", "画面暂时无法恢复", text, "重新读取存档", "返回存档菜单")


# 玩家确认后恢复备份；存档模块保留损坏原件，成功后走普通读档流程。
func _recover() -> void:
	var result: Dictionary = store.recover_backup(_selected_slot, _slot_info.token, _slot_info.backup.get("token", ""))
	if result.ok:
		_choose_continue(_selected_slot)
	elif result.get("uncertain", false):
		_recovery = {"commit":result.commit, "old_token":_slot_info.token}
		_dialog("resolve_restore", "恢复状态待确认", "请先检查这次恢复的结果，不会重复结算作物。", "重新检查", "返回存档菜单")
	else:
		_dialog("menu_error", "恢复未完成", "原文件和有效备份已保留，请检查存储后重试。", "返回存档菜单", "")


func _resolve_recovery() -> void:
	var result: Dictionary = store.resolve_commit(_selected_slot, _recovery.commit, _recovery.old_token)
	if result.ok:
		_choose_continue(_selected_slot)
	elif result.reason == &"not_committed":
		_dialog("menu_error", "恢复未完成", "原文件和备份已保留。", "返回存档菜单", "")


func _request_menu() -> void:
	if world != null and modal_kind == "":
		_dialog("return_menu", "返回存档菜单？", "当前没有自动保存。继续游戏将回到最近一次睡觉后的早晨；首次睡觉前的进度不会保留。", "返回存档菜单")


# 退出只做确认，不自动保存；正式进度以最近一次成功睡觉为准。
func _request_quit() -> void:
	if world == null and modal_kind == "menu":
		get_tree().quit()
	else:
		_dialog("quit", "退出游戏？", "当前没有自动保存。重启将回到最近一次成功睡觉后的早晨；首次睡觉前的进度不会保留。", "退出")


func _leave_world() -> void:
	if world != null and world.changed.is_connected(_refresh_world):
		world.changed.disconnect(_refresh_world)
	world = null
	_show_menu()


func _close_modal() -> void:
	modal_kind = ""
	_shade.hide()
	_set_input_enabled(world != null and world.can_act())
	grid._refresh_pointer()


# 弹窗同时禁用移动、选格、快捷栏；释放旧按键，防止关闭弹窗后继续走。
func _set_input_enabled(enabled: bool) -> void:
	enabled = enabled and not _view_error
	player.set_physics_process(enabled)
	player.velocity = Vector2.ZERO
	for action in ["move_left", "move_right", "move_up", "move_down", "sprint"]:
		Input.action_release(action)
	grid.set_process_unhandled_input(enabled)
	hotbar.set_process_unhandled_key_input(enabled)
	for button in hotbar.buttons:
		button.disabled = not enabled


# 同步角色的有效位置到逻辑世界；画面节点本身不直接写存档。
func _process(_delta: float) -> void:
	if world != null and modal_kind == "" and world.can_act() and ruleset.valid_position(player.global_position):
		world.player_position = player.global_position


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		_request_quit()


func _draw() -> void:
	draw_rect(ruleset.BED_RECT, Color(0.55, 0.54, 0.39))
	for x in range(886, 1000, 10):
		draw_line(Vector2(x, 288), Vector2(x, 343), Color(0.76, 0.75, 0.57), 2)
	draw_rect(Rect2(884, 288, 23, 52), Color(0.83, 0.81, 0.67))
	draw_string(ThemeDB.fallback_font, Vector2(870, 267), "竹床 · 走近点击休息", HORIZONTAL_ALIGNMENT_LEFT, -1, 18)
	draw_string(ThemeDB.fallback_font, Vector2(360, 247), "菜地 · 韭菜 / 胡萝卜", HORIZONTAL_ALIGNMENT_LEFT, -1, 18)
	if world != null:
		for pile in world.pickups.get_items(ruleset.MAP).values():
			draw_circle(pile.position, 10, Color(0.75, 0.61, 0.81))


func _exit_tree() -> void:
	if world != null and world.changed.is_connected(_refresh_world):
		world.changed.disconnect(_refresh_world)
