class_name RoomGenerator
extends RefCounted

## Генерация комнаты: редкость, доминирующий тип, половина случайных петов.

var _catalog: GameCatalog
var _rules: OpenRules
var _rooms: RoomGenConfig
var _rng := RandomNumberGenerator.new()


func setup(catalog: GameCatalog) -> void:
	_catalog = catalog
	_rules = catalog.open_rules
	_rooms = catalog.rooms
	_rng.randomize()


func ensure_room(run: RunState, room_number: int, forced_type: StringName = &"") -> RoomData:
	var existing := run.room_at(room_number)
	if existing != null and existing.generated:
		return existing
	var room := _generate(room_number, forced_type)
	run.store_room(room)
	return room


func regenerate_room(run: RunState, room_number: int) -> RoomData:
	var room := _generate(room_number, &"")
	run.store_room(room)
	return room


func _generate(room_number: int, forced_type: StringName) -> RoomData:
	var room := RoomData.new()
	room.room_number = room_number
	room.is_boss = room_number in _rooms.boss_rooms
	room.dominant_type = forced_type if forced_type != &"" else _random_type()
	room.choice_types = [_random_type(), _random_type(), _random_type()]
	var pet_count := _enemy_pet_count(room_number)
	var half := int(floor(float(pet_count) / 2.0)) if pet_count >= 2 else 0
	var aux_type := _other_type(room.dominant_type) if room.is_boss else &""
	var summoner_species := _roll_species(room.dominant_type, room_number)
	var summoner_rarity := _catalog.pets.by_id(summoner_species).rarity
	var pets: Array[StringName] = []
	var rarities: Array[StringName] = []
	var legendary_taken := summoner_rarity == GameIds.RARITY_LEGENDARY
	for i in pet_count:
		var use_type := room.dominant_type
		if i < half:
			if room.is_boss:
				use_type = aux_type
			else:
				use_type = _random_type()
		var species_id := _roll_species(use_type, room_number)
		var rarity := _catalog.pets.by_id(species_id).rarity
		if rarity == GameIds.RARITY_LEGENDARY and not legendary_taken:
			# prototype: первый легендарный занимает слот саммонера
			pets.append(summoner_species)
			rarities.append(summoner_rarity)
			summoner_species = species_id
			summoner_rarity = rarity
			legendary_taken = true
		else:
			pets.append(species_id)
			rarities.append(rarity)
	room.enemy_summoner_species = summoner_species
	room.enemy_summoner_rarity = summoner_rarity
	room.enemy_pet_species = pets
	room.enemy_pet_rarities = rarities
	room.generated = true
	return room


func _enemy_pet_count(room_number: int) -> int:
	var raw := _rules.enemy_pet_count_base + int(floor(float(room_number - 1) / float(_rules.enemy_pet_count_every_rooms)))
	return mini(raw, _rules.enemy_charisma)


func _roll_species(creature_type: StringName, room_number: int) -> StringName:
	var rarity := _roll_rarity(room_number)
	var pool := _catalog.pets.of_type_and_rarity(creature_type, rarity)
	if pool.is_empty():
		pool = _catalog.pets.of_type(creature_type)
	if pool.is_empty():
		pool = _catalog.pets.pets
	return pool[_rng.randi() % pool.size()].id


func _roll_rarity(room_number: int) -> StringName:
	var common := _rooms.early_common_chance
	var rare := _rooms.early_rare_chance
	if room_number >= _rooms.late_rarity_from_room:
		common = _rooms.late_common_chance
		rare = _rooms.late_rare_chance
	var roll := _rng.randf()
	if roll < common:
		return GameIds.RARITY_COMMON
	if roll < common + rare:
		return GameIds.RARITY_RARE
	return GameIds.RARITY_LEGENDARY


func _random_type() -> StringName:
	var types := GameIds.all_types()
	return types[_rng.randi() % types.size()]


func _other_type(dominant: StringName) -> StringName:
	var options: Array[StringName] = []
	for creature_type in GameIds.all_types():
		if creature_type != dominant:
			options.append(creature_type)
	return options[_rng.randi() % options.size()]
