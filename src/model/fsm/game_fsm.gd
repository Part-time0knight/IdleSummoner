class_name GameFsm
extends Fsm

## Стейт-машина игры: Boot, HeroSelect, Combat, PetPick, DoorChoice, RunComplete.

const BOOT := &"boot"
const HERO_SELECT := &"hero_select"
const COMBAT := &"combat"
const PET_PICK := &"pet_pick"
const DOOR_CHOICE := &"door_choice"
const RUN_COMPLETE := &"run_complete"

var session: GameSession
var windows: WindowPort


func setup(game_session: GameSession, window_port: WindowPort) -> void:
	session = game_session
	windows = window_port
	var boot := BootState.new()
	var heroes := HeroSelectState.new()
	var combat := CombatState.new()
	var pick := PetPickState.new()
	var doors := DoorChoiceState.new()
	var complete := RunCompleteState.new()
	add_state(boot)
	add_state(heroes)
	add_state(combat)
	add_state(pick)
	add_state(doors)
	add_state(complete)


func pick_hero(hero_id: StringName) -> void:
	if current is HeroSelectState:
		(current as HeroSelectState).pick_hero(hero_id)


func pick_pet(species_id: StringName) -> void:
	if current is PetPickState:
		(current as PetPickState).pick_pet(species_id)


func choose_door(choice_index: int) -> void:
	if current is DoorChoiceState:
		(current as DoorChoiceState).choose_door(choice_index)


func go_back() -> void:
	if current is DoorChoiceState:
		(current as DoorChoiceState).go_back()


func return_to_heroes() -> void:
	if current is RunCompleteState:
		(current as RunCompleteState).return_to_heroes()


func upgrade_summoner(stat_id: StringName) -> bool:
	if not session.combat_enabled and current_id != COMBAT:
		# прокачка разрешена в бою; между боями тоже не запрещена GDD явно — prototype: всегда в забеге
		pass
	return session.upgrades.try_upgrade_summoner(stat_id)


func upgrade_pet(instance_id: int, stat_id: StringName) -> bool:
	return session.upgrades.try_upgrade_pet(instance_id, stat_id)


func select_pet(instance_id: int) -> void:
	session.run.selected_pet_id = instance_id
	session.state_dirty.emit()


func move_to_field(instance_id: int) -> bool:
	if not session.management_enabled:
		return false
	return session.team.try_move_to_field(instance_id)


func move_to_retinue(instance_id: int) -> bool:
	if not session.management_enabled:
		return false
	return session.team.try_move_to_retinue(instance_id)


func try_merge(species_id: StringName, rank: int) -> bool:
	if session.catalog.open_rules.merge_between_fights_only and not session.management_enabled:
		return false
	return session.merge.try_merge(species_id, rank)


func debug_skip_fight() -> void:
	if session.catalog.open_rules.debug_skip_enabled and current_id == COMBAT:
		session.combat.debug_force_win()


func debug_force_death() -> void:
	if session.catalog.open_rules.debug_skip_enabled and current_id == COMBAT:
		session.combat.debug_force_lose()


func debug_grant_merge_copies() -> void:
	if not session.catalog.open_rules.debug_skip_enabled:
		return
	if not session.management_enabled:
		return
	var species_id: StringName = &""
	var selected := session.run.pet_by_id(session.run.selected_pet_id)
	if selected != null:
		species_id = selected.species_id
	elif not session.run.pets.is_empty():
		species_id = session.run.pets[0].species_id
	if species_id == &"":
		return
	session.team.debug_ensure_copies(species_id, 3)


func debug_skip_to_room(room_number: int) -> void:
	if not session.catalog.open_rules.debug_skip_enabled:
		return
	if session.run.hero_id == &"":
		return
	session.run.current_room = clampi(room_number, 1, session.catalog.rooms.total_rooms)
	session.rooms.ensure_room(session.run, session.run.current_room)
	session.run.room_changed.emit(session.run.current_room)
	change_state(COMBAT)
