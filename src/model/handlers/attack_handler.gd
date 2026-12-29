class_name AttackHandler
extends RefCounted

## Темп обычных атак: скорость атаки = число атак в секунду.

var cooldown: float = 0.0
var cycle_index: int = 0


func reset() -> void:
	cooldown = 0.0
	cycle_index = 0


func tick(delta: float, attack_speed: float) -> bool:
	cooldown -= delta
	if cooldown > 0.0:
		return false
	var speed := maxf(0.05, attack_speed)
	cooldown = 1.0 / speed
	return true


func next_basic_index(count: int) -> int:
	if count <= 0:
		return 0
	var index := cycle_index % count
	cycle_index += 1
	return index


func reset_cooldown() -> void:
	cooldown = 0.0
