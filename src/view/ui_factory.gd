class_name UiFactory
extends RefCounted

## Сборка контролов из HAS UI: 9-slice окон в масштабе HUD, шрифт, кнопки.

var ui: UiArtConfig
var font: Font


func setup(art: UiArtConfig) -> void:
	ui = art
	font = art.font


func pixel_scale() -> int:
	if ui == null:
		return 2
	return maxi(1, ui.ui_pixel_scale)


func panel(min_size: Vector2 = Vector2(200, 80)) -> PanelContainer:
	return _sliced_panel(ui.window_texture, ui.window_margin, min_size, 10)


func tooltip_panel(min_size: Vector2 = Vector2(200, 80)) -> PanelContainer:
	var texture := ui.tooltip_window_texture if ui.tooltip_window_texture != null else ui.window_texture
	var margin := ui.tooltip_window_margin if ui.tooltip_window_texture != null else ui.window_margin
	return _sliced_panel(texture, margin, min_size, 14)


func _sliced_panel(texture: Texture2D, margin: int, min_size: Vector2, content_margin: int) -> PanelContainer:
	var panel_node := PanelContainer.new()
	panel_node.custom_minimum_size = min_size
	panel_node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var empty := StyleBoxEmpty.new()
	empty.content_margin_left = content_margin
	empty.content_margin_right = content_margin
	empty.content_margin_top = content_margin
	empty.content_margin_bottom = content_margin
	panel_node.add_theme_stylebox_override("panel", empty)
	var bg := SlicedWindowView.new()
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_node.add_child(bg)
	bg.setup_window(
		texture,
		pixel_scale(),
		Vector4i(margin, margin, margin, margin),
		1.0
	)
	bg.fit_to(min_size)
	panel_node.resized.connect(func() -> void:
		_pin_panel_bg(panel_node, bg)
	)
	panel_node.ready.connect(func() -> void:
		_pin_panel_bg(panel_node, bg)
	)
	return panel_node


func _pin_panel_bg(panel_node: PanelContainer, bg: SlicedWindowView) -> void:
	if panel_node == null or bg == null:
		return
	bg.set_anchors_preset(Control.PRESET_TOP_LEFT)
	bg.position = Vector2.ZERO
	bg.size = panel_node.size
	bg.fit_to(panel_node.size)
	bg.call_deferred("fit_to", panel_node.size)


func sliced_plus_button() -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.custom_minimum_size = ui.upgrade_buy_size
	btn.size = ui.upgrade_buy_size
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn.clip_contents = false
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.focus_mode = Control.FOCUS_NONE
	var empty := StyleBoxEmpty.new()
	btn.add_theme_stylebox_override("normal", empty)
	btn.add_theme_stylebox_override("hover", empty)
	btn.add_theme_stylebox_override("pressed", empty)
	btn.add_theme_stylebox_override("disabled", empty)
	btn.add_theme_stylebox_override("focus", empty)
	_attach_button_bg(btn, ui.slot_window_texture, ui.slot_window_margin, ui.upgrade_buy_size)
	var plus := PlusMarkView.new()
	plus.name = "PlusMark"
	plus.setup_plus(font, ui.upgrade_plus_font_size)
	btn.add_child(plus)
	_place_plus_in_inner(btn, plus)
	btn.resized.connect(func() -> void:
		_place_plus_in_inner(btn, plus)
	)
	return btn


func plus_inner_center(btn_size: Vector2) -> Vector2:
	var inset := float(ui.slot_window_margin * pixel_scale())
	var inner := Vector2(
		maxf(1.0, btn_size.x - inset * 2.0),
		maxf(1.0, btn_size.y - inset * 2.0)
	)
	return Vector2(inset, inset) + inner * 0.5


func _place_plus_in_inner(btn: Button, plus: PlusMarkView) -> void:
	var inset := float(ui.slot_window_margin * pixel_scale())
	plus.position = Vector2(inset, inset)
	plus.size = Vector2(
		maxf(1.0, btn.size.x - inset * 2.0),
		maxf(1.0, btn.size.y - inset * 2.0)
	)
	var enabled := not btn.disabled
	plus.set_mark_color(
		Color(0.95, 0.92, 0.82) if enabled else Color(0.55, 0.52, 0.48)
	)


func button(text: String) -> Button:
	return _text_button(text, Vector2(180, 54), 24)


func compact_button(text: String, min_size: Vector2) -> Button:
	return _text_button(text, min_size, 16)


func _text_button(text: String, min_size: Vector2, font_size: int) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = min_size
	btn.size = min_size
	btn.clip_contents = true
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if font != null:
		btn.add_theme_font_override("font", font)
		btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color(0.15, 0.08, 0.05))
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.04, 0.02))
	btn.add_theme_color_override("font_pressed_color", Color(0.2, 0.1, 0.06))
	var empty := StyleBoxEmpty.new()
	btn.add_theme_stylebox_override("normal", empty)
	btn.add_theme_stylebox_override("hover", empty)
	btn.add_theme_stylebox_override("pressed", empty)
	btn.add_theme_stylebox_override("disabled", empty)
	btn.add_theme_stylebox_override("focus", empty)
	_attach_button_bg(btn, ui.button_texture, 6, min_size)
	return btn


func _attach_button_bg(btn: Button, texture: Texture2D, margin: int, min_size: Vector2) -> void:
	var bg := SlicedWindowView.new()
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.position = Vector2.ZERO
	bg.show_behind_parent = true
	btn.add_child(bg)
	bg.setup_window(
		texture,
		pixel_scale(),
		Vector4i(margin, margin, margin, margin),
		1.0
	)
	bg.fit_to(min_size)
	btn.resized.connect(func() -> void:
		bg.fit_to(btn.size)
	)


func label(text: String, size: int = 24) -> Label:
	var lab := Label.new()
	lab.text = text
	if font != null:
		lab.add_theme_font_override("font", font)
		lab.add_theme_font_size_override("font_size", size)
	lab.add_theme_color_override("font_color", Color(0.95, 0.9, 0.8))
	return lab


func dark_label(text: String, size: int = 24) -> Label:
	var lab := label(text, size)
	lab.add_theme_color_override("font_color", Color(0.18, 0.1, 0.06))
	return lab


func outlined_label(text: String, size: int = 16) -> Label:
	var lab := Label.new()
	lab.text = text
	if font != null:
		lab.add_theme_font_override("font", font)
		lab.add_theme_font_size_override("font_size", size)
	lab.add_theme_color_override("font_color", Color.BLACK)
	lab.add_theme_color_override("font_outline_color", Color.WHITE)
	lab.add_theme_constant_override("outline_size", 4)
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return lab
