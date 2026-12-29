class_name WindowMachine
extends RefCounted

## Машина окон во вью: какое окно видно.

signal window_changed(window_id: StringName)

var current: StringName = &""


func show_window(window_id: StringName) -> void:
	current = window_id
	window_changed.emit(window_id)
