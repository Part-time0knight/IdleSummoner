class_name GameIds
extends Object

## Стабильные идентификаторы типов, статов, редкостей и сторон.

const TYPE_FAIRY := &"fairy"
const TYPE_FAMILIAR := &"familiar"
const TYPE_HUMAN := &"human"

const RARITY_COMMON := &"common"
const RARITY_RARE := &"rare"
const RARITY_LEGENDARY := &"legendary"

const SIDE_PLAYER := &"player"
const SIDE_ENEMY := &"enemy"

const STAT_ATTACK := &"attack"
const STAT_DEFENSE := &"defense"
const STAT_ATTACK_SPEED := &"attack_speed"
const STAT_HP := &"hp"
const STAT_MAGIC := &"magic"
const STAT_CHARISMA := &"charisma"
const STAT_CRIT_CHANCE := &"crit_chance"
const STAT_CRIT_MULT := &"crit_mult"

const HERO_KHIARA := &"khiara"
const HERO_QUIXOTE := &"quixote"
const HERO_SLY_FOX := &"sly_fox"

const ABILITY_BASIC := &"basic"
const ABILITY_ACTIVE := &"active"
const ABILITY_PASSIVE := &"passive"

const WINDOW_HERO_SELECT := &"hero_select"
const WINDOW_COMBAT := &"combat"
const WINDOW_PET_PICK := &"pet_pick"
const WINDOW_DOORS := &"doors"
const WINDOW_RUN_COMPLETE := &"run_complete"

static func all_types() -> Array[StringName]:
	return [TYPE_FAIRY, TYPE_FAMILIAR, TYPE_HUMAN]


static func all_upgrade_stats(include_charisma: bool) -> Array[StringName]:
	var stats: Array[StringName] = [
		STAT_ATTACK,
		STAT_DEFENSE,
		STAT_ATTACK_SPEED,
		STAT_HP,
		STAT_MAGIC,
		STAT_CRIT_CHANCE,
		STAT_CRIT_MULT,
	]
	if include_charisma:
		stats.append(STAT_CHARISMA)
	return stats


static func type_fill_color(creature_type: StringName) -> Color:
	match creature_type:
		TYPE_FAIRY:
			return Color(0.42, 0.86, 0.38)
		TYPE_FAMILIAR:
			return Color(0.38, 0.62, 0.98)
		TYPE_HUMAN:
			return Color(0.86, 0.86, 0.82)
		_:
			return Color.WHITE


static func type_outline_color(creature_type: StringName) -> Color:
	var fill := type_fill_color(creature_type)
	var luma := fill.r * 0.299 + fill.g * 0.587 + fill.b * 0.114
	if luma >= 0.55:
		return Color(0.08, 0.05, 0.04)
	return Color.WHITE


static func type_display_name(creature_type: StringName) -> String:
	match creature_type:
		TYPE_FAIRY:
			return "Феи"
		TYPE_FAMILIAR:
			return "Фамильяры"
		TYPE_HUMAN:
			return "Люди"
		_:
			return String(creature_type)


static func rarity_display_name(rarity: StringName) -> String:
	match rarity:
		RARITY_COMMON:
			return "Обычный"
		RARITY_RARE:
			return "Редкий"
		RARITY_LEGENDARY:
			return "Легендарный"
		_:
			return String(rarity)


static func stat_display_name(stat_id: StringName) -> String:
	match stat_id:
		STAT_ATTACK:
			return "Атака"
		STAT_DEFENSE:
			return "Защита"
		STAT_ATTACK_SPEED:
			return "Скор. атаки"
		STAT_HP:
			return "Хиты"
		STAT_MAGIC:
			return "Сила магии"
		STAT_CHARISMA:
			return "Харизма"
		STAT_CRIT_CHANCE:
			return "Шанс крита"
		STAT_CRIT_MULT:
			return "Множ. крита"
		_:
			return String(stat_id)
