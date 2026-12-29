class_name UnitFsm
extends Fsm

## Вложенная FSM юнита: появление, бой, вывод из строя.

const APPEAR := &"appear"
const COMBAT := &"combat"
const DOWNED := &"downed"


func setup_states() -> void:
	add_state(_make(APPEAR))
	add_state(_make(COMBAT))
	add_state(_make(DOWNED))


func _make(id: StringName) -> FsmState:
	var state := FsmState.new()
	state.setup(self, id)
	return state
