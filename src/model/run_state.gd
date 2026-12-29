class_name RunState
extends RefCounted

## Данные забега. Сессия без сейва: золото, статы, команда, комнаты.

signal gold_changed(gold: int)
signal team_changed
signal stats_changed
signal room_changed(room_number: int)

var catalog: GameCatalog
var hero_id: StringName = &""
var gold: int = 0
var current_room: int = 1
var previous_room: int = 0
var summoner_upgrades: Dictionary = {}
var pets: Array[PetInstance] = []
var rooms: Dictionary = {}
var next_pet_id: int = 1
var selected_pet_id: int = 0
var pending_pick_species: Array[StringName] = []
var last_fought_species: Array[StringName] = []
var last_choice_index: int = -1
var death_closed_room: int = 0
var death_closed_choice: int = -1
var awaiting_regen_room: int = 0
var run_won: bool = false
var rooms_cleared: int = 0


func setup(game_catalog: GameCatalog) -> void:
	catalog = game_catalog


func reset_for_hero(picked_hero: StringName) -> void:
	hero_id = picked_hero
	gold = catalog.gold.starting_gold
	current_room = 1
	previous_room = 0
	summoner_upgrades.clear()
	pets.clear()
	rooms.clear()
	next_pet_id = 1
	selected_pet_id = 0
	pending_pick_species.clear()
	last_fought_species.clear()
	last_choice_index = -1
	death_closed_room = 0
	death_closed_choice = -1
	awaiting_regen_room = 0
	run_won = false
	rooms_cleared = 0
	gold_changed.emit(gold)
	team_changed.emit()
	stats_changed.emit()
	room_changed.emit(current_room)


func hero_def() -> HeroDef:
	return catalog.heroes.by_id(hero_id)


func summoner_upgrade_count(stat_id: StringName) -> int:
	return int(summoner_upgrades.get(stat_id, 0))


func add_summoner_upgrade(stat_id: StringName) -> void:
	summoner_upgrades[stat_id] = summoner_upgrade_count(stat_id) + 1
	stats_changed.emit()


func set_gold(value: int) -> void:
	gold = maxi(0, value)
	gold_changed.emit(gold)


func add_gold(amount: int) -> void:
	set_gold(gold + amount)


func pet_by_id(instance_id: int) -> PetInstance:
	for pet in pets:
		if pet.instance_id == instance_id:
			return pet
	return null


func field_pets() -> Array[PetInstance]:
	var result: Array[PetInstance] = []
	for pet in pets:
		if pet.on_field:
			result.append(pet)
	return result


func retinue_pets() -> Array[PetInstance]:
	var result: Array[PetInstance] = []
	for pet in pets:
		if not pet.on_field:
			result.append(pet)
	return result


func room_at(number: int) -> RoomData:
	if rooms.has(number):
		return rooms[number]
	return null


func store_room(room: RoomData) -> void:
	rooms[room.room_number] = room
