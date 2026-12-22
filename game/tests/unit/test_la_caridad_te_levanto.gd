extends GutTest
## la-caridad-te-levanto (survival-meters "The medal says it raised you"): with exactly 1 player, offline,
## the Caridad medal standing them up is said on the notice row, with that it will not again; and in co-op
## the host tells the client whose player it was, and nobody else.

const LIST_SCENES: GDScript = preload("res://tests/unit/test_raft_list.gd")
const TIMEOUT_S: float = 5.0

var text: HudText = HudText.load_default()
var net: NetHarness = null


func after_each() -> void:
	if net != null:
		net.teardown()
		net = null
	WeatherManager.stop()
	NetManager.leave()


func test_solo_the_medal_says_it_raised_you() -> void:
	NetManager.start_solo()
	var session := LIST_SCENES.SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var body := session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	var hud := LIST_SCENES.HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	Recuerdos.equip(body, [&"medalla_caridad"] as Array[StringName])
	assert_eq(body.meters.free_revives, 1)
	body.meters.harm(500.0, DeathCause.OTHER)
	assert_false(body.meters.last_stand)
	assert_almost_eq(body.meters.health, body.meters.tuning.revive_health, 0.01)
	assert_eq(hud.notice.shown_text(), text.line(&"medal_raised", "es"))
	assert_gt(text.line(&"medal_raised", "en").length(), 0)


func test_the_line_fits_the_notice_whole() -> void:
	for locale: String in ["es", "en"]:
		assert_lte(Letra.wrap(text.line(&"medal_raised", locale), HudNotice.GLYPHS * HudStyle.GLYPH_PX).size(), HudNotice.ROWS_MAX, locale)


func test_the_host_tells_only_the_client_it_raised() -> void:
	net = NetHarness.new(self)
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var theirs := host.body(net.peer_id(client))
	var heard: Array[int] = []
	net.own_body(client).meters.free_revive_used.connect(func() -> void: heard.append(1))
	host.body(CoopSession.HOST_ID).meters.free_revive_used.connect(func() -> void: heard.append(2))
	theirs.meters.free_revives = 1
	theirs.meters.harm(500.0, DeathCause.OTHER)
	assert_true(await wait_until(func() -> bool: return not heard.is_empty(), TIMEOUT_S))
	await wait_process_frames(5)
	assert_eq(heard, [1] as Array[int])
