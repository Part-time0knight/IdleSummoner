class_name ProjectileView
extends Node2D

## Визуальный снаряд: летит от атакующего к цели. Урон уже посчитан моделью.

var _sprite: Sprite2D
var _frames: Array[AtlasTexture] = []
var _from: Vector2 = Vector2.ZERO
var _to: Vector2 = Vector2.ZERO
var _speed: float = 420.0
var _travelled: float = 0.0
var _distance: float = 1.0
var _anim_time: float = 0.0
var _frame: int = 0


func setup_projectile(frames: Array[AtlasTexture], from_pos: Vector2, to_pos: Vector2, scale_value: float, speed: float) -> void:
	_frames = frames
	_from = from_pos
	_to = to_pos
	_speed = maxf(40.0, speed)
	_distance = maxf(1.0, from_pos.distance_to(to_pos))
	position = from_pos
	_sprite = Sprite2D.new()
	_sprite.centered = true
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.scale = Vector2(scale_value, scale_value)
	_sprite.flip_h = to_pos.x < from_pos.x
	add_child(_sprite)
	if not _frames.is_empty():
		_sprite.texture = _frames[0]
	look_at(to_pos)


func _process(delta: float) -> void:
	_travelled += _speed * delta
	var t := clampf(_travelled / _distance, 0.0, 1.0)
	position = _from.lerp(_to, t)
	_anim_time += delta
	if _anim_time >= 0.06 and not _frames.is_empty():
		_anim_time = 0.0
		_frame = (_frame + 1) % _frames.size()
		_sprite.texture = _frames[_frame]
	if t >= 1.0:
		queue_free()
