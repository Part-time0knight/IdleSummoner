class_name TeamSlotView
extends Control

## Квадратный слот: 9-slice sheet_window__8 в масштабе HUD, портрет, звёзды, «+» или стрелка.

signal slot_pressed(instance_id: int, is_summoner: bool, is_empty: bool)

var _instance_id: int = 0
var _occupied: bool = false
var _is_summoner: bool = false
var _is_empty: bool = false
var _panel: SlicedWindowView
var _icon: TextureRect
var _plus: TextureRect
var _stars: HBoxContainer
var _arrow: UpgradeArrowView
var _hit: Button
var _star_tex: Texture2D
var _slot_size: Vector2 = Vector2(96, 96)
var _star_size: Vector2 = Vector2(22, 22)
var _icon_base_y: float = 0.0


func setup_slot(
	slot_size: Vector2,
	window_tex: Texture2D,
	window_margin: int,
	pixel_scale: int,
	star_tex: Texture2D,
	star_size: Vector2,
	plus_tex: Texture2D,
	arrow_tex: Texture2D,
	arrow_size: Vector2,
	arrow_bob: float,
	arrow_period: float,
	icon_size: Vector2 = Vector2.ZERO,
	icon_y: float = NAN
) -> void:
	_slot_size = slot_size
	_star_tex = star_tex
	_star_size = star_size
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
	var star_band := star_size.y + 4.0
	var drawn_icon := icon_size
	if drawn_icon.x <= 0.0 or drawn_icon.y <= 0.0:
		drawn_icon = Vector2(
			maxf(8.0, slot_size.x - inset * 2.0),
			maxf(8.0, slot_size.y - inset - star_band)
		)
	_icon = TextureRect.new()
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.size = drawn_icon
	var drawn_icon_y := icon_y
	if is_nan(drawn_icon_y):
		drawn_icon_y = (slot_size.y - drawn_icon.y) * 0.5
	_icon.position = Vector2(
		(slot_size.x - drawn_icon.x) * 0.5,
		drawn_icon_y
	)
	_icon_base_y = drawn_icon_y
	add_child(_icon)
	var plus_px := 16.0 * float(maxi(1, pixel_scale))
	_plus = TextureRect.new()
	_plus.texture = plus_tex
	_plus.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plus.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_plus.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_plus.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_plus.size = Vector2(plus_px, plus_px)
	_plus.position = Vector2((slot_size.x - plus_px) * 0.5, (slot_size.y - plus_px) * 0.5)
	_plus.visible = false
	add_child(_plus)
	_stars = HBoxContainer.new()
	_stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stars.alignment = BoxContainer.ALIGNMENT_CENTER
	_stars.add_theme_constant_override("separation", 1)
	_stars.position = Vector2(2, slot_size.y - star_size.y - 4)
	_stars.size = Vector2(slot_size.x - 4, star_size.y)
	add_child(_stars)
	_arrow = UpgradeArrowView.new()
	_arrow.setup_arrow(arrow_tex, arrow_size, arrow_bob, arrow_period, true)
	_arrow.set_base_position(Vector2((slot_size.x - arrow_size.x) * 0.5, -arrow_size.y - 2.0))
	_arrow.visible = false
	_arrow.z_index = 3
	_arrow.pressed.connect(_on_hit_pressed)
	add_child(_arrow)
	_hit = Button.new()
	_hit.flat = true
	_hit.focus_mode = Control.FOCUS_NONE
	_hit.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hit.mouse_filter = Control.MOUSE_FILTER_STOP
	var empty := StyleBoxEmpty.new()
	_hit.add_theme_stylebox_override("normal", empty)
	_hit.add_theme_stylebox_override("hover", empty)
	_hit.add_theme_stylebox_override("pressed", empty)
	_hit.add_theme_stylebox_override("focus", empty)
	_hit.pressed.connect(_on_hit_pressed)
	add_child(_hit)


func apply_dto(dto: TeamSlotDto) -> void:
	_occupied = dto != null and dto.occupied
	_is_summoner = dto != null and dto.is_summoner
	_is_empty = dto != null and dto.show_plus
	_instance_id = dto.instance_id if dto != null else 0
	if _icon != null:
		_icon.texture = SpriteSheetSlicer.first_frame(dto.sheet) if _occupied and dto.sheet != null else null
		_icon.visible = _occupied
		_center_icon_in_slot()
	if _plus != null:
		_plus.visible = _is_empty
	_rebuild_stars(dto.star_count if _occupied and dto != null else 0)
	if _arrow != null:
		_arrow.visible = dto != null and dto.can_upgrade
	modulate = Color(1.15, 1.1, 0.85) if dto != null and dto.selected else Color.WHITE
	mouse_filter = Control.MOUSE_FILTER_STOP


func _center_icon_in_slot() -> void:
	if _icon == null:
		return
	_icon.position = Vector2(
		(_slot_size.x - _icon.size.x) * 0.5,
		_icon_base_y
	)
	if _icon.texture == null:
		return
	var bounds := SpriteSheetSlicer.opaque_bounds(_icon.texture)
	if bounds.size.x <= 0 or bounds.size.y <= 0:
		return
	var tex_size := Vector2(_icon.texture.get_width(), _icon.texture.get_height())
	if tex_size.x <= 0.0 or tex_size.y <= 0.0:
		return
	var fit := minf(_icon.size.x / tex_size.x, _icon.size.y / tex_size.y)
	var drawn := tex_size * fit
	var draw_off := (_icon.size - drawn) * 0.5
	var content_cx := _icon.position.x + draw_off.x + (float(bounds.position.x) + float(bounds.size.x) * 0.5) * fit
	var content_cy := _icon.position.y + draw_off.y + (float(bounds.position.y) + float(bounds.size.y) * 0.5) * fit
	_icon.position.x += _slot_size.x * 0.5 - content_cx
	_icon.position.y += _slot_size.y * 0.5 - content_cy


func _rebuild_stars(count: int) -> void:
	if _stars == null:
		return
	for child in _stars.get_children():
		_stars.remove_child(child)
		child.queue_free()
	var shown := clampi(count, 0, 3)
	for _i in shown:
		var star := TextureRect.new()
		star.texture = _star_tex
		star.custom_minimum_size = _star_size
		star.size = _star_size
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		star.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_stars.add_child(star)


func _on_hit_pressed() -> void:
	slot_pressed.emit(_instance_id, _is_summoner, _is_empty)
