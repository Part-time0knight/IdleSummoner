class_name TypeBonusBarView
extends Control

## Полоса бонусов типа со скруглёнными углами: 9-slice рамка и заливки, подписи из DTO.

signal bar_pressed

var _bg: Texture2D
var _fill_fairy: Texture2D
var _fill_familiar: Texture2D
var _fill_human: Texture2D
var _font: Font
var _pixel_scale: int = 2
var _frame_margins := Vector4i(3, 2, 3, 2)
var _fill_margins := Vector4i(3, 2, 3, 3)
var _fairy: int = 0
var _familiar: int = 0
var _human: int = 0
var _art: Control
var _fill_root: Control
var _frame: NinePatchRect
var _label_root: Control
var _shown_fairy: int = -1
var _shown_familiar: int = -1
var _shown_human: int = -1


func setup_bar(
	bg: Texture2D,
	fill_fairy: Texture2D,
	fill_familiar: Texture2D,
	fill_human: Texture2D,
	bar_size: Vector2,
	font: Font,
	pixel_scale: int,
	frame_margins: Vector4i,
	fill_margins: Vector4i
) -> void:
	_bg = bg
	_fill_fairy = fill_fairy
	_fill_familiar = fill_familiar
	_fill_human = fill_human
	_font = font
	_pixel_scale = maxi(1, pixel_scale)
	_frame_margins = frame_margins
	_fill_margins = fill_margins
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size = bar_size
	size = bar_size
	_ensure_nodes()
	_rebuild_frame()
	_shown_fairy = -1
	show_levels(0, 0, 0)


func show_levels(fairy: int, familiar: int, human: int) -> void:
	_fairy = maxi(0, fairy)
	_familiar = maxi(0, familiar)
	_human = maxi(0, human)
	if _fairy == _shown_fairy and _familiar == _shown_familiar and _human == _shown_human:
		return
	_shown_fairy = _fairy
	_shown_familiar = _familiar
	_shown_human = _human
	_rebuild_fills_and_labels()


func _gui_input(event: InputEvent) -> void:
	var tap := false
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		tap = mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventScreenTouch:
		tap = (event as InputEventScreenTouch).pressed
	if tap:
		bar_pressed.emit()
		accept_event()


func _ensure_nodes() -> void:
	if _art == null:
		_art = Control.new()
		_art.mouse_filter = Control.MOUSE_FILTER_PASS
		_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(_art)
	if _fill_root == null:
		_fill_root = Control.new()
		_fill_root.mouse_filter = Control.MOUSE_FILTER_PASS
		_fill_root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_art.add_child(_fill_root)
	if _frame == null:
		_frame = NinePatchRect.new()
		_frame.mouse_filter = Control.MOUSE_FILTER_PASS
		_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_art.add_child(_frame)
	if _label_root == null:
		_label_root = Control.new()
		_label_root.mouse_filter = Control.MOUSE_FILTER_PASS
		_label_root.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(_label_root)


func _native_width() -> float:
	return maxf(1.0, floorf(size.x / float(_pixel_scale)))


func _native_art_height() -> float:
	return maxf(1.0, floorf(size.y / float(_pixel_scale)))


func _native_size() -> Vector2:
	return Vector2(_native_width(), _native_art_height())


func _rebuild_frame() -> void:
	var native := _native_size()
	var art_h := native.y * float(_pixel_scale)
	_art.position = Vector2(0.0, floorf((size.y - art_h) * 0.5))
	_art.scale = Vector2(_pixel_scale, _pixel_scale)
	_art.size = native
	_fill_root.position = Vector2.ZERO
	_fill_root.size = native
	_apply_nine_patch(_frame, _bg, _frame_margins)
	_frame.position = Vector2.ZERO
	_frame.scale = Vector2.ONE
	_frame.size = native


func _rebuild_fills_and_labels() -> void:
	_clear(_fill_root)
	_clear(_label_root)
	var total := _fairy + _familiar + _human
	if total <= 0:
		return
	var runs: Array[Dictionary] = []
	if _fairy > 0:
		runs.append({"count": _fairy, "fill": _fill_fairy, "name": GameIds.type_display_name(GameIds.TYPE_FAIRY)})
	if _familiar > 0:
		runs.append({"count": _familiar, "fill": _fill_familiar, "name": GameIds.type_display_name(GameIds.TYPE_FAMILIAR)})
	if _human > 0:
		runs.append({"count": _human, "fill": _fill_human, "name": GameIds.type_display_name(GameIds.TYPE_HUMAN)})
	var native := _native_size()
	var native_w := int(native.x)
	var native_h := int(native.y)
	var cursor := 0
	var taken := 0
	for i in runs.size():
		var run: Dictionary = runs[i]
		taken += int(run["count"])
		var next_x := native_w if i == runs.size() - 1 else int(round(float(native_w) * float(taken) / float(total)))
		var width := maxi(1, next_x - cursor)
		_add_fill_segment(cursor, width, native_w, native_h, run["fill"] as Texture2D)
		_add_label(cursor * _pixel_scale, width * _pixel_scale, int(size.y), "%s %d" % [String(run["name"]), int(run["count"])])
		cursor = next_x


func _add_fill_segment(x: int, width: int, native_w: int, native_h: int, fill: Texture2D) -> void:
	if fill == null:
		return
	var clip := Control.new()
	clip.mouse_filter = Control.MOUSE_FILTER_PASS
	clip.clip_contents = true
	clip.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip.position = Vector2(x, 0)
	clip.size = Vector2(width, native_h)
	_fill_root.add_child(clip)
	var patch := NinePatchRect.new()
	patch.mouse_filter = Control.MOUSE_FILTER_PASS
	patch.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_apply_nine_patch(patch, fill, _fill_margins)
	patch.scale = Vector2.ONE
	patch.size = Vector2(native_w, native_h)
	patch.position = Vector2(-x, 0)
	clip.add_child(patch)


func _add_label(x: int, width: int, bar_h: int, text: String) -> void:
	var lab := Label.new()
	lab.text = text
	lab.mouse_filter = Control.MOUSE_FILTER_PASS
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lab.position = Vector2(x, 0)
	lab.size = Vector2(width, bar_h)
	if _font != null:
		lab.add_theme_font_override("font", _font)
		lab.add_theme_font_size_override("font_size", 12)
	lab.add_theme_constant_override("outline_size", 3)
	lab.add_theme_color_override("font_color", Color.BLACK)
	lab.add_theme_color_override("font_outline_color", Color.WHITE)
	_label_root.add_child(lab)


func _apply_nine_patch(patch: NinePatchRect, tex: Texture2D, margins: Vector4i) -> void:
	patch.texture = tex
	patch.draw_center = true
	patch.patch_margin_left = margins.x
	patch.patch_margin_top = margins.y
	patch.patch_margin_right = margins.z
	patch.patch_margin_bottom = margins.w
	patch.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE
	patch.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_STRETCH


func _clear(node: Node) -> void:
	if node == null:
		return
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()
