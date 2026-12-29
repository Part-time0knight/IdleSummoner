class_name GoldHudView
extends Control

## HUD золота: анимированная монета и число из ViewModel. Тряска только на доход.

var _icon: TextureRect
var _amount: Label
var _frames: Array[Texture2D] = []
var _step: float = 0.12
var _time: float = 0.0
var _frame: int = 0
var _icon_rest: Vector2 = Vector2.ZERO
var _amount_rest: Vector2 = Vector2(54, 8)
var _shake_left: float = 0.0
var _shake_span: float = 0.22


func setup_gold(frames: Array[Texture2D], step: float, font: Font, pixel_scale: int = 2) -> void:
	_frames = frames
	_step = maxf(0.04, step)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(180, 48)
	size = custom_minimum_size
	var icon_px := 16.0 * float(maxi(1, pixel_scale))
	_amount_rest = Vector2(icon_px + 6.0, 8.0)
	_icon = TextureRect.new()
	_icon.position = _icon_rest
	_icon.custom_minimum_size = Vector2(icon_px, icon_px)
	_icon.size = Vector2(icon_px, icon_px)
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_icon)
	_amount = Label.new()
	_amount.position = _amount_rest
	_amount.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if font != null:
		_amount.add_theme_font_override("font", font)
		_amount.add_theme_font_size_override("font_size", 30)
	_amount.add_theme_color_override("font_color", Color(0.95, 0.9, 0.8))
	_amount.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_amount)
	_show_frame(0)
	set_amount("0", false)


func set_amount(text: String, income: bool) -> void:
	if _amount != null:
		_amount.text = text
	if income:
		_shake_left = _shake_span


func _process(delta: float) -> void:
	_tick_coin(delta)
	_tick_shake(delta)


func _tick_coin(delta: float) -> void:
	if _frames.size() <= 1:
		return
	_time += delta
	if _time < _step:
		return
	_time = 0.0
	_frame = (_frame + 1) % _frames.size()
	_show_frame(_frame)


func _tick_shake(delta: float) -> void:
	if _icon == null or _amount == null:
		return
	if _shake_left <= 0.0:
		_icon.position = _icon_rest
		_amount.position = _amount_rest
		return
	_shake_left = maxf(0.0, _shake_left - delta)
	var falloff := _shake_left / _shake_span
	var jitter := Vector2(randf_range(-4.0, 4.0), randf_range(-3.0, 3.0)) * falloff
	_icon.position = _icon_rest + jitter
	_amount.position = _amount_rest + jitter


func _show_frame(index: int) -> void:
	if _icon == null or _frames.is_empty():
		return
	_icon.texture = _frames[clampi(index, 0, _frames.size() - 1)]
