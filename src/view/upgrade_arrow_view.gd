class_name UpgradeArrowView
extends Control

## Золотая стрелка доступной прокачки. Качается вверх-вниз, пока видна.

signal pressed

var _icon: TextureRect
var _hit: Button
var _base: Vector2 = Vector2.ZERO
var _time: float = 0.0
var _bob: float = 4.0
var _period: float = 0.7
var _interactive: bool = false


func setup_arrow(
	texture: Texture2D,
	arrow_size: Vector2,
	bob: float,
	period: float,
	interactive: bool = false
) -> void:
	_interactive = interactive
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size = arrow_size
	size = arrow_size
	_bob = bob
	_period = maxf(0.2, period)
	_icon = TextureRect.new()
	_icon.texture = texture
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_icon)
	if _interactive:
		_hit = Button.new()
		_hit.flat = true
		_hit.focus_mode = Control.FOCUS_NONE
		_hit.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hit.set_anchors_preset(Control.PRESET_FULL_RECT)
		var empty := StyleBoxEmpty.new()
		_hit.add_theme_stylebox_override("normal", empty)
		_hit.add_theme_stylebox_override("hover", empty)
		_hit.add_theme_stylebox_override("pressed", empty)
		_hit.add_theme_stylebox_override("focus", empty)
		_hit.pressed.connect(_on_hit_pressed)
		add_child(_hit)
	_sync_mouse()
	set_process(true)


func set_base_position(pos: Vector2) -> void:
	_base = pos
	position = _base


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		_sync_mouse()


func _sync_mouse() -> void:
	var catch := _interactive and is_visible_in_tree()
	mouse_filter = Control.MOUSE_FILTER_STOP if catch else Control.MOUSE_FILTER_IGNORE
	if _hit != null:
		_hit.mouse_filter = Control.MOUSE_FILTER_STOP if catch else Control.MOUSE_FILTER_IGNORE
		_hit.disabled = not catch


func _on_hit_pressed() -> void:
	if not _interactive or not is_visible_in_tree():
		return
	pressed.emit()


func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	var wave := sin(_time * TAU / _period)
	position = _base + Vector2(0.0, wave * _bob)
