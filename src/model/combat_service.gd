class_name CombatService
extends RefCounted

## Автобой в реальном времени. Цель случайная; саммонер не цель, пока живы петы.

signal combat_started
signal combat_won
signal combat_lost
signal unit_spawned(unit: UnitFacade)
signal unit_attacked(attacker_id: int, target_id: int, ability_id: StringName, damage: float, crit: bool)

var _run: RunState
var _catalog: GameCatalog
var _rules: OpenRules
var _gold: GoldService
var _upgrades: StatUpgradeService
var _bonuses: TypeBonusService
var _rng := RandomNumberGenerator.new()
var units: Array[UnitFacade] = []
var active: bool = false
var _next_unit_id: int = 1
var _player_summoner: UnitFacade
var _enemy_summoner: UnitFacade
var _summoner_gold_given: bool = false
var _test_mode: bool = false


func setup(run: RunState, catalog: GameCatalog, gold: GoldService, upgrades: StatUpgradeService, bonuses: TypeBonusService) -> void:
	_run = run
	_catalog = catalog
	_rules = catalog.open_rules
	_gold = gold
	_upgrades = upgrades
	_bonuses = bonuses
	_test_mode = false
	_rng.randomize()


func setup_test(catalog: GameCatalog) -> void:
	_run = null
	_catalog = catalog
	_rules = catalog.open_rules
	_gold = null
	_upgrades = null
	_bonuses = null
	_test_mode = true
	_rng.randomize()


func start_test_pair(player: UnitFacade, dummy: UnitFacade) -> void:
	units.clear()
	_next_unit_id = 1
	active = true
	_summoner_gold_given = false
	_player_summoner = player if player != null and player.is_player_hero else null
	_enemy_summoner = null
	if player != null:
		player.unit_id = _take_id()
		units.append(player)
		unit_spawned.emit(player)
	if dummy != null:
		dummy.unit_id = _take_id()
		units.append(dummy)
		unit_spawned.emit(dummy)
	_refresh_passives()
	combat_started.emit()


func is_active() -> bool:
	return active


func all_units() -> Array[UnitFacade]:
	return units


func start_fight(room: RoomData) -> void:
	units.clear()
	_next_unit_id = 1
	active = true
	_summoner_gold_given = false
	_spawn_player_team()
	_spawn_enemy_team(room)
	_refresh_passives()
	combat_started.emit()


func stop() -> void:
	active = false


func debug_force_win() -> void:
	if not active:
		return
	for unit in units:
		if unit.side == GameIds.SIDE_ENEMY and unit.alive:
			unit.apply_true_damage(unit.hp + 1.0)
	_check_end()


func debug_force_lose() -> void:
	if not active or _player_summoner == null:
		return
	for unit in units:
		if unit.side == GameIds.SIDE_PLAYER and not unit.is_summoner and unit.alive:
			unit.apply_true_damage(unit.hp + 1.0)
	_player_summoner.apply_true_damage(_player_summoner.hp + 1.0)
	_check_end()


func tick(delta: float) -> void:
	if not active:
		return
	if not _test_mode:
		_refresh_live_stats()
	_refresh_passives()
	for unit in units:
		unit.tick_status(delta)
		unit.attack_handler.cooldown -= delta
	for unit in units:
		if not unit.can_act():
			continue
		_try_actives(unit)
		_try_basic(unit)
	_check_end()


func _spawn_player_team() -> void:
	var hero := _run.hero_def()
	var summoner := UnitFacade.new()
	summoner.setup_unit(_take_id(), GameIds.SIDE_PLAYER, hero.display_name, _upgrades.summoner_stats(), true, true)
	summoner.species_id = hero.id
	summoner.hero_def = hero
	summoner.appear_left = _rules.appear_seconds
	summoner.rank = 3
	units.append(summoner)
	_player_summoner = summoner
	unit_spawned.emit(summoner)
	for pet in _run.field_pets():
		_spawn_player_pet(pet)


func _spawn_player_pet(pet: PetInstance) -> void:
	var species := _catalog.pets.by_id(pet.species_id)
	var unit := UnitFacade.new()
	unit.setup_unit(_take_id(), GameIds.SIDE_PLAYER, species.display_name, _upgrades.pet_stats(pet), false, false)
	unit.species_id = pet.species_id
	unit.pet_instance_id = pet.instance_id
	unit.rank = pet.rank
	unit.abilities = species.abilities
	unit.appear_left = _rules.appear_seconds
	units.append(unit)
	unit_spawned.emit(unit)


func _spawn_enemy_team(room: RoomData) -> void:
	var summoner_stats := _upgrades.enemy_summoner_stats(room.room_number, room.is_boss, _rules)
	var species := _catalog.pets.by_id(room.enemy_summoner_species)
	var summoner := UnitFacade.new()
	var title := "Саммонер"
	if species != null:
		title = species.display_name
	summoner.setup_unit(_take_id(), GameIds.SIDE_ENEMY, title, summoner_stats, true, false)
	summoner.species_id = room.enemy_summoner_species
	summoner.rank = 3
	if species != null:
		summoner.abilities = species.abilities
	summoner.appear_left = _rules.appear_seconds
	units.append(summoner)
	_enemy_summoner = summoner
	unit_spawned.emit(summoner)
	for species_id in room.enemy_pet_species:
		var pet_species := _catalog.pets.by_id(species_id)
		if pet_species == null:
			continue
		var pet := UnitFacade.new()
		pet.setup_unit(
			_take_id(),
			GameIds.SIDE_ENEMY,
			pet_species.display_name,
			_upgrades.enemy_pet_stats(pet_species.id, summoner_stats, room.room_number, _rules),
			false,
			false
		)
		pet.species_id = pet_species.id
		pet.rank = 1
		pet.abilities = pet_species.abilities
		pet.appear_left = _rules.appear_seconds
		units.append(pet)
		unit_spawned.emit(pet)


func _refresh_live_stats() -> void:
	if _player_summoner != null and _player_summoner.alive:
		_player_summoner.refresh_stats(_upgrades.summoner_stats())
	for unit in units:
		if unit.side != GameIds.SIDE_PLAYER or unit.is_summoner or not unit.alive:
			continue
		var pet := _run.pet_by_id(unit.pet_instance_id)
		if pet != null:
			unit.refresh_stats(_upgrades.pet_stats(pet))


func _refresh_passives() -> void:
	for side in [GameIds.SIDE_PLAYER, GameIds.SIDE_ENEMY]:
		var allies := _alive_of(side)
		var formation_count := 0
		for unit in allies:
			if unit.has_passive(&"formation"):
				formation_count = allies.size()
		for unit in allies:
			unit.formation_allies = formation_count
			unit.damage_handler.incoming_reduction = _rules.treant_iron_bark_reduction if unit.has_passive(&"iron_bark") else 0.0
			unit.damage_handler.armor_ignore = _rules.swash_armor_ignore if unit.has_passive(&"armor_ignore") else 0.0


func _try_basic(unit: UnitFacade) -> void:
	if unit.attack_handler.cooldown > 0.0:
		return
	if unit.skip_next_attack:
		unit.skip_next_attack = false
		unit.attack_handler.cooldown = 1.0 / unit.current_attack_speed()
		return
	var basics := unit.basic_abilities()
	if basics.is_empty():
		return
	var ability := basics[unit.attack_handler.next_basic_index(basics.size())]
	unit.attack_handler.cooldown = 1.0 / unit.current_attack_speed()
	_perform_attack(unit, ability, false)
	if unit.is_player_hero and unit.hero_def != null and unit.hero_def.extra_attack_per_familiar:
		var familiars := 0
		if not _test_mode and _bonuses != null:
			familiars = int(_bonuses.player_bonuses().get("familiars", 0))
		var chance := _rules.fox_extra_attack_chance_per_familiar * float(familiars)
		if _rng.randf() < chance:
			_perform_attack(unit, ability, false)
	if unit.has_passive(&"judgment") and ability.id == &"swash_lunge" and _rng.randf() < _rules.swash_judgment_chance:
		unit.attack_handler.reset_cooldown()
		_perform_attack(unit, ability, false)
	if unit.has_passive(&"kitsune_reset") and _rng.randf() < _rules.kitsune_reset_chance:
		unit.attack_handler.reset_cooldown()


func _try_actives(unit: UnitFacade) -> void:
	for ability in unit.active_abilities():
		if not unit.ability_handler.is_ready(ability.id):
			continue
		unit.ability_handler.start_cooldown(ability.id, _rules.described_ability_cooldown)
		_perform_active(unit, ability)


func _perform_active(unit: UnitFacade, ability: PetAbilityDef) -> void:
	match ability.effect_id:
		&"stun":
			var target := _pick_target(unit)
			if target != null:
				target.stun_left = _rules.pixie_stun_seconds
				_grant_attack_gold(unit)
				unit_attacked.emit(unit.unit_id, target.unit_id, ability.id, 0.0, false)
		&"charm":
			var charm_target := _pick_target(unit)
			if charm_target != null:
				charm_target.charm_next = true
				_grant_attack_gold(unit)
				unit_attacked.emit(unit.unit_id, charm_target.unit_id, ability.id, 0.0, false)
		&"auto_miss":
			var miss_target := _pick_target(unit)
			if miss_target != null:
				miss_target.auto_miss_next = true
				_grant_attack_gold(unit)
				unit_attacked.emit(unit.unit_id, miss_target.unit_id, ability.id, 0.0, false)
		&"griffin_slow":
			for enemy in _enemies_of(unit):
				enemy.attack_speed_mod = 1.0 - _rules.griffin_as_slow
				enemy.griffin_slow_uses = _rules.griffin_slow_ability_uses
			_grant_attack_gold(unit)
		&"refresh_one":
			var allies := _alive_of(unit.side)
			if not allies.is_empty():
				var ally := allies[_rng.randi() % allies.size()]
				ally.ability_handler.reduce_all(1.0)
				ally.attack_handler.cooldown = maxf(0.0, ally.attack_handler.cooldown - 1.0)
		&"refresh_all":
			for ally in _alive_of(unit.side):
				ally.ability_handler.reduce_all(1.0)
				ally.attack_handler.cooldown = maxf(0.0, ally.attack_handler.cooldown - 1.0)
		&"nymph_song":
			for ally in _alive_of(unit.side):
				ally.song_bonus = _rules.nymph_song_damage_bonus
				ally.song_left = _rules.described_ability_cooldown
		&"aimed_shot":
			_perform_attack(unit, ability, false, 1.0 + _rules.archer_aimed_bonus)
			if unit.has_passive(&"double_shot") and _rng.randf() < _rules.archer_double_chance:
				_perform_attack(unit, ability, false, 1.0 + _rules.archer_aimed_bonus)
		&"aoe_attack":
			_perform_aoe(unit, ability)
		_:
			_perform_attack(unit, ability, false)


func _perform_attack(unit: UnitFacade, ability: PetAbilityDef, _is_extra: bool, damage_scale: float = 1.0) -> void:
	if unit.auto_miss_next:
		unit.auto_miss_next = false
		unit_attacked.emit(unit.unit_id, 0, ability.id, 0.0, false)
		return
	var target := _pick_target(unit)
	if unit.charm_next:
		unit.charm_next = false
		target = _pick_ally_target(unit)
	if target == null:
		return
	target = _maybe_redirect(unit, target)
	_maybe_mage_shield(target)
	_maybe_nymph_slow(unit, target)
	var raw := _compute_raw(unit, ability, target, damage_scale)
	var crit := false
	if ability.can_crit and _rng.randf() * 100.0 < unit.stats.crit_chance:
		raw *= unit.stats.crit_mult
		crit = true
	if unit.has_passive(&"seasons"):
		unit.hit_counter += 1
		if unit.hit_counter % _rules.seasons_every_n_hits == 0:
			raw = _rules.seasons_exact_damage
	var dealt := target.apply_damage(raw)
	_after_hit(unit, target, dealt)
	_grant_attack_gold(unit)
	unit.attacked.emit(unit.unit_id, target.unit_id, ability.id, dealt, crit)
	unit_attacked.emit(unit.unit_id, target.unit_id, ability.id, dealt, crit)
	if unit.has_passive(&"pierce") and ability.id == &"pike_hit" and _rng.randf() < _rules.pikeman_pierce_chance:
		var extra := _pick_target_except(unit, target)
		if extra != null:
			var extra_dealt := extra.apply_damage(raw)
			_after_hit(unit, extra, extra_dealt)
			unit_attacked.emit(unit.unit_id, extra.unit_id, ability.id, extra_dealt, crit)
	if unit.has_passive(&"double_shot") and ability.kind == GameIds.ABILITY_BASIC and _rng.randf() < _rules.archer_double_chance:
		var again := target if target.alive else _pick_target(unit)
		if again != null:
			var second := again.apply_damage(raw)
			_after_hit(unit, again, second)
			unit_attacked.emit(unit.unit_id, again.unit_id, ability.id, second, crit)
	if unit.is_player_hero and unit.hero_def != null and unit.hero_def.entangle_on_attack:
		if _rng.randf() < _rules.khiara_entangle_chance:
			target.skip_next_attack = true
	_consume_griffin_slow(unit)


func _perform_aoe(unit: UnitFacade, ability: PetAbilityDef) -> void:
	var targets := _valid_targets(unit)
	if targets.is_empty():
		return
	_grant_attack_gold(unit)
	for target in targets:
		var raw := _compute_raw(unit, ability, target, 1.0)
		var crit := false
		if ability.can_crit and _rng.randf() * 100.0 < unit.stats.crit_chance:
			raw *= unit.stats.crit_mult
			crit = true
		var dealt := target.apply_damage(raw)
		_after_hit(unit, target, dealt)
		unit_attacked.emit(unit.unit_id, target.unit_id, ability.id, dealt, crit)


func _compute_raw(unit: UnitFacade, ability: PetAbilityDef, target: UnitFacade, damage_scale: float) -> float:
	var raw := unit.stats.magic if ability.uses_magic else unit.stats.attack
	raw *= damage_scale
	if not _test_mode:
		var bonuses := _side_bonuses(unit.side)
		if ability.uses_magic:
			raw *= _bonuses.nature_multiplier(bonuses)
		if unit.is_player_hero:
			raw *= _bonuses.companion_multiplier(bonuses)
	if unit.formation_allies > 0:
		raw *= 1.0 + _rules.pikeman_formation_per_ally * float(unit.formation_allies)
	if unit.song_bonus > 0.0:
		raw *= 1.0 + unit.song_bonus
	if unit.has_passive(&"rend"):
		var stacks := int(unit.rend_by_target.get(target.unit_id, 0))
		raw *= 1.0 + minf(_rules.bear_rend_bonus_cap, _rules.bear_rend_bonus_per_hit * float(stacks))
	return raw


func _after_hit(attacker: UnitFacade, target: UnitFacade, _dealt: float) -> void:
	if attacker.has_passive(&"rend"):
		var stacks := int(attacker.rend_by_target.get(target.unit_id, 0))
		attacker.rend_by_target[target.unit_id] = stacks + 1
	if _test_mode or _gold == null:
		return
	if not target.alive:
		if target.side == GameIds.SIDE_ENEMY and not target.is_summoner:
			_gold.grant_pet_down()
		if target.side == GameIds.SIDE_ENEMY and target.is_summoner and not _summoner_gold_given:
			_summoner_gold_given = true
			_gold.grant_summoner_win()


func _grant_attack_gold(unit: UnitFacade) -> void:
	if _test_mode or _gold == null:
		return
	if unit.side == GameIds.SIDE_PLAYER:
		_gold.grant_attack()


func _pick_target(unit: UnitFacade) -> UnitFacade:
	var targets := _valid_targets(unit)
	if targets.is_empty():
		return null
	return targets[_rng.randi() % targets.size()]


func _pick_target_except(unit: UnitFacade, except: UnitFacade) -> UnitFacade:
	var targets := _valid_targets(unit)
	var filtered: Array[UnitFacade] = []
	for target in targets:
		if target.unit_id != except.unit_id:
			filtered.append(target)
	if filtered.is_empty():
		return null
	return filtered[_rng.randi() % filtered.size()]


func _pick_ally_target(unit: UnitFacade) -> UnitFacade:
	var allies: Array[UnitFacade] = []
	for ally in _alive_of(unit.side):
		if ally.unit_id != unit.unit_id:
			allies.append(ally)
	if allies.is_empty():
		return unit
	return allies[_rng.randi() % allies.size()]


func _valid_targets(unit: UnitFacade) -> Array[UnitFacade]:
	var enemies := _enemies_of(unit)
	var pets: Array[UnitFacade] = []
	var summoners: Array[UnitFacade] = []
	for enemy in enemies:
		if enemy.is_summoner:
			summoners.append(enemy)
		else:
			pets.append(enemy)
	if not pets.is_empty():
		return pets
	return summoners


func _enemies_of(unit: UnitFacade) -> Array[UnitFacade]:
	var side := GameIds.SIDE_ENEMY if unit.side == GameIds.SIDE_PLAYER else GameIds.SIDE_PLAYER
	return _alive_of(side)


func _alive_of(side: StringName) -> Array[UnitFacade]:
	var result: Array[UnitFacade] = []
	for unit in units:
		if unit.alive and unit.side == side:
			result.append(unit)
	return result


func _maybe_redirect(attacker: UnitFacade, target: UnitFacade) -> UnitFacade:
	for ally in _alive_of(target.side):
		if ally.has_passive(&"redirect") and ally.unit_id != target.unit_id:
			if _rng.randf() < _rules.treant_redirect_chance:
				return ally
	return target


func _maybe_mage_shield(target: UnitFacade) -> void:
	for ally in _alive_of(target.side):
		if ally.has_passive(&"mage_shield") and _rng.randf() < _rules.mage_shield_chance:
			target.damage_handler.damage_block = true
			return


func _maybe_nymph_slow(attacker: UnitFacade, target: UnitFacade) -> void:
	if target.has_passive(&"nymph_slow"):
		attacker.attack_speed_mod = 1.0 - _rules.nymph_slow
		attacker.slow_left = _rules.nymph_slow_seconds


func _consume_griffin_slow(unit: UnitFacade) -> void:
	if unit.griffin_slow_uses > 0:
		unit.griffin_slow_uses -= 1
		if unit.griffin_slow_uses <= 0 and unit.slow_left <= 0.0:
			unit.attack_speed_mod = 1.0


func _side_bonuses(side: StringName) -> Dictionary:
	if _test_mode or _bonuses == null:
		return {}
	var species: Array[StringName] = []
	for unit in _alive_of(side):
		if not unit.is_summoner or side == GameIds.SIDE_ENEMY:
			if not unit.is_player_hero:
				species.append(unit.species_id)
	var hero: HeroDef = _run.hero_def() if side == GameIds.SIDE_PLAYER and _run != null else null
	return _bonuses.bonus_levels(species, hero)


func _check_end() -> void:
	if not active or _test_mode:
		return
	if _player_summoner != null and not _player_summoner.alive:
		active = false
		combat_lost.emit()
		return
	var enemies_alive := false
	for unit in units:
		if unit.side == GameIds.SIDE_ENEMY and unit.alive:
			enemies_alive = true
			break
	if not enemies_alive:
		active = false
		combat_won.emit()


func _take_id() -> int:
	var id := _next_unit_id
	_next_unit_id += 1
	return id
