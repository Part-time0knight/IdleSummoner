class_name HeroCatalog
extends Resource

@export var heroes: Array[HeroDef] = []


func by_id(hero_id: StringName) -> HeroDef:
	for hero in heroes:
		if hero != null and hero.id == hero_id:
			return hero
	return null
