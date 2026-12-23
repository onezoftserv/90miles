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
