class_name AbilityHandler
extends RefCounted

## Описанные способности идут по своей перезарядке. Пассивки без таймера.

var cooldowns: Dictionary = {}


func reset() -> void:
	cooldowns.clear()


func tick(delta: float) -> void:
	for key in cooldowns.keys():
		cooldowns[key] = maxf(0.0, float(cooldowns[key]) - delta)


func is_ready(ability_id: StringName) -> bool:
	return float(cooldowns.get(ability_id, 0.0)) <= 0.0


func start_cooldown(ability_id: StringName, seconds: float) -> void:
	cooldowns[ability_id] = seconds


func reduce_all(seconds: float) -> void:
	for key in cooldowns.keys():
		cooldowns[key] = maxf(0.0, float(cooldowns[key]) - seconds)
