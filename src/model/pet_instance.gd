class_name PetInstance
extends RefCounted

## Экземпляр пета в забеге: вид, ранг, своя прокачка, поле или свита.

var instance_id: int = 0
var species_id: StringName = &""
var rank: int = 1
var on_field: bool = true
var ignores_charisma: bool = false
var upgrade_counts: Dictionary = {}


func unlocked_ability_count() -> int:
	return clampi(rank, 1, 3)


func upgrade_count(stat_id: StringName) -> int:
	return int(upgrade_counts.get(stat_id, 0))


func add_upgrade(stat_id: StringName) -> void:
	upgrade_counts[stat_id] = upgrade_count(stat_id) + 1
