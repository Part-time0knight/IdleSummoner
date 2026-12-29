class_name UnitView
extends Node2D

## Тело представления юнита: спрайт, HP, атака на месте.

signal unit_pressed(unit_id: int, pet_instance_id: int, is_summoner: bool)

var unit_id: int = 0
var pet_instance_id: int = 0
var is_summoner: bool = false
var attack_style: StringName = &"melee"
var _sprite: Sprite2D
var _name_label: Label
var _hp_bar: HpBarView
var _hit: Button
var _arrow: UpgradeArrowView
var _idle: Array[AtlasTexture] = []
var _attack: Array[AtlasTexture] = []
var _death: Array[AtlasTexture] = []
var _anim_time: float = 0.0
var _mode: StringName = &"idle"
var _frame: int = 0
var _flip: bool = false
var _home: Vector2 = Vector2.ZERO
var _lunge: float = 10.0
var _lunge_left: float = 0.0
var _player_clickable: bool = false
var _display_scale: float = 3.0
var _hp_bar_size: Vector2 = Vector2(72, 16)
var _hp_bar_gap: float = 2.0
var _name_width: float = 160.0
var _name_height: float = 22.0
var _name_gap: float = 2.0
var _arrow_gap: float = 0.0
var _arrow_size: Vector2 = Vector2(26, 22)


func setup_view(
	dto: UnitViewDto,
	font: Font,
	lunge_pixels: float,
	bar_bg: Texture2D,
	bar_fill: Texture2D,
	arrow_tex: Texture2D = null,
	arrow_size: Vector2 = Vector2(26, 22),
	arrow_bob: float = 4.0,
	arrow_period: float = 0.7,
	pixel_scale: int = 2,
	hp_bar_size: Vector2 = Vector2(72, 16),
	hp_bar_gap: float = 2.0,
	hp_bg_margins: Vector4i = Vector4i(5, 2, 5, 2),
	hp_fill_margins: Vector4i = Vector4i(4, 2, 4, 3),
	name_width: float = 160.0,
	name_height: float = 22.0,
	name_font_size: int = 18,
	name_gap: float = 2.0,
	arrow_gap: float = 0.0,
	interactive: bool = true
) -> void:
	unit_id = dto.unit_id
	pet_instance_id = dto.pet_instance_id
	is_summoner = dto.is_summoner
	attack_style = dto.attack_style
	_flip = dto.side == GameIds.SIDE_ENEMY
	_player_clickable = interactive and dto.side == GameIds.SIDE_PLAYER
	_lunge = lunge_pixels
	_home = Vector2.ZERO
	_display_scale = dto.display_scale
	_hp_bar_size = hp_bar_size
	_hp_bar_gap = hp_bar_gap
	_name_width = name_width
	_name_height = name_height
	_name_gap = name_gap
	_arrow_gap = arrow_gap
	_arrow_size = arrow_size
	_sprite = Sprite2D.new()
	_sprite.centered = true
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.flip_h = _flip
	_sprite.scale = Vector2(dto.display_scale, dto.display_scale)
	add_child(_sprite)
	_name_label = Label.new()
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_name_label.size = Vector2(name_width, name_height)
	_name_label.add_theme_font_override("font", font)
	_name_label.add_theme_font_size_override("font_size", name_font_size)
	add_child(_name_label)
	_hp_bar = HpBarView.new()
	_hp_bar.setup_bar(
		bar_bg,
		bar_fill,
		hp_bar_size,
		font,
		false,
		pixel_scale,
		hp_bg_margins,
		hp_fill_margins
	)
	add_child(_hp_bar)
	if _player_clickable:
		_hit = Button.new()
		_hit.flat = true
		_hit.focus_mode = Control.FOCUS_NONE
		_hit.position = Vector2(-36, -52)
		_hit.size = Vector2(72, 120)
		_hit.mouse_filter = Control.MOUSE_FILTER_STOP
		var empty := StyleBoxEmpty.new()
		_hit.add_theme_stylebox_override("normal", empty)
		_hit.add_theme_stylebox_override("hover", empty)
		_hit.add_theme_stylebox_override("pressed", empty)
		_hit.add_theme_stylebox_override("focus", empty)
		_hit.pressed.connect(_on_hit_pressed)
		add_child(_hit)
		_arrow = UpgradeArrowView.new()
		_arrow.setup_arrow(arrow_tex, arrow_size, arrow_bob, arrow_period, true)
		_arrow.visible = false
		_arrow.z_index = 4
		_arrow.pressed.connect(_on_hit_pressed)
		add_child(_arrow)
	apply_dto(dto)
	if dto.sheet != null:
		_idle = SpriteSheetSlicer.idle_frames(dto.sheet)
		_attack = SpriteSheetSlicer.attack_frames(dto.sheet)
		_death = SpriteSheetSlicer.death_frames(dto.sheet)
		_show_frame(_idle, 0)
	_layout_overlays()


func apply_dto(dto: UnitViewDto) -> void:
	pet_instance_id = dto.pet_instance_id
	is_summoner = dto.is_summoner
	_name_label.text = dto.display_name
	_hp_bar.show_hp(dto.hp, dto.max_hp)
	modulate = Color.WHITE if dto.alive else Color(0.4, 0.4, 0.4, 0.7)
	if _arrow != null:
		_arrow.visible = dto.can_upgrade and dto.alive
	if not dto.alive:
		_mode = &"death"
	elif _mode == &"death":
		_mode = &"idle"
		_frame = 0
		_anim_time = 0.0
		_show_frame(_idle, 0)


func _on_hit_pressed() -> void:
	if not _player_clickable:
		return
	unit_pressed.emit(unit_id, pet_instance_id, is_summoner)


func play_attack() -> void:
	if _mode == &"death":
		return
	_mode = &"attack"
	_frame = 0
	_anim_time = 0.0
	if attack_style == &"melee":
		_lunge_left = 0.12
		modulate = Color(1.3, 1.2, 0.9)


func muzzle_global() -> Vector2:
	return global_position


func _process(delta: float) -> void:
	_anim_time += delta
	if _lunge_left > 0.0:
		_lunge_left -= delta
		var dir := -1.0 if _flip else 1.0
		_sprite.position.x = dir * _lunge * clampf(_lunge_left / 0.12, 0.0, 1.0)
		if _lunge_left <= 0.0:
			_sprite.position.x = 0.0
			if _mode != &"death":
				modulate = Color.WHITE
	var frames := _idle
	var step := 0.18
	if _mode == &"attack":
		frames = _attack if not _attack.is_empty() else _idle
		step = 0.08
	elif _mode == &"death":
		frames = _death if not _death.is_empty() else _idle
		step = 0.12
	if frames.is_empty():
		return
	if _anim_time >= step:
		_anim_time = 0.0
		_frame += 1
		if _mode == &"attack" and _frame >= frames.size():
			_mode = &"idle"
			_frame = 0
			frames = _idle
		elif _mode == &"death":
			_frame = mini(_frame, frames.size() - 1)
		else:
			_frame %= frames.size()
		_show_frame(frames, _frame)


func _show_frame(frames: Array[AtlasTexture], index: int) -> void:
	if frames.is_empty():
		return
	_sprite.texture = frames[clampi(index, 0, frames.size() - 1)]


func _layout_overlays() -> void:
	if _sprite == null:
		return
	var tex: Texture2D = _idle[0] if not _idle.is_empty() else _sprite.texture
	var cell := Vector2(32, 32)
	if tex != null:
		cell = Vector2(tex.get_width(), tex.get_height())
	var bounds := SpriteSheetSlicer.opaque_bounds(tex)
	var head_px := 0.0
	var feet_px := cell.y
	if bounds.size.y > 0:
		head_px = float(bounds.position.y)
		feet_px = float(bounds.position.y + bounds.size.y)
	var head_y := (-cell.y * 0.5 + head_px) * _display_scale
	var feet_y := (-cell.y * 0.5 + feet_px) * _display_scale
	if _name_label != null:
		_name_label.size = Vector2(_name_width, _name_height)
		_name_label.position = Vector2(-_name_width * 0.5, head_y - _name_gap - _name_height)
	if _arrow != null:
		var name_top := head_y - _name_gap - _name_height
		_arrow.set_base_position(Vector2(-_arrow_size.x * 0.5, name_top - _arrow_gap - _arrow_size.y))
	if _hp_bar != null:
		_hp_bar.position = Vector2(-_hp_bar_size.x * 0.5, feet_y + _hp_bar_gap)
