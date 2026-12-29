class_name CharismaBuySlotView
extends Control

## Слот покупки харизмы: монета и цена из DTO. Клик шлёт сигнал, цену не считает.

signal slot_pressed

var _panel: SlicedWindowView
var _coin: TextureRect
var _price: Label
var _hit: Button
var _slot_size: Vector2 = Vector2(80, 96)


func setup_slot(
	slot_size: Vector2,
	window_tex: Texture2D,
	window_margin: int,
	pixel_scale: int,
	coin_tex: Texture2D,
	coin_size: Vector2,
	font: Font,
	price_font_size: int
) -> void:
	_slot_size = slot_size
	custom_minimum_size = slot_size
	size = slot_size
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = false
	_panel = SlicedWindowView.new()
	_panel.position = Vector2.ZERO
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)
	_panel.setup_window(
		window_tex,
		pixel_scale,
		Vector4i(window_margin, window_margin, window_margin, window_margin),
		1.0
	)
	_panel.fit_to(slot_size)
	var inset := float(window_margin * maxi(1, pixel_scale))
	var price_h := maxf(16.0, float(price_font_size) + 4.0)
	var coin_drawn := coin_size
	var stack_h := coin_drawn.y + 2.0 + price_h
	var inner_h := maxf(8.0, slot_size.y - inset * 2.0)
	if stack_h > inner_h and coin_drawn.y > 8.0:
		var shrink := inner_h / stack_h
		coin_drawn = Vector2(maxf(8.0, coin_drawn.x * shrink), maxf(8.0, coin_drawn.y * shrink))
		stack_h = coin_drawn.y + 2.0 + price_h
	var stack_top := inset + maxf(0.0, (inner_h - stack_h) * 0.5)
	_coin = TextureRect.new()
	_coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coin.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_coin.texture = coin_tex
	_coin.size = coin_drawn
	_coin.position = Vector2((slot_size.x - coin_drawn.x) * 0.5, stack_top)
	add_child(_coin)
	_price = Label.new()
	_price.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_price.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_price.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if font != null:
		_price.add_theme_font_override("font", font)
		_price.add_theme_font_size_override("font_size", price_font_size)
	_price.add_theme_color_override("font_color", Color(0.95, 0.92, 0.82))
	_price.position = Vector2(inset, _coin.position.y + coin_drawn.y + 2.0)
	_price.size = Vector2(maxf(8.0, slot_size.x - inset * 2.0), price_h)
	add_child(_price)
	_hit = Button.new()
	_hit.flat = true
	_hit.focus_mode = Control.FOCUS_NONE
	_hit.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hit.mouse_filter = Control.MOUSE_FILTER_STOP
	var empty := StyleBoxEmpty.new()
	_hit.add_theme_stylebox_override("normal", empty)
	_hit.add_theme_stylebox_override("hover", empty)
	_hit.add_theme_stylebox_override("pressed", empty)
	_hit.add_theme_stylebox_override("disabled", empty)
	_hit.add_theme_stylebox_override("focus", empty)
	_hit.pressed.connect(_on_hit_pressed)
	add_child(_hit)


func apply_offer(price: int, can_afford: bool) -> void:
	if _price != null:
		_price.text = str(price)
		_price.add_theme_color_override(
			"font_color",
			Color(0.95, 0.92, 0.82) if can_afford else Color(0.55, 0.52, 0.48)
		)
	if _coin != null:
		_coin.modulate = Color.WHITE if can_afford else Color(0.7, 0.7, 0.7)
	if _hit != null:
		_hit.disabled = not can_afford
	modulate = Color.WHITE if can_afford else Color(0.82, 0.82, 0.82)


func _on_hit_pressed() -> void:
	slot_pressed.emit()
