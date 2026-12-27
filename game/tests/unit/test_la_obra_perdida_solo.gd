extends GutTest
## la-obra-perdida with exactly 1 player, offline (core-services "The lost work is given back"): a run left halfway
## begins its island again with nothing built, so most of what building it cost the body comes back too. What
## mistakes cost does not, and closing the game saves nobody.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SLACK: float = 0.5

var _shell: GameShell
var _path: String
var _share: float = RunSaveTuning.standard().work_back_share


func before_each() -> void:
	RunSave.enabled = true
	_path = UserTmp.path("test_la_obra_perdida.cfg")
	_forget()
	_shell = SHELL.instantiate() as GameShell
	_shell.settings_path = _path
	_shell.seed_source = func() -> int: return 7
	add_child_autofree(_shell)


func after_each() -> void:
	_shell._end_run()
	NetManager.leave()
	_forget()
	RunSave.enabled = false


func _forget() -> void:
	RunSave.new(Perfil.path_beside(_path)).forget()
	for base: String in [_path, Perfil.path_beside(_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base + end))


func _meters() -> SurvivalMeters:
	return _shell.session.body(1).meters


func _wear(thirst: float, hunger: float, energy: float) -> void:
	_meters().thirst = thirst
	_meters().hunger = hunger
	_meters().energy = energy


# As the game closed and opened again.
func _close_and_go_on() -> void:
	var keeper := RunSaveKeeper.of(_shell.session)
	assert_true(keeper.save())
	keeper._done = true
	_shell.back_to_title()
	await wait_process_frames(2)
	assert_true(_shell.go_on_solo())


func test_solo_most_of_what_the_lost_work_cost_comes_back() -> void:
	_shell.start_solo()
	assert_eq(_shell.session.peer_ids().size(), 1, "exactly one player")
	_wear(36.0, 60.0, 11.0)
	_meters().health = 42.0
	_meters().morale = 30.0
	await _close_and_go_on()
	for value: float in [_meters().thirst, _meters().hunger, _meters().energy] as Array[float]:
		assert_almost_eq(value, 100.0 * _share, SLACK)
	assert_almost_eq(_meters().health, 42.0, SLACK, "a bad step is not work")
	assert_almost_eq(_meters().morale, 30.0, SLACK)
	# Again and again on one island: each time worth less.
	_wear(0.5, 0.5, 0.5)
	await _close_and_go_on()
	assert_almost_eq(_meters().thirst, 100.0 * _share * _share, SLACK)
	assert_almost_eq(_meters().energy, 100.0 * _share * _share, SLACK)


func test_solo_who_worked_little_loses_nothing_to_it() -> void:
	_shell.start_solo()
	_wear(95.0, 97.0, 90.0)
	await _close_and_go_on()
	assert_almost_eq(_meters().thirst, 95.0, SLACK)
	assert_almost_eq(_meters().hunger, 97.0, SLACK)
	assert_almost_eq(_meters().energy, 90.0, SLACK)


# "Guardar y salir" says what comes back and what does not, and its longest question fits its window.
func test_solo_the_question_says_what_comes_back() -> void:
	_shell.start_solo()
	var menu: PauseMenu = _shell.hud.pause_menu
	var says: Dictionary[String, PackedStringArray] = {
		"es": ["La salud y las cosas que perdiste no vuelven", "la sed, el hambre y la energía quedan casi como cuando empezaste en ella, y lo dormido no se pierde"],
		"en": ["The health and the things you lost stay lost", "your thirst, hunger and energy are almost what you last started here with, and the sleep you got still counts"],
	}
	for locale: String in says:
		Habla.set_locale(locale)
		assert_true(menu.open())
		menu.ask_leave()
		var box := menu.view as ConfirmBox
		for part: String in says[locale]:
			assert_string_contains(box.line.text, part)
		box.line.text = "%s %s" % [Habla.t(PauseMenu.HERE_MIN) % 125, Habla.t(PauseMenu.LEAVE_LINE)]
		await wait_process_frames(2)
		var panel := box.get_node(^"%Panel") as Control
		assert_true(Rect2(0.0, 0.0, 640.0, 360.0).encloses(panel.get_global_rect()), "%s: %s" % [locale, panel.get_global_rect()])
		menu.resume()
	Habla.set_locale("es")


func test_solo_a_last_stand_goes_on_as_it_was() -> void:
	_shell.start_solo()
	_wear(0.0, 50.0, 40.0)
	_meters().health = 0.0
	_meters().last_stand = true
	_meters().downed_time_left_s = 6.0
	await _close_and_go_on()
	assert_true(_meters().last_stand)
	assert_almost_eq(_meters().thirst, 0.0, SLACK, "closing the game is no drink")
	assert_almost_eq(_meters().energy, 40.0, SLACK)


func test_nobody_goes_on_with_more_than_they_landed_with() -> void:
	var landed: Dictionary = {RunSnapshot.METERS: _some_meters(20.0, 40.0, 30.0), RunSnapshot.PLAYER: {}}
	RunSave._own_worst(landed, {"meters": _some_meters(90.0, 5.0, 100.0), "timed": [], "falls": 0, "lent": {}})
	var meters: Dictionary = landed[RunSnapshot.METERS]
	assert_almost_eq(float(meters[&"thirst"]), 20.0, 0.01, "what they drank is on the island again")
	assert_almost_eq(float(meters[&"hunger"]), 40.0 * _share, 0.01)
	assert_almost_eq(float(meters[&"energy"]), 30.0, 0.01)


func _some_meters(thirst: float, hunger: float, energy: float) -> Dictionary:
	var meters := SurvivalMeters.new()
	meters.tuning = SurvivalTuning.new()
	meters.thirst = thirst
	meters.hunger = hunger
	meters.energy = energy
	var out: Dictionary = RunSnapshot.fields_out(meters, RunSnapshot.KEPT[RunSnapshot.METERS])
	meters.free()
	return out


func test_a_companion_gets_its_water_and_food_back_too() -> void:
	var landed: Dictionary = {&"marisol": _member(80.0, 90.0, 100.0)}
	RunSave._companions(landed, {&"marisol": _member(3.0, 88.0, 35.0)}, {})
	var state: Dictionary = landed[&"marisol"][&"state"]
	assert_almost_eq(float(state["thirst"]), 80.0 * _share, 0.01)
	assert_almost_eq(float(state["hunger"]), 88.0, 0.01)
	assert_almost_eq(float(state["health"]), 35.0, 0.01, "nor does its health come back")


func _member(thirst: float, hunger: float, health: float) -> Dictionary:
	return {&"fate": EndingRoleData.NpcEndState.ANY, &"where": &"", &"state": {"thirst": thirst, "hunger": hunger, "health": health, "statuses": []}}


func test_each_of_a_party_gets_their_own_back() -> void:
	var rows: Dictionary = {}
	var later: Dictionary = {}
	for id: String in ["host", "guest"]:
		var landed: float = 100.0 if id == "host" else 60.0
		rows[id] = {"bag": [], "state": {RunSnapshot.METERS: _some_meters(landed, landed, landed), RunSnapshot.PLAYER: {}},
				"captive": false, "dead": false, "cause": &"", "pinta": 0}
		later[id] = {"meters": _some_meters(10.0, 10.0, 10.0), "timed": [], "falls": 0, "lent": {}, "own": {}, "captive": false, "dead": false}
	var kept: Dictionary = {"arrival": {"host": "host", "players": rows, "landing": {}, "state": {&"members": {},
			RunSnapshot.RECORD: {&"flags": {}}}}, "now": {"players": later, "items": {}, "members": {}, "flags": {},
			"captive": false, "sky": {}, "played_s": 0.0, "stay_s": 0.0, "removed": [], "causes": {}}}
	var run: Dictionary = PartySave.new(Perfil.path_beside(_path)).worst(kept)
	assert_almost_eq(float(run["players"]["host"]["state"][RunSnapshot.METERS][&"thirst"]), 100.0 * _share, 0.01)
	assert_almost_eq(float(run["players"]["guest"]["state"][RunSnapshot.METERS][&"thirst"]), 60.0 * _share, 0.01)
