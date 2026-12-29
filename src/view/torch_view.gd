class_name TorchView
extends Sprite2D

## Анимированный предмет на клетке арены: факел или флаг. Кадры и шаг приходят из конфига.

var _frames: Array[Texture2D] = []
var _step: float = 0.12
var _time: float = 0.0
var _frame: int = 0


func setup_torch(frames: Array[Texture2D], step: float, cell: Vector2i, tile_size: Vector2i) -> void:
	_frames = frames
	_step = maxf(0.04, step)
	centered = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	position = Vector2(cell.x * tile_size.x, cell.y * tile_size.y)
	_frame = 0
	_time = 0.0
	if _frames.is_empty():
		return
	_frame = randi() % _frames.size()
	_time = randf() * _step
	texture = _frames[_frame]


func _process(delta: float) -> void:
	if _frames.size() <= 1:
		return
	_time += delta
	if _time < _step:
		return
	_time = 0.0
	_frame = (_frame + 1) % _frames.size()
	texture = _frames[_frame]
