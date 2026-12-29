class_name PlusMarkView
extends Control

## «+» кнопки покупки: глиф центрируется в пустой внутренней зоне рамки.

var _font: Font
var _font_size: int = 24
var _color: Color = Color(0.95, 0.92, 0.82)


func setup_plus(font: Font, font_size: int) -> void:
	_font = font
	_font_size = maxi(1, font_size)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()


func set_mark_color(color: Color) -> void:
	_color = color
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	if _font == null:
		return
	var inner_center := size * 0.5
	var baseline := _baseline_for_plus(inner_center)
	_font.draw_char(get_canvas_item(), baseline, "+".unicode_at(0), _font_size, _color)


func _baseline_for_plus(inner_center: Vector2) -> Vector2:
	var glyph := _plus_glyph_rect()
	if glyph.size.x > 0.0 and glyph.size.y > 0.0:
		var glyph_center := glyph.position + glyph.size * 0.5
		return (inner_center - glyph_center).round()
	var ascent := _font.get_ascent(_font_size)
	var descent := _font.get_descent(_font_size)
	var text_size := _font.get_string_size("+", HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size)
	return Vector2(
		inner_center.x - text_size.x * 0.5,
		inner_center.y - (ascent + descent) * 0.5 + ascent
	).round()


func _plus_glyph_rect() -> Rect2:
	var ts := TextServerManager.get_primary_interface()
	if ts == null or _font == null:
		return Rect2()
	var rids := _font.get_rids()
	if rids.is_empty():
		return Rect2()
	var rid: RID = rids[0]
	var glyph := ts.font_get_glyph_index(rid, _font_size, "+".unicode_at(0), 0)
	var glyph_size := Vector2i(_font_size, 0)
	var offset := ts.font_get_glyph_offset(rid, glyph_size, glyph)
	var size_px := ts.font_get_glyph_size(rid, glyph_size, glyph)
	return Rect2(offset, size_px)
