class_name UnitFacade
extends RefCounted

## Фасад юнита на поле. Снаружи бой зовёт фасад, фасад держит хендлеры и FSM.

signal hp_changed(unit_id: int, hp: float, max_hp: float)
signal attacked(unit_id: int, target_id: int, ability_id: StringName)
signal downed(unit_id: int)
signal appeared(unit_id: int)

var unit_id: int = 0
var side: StringName = GameIds.SIDE_PLAYER
var species_id: StringName = &""
var display_name: String = ""
var is_summoner: bool = false
var is_player_hero: bool = false
var pet_instance_id: int = 0
var rank: int = 1
var stats: StatBlock
var hp: float = 100.0
var alive: bool = true
var abilities: Array[PetAbilityDef] = []
var attack_handler := AttackHandler.new()
var ability_handler := AbilityHandler.new()
var damage_handler := DamageHandler.new()
var fsm := UnitFsm.new()
var appear_left: float = 0.25
var stun_left: float = 0.0
var skip_next_attack: bool = false
var auto_miss_next: bool = false
var charm_next: bool = false
var attack_speed_mod: float = 1.0
var slow_left: float = 0.0
var griffin_slow_uses: int = 0
var hit_counter: int = 0
var rend_by_target: Dictionary = {}
var formation_allies: int = 0
var song_bonus: float = 0.0
var song_left: float = 0.0
var hero_def: HeroDef
var inert: bool = false


func setup_unit(id: int, unit_side: StringName, name: String, block: StatBlock, summoner: bool, hero: bool) -> void:
	unit_id = id
	side = unit_side
	display_name = name
	stats = block
	hp = block.max_hp
	is_summoner = summoner
	is_player_hero = hero
	alive = true
	fsm.setup_states()
	fsm.start(UnitFsm.APPEAR)


func restore_full() -> void:
	hp = stats.max_hp
	alive = true
	stun_left = 0.0
	skip_next_attack = false
	auto_miss_next = false
	charm_next = false
	attack_speed_mod = 1.0
	slow_left = 0.0
	griffin_slow_uses = 0
	hit_counter = 0
	rend_by_target.clear()
	song_bonus = 0.0
	song_left = 0.0
	attack_handler.reset()
	ability_handler.reset()
	damage_handler.damage_block = false
	fsm.start(UnitFsm.APPEAR)
	hp_changed.emit(unit_id, hp, stats.max_hp)


func restore_combat() -> void:
	hp = stats.max_hp
	alive = true
	stun_left = 0.0
	skip_next_attack = false
	auto_miss_next = false
	charm_next = false
	attack_speed_mod = 1.0
	slow_left = 0.0
	griffin_slow_uses = 0
	damage_handler.damage_block = false
	fsm.change_state(UnitFsm.COMBAT)
	hp_changed.emit(unit_id, hp, stats.max_hp)


func refresh_stats(block: StatBlock) -> void:
	var ratio := 1.0
	if stats != null and stats.max_hp > 0.0:
		ratio = hp / stats.max_hp
	stats = block
	hp = clampf(ratio * stats.max_hp, 0.0, stats.max_hp)
	if alive:
		hp = maxf(hp, 1.0) if ratio > 0.0 else hp
	hp_changed.emit(unit_id, hp, stats.max_hp)


func current_attack_speed() -> float:
	var speed := stats.attack_speed * attack_speed_mod
	return maxf(0.05, speed)


func unlocked_abilities() -> Array[PetAbilityDef]:
	var result: Array[PetAbilityDef] = []
	var count := clampi(rank, 1, abilities.size())
	if is_player_hero:
		count = abilities.size()
	for i in count:
		result.append(abilities[i])
	return result


func basic_abilities() -> Array[PetAbilityDef]:
	var result: Array[PetAbilityDef] = []
	for ability in unlocked_abilities():
		if ability.kind == GameIds.ABILITY_BASIC:
			result.append(ability)
	if result.is_empty() and is_player_hero:
		var fallback := PetAbilityDef.new()
		fallback.id = &"hero_attack"
		fallback.display_name = "Атака"
		fallback.kind = GameIds.ABILITY_BASIC
		fallback.can_crit = true
		result.append(fallback)
	return result


func active_abilities() -> Array[PetAbilityDef]:
	var result: Array[PetAbilityDef] = []
	for ability in unlocked_abilities():
		if ability.kind == GameIds.ABILITY_ACTIVE:
			result.append(ability)
	return result


func has_passive(effect_id: StringName) -> bool:
	for ability in unlocked_abilities():
		if ability.effect_id == effect_id:
			return true
	return false


func tick_status(delta: float) -> void:
	if fsm.is_in(UnitFsm.APPEAR):
		appear_left -= delta
		if appear_left <= 0.0:
			fsm.change_state(UnitFsm.COMBAT)
			appeared.emit(unit_id)
	if stun_left > 0.0:
		stun_left = maxf(0.0, stun_left - delta)
	if slow_left > 0.0:
		slow_left = maxf(0.0, slow_left - delta)
		if slow_left <= 0.0 and griffin_slow_uses <= 0:
			attack_speed_mod = 1.0
	if song_left > 0.0:
		song_left = maxf(0.0, song_left - delta)
		if song_left <= 0.0:
			song_bonus = 0.0
	ability_handler.tick(delta)
	attack_handler.cooldown = maxf(-1.0, attack_handler.cooldown)


func can_act() -> bool:
	return alive and not inert and fsm.is_in(UnitFsm.COMBAT) and stun_left <= 0.0


func apply_damage(amount: float) -> float:
	if not alive:
		return 0.0
	var dealt := damage_handler.apply(amount, stats.defense)
	hp = maxf(0.0, hp - dealt)
	hp_changed.emit(unit_id, hp, stats.max_hp)
	if hp <= 0.0:
		alive = false
		fsm.change_state(UnitFsm.DOWNED)
		downed.emit(unit_id)
	return dealt


func apply_true_damage(amount: float) -> float:
	if not alive:
		return 0.0
	hp = maxf(0.0, hp - amount)
	hp_changed.emit(unit_id, hp, stats.max_hp)
	if hp <= 0.0:
		alive = false
		fsm.change_state(UnitFsm.DOWNED)
		downed.emit(unit_id)
	return amount
