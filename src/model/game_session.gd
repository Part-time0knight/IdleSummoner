class_name GameSession
extends RefCounted

## Фасад модели для FSM и view model. Собирает сервисы забега.

signal state_dirty

var catalog: GameCatalog
var run: RunState
var gold: GoldService
var upgrades: StatUpgradeService
var team: TeamService
var merge: MergeService
var rooms: RoomGenerator
var bonuses: TypeBonusService
var combat: CombatService
var combat_enabled: bool = false
var management_enabled: bool = false


func setup(game_catalog: GameCatalog) -> void:
	catalog = game_catalog
	run = RunState.new()
	run.setup(catalog)
	gold = GoldService.new()
	gold.setup(run, catalog.gold)
	upgrades = StatUpgradeService.new()
	upgrades.setup(run, gold, catalog)
	team = TeamService.new()
	team.setup(run, upgrades, catalog)
	merge = MergeService.new()
	merge.setup(run, catalog.open_rules)
	rooms = RoomGenerator.new()
	rooms.setup(catalog)
	bonuses = TypeBonusService.new()
	bonuses.setup(run, catalog)
	combat = CombatService.new()
	combat.setup(run, catalog, gold, upgrades, bonuses)
	run.gold_changed.connect(func(_g: int) -> void: state_dirty.emit())
	run.team_changed.connect(func() -> void: state_dirty.emit())
	run.stats_changed.connect(func() -> void: state_dirty.emit())
	run.room_changed.connect(func(_n: int) -> void: state_dirty.emit())


func start_hero(hero_id: StringName) -> void:
	run.reset_for_hero(hero_id)
	team.grant_starter_team()
	rooms.ensure_room(run, 1)
	run.room_changed.emit(1)


func current_room() -> RoomData:
	return rooms.ensure_room(run, run.current_room)


func begin_combat() -> void:
	var room := current_room()
	combat_enabled = true
	management_enabled = false
	combat.start_fight(room)


func tick(delta: float) -> void:
	if combat_enabled:
		combat.tick(delta)


func collect_defeated_species() -> Array[StringName]:
	var ids: Array[StringName] = []
	for unit in combat.all_units():
		if unit.side == GameIds.SIDE_ENEMY:
			ids.append(unit.species_id)
	run.last_fought_species = ids
	run.pending_pick_species = ids.duplicate()
	return ids


func pick_pet(species_id: StringName) -> bool:
	if run.pending_pick_species.is_empty():
		return false
	if not (species_id in run.pending_pick_species):
		return false
	team.add_picked_pet(species_id)
	run.pending_pick_species.clear()
	var room := current_room()
	room.cleared = true
	run.rooms_cleared += 1
	if run.current_room >= catalog.rooms.total_rooms:
		run.run_won = true
	management_enabled = true
	combat_enabled = false
	state_dirty.emit()
	return true


func choose_door(choice_index: int) -> bool:
	var room := current_room()
	if choice_index < 0 or choice_index >= room.choice_types.size():
		return false
	if room.closed_choice_index == choice_index:
		return false
	run.last_choice_index = choice_index
	run.previous_room = run.current_room
	run.current_room += 1
	var forced := room.choice_types[choice_index]
	if run.awaiting_regen_room == run.current_room:
		rooms.regenerate_room(run, run.current_room)
		run.awaiting_regen_room = 0
	else:
		rooms.ensure_room(run, run.current_room, forced)
	run.room_changed.emit(run.current_room)
	return true


func go_back_entrance() -> bool:
	if run.current_room <= 1:
		return false
	run.previous_room = run.current_room
	run.current_room -= 1
	run.room_changed.emit(run.current_room)
	management_enabled = true
	combat_enabled = false
	return true


func apply_death_rollback() -> void:
	combat.stop()
	combat_enabled = false
	if run.current_room <= 1:
		begin_combat()
		return
	var died_in := run.current_room
	var from_room := died_in - 1
	var previous := rooms.ensure_room(run, from_room)
	if run.death_closed_room == died_in and run.death_closed_choice >= 0:
		run.awaiting_regen_room = died_in
		previous.closed_choice_index = -1
	else:
		var closed := run.last_choice_index
		if closed < 0:
			closed = 0
		previous.closed_choice_index = closed
		run.death_closed_room = died_in
		run.death_closed_choice = closed
	run.current_room = from_room
	run.room_changed.emit(from_room)
	begin_combat()


func finish_return_fight_cycle() -> void:
	var room := current_room()
	if room.closed_choice_index >= 0:
		room.closed_choice_index = -1
		run.death_closed_choice = -1
		run.death_closed_room = 0

