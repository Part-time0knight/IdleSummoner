class_name StatsConfig
extends Resource

## Таблица статов саммонера и правило цены P(n)=ceil(P(n-1)*J).

@export var stats: Array[StatUpgradeDef] = []
@export var pet_half_share: float = 0.5


func def_for(stat_id: StringName) -> StatUpgradeDef:
	for item in stats:
		if item != null and item.stat_id == stat_id:
			return item
	return null


func start_value(stat_id: StringName) -> float:
	var def := def_for(stat_id)
	if def == null:
		return 0.0
	return def.start_value


func growth_of(stat_id: StringName) -> float:
	var def := def_for(stat_id)
	if def == null:
		return 0.0
	return def.growth


func price_after_purchases(stat_id: StringName, purchases: int) -> int:
	var def := def_for(stat_id)
	if def == null:
		return 0
	var price := float(def.base_cost)
	for _i in purchases:
		price = ceil(price * def.cost_multiplier)
	return int(price)
