class_name OpenRules
extends Resource

## Prototype: открытые числа GDD. Не переносить в GDD.

@export var comment: String = "prototype"
@export var described_ability_cooldown: float = 4.0
@export var khiara_entangle_chance: float = 0.20
@export var fox_extra_attack_chance_per_familiar: float = 0.10
@export var pikeman_pierce_chance: float = 0.25
@export var seasons_every_n_hits: int = 4
@export var seasons_exact_damage: float = 2.0
@export var unity_tie_break: Array[StringName] = [&"companion", &"nature_chaos"]
@export var enemy_charisma: int = 6
@export var enemy_pet_count_base: int = 1
@export var enemy_pet_count_every_rooms: int = 5
@export var difficulty_upgrade_per_room: int = 1
@export var boss_extra_upgrades: int = 5
@export var room1_enemy_stat_scale: float = 0.45
@export var starter_pets_count_charisma: bool = true
@export var starter_pets_start_on_field: bool = true
@export var merge_between_fights_only: bool = true
@export var merge_max_rank: int = 3
@export var combat_pause_enabled: bool = false
@export var bear_rend_bonus_per_hit: float = 0.10
@export var bear_rend_bonus_cap: float = 1.0
@export var kitsune_reset_chance: float = 0.30
@export var griffin_as_slow: float = 0.30
@export var griffin_slow_ability_uses: int = 3
@export var pixie_stun_seconds: float = 2.0
@export var treant_iron_bark_reduction: float = 0.20
@export var treant_redirect_chance: float = 0.30
@export var nymph_song_damage_bonus: float = 0.10
@export var nymph_slow: float = 0.30
@export var nymph_slow_seconds: float = 6.0
@export var pikeman_formation_per_ally: float = 0.05
@export var archer_aimed_bonus: float = 0.50
@export var archer_double_chance: float = 0.30
@export var mage_shield_chance: float = 0.20
@export var swash_armor_ignore: float = 0.20
@export var swash_judgment_chance: float = 0.30
@export var companion_damage_per_level: float = 0.10
@export var nature_chaos_magic_per_level: float = 0.10
@export var appear_seconds: float = 0.25
@export var debug_skip_enabled: bool = true
@export var creature_test_unit_rank: int = 1
@export var creature_test_dummy_id: StringName = &"pikeman"
