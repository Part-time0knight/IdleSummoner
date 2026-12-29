class_name DamageHandler
extends RefCounted

## Защита вычитается из урона. Если защита >= урона, урон 0.

var armor_ignore: float = 0.0
var incoming_reduction: float = 0.0
var damage_block: bool = false


func apply(raw_damage: float, defense: float) -> float:
	if damage_block:
		damage_block = false
		return 0.0
	var effective_defense := defense * (1.0 - clampf(armor_ignore, 0.0, 1.0))
	var reduced := raw_damage
	if effective_defense >= reduced:
		reduced = 0.0
	else:
		reduced -= effective_defense
	reduced *= (1.0 - clampf(incoming_reduction, 0.0, 0.95))
	return maxf(0.0, reduced)
