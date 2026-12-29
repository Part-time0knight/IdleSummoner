class_name HpBarView
extends Control

## Полоска HP из ассетов Bar 24×8. Native-пиксели спрайта, затем целочисленный pixel scale.

var _value_label: Label
var _pixel_scale: int = 2
var _bg: Texture2D
var _fill: Texture2D
var _art: Control
var _bg_patch: NinePatchRect
var _fill_clip: Control
var _fill_patch: NinePatchRect
var _ratio: float = 1.0
var _bg_margins := Vector4i(2, 3, 2, 3)
var _fill_margins := Vector4i(2, 2, 2, 3)


func setup_bar(
	bg: Texture2D,
	fill: Texture2D,
	bar_size: Vector2,
	font: Font = null,
	show_value: bool = false,
	pixel_scale: int = 2,
	bg_margins: Vector4i = Vector4i(2, 3, 2, 3),
	fill_margins: Vector4i = Vector4i(2, 2, 2, 3)
) -> void:
	_bg = bg
	_fill = fill
	_pixel_scale = maxi(1, pixel_scale)
	_bg_margins = bg_margins
	_fill_margins = fill_margins
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size = bar_size
	size = bar_size
	_ensure_nodes()
	_sync_art()
	if show_value:
		_ensure_value_label(font)
	show_hp(1.0, 1.0)


func show_hp(hp: float, max_hp: float, value_text: String = "") -> void:
	var safe_max := maxf(1.0, max_hp)
	_ratio = clampf(hp / safe_max, 0.0, 1.0)
	_sync_fill()
	if _value_label != null:
		_value_label.text = value_text


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_sync_art()


func _ensure_nodes() -> void:
	if _art == null:
		_art = Control.new()
		_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(_art)
	if _bg_patch == null:
		_bg_patch = NinePatchRect.new()
		_bg_patch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_bg_patch.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_art.add_child(_bg_patch)
	if _fill_clip == null:
		_fill_clip = Control.new()
		_fill_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_fill_clip.clip_contents = true
		_fill_clip.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_art.add_child(_fill_clip)
	if _fill_patch == null:
		_fill_patch = NinePatchRect.new()
		_fill_patch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_fill_patch.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_fill_clip.add_child(_fill_patch)


func _native_width() -> float:
	return maxf(1.0, floorf(size.x / float(_pixel_scale)))


func _native_art_height() -> float:
	var tex_h := 8.0
	if _bg != null:
		tex_h = float(_bg.get_height())
	elif _fill != null:
		tex_h = float(_fill.get_height())
	var widget_h := floorf(size.y / float(_pixel_scale))
	return maxf(1.0, maxf(tex_h, widget_h))


func _native_art_size() -> Vector2:
	return Vector2(_native_width(), _native_art_height())


func _sync_art() -> void:
	if _art == null:
		return
	var native := _native_art_size()
	var art_h := native.y * float(_pixel_scale)
	_art.position = Vector2(0.0, floorf((size.y - art_h) * 0.5))
	_art.scale = Vector2(_pixel_scale, _pixel_scale)
	_art.size = native
	_apply_nine_patch(_bg_patch, _bg, _bg_margins)
	_bg_patch.position = Vector2.ZERO
	_bg_patch.size = native
	_apply_nine_patch(_fill_patch, _fill, _fill_margins)
	_fill_patch.position = Vector2.ZERO
	_fill_patch.size = native
	_sync_fill()


func _sync_fill() -> void:
	if _fill_clip == null:
		return
	var native := _native_art_size()
	_fill_clip.position = Vector2.ZERO
	_fill_clip.size = Vector2(maxf(0.0, native.x * _ratio), native.y)


func _apply_nine_patch(patch: NinePatchRect, tex: Texture2D, margins: Vector4i) -> void:
	if patch == null:
		return
	patch.texture = tex
	patch.draw_center = true
	patch.patch_margin_left = margins.x
	patch.patch_margin_top = margins.y
	patch.patch_margin_right = margins.z
	patch.patch_margin_bottom = margins.w
	patch.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE
	patch.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_STRETCH
	patch.custom_minimum_size = Vector2.ZERO


func _ensure_value_label(font: Font) -> void:
	if _value_label != null:
		return
	_value_label = Label.new()
	_value_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_value_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if font != null:
		_value_label.add_theme_font_override("font", font)
		_value_label.add_theme_font_size_override("font_size", 16)
	_value_label.add_theme_color_override("font_color", Color.WHITE)
	_value_label.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.03))
	_value_label.add_theme_constant_override("outline_size", 4)
	add_child(_value_label)
