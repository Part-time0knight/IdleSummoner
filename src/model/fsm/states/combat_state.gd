class_name CombatState
extends FsmState

## Автобой комнаты. Победа — выбор пета, смерть — откат.


func _init() -> void:
	state_id = GameFsm.COMBAT


func enter(_payload: Variant = null) -> void:
	var game := fsm as GameFsm
	game.windows.show_window(GameIds.WINDOW_COMBAT)
	if not game.session.combat.combat_won.is_connected(_on_won):
		game.session.combat.combat_won.connect(_on_won)
	if not game.session.combat.combat_lost.is_connected(_on_lost):
		game.session.combat.combat_lost.connect(_on_lost)
	game.session.begin_combat()


func exit() -> void:
	var game := fsm as GameFsm
	if game.session.combat.combat_won.is_connected(_on_won):
		game.session.combat.combat_won.disconnect(_on_won)
	if game.session.combat.combat_lost.is_connected(_on_lost):
		game.session.combat.combat_lost.disconnect(_on_lost)
	game.session.combat_enabled = false


func tick(delta: float) -> void:
	var game := fsm as GameFsm
	game.session.tick(delta)


func _on_won() -> void:
	var game := fsm as GameFsm
	game.session.collect_defeated_species()
	game.session.finish_return_fight_cycle()
	fsm.change_state(GameFsm.PET_PICK)


func _on_lost() -> void:
	var game := fsm as GameFsm
	game.session.apply_death_rollback()
	game.windows.show_window(GameIds.WINDOW_COMBAT)
