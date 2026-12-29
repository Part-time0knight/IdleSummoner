class_name GoldService
extends RefCounted

## Золото боя: атака, вывод пета, победа над саммонером.

signal gold_changed(gold: int)

var _run: RunState
var _config: GoldConfig


func setup(run: RunState, config: GoldConfig) -> void:
	_run = run
	_config = config
	_run.gold_changed.connect(_on_gold_changed)


func current_gold() -> int:
	return _run.gold


func grant_attack() -> void:
	_run.add_gold(_config.gold_per_attack)


func grant_pet_down() -> void:
	_run.add_gold(_config.gold_per_pet_down)


func grant_summoner_win() -> void:
	_run.add_gold(_config.gold_per_summoner_win)


func can_afford(price: int) -> bool:
	return _run.gold >= price


func spend(price: int) -> bool:
	if not can_afford(price):
		return false
	_run.set_gold(_run.gold - price)
	return true


func _on_gold_changed(gold: int) -> void:
	gold_changed.emit(gold)
