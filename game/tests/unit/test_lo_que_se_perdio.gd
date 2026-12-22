extends GutTest
## lo-que-se-perdio with exactly 1 player, offline, through the real shell: the islands stood on as a
## joiner would be told them, and what the check of that world-state entry lets through.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COAST: StringName = &"coast_cay"

var settings_path: String = UserTmp.path("test_lo_que_se_perdio_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_a_lone_players_history_goes_into_the_world_state_once_each() -> void:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	for i: int in 20:
		shell.travel.history.arrive(COAST, 2, false)
		shell.travel.history.arrive(&"sandbar", 1, false)
	var texts: PackedStringArray = shell.travel.history_text()
	assert_eq(texts, PackedStringArray(["2|coast_cay", "1|sandbar"]), "each once, at its latest stay")
	var sent: Dictionary = CoopSession.checked_world_state(shell.session.join_state())
	assert_eq(sent.get("history"), texts)


func test_the_history_may_hold_more_islands_than_the_journey_has_stops() -> void:
	var many := PackedStringArray()
	for i: int in CoopSession.MAX_ISLAND_INDEX + 4:
		many.append("1|island_%d" % i)
	assert_eq(CoopSession.checked_world_state({"history": many}).get("history"), many)
	many.resize(CoopSession.MAX_HISTORY + 1)
	assert_false(CoopSession.checked_world_state({"history": many}).has("history"), "past the bound")
	assert_false(CoopSession.checked_world_state({"history": "1|sandbar"}).has("history"), "not a list")
