extends GutTest
## los-viajes-del-grupo (ui-shell "What the group has behind it"): the lobby after "Otra vez" says which trip of
## the group it is and how far it got, and only a landing gets to the last mile. Exactly 1 player, offline, but
## for the lobby shown by hand. The host-and-client cases are in test_los_viajes_del_grupo_net.gd.

const LOBBY_SCENE: PackedScene = preload("res://scenes/shell/lobby_screen.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_los_viajes_del_grupo.cfg")


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_a_run_alone_is_no_trip_of_a_group() -> void:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 0
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body: PlayerBody = shell.session.body(1)
	body.player_input.enabled = false
	body.meters.solo = true
	body.meters.thirst = 0.0
	body.meters.health = 2.0
	body.meters.tick(1.0, MeterContext.new())
	body.meters.tick(12.0, MeterContext.new())
	await wait_until(func() -> bool: return shell.screen is SummaryScreen, 3.0)
	assert_true(shell.screen is SummaryScreen)
	assert_eq(shell._party_runs, 0)


func test_the_rematch_lobby_says_what_the_group_has_behind_it() -> void:
	var lobby := LOBBY_SCENE.instantiate() as LobbyScreen
	add_child_autofree(lobby)
	lobby.rematch = true
	lobby.show_party(3, 45)
	assert_eq(lobby.rematch_line.text, "Viaje 3 de este grupo. Lo más lejos: milla 45.")
	assert_true(lobby.rematch_line.visible)
	lobby.show_party(2, 0)
	assert_eq(lobby.rematch_line.text, "Viaje 2 de este grupo. Lo más lejos: todavía se ve Cuba.", "a group that never left the first cay")
	lobby.show_party(4, Journey.total_miles())
	assert_eq(lobby.rematch_line.text, "Viaje 4 de este grupo, que ya sabe llegar.")


# hasta-donde-llegaste: the miles round up, and the last one is the beach.
func test_solo_only_a_landing_gets_to_the_last_mile() -> void:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.sea_mile = Journey.total_miles()
	assert_eq(shell._furthest_mile(), Journey.total_miles() - 1, "lost in the breakers")
	shell.travel.landed = true
	assert_eq(shell._furthest_mile(), Journey.total_miles())
	shell.back_to_title()


# A build before this one could keep the last mile for a raft lost in the breakers.
func test_solo_a_profile_that_never_landed_stops_short_of_the_beach() -> void:
	var path: String = Perfil.path_beside(settings_path)
	var perfil := Perfil.load_from(path)
	perfil.keep_mile(Journey.total_miles())
	perfil.keep_run(false, Journey.island_count())
	assert_eq(Perfil.load_from(path).best_mile, Journey.total_miles() - 1)
	Perfil.load_from(path).keep_run(true, Journey.island_count())
	assert_eq(Perfil.load_from(path).best_mile, Journey.total_miles(), "and a landing gives it")
