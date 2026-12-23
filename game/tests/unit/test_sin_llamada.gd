extends GutTest
## sin-llamada (coop-networking "Quick chat", ui-shell "The quick press", inventory-hud "Which use the button
## picks"): two friends with no voice call can say yes, that they are thirsty, danger, come here, wait, help,
## thanks and let's go; the wheel promises pointing only where it points; and on the ground at sea nothing in the
## bag looks ready to drink. With two in one session, and with exactly 1 player, offline.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const ME: int = CoopSession.HOST_ID
const PAPO: int = 7
const RECOMENDADO: StringName = &"recomendado_lemas"


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	NetManager.leave()


func _session(extra: Array[int] = []) -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	for peer_id: int in extra:
		session._add_player(peer_id)
		session.roster[peer_id] = "Papo"
	for peer_id: int in session.peer_ids():
		session.body(peer_id).player_input.enabled = false
	return session


func _hud(session: CoopSession) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, ME, session.peer_ids().size() == 1)
	return hud


func _put_to_sea(session: CoopSession) -> void:
	var routes := IslandRoutes.new()
	routes.name = "Routes"
	session.add_child(routes)
	for peer_id: int in session.peer_ids():
		routes.departed[peer_id] = &"raft"


func _fall(session: CoopSession, peer: int) -> void:
	var meters := session.body(peer).meters
	meters.solo = session.peer_ids().size() == 1
	meters.add(DataEnums.Meter.HEALTH, -meters.health)


## A slogan stands in the slot of the plain phrase, so it has to say the same thing: the word that carries it.
func test_el_recomendado_says_the_same_eight_things() -> void:
	var catalog := ContentCatalog.new()
	var slogans := QuickChatPhrases.from_dialogue(catalog.get_entry(QuickChatPhrases.CONTENT_TYPE, RECOMENDADO) as DialogueData)
	var spanish: Array[String] = ["Autorizado", "agua", "Peligro", "presentarse aquí", "Espere", "ayuda", "Gracias", "retirada"]
	var english: Array[String] = ["Authorized", "Water", "Danger", "summoned here", "Wait", "assistance", "Thank you", "withdrawal"]
	assert_eq(slogans.size(), QuickChatPhrases.SLOTS)
	for slot: int in slogans.size():
		assert_string_contains(slogans.text(slot, "es").to_lower(), spanish[slot].to_lower())
		assert_string_contains(slogans.text(slot, "en").to_lower(), english[slot].to_lower())


func test_a_friend_on_the_ground_at_sea_is_heard() -> void:
	var session := _session([PAPO])
	_put_to_sea(session)
	_fall(session, PAPO)
	session.show_quick_chat.rpc(PAPO, 1)
	var bubble := session.body(PAPO).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble)
	if bubble != null:
		assert_eq(bubble.text, "¡Dame agua!")


func test_the_hint_to_point_shows_only_where_a_press_points() -> void:
	var session := _session([PAPO])
	var hud := _hud(session)
	hud.wheel.open()
	assert_true(hud.wheel._hint.visible, "ashore a quick press points")
	hud.wheel.release()
	_put_to_sea(session)
	hud.wheel.open()
	assert_false(hud.wheel._hint.visible, "at sea it does nothing, so nothing is promised")


func test_the_dead_and_the_lonely_read_no_hint_to_point() -> void:
	var session := _session([PAPO])
	var hud := _hud(session)
	session.body(ME).meters.dead = true
	hud.wheel.open()
	assert_false(hud.wheel._hint.visible, "the dead point with another key")
	hud.wheel.release()
	session.body(ME).meters.dead = false
	session._dropped[PAPO] = 60.0
	hud.wheel.open()
	assert_false(hud.wheel._hint.visible, "nobody is there to look")


func test_with_one_press_it_takes_two_to_point_and_the_words_say_so() -> void:
	var session := _session([PAPO])
	var hud := _hud(session)
	PlayerInput.one_press = true
	hud.wheel.open()
	var said: String = (hud.wheel._hint.get_child(0) as Label).text
	PlayerInput.one_press = false
	hud.wheel.release()
	hud.wheel.open()
	assert_eq(said, "Dos toques: señalar")
	assert_eq((hud.wheel._hint.get_child(0) as Label).text, "Un toque: señalar")


func test_somebody_left_ashore_is_read_at_sea() -> void:
	var session := _session([PAPO])
	var hud := _hud(session)
	var heard: Array[String] = []
	hud.party_marks.said_elsewhere.connect(func(line: String) -> void: heard.append(line))
	session.show_quick_chat.rpc(PAPO, 4)
	assert_eq(heard, [] as Array[String], "in the same place the bubble is enough")
	var routes := IslandRoutes.new()
	routes.name = "Routes"
	session.add_child(routes)
	routes.departed[ME] = &"raft"
	session.show_quick_chat.rpc(PAPO, 4)
	assert_eq(heard, ["%s: ¡Espérate!" % session.player_name(PAPO)] as Array[String])


func test_a_crab_speaks_from_where_it_walks() -> void:
	var session := _session([PAPO])
	var hud := _hud(session)
	var keeper := Cangrejos.of(session)
	var crab := CangrejoLook.make(keeper.tuning, "Papo", Vector2(4000.0, 0.0))
	keeper.add_child(crab)
	keeper.looks[PAPO] = crab
	session.show_quick_chat.rpc(PAPO, 3)
	assert_not_null(crab.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)))
	assert_null(session.body(PAPO).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)))
	assert_eq(hud.party_marks.shout_of(PAPO, false).follows, crab)


func test_two_on_the_ground_at_sea_see_no_cup_lit() -> void:
	var session := _session([PAPO])
	var hud := _hud(session)
	session.body(ME).inventory.add(&"rain_cup", 1)
	_fall(session, ME)
	_fall(session, PAPO)
	assert_false(hud.strip.refused_now(0), "ashore, with nobody to help, the cup is the way up")
	_put_to_sea(session)
	assert_true(hud.strip.refused_now(0), "at sea nobody drinks")


func test_one_player_has_no_wheel_and_no_cup_lit_at_sea() -> void:
	var session := _session()
	var hud := _hud(session)
	assert_null(hud.wheel, "nobody to talk to")
	session.body(ME).inventory.add(&"rain_cup", 1)
	_fall(session, ME)
	assert_false(hud.strip.refused_now(0))
	_put_to_sea(session)
	assert_true(hud.strip.refused_now(0))
