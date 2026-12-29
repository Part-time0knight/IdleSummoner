class_name CheatPanelView
extends Control

## Отладочная панель: маленькая кнопка «Читы» справа снизу открывает кнопки читов.
## Весь блок снимается одним флагом enabled.

signal skip_pressed
signal to_room_10_pressed
signal death_pressed
signal merge_copies_pressed

const MODE_HIDDEN := &"hidden"
const MODE_COMBAT := &"combat"
const MODE_DOORS := &"doors"

var _factory: UiFactory
var _toggle: Button
var _combat_box: VBoxContainer
var _door_box: VBoxContainer
var _expanded: bool = false
var _mode: StringName = MODE_HIDDEN
var _viewport_size: Vector2 = Vector2(1280, 720)


func setup_panel(factory: UiFactory, viewport_size: Vector2) -> void:
	_factory = factory
	_viewport_size = viewport_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 20
	_toggle = _factory.compact_button("Читы", Vector2(88, 36))
	_toggle.pressed.connect(_on_toggle_pressed)
	add_child(_toggle)
	_combat_box = _make_box()
	_combat_box.add_child(_cheat_button("F8 скип боя", func() -> void: skip_pressed.emit()))
	_combat_box.add_child(_cheat_button("F9 к комнате 10", func() -> void: to_room_10_pressed.emit()))
	_combat_box.add_child(_cheat_button("F10 смерть", func() -> void: death_pressed.emit()))
	add_child(_combat_box)
	_door_box = _make_box()
	_door_box.add_child(_cheat_button("F7 три копии", func() -> void: merge_copies_pressed.emit()))
	add_child(_door_box)
	_apply_visibility()
	_place()


func set_mode(mode: StringName) -> void:
	_mode = mode
	if _mode == MODE_HIDDEN:
		_expanded = false
	_apply_visibility()
	_place()


func set_viewport_size(viewport_size: Vector2) -> void:
	_viewport_size = viewport_size
	_place()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_place()


func _make_box() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	box.add_theme_constant_override("separation", 6)
	box.visible = false
	return box


func _cheat_button(text: String, handler: Callable) -> Button:
	var btn := _factory.button(text)
	btn.custom_minimum_size = Vector2(248, 44)
	btn.pressed.connect(handler)
	return btn


func _on_toggle_pressed() -> void:
	_expanded = not _expanded
	_apply_visibility()
	_place()


func _apply_visibility() -> void:
	var cheats_here := _mode == MODE_COMBAT or _mode == MODE_DOORS
	visible = cheats_here
	if _toggle != null:
		_toggle.visible = cheats_here
	if _combat_box != null:
		_combat_box.visible = cheats_here and _expanded and _mode == MODE_COMBAT
	if _door_box != null:
		_door_box.visible = cheats_here and _expanded and _mode == MODE_DOORS


func _place() -> void:
	if _toggle == null:
		return
	var vp := size
	if vp.x <= 1.0 or vp.y <= 1.0:
		var parent_ctrl := get_parent() as Control
		if parent_ctrl != null and parent_ctrl.size.x > 1.0:
			vp = parent_ctrl.size
		else:
			vp = _viewport_size
	var toggle_size := Vector2(88, 36)
	_toggle.size = toggle_size
	_toggle.position = Vector2(vp.x - toggle_size.x - 16.0, vp.y - toggle_size.y - 16.0)
	_place_box(_combat_box, 3, vp)
	_place_box(_door_box, 1, vp)


func _place_box(box: VBoxContainer, rows: int, vp: Vector2) -> void:
	if box == null:
		return
	var min_size := box.get_combined_minimum_size()
	var box_size := Vector2(
		maxf(248.0, min_size.x),
		maxf(float(rows) * 44.0 + float(maxi(0, rows - 1)) * 6.0, min_size.y)
	)
	box.size = box_size
	box.position = Vector2(
		vp.x - box_size.x - 16.0,
		_toggle.position.y - box_size.y - 8.0
	)
