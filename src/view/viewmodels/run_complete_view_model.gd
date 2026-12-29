class_name RunCompleteViewModel
extends RefCounted

var _session: GameSession
var _fsm: GameFsm
var summary: String = ""


func setup(session: GameSession, fsm: GameFsm) -> void:
	_session = session
	_fsm = fsm


func rebuild() -> void:
	var hero := _session.run.hero_def()
	var hero_name := hero.display_name if hero else "?"
	summary = "Забег завершён\n%s\nКомнат пройдено: %d\nЗолото: %d\nПетов: %d" % [
		hero_name,
		_session.run.rooms_cleared,
		_session.run.gold,
		_session.run.pets.size(),
	]


func return_to_heroes() -> void:
	_fsm.return_to_heroes()
