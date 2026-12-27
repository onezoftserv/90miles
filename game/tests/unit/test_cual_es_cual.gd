extends GutTest
## cual-es-cual (ui-shell "Tu pinta", "The lobby's raft", "A friend hard to make out has their name over them",
## "Whose arrow it is", "The map is a chart", coop-networking "Looks in the lobby", "Names aboard are told apart"): four friends who want
## to look different from each other do. What several real peers share is in test_cual_es_cual_net.gd and 1 player
## in test_cual_es_cual_solo.gd.

const LOBBY_SCENE: PackedScene = preload("res://scenes/shell/lobby_screen.tscn")
const PINTA_SCENE: PackedScene = preload("res://scenes/shell/pinta_screen.tscn")
const MAP_SCENE: PackedScene = preload("res://scenes/shell/map_page.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
const GUEST: int = 7
## The usual heads of the four seats.
const USUAL: Array[StringName] = [&"hair_0", &"hair_6", &"hair_3", &"hair_2"]

var settings_path: String = UserTmp.path("test_cual_es_cual.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(200.0)


func after_each() -> void:
	Habla.set_locale("es")
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _lobby(own: int = CoopSession.HOST_ID) -> LobbyScreen:
	var lobby := LOBBY_SCENE.instantiate() as LobbyScreen
	lobby.is_host = own == CoopSession.HOST_ID
	lobby.own_id = own
	lobby.settings = GameSettings.new(settings_path)
	lobby.perfil_source = func() -> Perfil: return Perfil.load_from(Perfil.path_beside(settings_path))
	add_child_autofree(lobby)
	return lobby


func _four() -> Dictionary[int, String]:
	return {1: "Wwwwwwwwwwwwwwww", 5: "Papo", 6: "Dayana", GUEST: "El Flaco de la B"} as Dictionary[int, String]


func _hairs_of(looks: Dictionary[int, Array]) -> Array[StringName]:
	return CrewLooks.hairs(looks)


# --- the looks the host deals ----------------------------------------------------------------------------

func test_the_four_usual_heads_are_four_and_stay_as_they_were() -> void:
	var looks := CrewLooks.deal([1, 5, 6, GUEST] as Array[int], {} as Dictionary[int, int], {} as Dictionary[int, String])
	assert_eq(_hairs_of(looks), USUAL)
	for peer_id: int in looks:
		assert_eq(looks[peer_id][1], "", "nobody's look is touched for nothing")


func test_whoever_picked_none_never_has_a_friends_hair() -> void:
	for seat: int in 4:
		for picked: StringName in Pinta.HAIRS:
			var peers: Array[int] = [1, 5, 6, GUEST]
			var pinta: String = Pinta.make(&"body_woman", 1, picked)
			var looks := CrewLooks.deal(peers, {} as Dictionary[int, int], {peers[seat]: pinta} as Dictionary[int, String])
			assert_eq(looks[peers[seat]], [seat, pinta], "a picked look is theirs")
			var seen: Dictionary[StringName, bool] = {}
			for hair: StringName in _hairs_of(looks):
				seen[hair] = true
			assert_eq(seen.size(), 4, "%s on seat %d: %s" % [picked, seat, looks])
			for other: int in 4:
				var usual: String = Pinta.from_look(BodyArt.standard().look_for_slot(other))
				var given: String = looks[peers[other]][1]
				if other != seat and not given.is_empty():
					assert_eq([Pinta.body_of(given), Pinta.skin_of(given)], [Pinta.body_of(usual), Pinta.skin_of(usual)], "only the hair is another")


func test_two_who_picked_the_same_hair_keep_it() -> void:
	var same: Dictionary[int, String] = {1: "body_man:0:hair_5", 5: "body_woman:2:hair_5"}
	var looks := CrewLooks.deal([1, 5] as Array[int], {} as Dictionary[int, int], same)
	assert_eq([looks[1][1], looks[5][1]], [same[1], same[5]])


func test_a_dealt_hair_keeps_what_its_player_flies() -> void:
	var flag: String = String(LaBalsa.wares().flags[0].id)
	var flown: String = Pinta.with_flag("", flag)
	assert_eq(CrewLooks.unlike(1, flown, [&"hair_0"] as Array[StringName]), flown)
	var given: String = CrewLooks.unlike(1, flown, [&"hair_6"] as Array[StringName])
	assert_eq(Pinta.flag_of(given), flag)
	assert_eq(Pinta.hair_of(given), &"hair_2", "the other hair a woman usually has")


# --- the lobby and the look window -----------------------------------------------------------------------

func test_an_arrow_says_which_one_is_you() -> void:
	for own: int in [1, 6]:
		var lobby := _lobby(own)
		lobby.show_roster({own: "Yuni"} as Dictionary[int, String], own)
		assert_false(lobby.crew.you_rect().has_area(), "alone there is nobody to be taken for")
		lobby.show_roster(_four(), 1, {1: [0, ""], 5: [1, ""], 6: [2, ""], GUEST: [3, ""]} as Dictionary[int, Array])
		var arrow: Rect2 = lobby.crew.you_rect()
		assert_almost_eq(arrow.get_center().x, LobbyCrew.feet_of(0 if own == 1 else 2).x, 1.0)
		assert_gte(arrow.position.y, 1.0, "inside the picture, with its dark line")
		assert_lte(arrow.end.y + 1.0, LobbyCrew.feet_of(0).y - 32.0, "over the tallest hat")


func test_whoever_comes_back_stands_where_they_stood() -> void:
	var lobby := _lobby()
	var roster: Dictionary[int, String] = {1: "Yuni", 6: "Dayana", GUEST: "Tito", 9: "Papo"}
	lobby.show_roster(roster, 1, {1: [0, ""], 6: [2, ""], GUEST: [3, ""], 9: [1, ""]} as Dictionary[int, Array])
	assert_eq(lobby.rows(), ["Yuni (hospeda)", "Papo", "Dayana", "Tito"] as Array[String])
	lobby.show_roster(roster, 1)
	assert_eq(lobby.rows(), ["Yuni (hospeda)", "Dayana", "Tito", "Papo"] as Array[String], "as they joined, where nothing says how they look")


func test_a_name_is_nobodys_to_translate() -> void:
	Habla.set_locale("en")
	var lobby := _lobby()
	lobby.show_roster({1: "Salir", 5: "Libre"} as Dictionary[int, String])
	await wait_process_frames(2)
	for seat: int in 2:
		assert_false((lobby._rows.get_child(seat) as Label).can_auto_translate(), "a player's name stays as they wrote it")
	assert_true((lobby._rows.get_child(2) as Label).can_auto_translate(), "a free seat is the menu's word")
	for scene: String in ["res://scenes/ui/name_tag.tscn", "res://scenes/ui/teammate_block.tscn"]:
		var node := (load(scene) as PackedScene).instantiate()
		add_child_autofree(node)
		assert_false(((node as NameTag).label if node is NameTag else (node as TeammateBlock).name_label).can_auto_translate(), scene)


func test_down_from_ones_own_goes_to_the_start_and_never_to_closing_the_game() -> void:
	var lobby := _lobby()
	await wait_process_frames(2)
	for button: Button in [lobby.oficio_button, lobby.pinta_button, lobby.recuerdos_button]:
		assert_true(button.visible)
		assert_same(button.find_valid_focus_neighbor(SIDE_BOTTOM), lobby.start_button, button.text)
	var guest := _lobby(GUEST)
	await wait_process_frames(2)
	assert_same(guest.pinta_button.find_valid_focus_neighbor(SIDE_BOTTOM), guest.leave_button, "a guest has that one alone")


func test_the_look_window_shows_the_friends_and_says_whose_hair_one_has() -> void:
	var lobby := _lobby(GUEST)
	var looks: Dictionary[int, Array] = {1: [0, "body_woman:0:hair_4"], 5: [1, ""], 6: [2, "body_man:1:hair_5"], GUEST: [3, ""]}
	for language: String in ["es", "en"]:
		Habla.set_locale(language)
		lobby.settings.pinta = ""
		lobby.show_roster(_four(), 1, looks)
		lobby.ask_pinta()
		var window: PintaScreen = lobby.pinta_screen
		await wait_process_frames(3)
		assert_true(window.friends_row.visible)
		assert_eq(window.friends_row.get_child_count(), 3, "everybody else aboard")
		assert_string_starts_with(window.note.text, Habla.t(PintaScreen.SLOT_NOTE))
		assert_eq(window.same_hair().size(), 0)
		# The host's hair, by its row: five steps from the third.
		while Pinta.hair_of(window.shown_pinta()) != &"hair_4":
			window.step(PintaScreen.Row.HAIR, 1)
		assert_eq(window.note.text, Habla.t(PintaScreen.SAME_HAIR_NOTE) % "Wwwwwwwwwwwwwwww")
		await wait_process_frames(3)
		var paper: Rect2 = (window.get_node(^"%Panel") as Control).get_global_rect()
		assert_true(VIEW.encloses(paper), "%s: %s" % [language, paper])
		for part: Control in [window.note, window.friends_row, window.back_button, window.slot_button]:
			assert_true(paper.encloses(part.get_global_rect()), "%s: %s in %s" % [language, part.name, part.get_global_rect()])
		# A friend changes theirs meanwhile: seen at once.
		var before: Node = window.friends_row.get_child(0)
		looks[1] = [0, "body_woman:0:hair_7"]
		lobby.show_roster(_four(), 1, looks)
		assert_not_same(window.friends_row.get_child(0), before)
		assert_string_starts_with(window.note.text, Habla.t(PintaScreen.OWN_NOTE))
		looks[1] = [0, "body_woman:0:hair_4"]
		window.close()
		await wait_process_frames(1)


func test_the_look_window_shows_the_hair_the_host_dealt() -> void:
	var lobby := _lobby(GUEST)
	var given: String = CrewLooks.unlike(1, "", [&"hair_6"] as Array[StringName])
	lobby.show_roster({1: "Yuni", GUEST: "Papo"} as Dictionary[int, String], 1, {1: [0, "body_woman:0:hair_6"], GUEST: [1, given]} as Dictionary[int, Array])
	lobby.ask_pinta()
	var window: PintaScreen = lobby.pinta_screen
	assert_eq(window.shown_pinta(), given, "not a head that is on somebody else")
	assert_string_starts_with(window.note.text, PintaScreen.DEALT_NOTE)
	assert_true(window.slot_button.disabled, "they picked none")
	window.step(PintaScreen.Row.SKIN, 1)
	assert_eq(Pinta.hair_of(lobby.settings.pinta), Pinta.hair_of(given), "and goes on from it")
	# They pick the very look they were dealt, and give it back: the host's answer is the same as before.
	var roster: Dictionary[int, String] = {1: "Yuni", GUEST: "Papo"}
	var looks: Dictionary[int, Array] = {1: [0, "body_woman:0:hair_6"], GUEST: [1, given]}
	window.step(PintaScreen.Row.SKIN, -1)
	assert_eq(lobby.settings.pinta, given)
	lobby.show_roster(roster, 1, looks)
	window.use_slot_look()
	lobby.show_roster(roster, 1, looks)
	assert_eq(window.shown_pinta(), given)
	assert_string_starts_with(window.note.text, PintaScreen.DEALT_NOTE)


func test_the_other_windows_of_the_lobby_show_it_too() -> void:
	var lobby := _lobby(GUEST)
	var given: String = CrewLooks.unlike(1, "", [&"hair_6"] as Array[StringName])
	var roster: Dictionary[int, String] = {1: "Yuni", GUEST: "Papo"}
	lobby.show_roster(roster, 1, {1: [0, "body_woman:0:hair_6"], GUEST: [1, given]} as Dictionary[int, Array])
	lobby.ask_oficio()
	assert_eq(lobby.oficio_screen.place.pinta, given)
	lobby._on_oficio_closed()
	lobby.ask_recuerdos()
	assert_eq(lobby.recuerdos.pinta, given)
	lobby._on_recuerdos_closed()
	# With a look of their own, it is that one, also before the host has heard of it.
	lobby.settings.pinta = "body_man:2:hair_4"
	lobby.ask_oficio()
	assert_eq(lobby.oficio_screen.place.pinta, "body_man:2:hair_4")
	lobby._on_oficio_closed()
	lobby.ask_recuerdos()
	assert_eq(lobby.recuerdos.pinta, "body_man:2:hair_4")
	lobby._on_recuerdos_closed()


func test_the_note_names_two_and_three_friends_as_one_says_them() -> void:
	for told: Array in [
		[["José"], "José", "José"], [["José", "Dayana"], "José y Dayana", "José and Dayana"], [["José", "Dayana", "Iván"], "José, Dayana e Iván", "José, Dayana and Iván"],
		[["José", "Hilda"], "José e Hilda", "José and Hilda"], [["José", "Hiedra"], "José y Hiedra", "José and Hiedra"],
	]:
		var lobby := _lobby()
		lobby.settings.pinta = "body_man:0:hair_4"
		var roster: Dictionary[int, String] = {1: "Yuni"}
		var looks: Dictionary[int, Array] = {1: [0, "body_man:0:hair_4"]}
		for i: int in told[0].size():
			roster[i + 2] = told[0][i]
			looks[i + 2] = [i + 1, "body_woman:0:hair_4"]
		lobby.show_roster(roster, 1, looks)
		for language: String in ["es", "en"]:
			Habla.set_locale(language)
			lobby.ask_pinta()
			assert_eq(lobby.pinta_screen.note.text, Habla.t(PintaScreen.SAME_HAIR_NOTE) % told[1 if language == "es" else 2])
			lobby.pinta_screen.close()
			await wait_process_frames(1)
		Habla.set_locale("es")


func test_on_a_phone_the_look_window_fits_with_friends_aboard() -> void:
	for language: String in ["es", "en"]:
		Habla.set_locale(language)
		var window := PINTA_SCENE.instantiate() as PintaScreen
		window.ready.connect(FingerMenus.lay_out.bind(window), CONNECT_ONE_SHOT)
		add_child_autofree(window)
		window.ask(GameSettings.new(settings_path))
		for aboard: Array in [[["Wwwwwwwwwwwwwwww", 1, ""]], [["Wwwwwwwwwwwwwwww", 1, ""], ["José", 2, ""], ["Papo", 3, ""]], []]:
			var friends: Array[Array] = []
			friends.assign(aboard)
			window.meet(friends)
			await wait_process_frames(3)
			assert_eq(FingerChecks.slips(window), PackedStringArray(), "%s, %d friends" % [language, friends.size()])
			var paper: Rect2 = (window.get_node(^"%Panel") as Control).get_global_rect()
			assert_true(VIEW.encloses(paper), "%s, %d friends: %s" % [language, friends.size(), paper])


# --- names -----------------------------------------------------------------------------------------------

func test_two_names_that_read_the_same_are_told_apart() -> void:
	var roster: Dictionary[int, String] = {1: "José Ángel"}
	assert_eq(CoopSession.free_name("jose angel", roster), "jose angel 2")
	assert_eq(CoopSession.free_name("JOSÉ ANGEL", roster), "JOSÉ ANGEL 2")
	assert_eq(CoopSession.free_name("José Ange", roster), "José Ange")
	roster = {1: "Ñico"}
	assert_eq(CoopSession.free_name("ñico", roster), "ñico 2")
	assert_eq(CoopSession.free_name("Nico", roster), "Nico", "the ñ is a letter of its own")


func test_a_letter_in_two_pieces_is_the_one_the_game_can_draw() -> void:
	assert_eq(GameSettings.clean_name("Jose\u0301 N\u0303ico"), "José Ñico")
	assert_eq(GameSettings.clean_name("Yu\u0301nior de la U\u0308"), "Yúnior de la Ü", "and counts as one letter")
	assert_eq(GameSettings.clean_name("Joa\u0303o"), "João")
	assert_eq(GameSettings.clean_name("Miche\u0300le Franc\u0327ois"), "Michèle François")
	assert_true(GameSettings.same_name(GameSettings.clean_name("Joa\u0303o"), "Joao"))
	for accent: String in GameSettings.IN_PIECES:
		assert_eq((GameSettings.IN_PIECES[accent][0] as String).length(), (GameSettings.IN_PIECES[accent][1] as String).length(), accent)
		for font: Font in [HudStyle.FONT, Letra.MENU_FONT]:
			for letter: String in (GameSettings.IN_PIECES[accent][1] as String):
				assert_true(font.has_char(letter.unicode_at(0)), "%s in %s" % [letter, font.resource_path])


func test_a_name_cut_short_is_nobody_elses() -> void:
	var names := PackedStringArray(["José Luis", "José Ángel", "Yuni", "Yuni 2"])
	assert_eq(ShortNames.starts_of(names, 8), names, "\"José\" would do for two of them")
	assert_eq(ShortNames.starts_of(PackedStringArray(["Papo", "Dayana", "Ñico de los Palotes"]), 8), PackedStringArray(["Papo", "Dayana", "Ñico"]), "one that is nobody's stays short")
	assert_eq(ShortNames.letters_of(PackedStringArray(["Papo", "Dayana", "Tito"])), PackedStringArray(["P", "D", "T"]))
	assert_eq(ShortNames.letters_of(PackedStringArray(["Yuni", "Yoel", "Papo"])), PackedStringArray(["Yu", "Yo", "P"]))
	assert_eq(ShortNames.letters_of(PackedStringArray(["Balsero", "Balsero 2", "Balsero 3"])), PackedStringArray(["B", "B2", "B3"]))
	assert_eq(ShortNames.letters_of(PackedStringArray(["Ana", "Anabel"])), PackedStringArray(["Ana", "Anab"]))
	assert_eq(ShortNames.letters_of(PackedStringArray(["jose", "José Luis"])), PackedStringArray(["jose", "José L"]))
	assert_eq(ShortNames.starts_of(PackedStringArray(), 8), PackedStringArray())
	for told: Array in [
		[["Mariana Lopez", "Mariana Luz", "Yuni"], ["Maria…Lo", "Maria…Lu", "Y"]], [["Alejandrito", "Alejandrina", "Alejandro"], ["Aleja…it", "Aleja…in", "Alejan…o"]],
		[["Maximiliano", "Maximiliano Rey", "Papo"], ["Maximil…", "Maximi…R", "P"]], [["El Flaco Miguel", "El Flaco Mario", "El Flaco Manolo"], ["El Fl…Mi", "El F…Mar", "El F…Man"]],
	]:
		assert_eq(ShortNames.marks_of(PackedStringArray(told[0]), 8), PackedStringArray(told[1]))
	for alike: Array in [["El Flaco de la B", "El Flaco de Lima", "Yuni"], ["Maximiliano", "Maximiliana", "Dayana"]]:
		var marks := ShortNames.marks_of(PackedStringArray(alike), 8)
		assert_ne(marks[0], marks[1])
		for mark: String in marks:
			assert_lte(mark.length(), 9, "%s" % [marks])


func test_no_two_short_names_are_ever_the_same() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var parts: Array[String] = ["José", "Jose", "Ana", "Yu", "Ñi", "de", "la", "2", "3", "B", "Balsero", "Ángel"]
	for turn: int in 400:
		var roster: Dictionary[int, String] = {}
		for peer_id: int in range(1, 5):
			var words := PackedStringArray()
			for i: int in rng.randi_range(0, 3):
				words.append(parts[rng.randi_range(0, parts.size() - 1)])
			roster[peer_id] = CoopSession.free_name(" ".join(words), roster)
		var names := PackedStringArray(roster.values())
		for short: PackedStringArray in [ShortNames.starts_of(names, 8), ShortNames.letters_of(names), ShortNames.marks_of(names, 8)]:
			assert_eq(short.size(), 4)
			for i: int in 4:
				for j: int in i:
					assert_false(GameSettings.same_name(short[i], short[j]), "%s of %s" % [short, names])


# --- what the host remembers -----------------------------------------------------------------------------

func test_the_places_of_the_last_friends_are_kept_with_the_settings() -> void:
	var settings := GameSettings.new(settings_path)
	for i: int in GameSettings.MAX_CREW + 3:
		settings.remember_seat("friend%d" % i, i % 4)
	settings.remember_seat("", 1)
	settings.remember_seat("friend14", 9)
	assert_eq(settings.crew["friend14"], 2, "there is no place 9")
	assert_eq(settings.crew.size(), GameSettings.MAX_CREW)
	assert_false(settings.crew.has("friend0"), "the first to be forgotten is who played longest ago")
	settings.remember_seat("friend5", 3)
	assert_eq(settings.save(), OK)
	var again := GameSettings.load_from(settings_path)
	assert_eq(again.crew, settings.crew)
	assert_eq(again.crew.keys()[-1], "friend5", "in the order they played")
	var config := ConfigFile.new()
	config.load(settings_path)
	config.set_value(GameSettings.CREW, "friend5", "x")
	config.set_value(GameSettings.CREW, "friend6", 77)
	config.save(settings_path)
	again = GameSettings.load_from(settings_path)
	assert_false(again.crew.has("friend5") or again.crew.has("friend6"), "what is no place is let go")


# --- on the island, at sea and on the map ------------------------------------------------------------------

# A session with `players` bodies in the four places, out of order as real peer ids are, and its HUD.
func _party(players: int) -> RunHud:
	var session := CrossingRig.make_session(self, players)
	for peer_id: int in range(2, players + 1):
		session.body(peer_id).look_slot = players + 1 - peer_id
		session.roster[peer_id] = ["", "", "José Luis", "José Ángel", "Yuni"][peer_id]
		session.body(peer_id).global_position = Vector2(200.0 + 40.0 * peer_id, 180.0)
	session.body(1).global_position = Vector2(200.0, 180.0)
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, false)
	return hud


func _tag(hud: RunHud, peer_id: int) -> NameTag:
	return hud.session.body(peer_id).get_node(^"NameTag") as NameTag


func test_the_list_of_friends_goes_by_place() -> void:
	var hud := _party(4)
	hud.refresh()
	var rows: Array = hud.teammate_rows()
	assert_eq(rows.size(), 3)
	for i: int in 3:
		assert_string_starts_with(rows[i], ["Yuni", "José Ángel", "José Luis"][i])
	assert_eq(hud.session.peers_by_place(), [1, 4, 3, 2] as Array[int])
	var others: Array[PlayerBody] = SpectateView.watchable(hud.session, hud.session.body(1))
	assert_eq(others.map(func(body: PlayerBody) -> int: return hud.session.peer_of(body)), [4, 3, 2], "the dead go from one to the next as the list has them")


func test_a_head_in_the_water_has_its_name_when_it_could_be_another() -> void:
	for players: int in [2, 3]:
		var hud := _party(players)
		await wait_process_frames(2)
		var tag := _tag(hud, 2)
		assert_false(tag.visible, "on the sand their clothes tell them")
		hud.session.body(2).movement_state = MovementStep.Move.SWIM
		tag.refresh()
		assert_eq(tag.visible, players == 3, "with %d others" % (players - 1))
		if players == 3:
			assert_false(tag.strip.visible, "there is nothing wrong with them")
			assert_eq(tag.label.get_theme_color(&"font_color"), TeammateBlock.ink_of(hud.session.body(2).look_slot), "in the colour of their clothes")
			hud.session.body(2).meters.health = 40.0
			tag.refresh()
			assert_true(tag.strip.visible, "hurt, the strip says so as ever")
			hud.session.body(2).meters.health = 100.0
			hud.session.body(2).movement_state = MovementStep.Move.WALK
			tag.refresh()
			assert_true(tag.visible, "it does not blink at the edge of the water")
			tag._process(NameTag.LINGER_S + 0.1)
			assert_false(tag.visible, "and goes")
			hud.session.body(2).movement_state = MovementStep.Move.SWIM
			hud.session.body(2).meters.dead = true
			tag.refresh()
			assert_false(tag.visible, "the dead have their crab")


# escape-routes: whoever set out is away from the island for the whole crossing, and its water is one more.
func test_heads_in_the_water_at_sea_have_their_names_too() -> void:
	var crossing := CrossingRig.make(self, &"raft", 4, 100.0, 60.0)
	var session: CoopSession = crossing.session()
	var routes := IslandRoutes.new()
	routes.name = "Routes"
	session.add_child(routes)
	for peer_id: int in range(1, 5):
		routes.departed[peer_id] = &"raft"
	assert_true(session.has_left(1))
	for peer_id: int in [2, 3, 4]:
		session.body(peer_id).movement_state = MovementStep.Move.SWIM
		assert_true(HardToSee.is_so(session, 1, session.body(peer_id)), "one of three")
	routes.departed.erase(3)
	routes.departed.erase(4)
	assert_false(HardToSee.is_so(session, 1, session.body(2)), "the other two are still ashore")
	# And the other way round: whoever stayed watches the three who went.
	for peer_id: int in range(1, 5):
		routes.departed[peer_id] = &"raft"
	routes.departed.erase(1)
	assert_true(HardToSee.is_so(session, 1, session.body(2)), "one of three out there")


func test_a_friend_in_the_dark_has_their_name_also_when_there_is_but_one() -> void:
	var hud := _party(2)
	var dark := NightDarkness.make(hud.session)
	add_child_autofree(dark)
	WeatherManager.sky.start_at(500.0)
	await wait_process_frames(3)
	assert_almost_eq(dark.level, dark.tuning.darkness, 0.001)
	var tag := _tag(hud, 2)
	hud.session.body(2).global_position = hud.session.body(1).global_position + Vector2(20.0, 0.0)
	tag._process(NameTag.LINGER_S + 0.1)
	assert_false(dark.hides(hud.session.body(2).global_position))
	hud.session.body(2).global_position += Vector2(200.0, 0.0)
	assert_true(dark.hides(hud.session.body(2).global_position))
	tag.refresh()
	assert_true(tag.visible, "beyond one's own light")
	assert_same(NightDarkness.of(hud.session), dark)


func test_the_moonlit_sea_and_the_day_hide_nobody() -> void:
	var tuning := LightTuning.standard()
	assert_lt(tuning.sea_darkness, NightDarkness.HIDES_FROM)
	assert_gt(tuning.darkness, NightDarkness.HIDES_FROM)
	var hud := _party(2)
	var dark := NightDarkness.make(hud.session)
	add_child_autofree(dark)
	await wait_process_frames(3)
	assert_false(dark.hides(Vector2(5000.0, 5000.0)))


func test_whoever_has_landed_watches_the_rest_in_the_seas_own_night() -> void:
	var session := CrossingRig.make_session(self, 3)
	var crossing := CrossingRig.launch_on(session, &"raft", [2, 3] as Array[int], 100.0, 60.0)
	assert_not_null(crossing)
	var dark := NightDarkness.make(session)
	add_child_autofree(dark)
	WeatherManager.sky.start_at(500.0)
	await wait_process_frames(3)
	assert_almost_eq(dark.level, dark.tuning.darkness, 0.001, "ashore, an island's")
	session.body(1).left_island = true
	session.watched = session.body(2)
	dark.settle()
	await wait_process_frames(2)
	assert_almost_eq(dark.level, dark.tuning.sea_darkness, 0.001)
	assert_false(dark.hides(session.body(3).global_position + Vector2(5000.0, 0.0)), "dry on the raft, nobody is hidden")
	session.watched = null


func _fog() -> WeatherData:
	for id: StringName in GameState.content.list_ids(&"weather"):
		var kind := GameState.content.get_entry(&"weather", id) as WeatherData
		if kind != null and kind.visibility_tiles > 0:
			return kind
	fail_test("no weather hides anything")
	return null


func test_a_friend_in_the_fog_is_hidden_past_what_one_sees() -> void:
	var fog: WeatherData = _fog()
	var sky: WorldSky = WeatherManager.sky
	assert_false(FogOverlay.hides(sky, Vector2.ZERO, Vector2(900.0, 0.0)))
	sky.weather.current = fog
	sky.weather.current_left_s = fog.duration_s
	assert_true(FogOverlay.hides(sky, Vector2.ZERO, Vector2((fog.visibility_tiles + 1) * 16.0, 0.0)))
	assert_false(FogOverlay.hides(sky, Vector2.ZERO, Vector2((fog.visibility_tiles - 1) * 16.0, 0.0)))
	var hud := _party(2)
	var friend: PlayerBody = hud.session.body(2)
	friend.global_position = hud.session.body(1).global_position + Vector2((fog.visibility_tiles + 1) * 16.0, 0.0)
	assert_true(HardToSee.is_so(hud.session, 1, friend), "so their name goes over them")
	friend.global_position = hud.session.body(1).global_position + Vector2(16.0, 0.0)
	assert_false(HardToSee.is_so(hud.session, 1, friend))


# FogOverlay clears the ground round whoever this screen follows.
func test_whoever_watches_a_friend_reads_the_names_of_those_hidden_from_them() -> void:
	var sky: WorldSky = WeatherManager.sky
	sky.weather.current = _fog()
	sky.weather.current_left_s = sky.weather.current.duration_s
	var hud := _party(3)
	var session: CoopSession = hud.session
	var far := Vector2((sky.weather.current.visibility_tiles + 1) * 16.0, 0.0)
	session.body(2).global_position = session.body(1).global_position + far * 3.0
	session.body(3).global_position = session.body(2).global_position + far
	for gone: String in ["dead", "on the next shore"]:
		session.body(1).meters.dead = gone == "dead"
		session.body(1).left_island = gone != "dead"
		session.watched = session.body(2)
		assert_true(HardToSee.is_so(session, 1, session.body(3)), gone)
		assert_false(HardToSee.is_so(session, 1, session.body(2)), "%s: the one they watch stands in the clear" % gone)
		session.body(3).global_position = session.body(1).global_position
		assert_true(HardToSee.is_so(session, 1, session.body(3)), "%s: beside one's own body is as far from them" % gone)
		session.body(3).global_position = session.body(2).global_position + far
	session.watched = null


func test_the_crab_of_the_dead_has_its_players_colour() -> void:
	for slot: int in 4:
		var look := CangrejoLook.make(CangrejoTuning.standard(), "Papo", Vector2.ZERO)
		look.look_slot = slot
		add_child_autofree(look)
		assert_eq((look.get(&"_name") as Label).get_theme_color(&"font_color"), TeammateBlock.ink_of(slot))


func test_a_party_does_not_begin_a_crossing_one_behind_another() -> void:
	for players: int in [2, 3, 4]:
		var crossing := CrossingRig.make(self, &"raft", players, 100.0, 60.0)
		var places: Array[float] = []
		for peer_id: int in range(1, players + 1):
			var at: Vector2 = crossing.body_of(peer_id).position
			assert_true(crossing.deck_rect().grow_individual(-4.0, 0.0, -4.0, 0.0).has_point(at), "on the deck")
			places.append(at.x - crossing.deck_center().x)
		for i: int in range(1, players):
			assert_eq(places[i] - places[i - 1], 11.0 if players == 4 else 14.0, "%d aboard" % players)
		assert_eq(places[0], -places[-1], "round the middle")


# el-polizon: whoever turns up at sea finds the rest where they are, not where so many would have begun.
func test_whoever_comes_aboard_at_sea_stands_on_nobody() -> void:
	for players: int in [1, 2, 3]:
		var session := CrossingRig.make_session(self, players + 1)
		var riders: Array[int] = []
		for peer_id: int in range(1, players + 1):
			riders.append(peer_id)
		var crossing := CrossingRig.launch_on(session, &"raft", riders, 100.0, 60.0)
		crossing.take_on(players + 1)
		_stand_apart(crossing, players + 1, "%d and one more" % players)
	# And whoever climbs back.
	var crossing := CrossingRig.make(self, &"raft", 4, 100.0, 60.0)
	crossing._set_state(2, Crossing.Rider.IN_WATER)
	crossing.body_of(3).global_position.x -= 10.0
	crossing.bring_aboard(2)
	assert_eq(crossing.rider_state(2), Crossing.Rider.ABOARD)
	_stand_apart(crossing, 4, "back on it")


func _stand_apart(crossing: Crossing, players: int, what: String) -> void:
	for peer_id: int in range(1, players + 1):
		var at: float = crossing.body_of(peer_id).global_position.x
		assert_between(at - crossing.deck_center().x, -17.0, 17.0, "%s: on the boards" % what)
		for other: int in range(1, peer_id):
			assert_gte(absf(at - crossing.body_of(other).global_position.x), 7.0 if players == 4 else 10.0, "%s: %d and %d" % [what, peer_id, other])


# a-bordo: npcs-dialogue "each in a seat of its own, clear of the riders' spots".
func test_a_full_raft_hides_no_companion() -> void:
	var crossing := CrossingRig.make(self, &"raft", 4, 100.0, 60.0)
	for seat: Vector2 in CrossingCompanionsLook.SEATS:
		assert_true(crossing.deck_rect().has_point(crossing.deck_center() + seat), "%s on the deck" % seat)
		for peer_id: int in range(1, 5):
			assert_gte(absf(crossing.deck_center().x + seat.x - crossing.body_of(peer_id).global_position.x), 11.0, "%s and %d" % [seat, peer_id])


func test_who_speaks_in_a_scene_is_nobodys_to_translate() -> void:
	var panel := ScenePanel.new()
	add_child_autofree(panel)
	assert_false(panel._name.can_auto_translate())


func test_the_map_says_who_is_where() -> void:
	var hud := _party(4)
	var session := hud.session
	var keeper := MapKeeper.of(session)
	keeper.set_process(false)
	var data := load("res://resources/islands/sandbar.tres") as IslandLayoutData
	keeper.use(IslandLayout.build(data), data)
	var page := MAP_SCENE.instantiate() as MapPage
	add_child_autofree(page)
	page.bind(session)
	assert_eq(page.legend().slice(0, 4), [&"you", &"mate_4", &"mate_3", &"mate_2"] as Array[StringName], "by place, as in the list")
	for language: String in ["es", "en"]:
		session.locale = language
		page.follow()
		await wait_process_frames(2)
		var said: Dictionary[StringName, String] = page.legend_words()
		assert_eq(said[&"mate_4"], "Yuni", language)
		assert_true(said[&"mate_3"].begins_with("José Á") and said[&"mate_2"].begins_with("José L"), "%s: %s" % [language, said])
		assert_lte(page._legend_px(said), page._legend.size.x, language)
		session.roster[2] = "Wwwwwwwwwwwwwwww"
		session.roster[3] = "Wwwwwwwwwwwwwwwm"
		session.roster[4] = "Mmmmmmmmmmmmmmmm"
		assert_lte(page._legend_px(page.legend_words()), page._legend.size.x, "%s: the widest names there are" % language)
		for alike: Array in [["Mariana Lopez", "Mariana Luz", "Mariana Sol"], ["Habanero Uno", "Habanero Dos", "Habanero Tres"], ["Alejandrito", "Alejandrina", "Alejandro"]]:
			for i: int in 3:
				session.roster[i + 2] = alike[i]
			var told: Dictionary[StringName, String] = page.legend_words()
			assert_lte(page._legend_px(told), page._legend.size.x, "%s: %s" % [language, alike])
			for i: int in 3:
				for j: int in i:
					assert_ne(told[page.mates()[i]], told[page.mates()[j]], "%s: %s" % [language, alike])
		session.roster[2] = "José Luis"
		session.roster[3] = "José Ángel"
		session.roster[4] = "Yuni"
	var colors: Dictionary[Color, bool] = {}
	for kind: StringName in page.mates():
		var square: Image = page.art_of(kind).get_image()
		assert_almost_eq(square.get_pixel(0, 0).v, MapPage.INK.v, 0.01, "a dark line round it")
		colors[square.get_pixel(4, 4)] = true
		assert_true(square.get_pixel(4, 4).is_equal_approx(TeammateBlock.chip_color(session.body(MapPage.peer_of(kind)).look_slot)))
	assert_eq(colors.size(), 3)
	# All four on one spot, then two of them: each square is whole, and the pin stands where one is.
	for together: int in [4, 2]:
		for peer_id: int in range(1, 5):
			session.body(peer_id).position = Vector2(300.0, 300.0) if peer_id <= together else Vector2(100.0 * peer_id, 500.0)
		var marks: Array = page.party_marks()
		assert_eq(marks.map(func(mark: Array) -> StringName: return mark[0]), [&"you", &"mate_4", &"mate_3", &"mate_2"])
		assert_eq(marks[0][1], Vector2i(page.chart_point(session.body(1).position).round()))
		for i: int in marks.size():
			for j: int in i:
				assert_false(page.mark_box(marks[i][0], marks[i][1]).intersects(page.mark_box(marks[j][0], marks[j][1])), "%s and %s" % [marks[i], marks[j]])
		page.follow()
		await wait_process_frames(2)
	session.body(3).meters.dead = true
	assert_eq(page.party_marks().size(), 3, "none for the dead")
