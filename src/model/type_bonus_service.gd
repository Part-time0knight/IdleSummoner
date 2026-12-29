class_name TypeBonusService
extends RefCounted

## Бонусы типов по уникальным видам на поле плюс мастер ГГ.

var _run: RunState
var _catalog: GameCatalog
var _rules: OpenRules


func setup(run: RunState, catalog: GameCatalog) -> void:
	_run = run
	_catalog = catalog
	_rules = catalog.open_rules


func unique_count(creature_type: StringName, field_species: Array[StringName]) -> int:
	var seen: Dictionary = {}
	for species_id in field_species:
		var pet := _catalog.pets.by_id(species_id)
		if pet != null and pet.creature_type == creature_type:
			seen[species_id] = true
	return seen.size()


func bonus_levels(field_species: Array[StringName], hero: HeroDef) -> Dictionary:
	var familiars := unique_count(GameIds.TYPE_FAMILIAR, field_species)
	var fairies := unique_count(GameIds.TYPE_FAIRY, field_species)
	var humans := unique_count(GameIds.TYPE_HUMAN, field_species)
	if hero != null:
		if hero.master_type == GameIds.TYPE_FAMILIAR:
			familiars += 1
		elif hero.master_type == GameIds.TYPE_FAIRY:
			fairies += 1
		elif hero.master_type == GameIds.TYPE_HUMAN:
			humans += 1
	var companion := familiars
	var nature := fairies
	var unity := int(floor(float(humans) / 2.0))
	if unity > 0:
		if companion > nature:
			companion += unity
		elif nature > companion:
			nature += unity
		else:
			# prototype: ничья — Спутник, затем Хаос природы
			companion += unity
	return {
		"companion": companion,
		"nature_chaos": nature,
		"unity": unity,
		"familiars": familiars,
		"fairies": fairies,
		"humans": humans,
	}


func player_field_species() -> Array[StringName]:
	var ids: Array[StringName] = []
	for pet in _run.field_pets():
		ids.append(pet.species_id)
	return ids


func player_bonuses() -> Dictionary:
	return bonus_levels(player_field_species(), _run.hero_def())


func companion_multiplier(levels: Dictionary) -> float:
	return 1.0 + _rules.companion_damage_per_level * float(levels.get("companion", 0))


func nature_multiplier(levels: Dictionary) -> float:
	return 1.0 + _rules.nature_chaos_magic_per_level * float(levels.get("nature_chaos", 0))
