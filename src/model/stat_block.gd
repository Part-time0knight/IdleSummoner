class_name StatBlock
extends RefCounted

## Runtime-статы юнита. Числа считает сервис прокачки из конфига.

var attack: float = 1.0
var defense: float = 0.0
var attack_speed: float = 1.0
var max_hp: float = 100.0
var magic: float = 1.0
var crit_chance: float = 5.0
var crit_mult: float = 1.5
var charisma: int = 1


func duplicate_block() -> StatBlock:
	var copy := StatBlock.new()
	copy.attack = attack
	copy.defense = defense
	copy.attack_speed = attack_speed
	copy.max_hp = max_hp
	copy.magic = magic
	copy.crit_chance = crit_chance
	copy.crit_mult = crit_mult
	copy.charisma = charisma
	return copy


func value_of(stat_id: StringName) -> float:
	match stat_id:
		GameIds.STAT_ATTACK:
			return attack
		GameIds.STAT_DEFENSE:
			return defense
		GameIds.STAT_ATTACK_SPEED:
			return attack_speed
		GameIds.STAT_HP:
			return max_hp
		GameIds.STAT_MAGIC:
			return magic
		GameIds.STAT_CRIT_CHANCE:
			return crit_chance
		GameIds.STAT_CRIT_MULT:
			return crit_mult
		GameIds.STAT_CHARISMA:
			return float(charisma)
		_:
			return 0.0
