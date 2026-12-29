class_name UiFactory
extends RefCounted

## Сборка контролов из HAS UI: 9-slice окон, шрифт, кнопки.

var ui: UiArtConfig
var font: Font


func setup(art: UiArtConfig) -> void:
	ui = art
	font = art.font


func panel(min_size: Vector2 = Vector2(200, 80)) -> PanelContainer:
	var panel_node := PanelContainer.new()
	panel_node.custom_minimum_size = min_size
	var style := StyleBoxTexture.new()
	style.texture = ui.window_texture
	style.texture_margin_left = ui.window_margin
	style.texture_margin_right = ui.window_margin
	style.texture_margin_top = ui.window_margin
	style.texture_margin_bottom = ui.window_margin
	panel_node.add_theme_stylebox_override("panel", style)
	return panel_node


func button(text: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(120, 36)
	if font != null:
		btn.add_theme_font_override("font", font)
		btn.add_theme_font_size_override("font_size", 16)
	var style := StyleBoxTexture.new()
	style.texture = ui.button_texture
	style.texture_margin_left = 6
	style.texture_margin_right = 6
	style.texture_margin_top = 6
	style.texture_margin_bottom = 6
	btn.add_theme_stylebox_override("normal", style)
	btn.add_theme_stylebox_override("hover", style)
	btn.add_theme_stylebox_override("pressed", style)
	btn.add_theme_color_override("font_color", Color(0.15, 0.08, 0.05))
	return btn


func label(text: String, size: int = 16) -> Label:
	var lab := Label.new()
	lab.text = text
	if font != null:
		lab.add_theme_font_override("font", font)
		lab.add_theme_font_size_override("font_size", size)
	lab.add_theme_color_override("font_color", Color(0.95, 0.9, 0.8))
	return lab


func dark_label(text: String, size: int = 16) -> Label:
	var lab := label(text, size)
	lab.add_theme_color_override("font_color", Color(0.18, 0.1, 0.06))
	return lab
