class_name CatalogLoader
extends RefCounted

## Собирает каталоги забега из GDD-чисел и путей ассетов. Баланс живёт здесь, не в модели.


func load_catalog() -> GameCatalog:
	var catalog := GameCatalog.new()
	catalog.stats = _build_stats()
	catalog.rarity_common = _rarity(GameIds.RARITY_COMMON, 0.5, 0.0, 0.5, 50.0, 0.5, 2.0, 1.2)
	catalog.rarity_rare = _rarity(GameIds.RARITY_RARE, 1.0, 0.0, 1.0, 100.0, 1.0, 5.0, 1.5)
	catalog.rarity_legendary = _rarity(GameIds.RARITY_LEGENDARY, 2.0, 1.0, 1.5, 150.0, 1.0, 10.0, 2.0)
	catalog.pets = _build_pets()
	catalog.heroes = _build_heroes()
	catalog.gold = GoldConfig.new()
	catalog.rooms = RoomGenConfig.new()
	catalog.open_rules = _load_open_rules()
	catalog.art_packs = load("res://data/art/art_packs.tres") as ArtPackCatalog
	catalog.ui = _build_ui()
	return catalog


func _load_open_rules() -> OpenRules:
	var path := "res://data/prototype/open_rules.tres"
	if ResourceLoader.exists(path):
		var loaded := load(path) as OpenRules
		if loaded != null:
			return loaded
	return OpenRules.new()


func _build_stats() -> StatsConfig:
	var cfg := StatsConfig.new()
	cfg.stats = [
		_stat(GameIds.STAT_ATTACK, 1.0, 1, 0.1, 1.5, false),
		_stat(GameIds.STAT_DEFENSE, 0.0, 1, 0.2, 1.5, false),
		_stat(GameIds.STAT_ATTACK_SPEED, 1.0, 1, 0.2, 2.0, false),
		_stat(GameIds.STAT_HP, 100.0, 1, 10.0, 1.2, false),
		_stat(GameIds.STAT_MAGIC, 1.0, 1, 0.2, 1.5, false),
		_stat(GameIds.STAT_CHARISMA, 1.0, 500, 1.0, 2.0, true),
		_stat(GameIds.STAT_CRIT_CHANCE, 5.0, 1, 1.0, 1.5, false),
		_stat(GameIds.STAT_CRIT_MULT, 1.5, 1, 0.1, 1.5, false),
	]
	return cfg


func _stat(id: StringName, start: float, cost: int, growth: float, j: float, summoner_only: bool) -> StatUpgradeDef:
	var def := StatUpgradeDef.new()
	def.stat_id = id
	def.start_value = start
	def.base_cost = cost
	def.growth = growth
	def.cost_multiplier = j
	def.summoner_only = summoner_only
	return def


func _rarity(id: StringName, atk: float, defense: float, asp: float, hp: float, mag: float, crit: float, mult: float) -> RarityStats:
	var block := RarityStats.new()
	block.rarity = id
	block.attack = atk
	block.defense = defense
	block.attack_speed = asp
	block.hp = hp
	block.magic = mag
	block.crit_chance = crit
	block.crit_mult = mult
	return block


func _build_heroes() -> HeroCatalog:
	var art := load("res://data/art/hero_art.tres") as HeroArtCatalog
	var catalog := HeroCatalog.new()
	catalog.heroes = [
		_hero(GameIds.HERO_KHIARA, "Дриада Кхиара", GameIds.TYPE_FAIRY, &"dryad_archer", _hero_art(art.khiara if art else null, &"fairy"), false, true, false),
		_hero(GameIds.HERO_QUIXOTE, "Сир Кихот", GameIds.TYPE_HUMAN, &"swashbuckler", _hero_art(art.quixote if art else null, &"melee"), true, false, false),
		_hero(GameIds.HERO_SLY_FOX, "Хитрый Лис", GameIds.TYPE_FAMILIAR, &"kitsune", _hero_art(art.sly_fox if art else null, &"melee"), false, false, true),
	]
	return catalog


func _hero_art(art: SpriteSheetRef, style: StringName) -> SpriteSheetRef:
	if art == null:
		return null
	art.attack_style = style
	art.cell_size = Vector2i(32, 32)
	art.idle_row = 0
	art.attack_row = 3
	art.min_frame_pixels = 8
	return art


func _hero(id: StringName, title: String, master: StringName, starter: StringName, art: SpriteSheetRef, free_pet: bool, entangle: bool, extra: bool) -> HeroDef:
	var hero := HeroDef.new()
	hero.id = id
	hero.display_name = title
	hero.master_type = master
	hero.starter_pet_id = starter
	hero.art = art
	hero.grants_free_nonhuman_pet = free_pet
	hero.entangle_on_attack = entangle
	hero.extra_attack_per_familiar = extra
	return hero


func _build_pets() -> PetCatalog:
	var catalog := PetCatalog.new()
	catalog.pets = [
		_pet(&"fox", "Лис", GameIds.TYPE_FAMILIAR, GameIds.RARITY_COMMON, "res://assets/characters/familiars/forest_animals/Outline/MiniFox.png", [
			_ab(&"fox_bite", "Атака зубами", "", GameIds.ABILITY_BASIC, false, true, &""),
			_ab(&"fox_claws", "Атака когтями", "", GameIds.ABILITY_BASIC, false, true, &""),
			_ab(&"fox_tail", "Лисий хвост", "Вешает на врага автопромах на следующую атаку.", GameIds.ABILITY_ACTIVE, false, false, &"auto_miss"),
		]),
		_pet(&"bear", "Медведь", GameIds.TYPE_FAMILIAR, GameIds.RARITY_COMMON, "res://assets/characters/familiars/forest_animals/Outline/MiniBear.png", [
			_ab(&"bear_bite", "Атака зубами", "", GameIds.ABILITY_BASIC, false, true, &""),
			_ab(&"bear_claws", "Атака когтями", "", GameIds.ABILITY_BASIC, false, true, &""),
			_ab(&"bear_rend", "Раздирающие удары", "За каждую атаку по цели медведь наносит на 10% больше. Бонус суммируется до 100%.", GameIds.ABILITY_PASSIVE, false, false, &"rend"),
		]),
		_pet(&"kitsune", "Кицунэ", GameIds.TYPE_FAMILIAR, GameIds.RARITY_RARE, "res://assets/characters/familiars/mythical/Outline/MiniKitsune-Sheet.png", [
			_ab(&"kitsune_bite", "Атака зубами", "", GameIds.ABILITY_BASIC, false, true, &""),
			_ab(&"kitsune_claws", "Атака когтями", "", GameIds.ABILITY_BASIC, false, true, &""),
			_ab(&"kitsune_flame", "Пламя кицунэ", "Шанс 30% в процессе любой атаки кицунэ сбросить перезарядку этой атаки.", GameIds.ABILITY_PASSIVE, false, false, &"kitsune_reset"),
		]),
		_pet(&"griffin", "Грифон", GameIds.TYPE_FAMILIAR, GameIds.RARITY_RARE, "res://assets/characters/familiars/mythical/Outline/MiniGriffin-Sheet.png", [
			_ab(&"griffin_beak", "Клюв", "", GameIds.ABILITY_BASIC, false, true, &""),
			_ab(&"griffin_claws", "Когти", "", GameIds.ABILITY_BASIC, false, true, &""),
			_ab(&"griffin_wings", "Взмах крыльев", "Снижает скорость атаки всех врагов на 30%. Длится 3 применения способности для каждой цели.", GameIds.ABILITY_ACTIVE, false, false, &"griffin_slow"),
		]),
		_pet(&"dragon", "Дракон", GameIds.TYPE_FAMILIAR, GameIds.RARITY_LEGENDARY, "res://assets/characters/familiars/mythical/Outline/MiniDragon-Sheet.png", [
			_ab(&"dragon_maw", "Драконья пасть", "", GameIds.ABILITY_BASIC, false, true, &""),
			_ab(&"dragon_tail", "Удар хвоста", "", GameIds.ABILITY_BASIC, false, true, &""),
			_ab(&"dragon_breath", "Дыхание пламени", "Атака по всем целям.", GameIds.ABILITY_ACTIVE, true, true, &"aoe_attack"),
		]),
		_pet(&"pixie", "Пикси", GameIds.TYPE_FAIRY, GameIds.RARITY_COMMON, "res://assets/characters/fairies/Outline/MiniPixie.png", [
			_ab(&"pixie_flash", "Вспышка", "", GameIds.ABILITY_BASIC, true, true, &""),
			_ab(&"pixie_stun", "Стан", "Выводит цель из строя на 2 секунды.", GameIds.ABILITY_ACTIVE, false, false, &"stun"),
			_ab(&"pixie_charm", "Чары", "Цель следующую агрессивную способность использует на союзников. Если следующая способность вспомогательная, она направляется юнитам ГГ.", GameIds.ABILITY_ACTIVE, false, false, &"charm"),
		]),
		_pet(&"satyr", "Сатир", GameIds.TYPE_FAIRY, GameIds.RARITY_COMMON, "res://assets/characters/fairies/Outline/MiniSatyr.png", [
			_ab(&"satyr_axe", "Топор", "", GameIds.ABILITY_BASIC, false, true, &""),
			_ab(&"satyr_wine", "Освежающее вино", "Сбрасывает все перезарядки случайного юнита на 1 секунду.", GameIds.ABILITY_ACTIVE, false, false, &"refresh_one"),
			_ab(&"satyr_endless", "Бесконечное вино", "Освежающее вино применяется на всех союзников.", GameIds.ABILITY_ACTIVE, false, false, &"refresh_all"),
		]),
		_pet(&"treant", "Древень", GameIds.TYPE_FAIRY, GameIds.RARITY_RARE, "res://assets/characters/fairies/Outline/MiniTreant.png", [
			_ab(&"treant_roots", "Корни", "", GameIds.ABILITY_BASIC, false, true, &""),
			_ab(&"treant_bark", "Железная кора", "Пассивка. Уменьшает входящий урон на 20%.", GameIds.ABILITY_PASSIVE, false, false, &"iron_bark"),
			_ab(&"treant_branches", "Широкие ветви", "Пассивка. Шанс 30%, что вместо атаки союзника целью станет Древень.", GameIds.ABILITY_PASSIVE, false, false, &"redirect"),
		]),
		_pet(&"nymph", "Нимфа", GameIds.TYPE_FAIRY, GameIds.RARITY_RARE, "res://assets/characters/fairies/Outline/MiniFairy.png", [
			_ab(&"nymph_bolt", "Огненный снаряд", "", GameIds.ABILITY_BASIC, true, true, &""),
			_ab(&"nymph_song", "Песнь нимфы", "Все союзники получают +10% к урону.", GameIds.ABILITY_ACTIVE, false, false, &"nymph_song"),
			_ab(&"nymph_charm", "Чары нимфы", "Пассивка. Все юниты, атакующие нимфу, замедляются на 30% на 6 секунд.", GameIds.ABILITY_PASSIVE, false, false, &"nymph_slow"),
		]),
		_pet(&"dryad_archer", "Дриада-лучник", GameIds.TYPE_FAIRY, GameIds.RARITY_LEGENDARY, "res://assets/characters/fairies/Outline/MiniDryadHuntress.png", [
			_ab(&"dryad_shot", "Выстрел из лука", "", GameIds.ABILITY_BASIC, false, true, &""),
			_ab(&"dryad_burst", "Разрывной выстрел", "Урон всем юнитам-врагам.", GameIds.ABILITY_ACTIVE, false, true, &"aoe_attack"),
			_ab(&"dryad_seasons", "Времена года", "Способность 3 уровня. Пассивка. Каждый четвёртый удар — 2 урона.", GameIds.ABILITY_PASSIVE, false, false, &"seasons"),
		]),
		_pet(&"pikeman", "Пикинёр", GameIds.TYPE_HUMAN, GameIds.RARITY_COMMON, "res://assets/characters/humans/Outline/MiniSpearMan.png", [
			_ab(&"pike_hit", "Удар пикой", "", GameIds.ABILITY_BASIC, false, true, &""),
			_ab(&"pike_pierce", "Сквозной удар", "Шанс нанести урон дополнительной цели при Ударе пикой.", GameIds.ABILITY_PASSIVE, false, false, &"pierce"),
			_ab(&"pike_formation", "Строй", "Каждый союзный юнит даёт 5% защиты и 5% урона.", GameIds.ABILITY_PASSIVE, false, false, &"formation"),
		]),
		_pet(&"archer", "Лучник", GameIds.TYPE_HUMAN, GameIds.RARITY_COMMON, "res://assets/characters/humans/Outline/MiniArcherMan.png", [
			_ab(&"archer_shot", "Выстрел", "", GameIds.ABILITY_BASIC, false, true, &""),
			_ab(&"archer_aimed", "Прицельный выстрел", "Урон +50%.", GameIds.ABILITY_ACTIVE, false, true, &"aimed_shot"),
			_ab(&"archer_double", "Две стрелы", "Шанс 30% при Выстреле или Прицельном выстреле, что способность сработает дважды.", GameIds.ABILITY_PASSIVE, false, false, &"double_shot"),
		]),
		_pet(&"cavalier", "Кавалер", GameIds.TYPE_HUMAN, GameIds.RARITY_RARE, "res://assets/characters/humans/Outline/MiniHorseMan.png", [
			_ab(&"cavalier_spear", "Удар копья", "", GameIds.ABILITY_BASIC, false, true, &""),
			_ab(&"cavalier_hoof", "Удар копытом", "", GameIds.ABILITY_BASIC, false, true, &""),
			_ab(&"cavalier_shield", "Удар щитом", "", GameIds.ABILITY_BASIC, false, true, &""),
		]),
		_pet(&"mage", "Маг", GameIds.TYPE_HUMAN, GameIds.RARITY_RARE, "res://assets/characters/humans/Outline/MiniMage.png", [
			_ab(&"mage_bolt", "Огненный снаряд", "", GameIds.ABILITY_BASIC, true, true, &""),
			_ab(&"mage_shield", "Магический щит", "Шанс 20% набросить на атакуемого союзника блок урона.", GameIds.ABILITY_PASSIVE, false, false, &"mage_shield"),
			_ab(&"mage_fireball", "Огненный шар", "Наносит урон всем юнитам врага.", GameIds.ABILITY_ACTIVE, true, true, &"aoe_attack"),
		]),
		_pet(&"swashbuckler", "Свашбаклер", GameIds.TYPE_HUMAN, GameIds.RARITY_LEGENDARY, "res://assets/characters/humans/Outline/MiniSwordMan.png", [
			_ab(&"swash_lunge", "Выпад", "", GameIds.ABILITY_BASIC, false, true, &""),
			_ab(&"swash_armor", "Удар сквозь броню", "Урон свашбаклера игнорирует 20% брони.", GameIds.ABILITY_PASSIVE, false, false, &"armor_ignore"),
			_ab(&"swash_judgment", "Судный удар", "При применении Выпада шанс 30%, что Свашбаклер сбросит перезарядку Выпада и сменит цель.", GameIds.ABILITY_PASSIVE, false, false, &"judgment"),
		]),
	]
	return catalog


func _pet(id: StringName, title: String, creature_type: StringName, rarity: StringName, sheet_path: String, abilities: Array) -> PetDef:
	var pet := PetDef.new()
	pet.id = id
	pet.display_name = title
	pet.creature_type = creature_type
	pet.rarity = rarity
	var typed: Array[PetAbilityDef] = []
	for ability in abilities:
		typed.append(ability)
	pet.abilities = typed
	pet.art = _sheet(id, title, sheet_path)
	return pet


func _ab(id: StringName, title: String, description: String, kind: StringName, uses_magic: bool, can_crit: bool, effect_id: StringName) -> PetAbilityDef:
	var ability := PetAbilityDef.new()
	ability.id = id
	ability.display_name = title
	ability.description = description
	ability.kind = kind
	ability.uses_magic = uses_magic
	ability.can_crit = can_crit
	ability.effect_id = effect_id
	return ability


func _sheet(id: StringName, title: String, path: String) -> SpriteSheetRef:
	var sheet := SpriteSheetRef.new()
	sheet.id = id
	sheet.display_name = title
	if ResourceLoader.exists(path):
		sheet.sheet_outline = load(path) as Texture2D
	sheet.cell_size = Vector2i(32, 32)
	sheet.idle_row = 0
	sheet.attack_row = 3
	sheet.death_row = -1
	sheet.attack_style = _attack_style_for(id)
	sheet.display_scale = 0.0
	if id == &"pixie":
		sheet.min_frame_pixels = 8
		sheet.display_scale = 3.4
	return sheet


func _attack_style_for(id: StringName) -> StringName:
	match id:
		&"archer", &"dryad_archer":
			return &"arrow"
		&"pixie", &"nymph", &"khiara":
			return &"fairy"
		&"mage", &"dragon":
			return &"fire"
		_:
			return &"melee"


func _load_dungeon_room(atlas: Texture2D) -> DungeonRoomConfig:
	var path := "res://data/art/dungeon_room_config.tres"
	var room: DungeonRoomConfig = null
	if ResourceLoader.exists(path):
		room = load(path) as DungeonRoomConfig
	if room == null:
		room = DungeonRoomConfig.new()
	if room.atlas == null:
		room.atlas = atlas
	if room.tileset == null:
		var tileset_path := "res://data/art/dungeon_tileset.tres"
		if ResourceLoader.exists(tileset_path):
			room.tileset = load(tileset_path) as TileSet
	if room.tileset == null:
		room.tileset = DungeonTilesetBuilder.from_atlas(
			room.atlas,
			room.tile_size,
			room.atlas_columns,
			room.atlas_rows
		)
	room.tilemap_map = TilemapJsonLoader.new().load_map(room.map_json_path)
	if room.tilemap_map != null:
		room.room_size = Vector2i(room.tilemap_map.width, room.tilemap_map.height)
	if room.front_torch_frames.is_empty():
		room.front_torch_frames = _torch_frames("torch")
	if room.side_torch_frames.is_empty():
		room.side_torch_frames = _torch_frames("side_torch")
	if room.flag_frames.is_empty():
		room.flag_frames = _flag_frames()
	return room


func _prepare_pixel_font(font: Font) -> void:
	var file := font as FontFile
	if file == null:
		return
	file.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	file.hinting = TextServer.HINTING_NONE
	file.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	file.force_autohinter = false
	file.generate_mipmaps = false


func _coin_frames() -> Array[Texture2D]:
	var frames: Array[Texture2D] = []
	for i in range(1, 5):
		var path := "res://assets/dungeon/items and trap_animation/coin/coin_%d.png" % i
		if ResourceLoader.exists(path):
			var frame := load(path) as Texture2D
			if frame != null:
				frames.append(frame)
	return frames


func _torch_frames(prefix: String) -> Array[Texture2D]:
	var frames: Array[Texture2D] = []
	for i in range(1, 5):
		var path := "res://assets/dungeon/items and trap_animation/torch/%s_%d.png" % [prefix, i]
		if ResourceLoader.exists(path):
			var frame := load(path) as Texture2D
			if frame != null:
				frames.append(frame)
	return frames


func _flag_frames() -> Array[Texture2D]:
	var frames: Array[Texture2D] = []
	for i in range(1, 5):
		var path := "res://assets/dungeon/items and trap_animation/flag/flag_%d.png" % i
		if ResourceLoader.exists(path):
			var frame := load(path) as Texture2D
			if frame != null:
				frames.append(frame)
	return frames


func _build_ui() -> UiArtConfig:
	var ui := UiArtConfig.new()
	ui.font = load("res://assets/ui/Font/Monocraft.otf") as Font
	_prepare_pixel_font(ui.font)
	ui.window_texture = load("res://assets/ui/Windows/window_1.png") as Texture2D
	ui.tooltip_window_texture = load("res://assets/ui/Windows/window_105.png") as Texture2D
	ui.tooltip_window_margin = 6
	ui.button_texture = load("res://assets/ui/Windows/window_10.png") as Texture2D
	ui.bar_bg = load("res://assets/ui/Bar/bar_00.png") as Texture2D
	ui.bar_fill = load("res://assets/ui/Bar/bar_21.png") as Texture2D
	ui.unit_bar_bg = load("res://assets/ui/Bar/bar_01.png") as Texture2D
	ui.unit_bar_fill = load("res://assets/ui/Bar/bar_19.png") as Texture2D
	ui.type_bar_bg = load("res://assets/ui/Bar/bar_02.png") as Texture2D
	ui.type_bar_fill_fairy = load("res://assets/ui/Bar/bar_20.png") as Texture2D
	ui.type_bar_fill_familiar = load("res://assets/ui/Bar/bar_26.png") as Texture2D
	ui.type_bar_fill_human = load("res://assets/ui/Bar/bar_human.png") as Texture2D
	ui.ui_pixel_scale = 2
	ui.type_bar_scale = ui.ui_pixel_scale
	ui.window_pixel_scale = ui.ui_pixel_scale
	ui.type_bar_size = Vector2(336, 32)
	ui.type_bar_y = 10.0
	ui.hp_bar_size = Vector2(262, 32)
	ui.hp_bar_pos = Vector2(16, 46)
	ui.gold_hud_pos = Vector2(286, 6)
	ui.team_slot_size = Vector2(86, 86)
	ui.team_icon_size = Vector2(103, 84)
	ui.team_icon_y = 1.0
	ui.team_icon_top_pad = 8.0
	ui.team_slot_separation = 8
	ui.team_slot_y = 552.0
	ui.team_star_size = Vector2(22, 22)
	ui.star_texture = load("res://assets/ui/Icons/star_sparkle.png") as Texture2D
	ui.slot_window_texture = load("res://assets/ui/Windows/slot_window_8.png") as Texture2D
	ui.slot_window_margin = 6
	ui.upgrade_panel_width = 484.0
	ui.upgrade_fill_alpha = 0.7
	ui.upgrade_buy_size = Vector2(52, 52)
	ui.upgrade_plus_font_size = 24
	ui.upgrade_row_separation = 12
	ui.upgrade_cost_icon_size = Vector2(32, 32)
	ui.upgrade_cost_font_size = 16
	ui.charisma_slot_size = Vector2(86, 86)
	ui.tooltip_size = Vector2(560, 0)
	ui.tooltip_wrap_width = 520.0
	ui.upgrade_title_star_size = Vector2(22, 22)
	ui.slot_plus_texture = load("res://assets/ui/Icons/slot_plus_blue.png") as Texture2D
	ui.upgrade_arrow_texture = load("res://assets/ui/Icons/upgrade_arrow_gold.png") as Texture2D
	ui.upgrade_arrow_size = Vector2(26, 22)
	ui.upgrade_arrow_bob = 4.0
	ui.upgrade_arrow_period = 0.7
	ui.hp_bar_patch_left = 2
	ui.hp_bar_patch_right = 2
	ui.hp_bar_patch_top = 3
	ui.hp_bar_patch_bottom = 3
	ui.hp_fill_patch_left = 2
	ui.hp_fill_patch_right = 2
	ui.hp_fill_patch_top = 2
	ui.hp_fill_patch_bottom = 3
	ui.unit_hp_bar_size = Vector2(72, 16)
	ui.unit_hp_bar_gap = 2.0
	ui.unit_hp_bar_patch_left = 5
	ui.unit_hp_bar_patch_right = 5
	ui.unit_hp_bar_patch_top = 2
	ui.unit_hp_bar_patch_bottom = 2
	ui.unit_hp_fill_patch_left = 4
	ui.unit_hp_fill_patch_right = 4
	ui.unit_hp_fill_patch_top = 2
	ui.unit_hp_fill_patch_bottom = 3
	ui.unit_name_width = 160.0
	ui.unit_name_height = 22.0
	ui.unit_name_font_size = 18
	ui.unit_name_gap = 2.0
	ui.unit_arrow_gap = 0.0
	ui.type_bar_patch_left = 3
	ui.type_bar_patch_right = 3
	ui.type_bar_patch_top = 2
	ui.type_bar_patch_bottom = 2
	ui.type_fill_patch_left = 3
	ui.type_fill_patch_right = 3
	ui.type_fill_patch_top = 2
	ui.type_fill_patch_bottom = 3
	ui.coin_frames = _coin_frames()
	ui.coin_frame_seconds = 0.12
	ui.tileset = load("res://assets/dungeon/character and tileset/Dungeon_Tileset.png") as Texture2D
	ui.dungeon_room = _load_dungeon_room(ui.tileset)
	ui.door_texture = ui.tileset
	ui.arrow_texture = load("res://assets/dungeon/interface/arrow_1.png") as Texture2D
	ui.merge_icon = load("res://assets/ui/Icons/Icon_1.png") as Texture2D
	ui.projectile_human = load("res://assets/characters/humans/HumansProjectiles.png") as Texture2D
	ui.projectile_fairy = load("res://assets/characters/fairies/Outline/MiniFPProjectiles.png") as Texture2D
	ui.projectile_fire = load("res://assets/characters/familiars/mythical/FireBall-Sheet.png") as Texture2D
	ui.unit_display_scale = 3.0
	ui.projectile_scale = 2.5
	ui.projectile_speed = 420.0
	ui.melee_lunge_pixels = 10.0
	return ui
