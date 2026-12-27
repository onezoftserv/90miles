extends GutTest
## cual-es-cual with exactly 1 player: hosting alone and playing alone, offline, nothing says which one is you, no
## name goes over anybody, the look and the colour are the ones there always were, and what the host remembers of
## their friends stays in the settings through a run.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_cual_es_cual_solo.cfg")
var shell: GameShell


func before_each() -> void:
	WeatherManager.stop()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	shell.port = 0
	var settings := GameSettings.new(settings_path)
	settings.player_name = "Yuni"
	settings.name_asked = true
	settings.remember_seat("papo", 2)
	settings.save()
	add_child(shell)


func after_each() -> void:
	shell._end_run()
	shell.free()
	NetManager.leave()
	WeatherManager.stop()
	get_tree().paused = false
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_playing_alone_nothing_is_marked_and_nobody_is_changed() -> void:
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_physics_frames(2)
	var session: CoopSession = shell.session
	assert_not_null(session)
	if session == null:
		return
	var me: PlayerBody = session.body(CoopSession.HOST_ID)
	assert_eq([me.look_slot, me.pinta], [0, ""], "the look of always")
	assert_eq(get_tree().get_nodes_in_group(NameTag.GROUP).size(), 0, "no name over anybody")
	assert_not_null(NightDarkness.of(session))
	me.movement_state = MovementStep.Move.SWIM
	assert_false(HardToSee.is_so(session, 2, me), "one head is nobody else's")
	var page := (load("res://scenes/shell/map_page.tscn") as PackedScene).instantiate() as MapPage
	add_child_autofree(page)
	MapKeeper.of(session).step()
	page.bind(session)
	assert_eq(page.legend(), MapPage.LEGEND, "the map's legend as it was")
	assert_eq(page.party_marks().size(), 1)


func test_hosting_alone_one_is_who_one_always_was() -> void:
	(shell.screen as TitleScreen).host_requested.emit()
	await wait_process_frames(2)
	var lobby := shell.screen as LobbyScreen
	assert_not_null(lobby)
	if lobby == null:
		return
	assert_eq(shell.session.looks_aboard(), {1: [0, ""]} as Dictionary[int, Array])
	assert_false(lobby.crew.you_rect().has_area())
	lobby.ask_pinta()
	assert_false(lobby.pinta_screen.friends_row.visible, "nobody to show")
	assert_string_starts_with(lobby.pinta_screen.note.text, PintaScreen.SLOT_NOTE)
	lobby.pinta_screen.close()
	assert_eq(shell.session.looks_before, {"papo": 2} as Dictionary[String, int], "who may come")
	lobby.start_requested.emit()
	assert_true(await wait_until(func() -> bool: return shell.session.body(1) != null, 5.0))
	assert_eq(shell.session.body(1).look_slot, 0)
	assert_eq(GameSettings.load_from(settings_path).crew, {"papo": 2} as Dictionary[String, int])
