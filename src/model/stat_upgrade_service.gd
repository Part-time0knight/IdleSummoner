class_name StatUpgradeService
extends RefCounted

## Прокачка ГГ и пета: цена из конфига, шаг роста из конфига.

signal upgraded(target_id: int, stat_id: StringName)

var _run: RunState
var _gold: GoldService
var _stats: StatsConfig
var _catalog: GameCatalog


func setup(run: RunState, gold: GoldService, catalog: GameCatalog) -> void:
	_run = run
	_gold = gold
	_catalog = catalog
	_stats = catalog.stats


func summoner_stats() -> StatBlock:
	var block := StatBlock.new()
	block.attack = _summoner_value(GameIds.STAT_ATTACK)
	block.defense = _summoner_value(GameIds.STAT_DEFENSE)
	block.attack_speed = _summoner_value(GameIds.STAT_ATTACK_SPEED)
	block.max_hp = _summoner_value(GameIds.STAT_HP)
	block.magic = _summoner_value(GameIds.STAT_MAGIC)
	block.crit_chance = _summoner_value(GameIds.STAT_CRIT_CHANCE)
	block.crit_mult = _summoner_value(GameIds.STAT_CRIT_MULT)
	block.charisma = int(round(_summoner_value(GameIds.STAT_CHARISMA)))
	return block


func pet_stats(pet: PetInstance) -> StatBlock:
	var own := pet_own_stats(pet)
	var bonus := pet_summoner_bonus(pet)
	var block := StatBlock.new()
	block.attack = own.attack + bonus.attack
	block.defense = own.defense + bonus.defense
	block.attack_speed = own.attack_speed + bonus.attack_speed
	block.max_hp = own.max_hp + bonus.max_hp
	block.magic = own.magic + bonus.magic
	block.crit_chance = own.crit_chance + bonus.crit_chance
	block.crit_mult = own.crit_mult + bonus.crit_mult
	block.charisma = 0
	return block


func pet_own_stats(pet: PetInstance) -> StatBlock:
	var species := _catalog.pets.by_id(pet.species_id)
	var rarity := _catalog.rarity_block(species.rarity if species else GameIds.RARITY_COMMON)
	var block := StatBlock.new()
	block.attack = _pet_own(rarity.attack, pet, GameIds.STAT_ATTACK)
	block.defense = _pet_own(rarity.defense, pet, GameIds.STAT_DEFENSE)
	block.attack_speed = _pet_own(rarity.attack_speed, pet, GameIds.STAT_ATTACK_SPEED)
	block.max_hp = _pet_own(rarity.hp, pet, GameIds.STAT_HP)
	block.magic = _pet_own(rarity.magic, pet, GameIds.STAT_MAGIC)
	block.crit_chance = _pet_own(rarity.crit_chance, pet, GameIds.STAT_CRIT_CHANCE)
	var own_mult_bonus := float(pet.upgrade_count(GameIds.STAT_CRIT_MULT)) * _stats.growth_of(GameIds.STAT_CRIT_MULT)
	block.crit_mult = rarity.crit_mult + own_mult_bonus
	block.charisma = 0
	return block


func pet_summoner_bonus(pet: PetInstance) -> StatBlock:
	var summoner := summoner_stats()
	var share := _stats.pet_half_share
	var block := StatBlock.new()
	block.attack = summoner.attack * share
	block.defense = summoner.defense * share
	block.attack_speed = summoner.attack_speed * share
	block.max_hp = summoner.max_hp * share
	block.magic = summoner.magic * share
	block.crit_chance = summoner.crit_chance * share
	block.crit_mult = (summoner.crit_mult - 1.0) * share
	block.charisma = 0
	if pet == null:
		return block
	return block


func enemy_summoner_stats(room_number: int, is_boss: bool, rules: OpenRules) -> StatBlock:
	var block := StatBlock.new()
	var steps := maxi(0, (room_number - 1) * rules.difficulty_upgrade_per_room)
	if is_boss:
		steps += rules.boss_extra_upgrades
	block.attack = _stats.start_value(GameIds.STAT_ATTACK) + _stats.growth_of(GameIds.STAT_ATTACK) * float(steps)
	block.defense = _stats.start_value(GameIds.STAT_DEFENSE)
	block.attack_speed = _stats.start_value(GameIds.STAT_ATTACK_SPEED)
	block.max_hp = _stats.start_value(GameIds.STAT_HP) + _stats.growth_of(GameIds.STAT_HP) * float(steps)
	block.magic = _stats.start_value(GameIds.STAT_MAGIC)
	block.crit_chance = _stats.start_value(GameIds.STAT_CRIT_CHANCE)
	block.crit_mult = _stats.start_value(GameIds.STAT_CRIT_MULT)
	block.charisma = rules.enemy_charisma
	if room_number == 1:
		block.attack *= rules.room1_enemy_stat_scale
		block.max_hp *= rules.room1_enemy_stat_scale
		block.defense *= rules.room1_enemy_stat_scale
	return block


func enemy_pet_stats(species_id: StringName, summoner: StatBlock, room_number: int, rules: OpenRules) -> StatBlock:
	var species := _catalog.pets.by_id(species_id)
	var rarity := _catalog.rarity_block(species.rarity if species else GameIds.RARITY_COMMON)
	var share := _stats.pet_half_share
	var block := StatBlock.new()
	block.attack = rarity.attack + summoner.attack * share
	block.defense = rarity.defense + summoner.defense * share
	block.attack_speed = rarity.attack_speed + summoner.attack_speed * share
	block.max_hp = rarity.hp + summoner.max_hp * share
	block.magic = rarity.magic + summoner.magic * share
	block.crit_chance = rarity.crit_chance + summoner.crit_chance * share
	block.crit_mult = rarity.crit_mult + (summoner.crit_mult - 1.0) * share
	if room_number == 1:
		block.attack *= rules.room1_enemy_stat_scale
		block.max_hp *= rules.room1_enemy_stat_scale
	return block


func price_for_summoner(stat_id: StringName) -> int:
	return _stats.price_after_purchases(stat_id, _run.summoner_upgrade_count(stat_id))


func price_for_pet(pet: PetInstance, stat_id: StringName) -> int:
	return _stats.price_after_purchases(stat_id, pet.upgrade_count(stat_id))


func summoner_has_affordable_upgrade() -> bool:
	for stat_id in GameIds.all_upgrade_stats(true):
		if _gold.can_afford(price_for_summoner(stat_id)):
			return true
	return false


func pet_has_affordable_upgrade(pet: PetInstance) -> bool:
	if pet == null:
		return false
	for stat_id in GameIds.all_upgrade_stats(false):
		if _gold.can_afford(price_for_pet(pet, stat_id)):
			return true
	return false


func try_upgrade_summoner(stat_id: StringName) -> bool:
	var price := price_for_summoner(stat_id)
	if not _gold.spend(price):
		return false
	_run.add_summoner_upgrade(stat_id)
	upgraded.emit(0, stat_id)
	return true


func try_upgrade_pet(instance_id: int, stat_id: StringName) -> bool:
	if stat_id == GameIds.STAT_CHARISMA:
		return false
	var pet := _run.pet_by_id(instance_id)
	if pet == null:
		return false
	var price := price_for_pet(pet, stat_id)
	if not _gold.spend(price):
		return false
	pet.add_upgrade(stat_id)
	_run.stats_changed.emit()
	upgraded.emit(instance_id, stat_id)
	return true


func _summoner_value(stat_id: StringName) -> float:
	return _stats.start_value(stat_id) + _stats.growth_of(stat_id) * float(_run.summoner_upgrade_count(stat_id))


func _pet_own(base: float, pet: PetInstance, stat_id: StringName) -> float:
	return base + _stats.growth_of(stat_id) * float(pet.upgrade_count(stat_id))
