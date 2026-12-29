class_name StatUpgradeDef
extends Resource

## Старт, базовая цена, рост шага и множитель J для одного стата.

@export var stat_id: StringName = &""
@export var start_value: float = 0.0
@export var base_cost: int = 1
@export var growth: float = 0.0
@export var cost_multiplier: float = 1.5
@export var summoner_only: bool = false
