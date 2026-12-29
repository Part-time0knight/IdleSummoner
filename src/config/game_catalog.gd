class_name GameCatalog
extends Resource

## Корневой каталог забега. Сборка загружает его и отдаёт слоям.

@export var stats: StatsConfig
@export var rarity_common: RarityStats
@export var rarity_rare: RarityStats
@export var rarity_legendary: RarityStats
@export var pets: PetCatalog
@export var heroes: HeroCatalog
@export var gold: GoldConfig
@export var rooms: RoomGenConfig
@export var open_rules: OpenRules
@export var art_packs: ArtPackCatalog
@export var ui: UiArtConfig


func rarity_block(rarity: StringName) -> RarityStats:
	match rarity:
		GameIds.RARITY_RARE:
			return rarity_rare
		GameIds.RARITY_LEGENDARY:
			return rarity_legendary
		_:
			return rarity_common
