class_name CreatureTestService
extends RefCounted

## Собирает пару для теста существа и гоняет CombatService.tick.
## Манекен не действует; при 0 HP хиты манекена восстанавливаются без appear.

signal pair_changed
signal units_changed
signal unit_attacked(attacker_id: int, target_id: int, ability_id: StringName, damage: float, crit: bool)

const MODE_IDLE := &"idle"
const MODE_COMBAT := &"combat"

var catalog: GameCatalog
var combat: CombatService
var selected_id: StringName = &""
var mode: StringName = MODE_IDLE
var tested: UnitFacade
var dummy: UnitFacade


func setup(game_catalog: GameCatalog) -> void:
	catalog = game_catalog
	combat = CombatService.new()
	combat.setup_test(catalog)
	combat.unit_attacked.connect(_on_attacked)
	var options := option_ids()
	if not options.is_empty():
		selected_id = options[0]
	rebuild()


func option_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	if catalog != null and catalog.pets != null:
		for pet in catalog.pets.pets:
			if pet != null:
				ids.append(pet.id)
	if catalog != null and catalog.heroes != null:
		for hero in catalog.heroes.heroes:
			if hero != null:
				ids.append(hero.id)
	return ids


func option_names() -> PackedStringArray:
	var names: PackedStringArray = []
	for option_id in option_ids():
		names.append(_display_name(option_id))
	return names


func selected_index() -> int:
	var ids := option_ids()
	for i in ids.size():
		if ids[i] == selected_id:
			return i
	return 0


func select_unit(option_id: StringName) -> void:
	if option_id == selected_id:
		return
	if not (option_id in option_ids()):
		return
	selected_id = option_id
	rebuild()


func set_mode(next_mode: StringName) -> void:
	if next_mode != MODE_IDLE and next_mode != MODE_COMBAT:
		return
	if next_mode == mode:
		return
	mode = next_mode
	rebuild()


func tick(delta: float) -> void:
	if mode != MODE_COMBAT or combat == null:
		return
	combat.tick(delta)
	_restore_dummy_if_downed()


func rebuild() -> void:
	if combat == null or catalog == null:
		return
	combat.stop()
	tested = _make_tested()
	dummy = _make_dummy()
	if dummy != null:
		dummy.inert = true
		if not dummy.downed.is_connected(_on_dummy_downed):
			dummy.downed.connect(_on_dummy_downed)
	combat.start_test_pair(tested, dummy)
	if mode != MODE_COMBAT:
		combat.stop()
	pair_changed.emit()
	units_changed.emit()


func _on_attacked(attacker_id: int, target_id: int, ability_id: StringName, damage: float, crit: bool) -> void:
	unit_attacked.emit(attacker_id, target_id, ability_id, damage, crit)
	units_changed.emit()


func _on_dummy_downed(_unit_id: int) -> void:
	_restore_dummy_if_downed()


func _restore_dummy_if_downed() -> void:
	if dummy == null or dummy.alive:
		return
	dummy.restore_combat()
	units_changed.emit()


func _make_tested() -> UnitFacade:
	var hero := catalog.heroes.by_id(selected_id) if catalog.heroes != null else null
	if hero != null:
		return _make_hero(hero)
	var species := catalog.pets.by_id(selected_id) if catalog.pets != null else null
	if species == null:
		return null
	return _make_pet(species, GameIds.SIDE_PLAYER, false)


func _make_hero(hero: HeroDef) -> UnitFacade:
	var unit := UnitFacade.new()
	unit.setup_unit(0, GameIds.SIDE_PLAYER, hero.display_name, _summoner_start_stats(), true, true)
	unit.species_id = hero.id
	unit.hero_def = hero
	unit.rank = catalog.open_rules.creature_test_unit_rank
	unit.appear_left = catalog.open_rules.appear_seconds
	return unit


func _make_dummy() -> UnitFacade:
	var dummy_id := catalog.open_rules.creature_test_dummy_id
	var species := catalog.pets.by_id(dummy_id)
	if species == null:
		return null
	return _make_pet(species, GameIds.SIDE_ENEMY, true)


func _make_pet(species: PetDef, side: StringName, inert: bool) -> UnitFacade:
	var unit := UnitFacade.new()
	unit.setup_unit(0, side, species.display_name, _own_rarity_stats(species), false, false)
	unit.species_id = species.id
	unit.rank = catalog.open_rules.creature_test_unit_rank
	unit.abilities = species.abilities
	unit.appear_left = catalog.open_rules.appear_seconds
	unit.inert = inert
	return unit


func _own_rarity_stats(species: PetDef) -> StatBlock:
	var rarity := catalog.rarity_block(species.rarity if species != null else GameIds.RARITY_COMMON)
	var block := StatBlock.new()
	block.attack = rarity.attack
	block.defense = rarity.defense
	block.attack_speed = rarity.attack_speed
	block.max_hp = rarity.hp
	block.magic = rarity.magic
	block.crit_chance = rarity.crit_chance
	block.crit_mult = rarity.crit_mult
	block.charisma = 0
	return block


func _summoner_start_stats() -> StatBlock:
	var stats := catalog.stats
	var block := StatBlock.new()
	block.attack = stats.start_value(GameIds.STAT_ATTACK)
	block.defense = stats.start_value(GameIds.STAT_DEFENSE)
	block.attack_speed = stats.start_value(GameIds.STAT_ATTACK_SPEED)
	block.max_hp = stats.start_value(GameIds.STAT_HP)
	block.magic = stats.start_value(GameIds.STAT_MAGIC)
	block.crit_chance = stats.start_value(GameIds.STAT_CRIT_CHANCE)
	block.crit_mult = stats.start_value(GameIds.STAT_CRIT_MULT)
	block.charisma = int(round(stats.start_value(GameIds.STAT_CHARISMA)))
	return block


func _display_name(option_id: StringName) -> String:
	var hero := catalog.heroes.by_id(option_id) if catalog.heroes != null else null
	if hero != null:
		return hero.display_name
	var species := catalog.pets.by_id(option_id) if catalog.pets != null else null
	if species != null:
		return species.display_name
	return String(option_id)
