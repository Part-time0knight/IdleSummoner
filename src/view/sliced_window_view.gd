class_name SlicedWindowView
extends Control

## 9-slice окно: native-пиксели, затем целочисленный scale HUD.
## Заливка и рамка рисуются отдельно, чтобы рамка оставалась непрозрачной.

var _pixel_scale: int = 2
var _margins := Vector4i(6, 6, 6, 6)
var _fill_alpha: float = 1.0
var _texture: Texture2D
var _art: Control
var _fill: NinePatchRect
var _frame: NinePatchRect


func setup_window(
	texture: Texture2D,
	pixel_scale: int,
	margins: Vector4i,
	fill_alpha: float = 1.0
) -> void:
	_texture = texture
	_pixel_scale = maxi(1, pixel_scale)
	_margins = margins
	_fill_alpha = clampf(fill_alpha, 0.0, 1.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = true
	_ensure_nodes()
	_apply_patches()
	_sync_art()


func fit_to(pixel_size: Vector2) -> void:
	custom_minimum_size = Vector2.ZERO
	size = pixel_size
	_sync_art()


func set_fill_alpha(fill_alpha: float) -> void:
	_fill_alpha = clampf(fill_alpha, 0.0, 1.0)
	_apply_patches()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED or what == NOTIFICATION_ENTER_TREE:
		_sync_art()


func _get_minimum_size() -> Vector2:
	return Vector2.ZERO


func _ensure_nodes() -> void:
	if _art == null:
		_art = Control.new()
		_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(_art)
	if _fill == null:
		_fill = NinePatchRect.new()
		_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_fill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_art.add_child(_fill)
	if _frame == null:
		_frame = NinePatchRect.new()
		_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_art.add_child(_frame)


func _apply_patches() -> void:
	if _fill == null or _frame == null:
		return
	_apply_nine_patch(_fill, true)
	_fill.modulate = Color(1, 1, 1, _fill_alpha)
	_apply_nine_patch(_frame, false)
	_frame.modulate = Color.WHITE
	_frame.visible = _fill_alpha < 0.999


func _apply_nine_patch(patch: NinePatchRect, draw_center: bool) -> void:
	patch.texture = _texture
	patch.draw_center = draw_center
	patch.patch_margin_left = _margins.x
	patch.patch_margin_top = _margins.y
	patch.patch_margin_right = _margins.z
	patch.patch_margin_bottom = _margins.w
	patch.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE
	patch.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_TILE
	patch.custom_minimum_size = Vector2.ZERO


func _native_size() -> Vector2:
	return Vector2(
		maxf(1.0, floorf(size.x / float(_pixel_scale))),
		maxf(1.0, floorf(size.y / float(_pixel_scale)))
	)


func _sync_art() -> void:
	if _art == null:
		return
	var native := _native_size()
	_art.position = Vector2.ZERO
	_art.scale = Vector2(_pixel_scale, _pixel_scale)
	_art.size = native
	if _fill != null:
		_fill.position = Vector2.ZERO
		_fill.size = native
	if _frame != null:
		_frame.position = Vector2.ZERO
		_frame.size = native
