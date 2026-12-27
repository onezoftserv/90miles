extends GutTest
## de-cangrejo-con-el-dedo (phone-play "Only the buttons that mean something"): on a phone's glass, whoever
## watches a friend has the buttons that the words name, and no arrow that goes nowhere. The rules of the crab
## are in test_de_cangrejo.gd. Alone nobody watches anybody, so the glass keeps the whole set.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const HOST: int = CoopSession.HOST_ID
const TITA: int = 9
const PAPO: int = 12
const LAND: Rect2i = Rect2i(0, 0, 60, 60)
const PHONES: Array[Vector2] = [Vector2(2400.0, 1080.0), Vector2(1920.0, 1080.0)]

var session: CoopSession
var hud: RunHud
var shell: GameShell
var controls: TouchControls


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	TouchNames.on = true


func after_each() -> void:
	TouchNames.on = false
	TouchNames.away = false
	Habla.locale = "es"
	if is_instance_valid(controls):
		controls.shell = null
	if is_instance_valid(shell):
		shell.free()
	WeatherManager.stop()
	NetManager.leave()


func _party(others: Array[int], screen: Vector2 = PHONES[0]) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var ground := GridTerrain.new()
	ground.fill_rect(LAND, DataEnums.Terrain.BEACH)
	for peer_id: int in others:
		session._add_player(peer_id)
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		body.player_input.enabled = false
		body.auto_advance = false
		body.terrain = ground
		body.position = Vector2(200.0, 200.0)
	Cangrejos.of(session).set_physics_process(false)
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, HOST, others.is_empty())
	hud.set_process(false)
	# Only what the glass asks a shell for: a run, and its HUD.
	shell = GameShell.new()
	shell.flow = GameShell.Flow.RUN
	shell.hud = hud
	controls = TouchControls.new()
	controls.send = func(_event: InputEvent) -> void: pass
	add_child_autofree(controls)
	controls.set_process(false)
	controls.lay_out(PhoneFit.new(screen))
	controls.shell = shell


func _dies(peer_id: int) -> void:
	session.body(peer_id).meters._die(DeathCause.OTHER)
	hud.spectate.update()


func _shown(id: StringName) -> bool:
	controls.set_mode(TouchControls.Mode.PLAY)
	return controls.button(id).shown


func _keys() -> AnimaControl:
	return hud.get_node(NodePath(AnimaControl.NODE_NAME)) as AnimaControl


func test_alone_the_glass_keeps_its_whole_set() -> void:
	_party([])
	hud.spectate.update()
	for id: StringName in [&"hand", &"use", &"attack", &"crouch", &"give", &"rest", &"card"]:
		assert_true(_shown(id), id)
	for id: StringName in [&"left", &"right"]:
		assert_false(_shown(id), id)


func test_a_finger_makes_the_crab_and_ends_it() -> void:
	_party([TITA])
	assert_true(_shown(&"attack"), "alive, it strikes")
	_dies(HOST)
	assert_true(_keys().returns_text(HudText.load_default(), "es").contains(TouchNames.letter(&"attack")), "the words name it")
	assert_true(_shown(&"attack"), "and it is there")
	for id: StringName in [&"crouch", &"rest", &"card"]:
		assert_false(_shown(id), "%s does nothing for the dead" % id)
	var crabs := Cangrejos.of(session)
	assert_true(crabs.answer(HOST, Cangrejos.Ask.COME, TITA))
	crabs.step(0.2)
	_keys()._step_crab(0.1, true)
	assert_true(_shown(&"attack"), "a crab ends with the same one")
	for id: StringName in [&"left", &"right"]:
		assert_false(_shown(id), "a crab looks at nobody else")


func test_nobody_ashore_leaves_no_crabs_button() -> void:
	_party([TITA])
	_dies(HOST)
	session.body(TITA).meters._die(DeathCause.OTHER)
	hud.spectate.update()
	assert_false(_keys().offers_crab())


func test_the_arrows_are_there_only_with_somebody_else_to_watch() -> void:
	_party([TITA])
	_dies(HOST)
	assert_true(hud.spectate.active())
	for id: StringName in [&"left", &"right"]:
		assert_false(_shown(id), "%s with one friend" % id)
	_party([TITA, PAPO])
	_dies(HOST)
	for id: StringName in [&"left", &"right"]:
		assert_true(_shown(id), "%s with two" % id)


func test_the_line_names_the_glasss_arrows_and_no_gamepads_cross() -> void:
	for locale: String in ["es", "en"]:
		var line: String = RunHud.watching_text(HudText.load_default(), "Papo", false, InputLabels.Device.GAMEPAD, locale, true)
		assert_false(line.contains("Cruz") or line.contains("D-pad"), line)
		for id: StringName in [&"left", &"right"]:
			assert_true(line.contains(TouchNames.letter(id)), line)
		TouchNames.away = true
		line = RunHud.watching_text(HudText.load_default(), "Papo", false, InputLabels.Device.GAMEPAD, locale, true)
		assert_false(TouchNames.has(line), "a gamepad in hand has its own: %s" % line)
		TouchNames.away = false


func test_what_stands_on_the_glass_stands_apart() -> void:
	for screen: Vector2 in PHONES:
		for left: bool in [false, true]:
			_party([TITA, PAPO], screen)
			controls.left_handed = left
			controls.lay_out(PhoneFit.new(screen))
			_dies(HOST)
			_shown(&"attack")
			var on: Array[TouchButton] = controls.buttons.filter(func(made: TouchButton) -> bool: return made.shown)
			assert_gt(on.size(), 6)
			for a: int in on.size():
				for b: int in range(a + 1, on.size()):
					assert_gte(on[a].center.distance_to(on[b].center), on[a].radius + on[b].radius, "%s and %s on %s, left %s" % [on[a].id, on[b].id, screen, left])


func test_the_deads_three_hands_are_lit() -> void:
	_party([TITA])
	_dies(HOST)
	controls.set_mode(TouchControls.Mode.PLAY)
	controls._read_use()
	for id: StringName in [&"hand", &"use", &"give"]:
		assert_true(controls.button(id).useful, id)
