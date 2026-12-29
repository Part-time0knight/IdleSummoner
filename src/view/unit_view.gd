class_name UnitView
extends Node2D

## Тело представления юнита: спрайт, HP, атака на месте.

var unit_id: int = 0
var attack_style: StringName = &"melee"
var _sprite: Sprite2D
var _name_label: Label
var _hp_bar: ProgressBar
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


func setup_view(dto: UnitViewDto, font: Font, lunge_pixels: float) -> void:
	unit_id = dto.unit_id
	attack_style = dto.attack_style
	_flip = dto.side == GameIds.SIDE_ENEMY
	_lunge = lunge_pixels
	_home = Vector2.ZERO
	_sprite = Sprite2D.new()
	_sprite.centered = true
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.flip_h = _flip
	_sprite.scale = Vector2(dto.display_scale, dto.display_scale)
	add_child(_sprite)
	_name_label = Label.new()
	_name_label.position = Vector2(-48, -58)
	_name_label.add_theme_font_override("font", font)
	_name_label.add_theme_font_size_override("font_size", 12)
	add_child(_name_label)
	_hp_bar = ProgressBar.new()
	_hp_bar.position = Vector2(-32, 36)
	_hp_bar.size = Vector2(64, 8)
	_hp_bar.show_percentage = false
	_hp_bar.max_value = 1.0
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.12, 0.08, 0.08)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.75, 0.18, 0.16)
	_hp_bar.add_theme_stylebox_override("background", bg)
	_hp_bar.add_theme_stylebox_override("fill", fill)
	add_child(_hp_bar)
	apply_dto(dto)
	if dto.sheet != null:
		_idle = SpriteSheetSlicer.idle_frames(dto.sheet)
		_attack = SpriteSheetSlicer.attack_frames(dto.sheet)
		_death = SpriteSheetSlicer.death_frames(dto.sheet)
		_show_frame(_idle, 0)


func apply_dto(dto: UnitViewDto) -> void:
	_name_label.text = dto.display_name
	_hp_bar.max_value = maxf(1.0, dto.max_hp)
	_hp_bar.value = dto.hp
	modulate = Color.WHITE if dto.alive else Color(0.4, 0.4, 0.4, 0.7)
	if not dto.alive:
		_mode = &"death"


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
