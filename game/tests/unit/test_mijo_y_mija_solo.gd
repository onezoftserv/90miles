extends GutTest
## mijo-y-mija with exactly 1 player, offline, through the real shell: whoever picks the woman is told
## "mija", is "Balsera" with no name of her own, reads her own words on the HUD, sleeps in the family's bed
## with her own head on the pillow, sees herself where a trade is picked and in Recuerdos, and comes to a
## summary that is about her. Going back to the man goes back in everything.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const HER: String = "body_woman:0:hair_6"

var settings_path: String = UserTmp.path("test_mijo_y_mija_solo.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _open(pinta: String) -> void:
	var stored := GameSettings.new(settings_path)
	stored.name_asked = true
	stored.pinta = pinta
	stored.save()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)


func _run() -> PlayerBody:
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_physics_frames(2)
	return shell.session.body(CoopSession.HOST_ID)


func test_the_words_change_with_the_look_and_back() -> void:
	_open("")
	assert_false(Habla.woman, "the seat's own look is a man's")
	shell.show_settings()
	var ajustes := shell.screen as SettingsScreen
	assert_eq(ajustes.name_field.text, "Balsero")
	ajustes.open_pinta()
	ajustes.pinta_screen.step(0, 1)
	assert_true(Habla.woman, "the moment she is picked")
	assert_eq(Habla.said("Agua, mijo."), "Agua, mija.")
	ajustes.pinta_screen.close()
	assert_eq(ajustes.name_field.text, "Balsera")
	assert_eq(shell.settings.player_name, "Balsero", "kept as every program knows it")
	ajustes.open_pinta()
	ajustes.pinta_screen.step(0, 1)
	assert_false(Habla.woman, "and back")
	ajustes.pinta_screen.close()
	assert_eq(ajustes.name_field.text, "Balsero")


func test_a_whole_run_talks_to_her() -> void:
	_open(HER)
	assert_true(Habla.woman, "from the title on, as she left it")
	var body: PlayerBody = await _run()
	assert_true(body.is_woman())
	assert_true(Habla.woman)
	assert_eq(shell.session.player_name(CoopSession.HOST_ID), "Balsera")
	var hud := shell.find_children("*", "MetersHud", true, false)[0] as MetersHud
	assert_eq(hud._soaked_row.word.text, "Mojá")
	assert_eq(hud._stung_row.word.text, "Picá")
	shell.settings.language = "en"
	shell.apply_language()
	await wait_process_frames(1)
	assert_eq(hud._soaked_row.word.text, "Soaked", "the row follows the language in the middle of a run")
	shell.settings.language = "es"
	shell.apply_language()
	await wait_process_frames(1)
	assert_eq(hud._soaked_row.word.text, "Mojá")
	assert_eq(HablaVoice.of(body).pitch, HablaVoice.of_player(0, true).pitch, "in her own voice")
	assert_gt(HablaVoice.of(body).pitch, HablaVoice.of_player(0, false).pitch)
	# The sea takes her.
	body.meters.death_cause = &"thirst"
	body.meters.dead = true
	assert_true(await wait_until(func() -> bool: return shell.flow == GameShell.Flow.SUMMARY, 10.0))
	var summary := shell.screen as SummaryScreen
	for shown: String in _texts(summary):
		assert_false(shown.contains("|"), "a mark on the summary: %s" % shown)
	assert_true(Habla.woman, "her words last through the summary")
	assert_eq(summary._pinta, HER)
	assert_true(await wait_until(summary.accepts_presses, 5.0))
	summary.open_recuerdos()
	assert_eq(summary.recuerdos.pinta, HER, "and Recuerdos shows her")
	# Another look for the next run changes the words beside it at once, not only the next run's.
	summary.recuerdos.back_requested.emit()
	summary.open_pinta()
	(summary.window as PintaScreen).step(0, 1)
	assert_false(Habla.woman, "the man she picked for the next run")
	(summary.window as PintaScreen).step(0, 1)
	assert_true(Habla.woman)


func _texts(from: Node) -> PackedStringArray:
	var found: PackedStringArray = []
	for node: Node in from.find_children("*", "", true, false):
		var shown: String = LanguageWatch.shown_text(node)
		if not shown.is_empty():
			found.append(shown)
	return found


func test_the_lobby_and_the_summary_name_her_trade() -> void:
	_open("")
	shell.settings.background_id = &"maestro"
	var lobby := (load("res://scenes/shell/lobby_screen.tscn") as PackedScene).instantiate() as LobbyScreen
	add_child_autofree(lobby)
	lobby.settings = shell.settings
	assert_string_contains(lobby.oficio_button.text, "Maestro")
	lobby.ask_pinta()
	lobby.pinta_screen.step(0, 1)
	lobby.pinta_screen.close()
	assert_string_contains(lobby.oficio_button.text, "Maestra")
	lobby.ask_oficio()
	var teacher: String = lobby.oficio_screen.lines_of(&"maestro")[lobby.oficio_screen.description]
	assert_eq(teacher, Habla.field(GameState.content.get_entry(OficioScreen.CONTENT_TYPE, &"maestro"), "description", true))
	var summary := (load("res://scenes/shell/summary_screen.tscn") as PackedScene).instantiate() as SummaryScreen
	add_child_autofree(summary)
	summary.settings = shell.settings
	Habla.woman = false
	assert_string_contains(summary.sets_out_with(), "Maestra", "the next run's, whoever this one was")


func test_recuerdos_from_the_lobby_draws_the_players_own_seat() -> void:
	_open("")
	var lobby := (load("res://scenes/shell/lobby_screen.tscn") as PackedScene).instantiate() as LobbyScreen
	add_child_autofree(lobby)
	lobby.settings = shell.settings
	lobby.perfil_source = func() -> Perfil: return Perfil.new("")
	lobby.own_id = 2
	lobby.show_roster({1: "Papo", 2: "Balsero"} as Dictionary[int, String], 1, {1: [0, ""], 2: [1, ""]} as Dictionary[int, Array])
	assert_eq(lobby.own_slot(), 1)
	lobby.ask_recuerdos()
	assert_eq(lobby.recuerdos.slot, 1, "seat 2's own look, which is a woman's")
	assert_eq((lobby.recuerdos.find_children("*", "EndingStamp", true, false)[0] as EndingStamp).slot, 1)


# --- the pictures ------------------------------------------------------------------------------------

func test_the_familys_bed_holds_who_sleeps_in_it() -> void:
	var him: Image = FamilyBedLook.slept_in([{"slot": 0, "pinta": ""}] as Array[Dictionary]).get_image()
	var her: Image = FamilyBedLook.slept_in([{"slot": 0, "pinta": HER}] as Array[Dictionary]).get_image()
	assert_eq(him.get_size(), Vector2i(44, 40))
	assert_gt(_apart(him, her), 40, "her head is not his")
	var two: Image = FamilyBedLook.slept_in([{"slot": 0, "pinta": HER}, {"slot": 0, "pinta": ""}] as Array[Dictionary]).get_image()
	assert_gt(_apart(her, two), 40, "two sleep, two are seen")
	# Under the one blanket and inside the net, however many they are.
	var bare: Image = Bed.ART.get_frame_texture(Bed.LOOK_SLEPT, 0).get_image()
	var four: Image = FamilyBedLook.slept_in([{"slot": 0, "pinta": ""}, {"slot": 1, "pinta": ""}, {"slot": 2, "pinta": ""}, {"slot": 3, "pinta": ""}] as Array[Dictionary]).get_image()
	assert_eq(_apart(bare.get_region(Rect2i(0, 28, 44, 12)), four.get_region(Rect2i(0, 28, 44, 12))), 0, "the bed is the same")
	var out: int = 0
	for y: int in 40:
		for x: int in 44:
			out += int((bare.get_pixel(x, y).a > 0.0) != (four.get_pixel(x, y).a > 0.0))
	assert_eq(out, 0, "nobody sticks out of the net")


func test_where_a_trade_is_picked_she_stands_in_the_place() -> void:
	_open("")
	var picker := (load("res://scenes/shell/oficio_screen.tscn") as PackedScene).instantiate() as OficioScreen
	add_child_autofree(picker)
	picker.ask(shell.settings, 1)
	assert_eq(picker.place.slot, 1, "seat 2 has its own woman")
	var second: Image = picker.place.figure.sprite_frames.get_frame_texture(&"idle_down", 0).get_image().duplicate()
	picker.place.show_place(null, "", false, 0)
	assert_eq(picker.place.slot, 0)
	assert_gt(_apart(second, picker.place.figure.sprite_frames.get_frame_texture(&"idle_down", 0).get_image()), 40)


func test_the_endings_kept_in_recuerdos_show_her() -> void:
	var catalog: ContentCatalog = GameState.content
	var id: StringName = EndingScene.IDS[DataEnums.Ending.SOLO]
	var seen: Array[Image] = []
	for look: Array in [[0, ""], [1, ""], [0, HER]]:
		var made: EndingPicture = autofree(EndingPicture.for_album(id, look[1], catalog, look[0]))
		var figure := made.figures()[0].find_children("*", "AnimatedSprite2D", true, false)
		var drawn: Texture2D = (figure[0] as AnimatedSprite2D).sprite_frames.get_frame_texture((figure[0] as AnimatedSprite2D).animation, 0) if not figure.is_empty() else (made.figures()[0].get_node(^"Sprite") as Sprite2D).texture
		seen.append(drawn.get_image().duplicate())
	assert_gt(_apart(seen[0], seen[1]), 40, "seat 2's own woman")
	assert_gt(_apart(seen[0], seen[2]), 40, "and the one she picked")


func _apart(one: Image, other: Image) -> int:
	var count: int = 0
	for y: int in one.get_height():
		for x: int in one.get_width():
			var a: Color = one.get_pixel(x, y)
			var b: Color = other.get_pixel(x, y)
			count += int(not (a.a == 0.0 and b.a == 0.0) and not a.is_equal_approx(b))
	return count
