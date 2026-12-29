class_name Fsm
extends RefCounted

## Общий движок FSM. Переход делает exit текущего и enter следующего.

signal state_changed(from_id: StringName, to_id: StringName)

var current: FsmState
var current_id: StringName = &""
var _states: Dictionary = {}


func add_state(state: FsmState) -> void:
	_states[state.state_id] = state
	state.fsm = self


func start(state_id: StringName, payload: Variant = null) -> void:
	change_state(state_id, payload)


func change_state(state_id: StringName, payload: Variant = null) -> void:
	if not _states.has(state_id):
		push_error("FSM: нет состояния %s" % String(state_id))
		return
	var from_id := current_id
	if current != null:
		current.exit()
	current = _states[state_id]
	current_id = state_id
	current.enter(payload)
	state_changed.emit(from_id, state_id)


func tick(delta: float) -> void:
	if current != null:
		current.tick(delta)


func is_in(state_id: StringName) -> bool:
	return current_id == state_id
