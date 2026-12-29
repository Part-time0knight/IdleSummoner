class_name PetPickState
extends FsmState

## После победы обязательно выбрать одного пета из сражавшихся.


func _init() -> void:
	state_id = GameFsm.PET_PICK


func enter(_payload: Variant = null) -> void:
	var game := fsm as GameFsm
	game.session.combat_enabled = false
	game.session.management_enabled = false
	game.windows.show_window(GameIds.WINDOW_PET_PICK)


func pick_pet(species_id: StringName) -> void:
	var game := fsm as GameFsm
	if not game.session.pick_pet(species_id):
		return
	if game.session.run.run_won:
		fsm.change_state(GameFsm.RUN_COMPLETE)
	else:
		fsm.change_state(GameFsm.DOOR_CHOICE)
