extends GutTest
## ui-shell "The lobby's raft" (openspec change cuatro-en-la-balsa): who is aboard stands on a raft, each over
## their name and in the look the run will give them; and the looks as the host deals and sends them
## (CrewLooks). The host and client case is in test_cuatro_en_la_balsa_net.gd.

const LOBBY_SCENE: PackedScene = preload("res://scenes/shell/lobby_screen.tscn")
const WOMAN: String = "body_woman:1:hair_3"

var settings_path: String = UserTmp.path("test_cuatro_en_la_balsa.cfg")


func after_each() -> void:
	Habla.set_locale("es")
	NetManager.leave()


func _lobby(host: bool = true) -> LobbyScreen:
	var lobby := LOBBY_SCENE.instantiate() as LobbyScreen
	lobby.is_host = host
	lobby.settings = GameSettings.new()
	add_child_autofree(lobby)
	if host:
		lobby.set_addresses(PackedStringArray(["192.168.1.70", "172.17.0.1"]), 7777)
	return lobby


func _four() -> Dictionary[int, String]:
	return {1: "Wwwwwwwwwwwwwwww", 5: "Papo", 6: "Dayana", 7: "El Flaco de la B"} as Dictionary[int, String]


## With exactly 1 player, hosting alone: one figure on the raft, over their own name, and three free places.
func test_a_host_alone_stands_on_the_raft() -> void:
	var lobby := _lobby()
	lobby.show_roster({1: "Yuni"} as Dictionary[int, String], 1, {1: [0, WOMAN]} as Dictionary[int, Array])
	await wait_process_frames(2)
	assert_eq(lobby.crew.figures().size(), 1)
	assert_eq(lobby.seats(), ["Yuni (hospeda)", "Libre", "Libre", "Libre"] as Array[String])
	var look := Pinta.apply(BodyArt.standard().look_for_slot(0), WOMAN)
	assert_eq(lobby.crew.figures()[0].sprite_frames, LookComposer.compose(look).frames, "in the look they picked")


func test_each_stands_over_their_own_name_in_their_own_clothes() -> void:
	var lobby := _lobby()
	lobby.show_roster(_four(), 1, {1: [2, ""], 5: [0, WOMAN], 6: [1, ""], 7: [3, ""]} as Dictionary[int, Array])
	await wait_process_frames(2)
	var figures := lobby.crew.figures()
	assert_eq(figures.size(), 4)
	for seat: int in 4:
		var label := lobby._rows.get_child(seat) as Label
		var middle: float = label.global_position.x + label.size.x * 0.5
		assert_almost_eq(lobby.crew.global_position.x + LobbyCrew.feet_of(seat).x, middle, 1.0, "over %s" % label.text)
		assert_lte(label.size.x, LobbyScreen.SEAT_WIDTH, "%s keeps to their place" % label.text)
	assert_eq((figures[0].material as ShaderMaterial).get_shader_parameter(&"slot_row"), 3, "the clothes of slot 2")
	assert_eq((figures[1].material as ShaderMaterial).get_shader_parameter(&"slot_row"), 1, "the clothes of slot 0")


func test_a_look_is_drawn_again_only_when_it_changes() -> void:
	var lobby := _lobby()
	var looks: Dictionary[int, Array] = {1: [0, ""]}
	lobby.show_roster({1: "Yuni"} as Dictionary[int, String], 1, looks)
	var before := lobby.crew.figures()[0]
	lobby.show_roster({1: "Yuni"} as Dictionary[int, String], 1, looks)
	assert_same(lobby.crew.figures()[0], before)
	lobby.show_roster({1: "Yuni"} as Dictionary[int, String], 1, {1: [0, WOMAN]} as Dictionary[int, Array])
	assert_not_same(lobby.crew.figures()[0], before)


func test_nobody_stands_on_it_while_the_game_opens() -> void:
	var lobby := _lobby()
	lobby.show_opening()
	assert_eq(lobby.crew.figures().size(), 0)
	assert_false(lobby.note_row.visible)
	assert_eq(lobby.seats().size(), 0)


## The lobby at its fullest, in both languages: inside the picture, and nothing cut or over anything else.
func test_the_fullest_lobby_fits() -> void:
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var lobby := _lobby()
		lobby.show_roster(_four())
		lobby.show_line("Sigue el viaje: isla 3, día 12.\nFaltan: Papo, Dayana, El Flaco de la B. Pueden entrar después.")
		await wait_process_frames(3)
		var window: Rect2 = lobby.panel.get_global_rect()
		assert_true(Rect2(0.0, 0.0, 640.0, 360.0).encloses(window), "%s: %s" % [locale, window])
		for name: String in ["Crew", "Rows", "AddressRow", "OtherAddresses", "NoteRow", "Yours", "Buttons"]:
			assert_true(window.encloses((lobby.get_node("%" + name) as Control).get_global_rect()), "%s: %s" % [locale, name])
		lobby.queue_free()
		await wait_process_frames(1)


# --- CrewLooks -------------------------------------------------------------------------------------------


func test_a_new_party_is_dealt_the_slots_in_order() -> void:
	var looks := CrewLooks.deal([1, 9, 4] as Array[int], {} as Dictionary[int, int], {9: WOMAN} as Dictionary[int, String])
	assert_eq(looks[1], [0, ""])
	assert_eq(looks[9], [1, WOMAN])
	assert_eq(looks[4][0], 2)


func test_a_rematch_keeps_the_slots_and_a_newcomer_takes_what_is_left() -> void:
	var looks := CrewLooks.deal([1, 9, 4] as Array[int], {1: 1, 4: 0} as Dictionary[int, int], {} as Dictionary[int, String])
	assert_eq(looks, {1: [1, ""], 9: [2, ""], 4: [0, ""]} as Dictionary[int, Array])


func test_two_of_a_kept_run_who_had_the_same_slot_do_not_share_it() -> void:
	var looks := CrewLooks.deal([1, 9, 4] as Array[int], {1: 0, 9: 1, 4: 1} as Dictionary[int, int], {} as Dictionary[int, String])
	assert_eq(looks, {1: [0, ""], 9: [1, ""], 4: [2, ""]} as Dictionary[int, Array])
	looks = CrewLooks.deal([1, 9, 7, 4] as Array[int], {1: 0, 9: 1, 4: 1} as Dictionary[int, int], {} as Dictionary[int, String])
	assert_eq(looks, {1: [0, ""], 9: [1, ""], 7: [2, ""], 4: [3, ""]} as Dictionary[int, Array])


func test_what_arrives_is_checked() -> void:
	var sent: Dictionary = CrewLooks.with_roster({1: "Yuni", 5: "Papo"} as Dictionary[int, String], {1: [0, WOMAN], 5: [1, ""]} as Dictionary[int, Array])
	assert_eq(CrewLooks.read(sent), {1: [0, WOMAN], 5: [1, ""]} as Dictionary[int, Array])
	assert_eq(CoopSession.clean_roster(sent), {1: "Yuni", 5: "Papo"} as Dictionary[int, String], "a copy that knows no looks reads the names")
	sent[CrewLooks.KEY] = {1: [99, "../../x"], 5: "x", 77: [0, ""], "a": [0, ""], 6: [1]}
	assert_eq(CrewLooks.read(sent), {1: [3, ""]} as Dictionary[int, Array])
	assert_eq(CrewLooks.read({1: "Yuni"}), {} as Dictionary[int, Array], "an older host sends none")
	assert_eq(CrewLooks.read({1: "Yuni", CrewLooks.KEY: 4}), {} as Dictionary[int, Array])
	assert_eq(CrewLooks.read({1: "Yuni"} as Dictionary[int, String]), {} as Dictionary[int, Array], "nor does one that sends its own roster as it is")
