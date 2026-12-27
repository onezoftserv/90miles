extends GutTest
## de-cangrejo (coop-networking "Back as a crab", ui-shell "The crab on screen"): a dead co-op player walks
## as a small crab near the living, carries one small loose thing, warns of a real threat and jokes. The
## host's rules in one session with no network; two peers are in test_de_cangrejo_net.gd. Solo: with
## exactly 1 player a death ends the run, so there is never a crab and nothing changes.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const K := Cangrejos.Ask
const TITA: int = 9
const HOST: int = CoopSession.HOST_ID
const HOME: Vector2 = Vector2(200.0, 200.0)
const TILE: float = 16.0
const LAND: Rect2i = Rect2i(0, 0, 60, 60)

var tuning: CangrejoTuning
var session: CoopSession
var crabs: Cangrejos
var ground: GridTerrain
var now_s: float = 100.0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = CangrejoTuning.standard()
	now_s = 100.0


func after_each() -> void:
	Habla.locale = "es"
	WeatherManager.stop()
	NetManager.leave()


func _party(others: Array[int]) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.clock = func() -> float: return now_s
	session.start()
	ground = GridTerrain.new()
	ground.fill_rect(LAND, DataEnums.Terrain.BEACH)
	for peer_id: int in others:
		session._add_player(peer_id)
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		body.player_input.enabled = false
		body.auto_advance = false
		body.terrain = ground
		body.position = HOME
	crabs = Cangrejos.of(session)
	crabs.set_physics_process(false)


func _tita_is_a_crab() -> void:
	_party([TITA])
	session.body(TITA).meters._die(DeathCause.OTHER)
	assert_true(crabs.answer(TITA, K.COME, HOST))
	crabs.step(0.2)


func _at() -> Vector2:
	return crabs._crabs[TITA].at


# Walks her crab `toward` for `seconds`.
func _walk(toward: Vector2, seconds: float) -> void:
	for _i: int in ceili(seconds / 0.1):
		crabs._crabs[TITA].toward = toward
		crabs._crabs[TITA].toward_left_s = 1.0
		crabs.step(0.1)


func _loose() -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for child: Node in session.pickups.get_children():
		if not child.is_queued_for_deletion():
			found.append(child as WorldItem)
	return found


func test_the_words_are_data_in_both_languages() -> void:
	assert_gt(tuning.jokes_es.size(), 9)
	assert_eq(tuning.jokes_es.size(), tuning.jokes_en.size())
	assert_eq(tuning.joke(0, "en"), tuning.jokes_en[0])
	assert_eq(tuning.joke(99), "")
	for line: String in tuning.jokes_es + tuning.jokes_en:
		assert_lte(line.length(), 52, "short, or it covers the island: " + line)
	for cue: StringName in [tuning.come_cue, tuning.snap_cue]:
		assert_not_null(AudioManager.bank.entry(cue), cue)


func test_solo_there_is_never_a_crab() -> void:
	_party([])
	assert_false(crabs.answer(HOST, K.COME))
	session.body(HOST).meters._die(DeathCause.OTHER)
	assert_false(crabs.may_come(HOST))
	assert_false(crabs.answer(HOST, K.COME))
	crabs.step(0.2)
	assert_true(crabs.looks.is_empty())


func test_only_the_dead_come_and_beside_whom_they_watch() -> void:
	_party([TITA, 11])
	assert_false(crabs.answer(TITA, K.COME, HOST), "alive")
	session.body(TITA).meters._die(DeathCause.OTHER)
	session.body(11).position = HOME + Vector2(160.0, 0.0)
	for wrong: K in [K.GO, K.CARRY, K.SNAP, K.JOKE] as Array[K]:
		assert_false(crabs.answer(TITA, wrong), "no crab yet")
	assert_true(crabs.answer(TITA, K.COME, 11))
	assert_lt(_at().distance_to(session.body(11).position), TILE * 1.5)
	assert_false(crabs.answer(TITA, K.COME, HOST), "one each")
	crabs.step(0.2)
	assert_true(crabs.has(TITA))
	assert_eq(crabs.looks[TITA].target, _at())
	assert_true(crabs.answer(TITA, K.GO))
	crabs.step(0.2)
	assert_false(crabs.has(TITA))


func test_it_walks_near_the_living_and_not_into_the_sea() -> void:
	_tita_is_a_crab()
	var from: Vector2 = _at()
	_walk(Vector2.RIGHT, 1.0)
	assert_almost_eq(_at().x - from.x, tuning.speed_tiles * TILE, 1.0)
	_walk(Vector2.RIGHT, 20.0)
	assert_almost_eq(_at().distance_to(HOME), tuning.walk_tiles * TILE, 10.0, "no farther from the living")
	_walk(Vector2.LEFT, 1.0)
	assert_lt(_at().distance_to(HOME), (tuning.walk_tiles - 3.0) * TILE, "but back it can")
	ground.fill_rect(Rect2i(0, 0, 60, 8), DataEnums.Terrain.DEEP)
	_walk(Vector2(-0.7, -0.7), 5.0)
	assert_gte(_at().y, 8.0 * TILE, "the deep stops it")
	assert_lt(_at().x, HOME.x + 150.0, "and it slides along")
	crabs._crabs[TITA].toward_left_s = 0.0
	var still: Vector2 = _at()
	crabs.step(0.5)
	assert_eq(_at(), still, "a walk not said again stops")
	session.body(HOST).position = HOME + Vector2(0.0, 500.0)
	crabs.step(0.1)
	assert_lt(_at().distance_to(session.body(HOST).position), TILE * 1.5, "left behind, it turns up beside them")


func test_it_carries_one_small_thing_and_loses_nothing() -> void:
	_tita_is_a_crab()
	var lying: WorldItem = session.spawn_pickup(&"coco", 1, _at() + Vector2(8.0, 0.0))
	lying.spoil_left_s = 50.0
	lying.set_down = true
	assert_true(crabs.answer(TITA, K.CARRY))
	assert_true(_loose().is_empty(), "off the ground")
	crabs.step(0.2)
	assert_true(crabs.carries(TITA))
	var from: Vector2 = _at()
	_walk(Vector2.DOWN, 1.0)
	assert_almost_eq(_at().y - from.y, tuning.loaded_speed_tiles * TILE, 1.0, "slower with a load")
	ground.fill_rect(Rect2i(0, 18, 60, 10), DataEnums.Terrain.SHALLOWS)
	_walk(Vector2.DOWN, 1.0)
	assert_false(crabs.answer(TITA, K.CARRY), "not into the water")
	crabs.answer(TITA, K.GO)
	assert_eq(_loose().size(), 1, "whoever goes leaves it")
	var laid: WorldItem = _loose()[0]
	assert_lt(laid.position.y, 18.0 * TILE + 1.0, "on dry ground")
	assert_eq([laid.item_id, laid.count, laid.spoil_left_s, laid.set_down], [&"coco", 1, 50.0, true])


func test_what_is_heavy_or_sealed_stays() -> void:
	_tita_is_a_crab()
	session.spawn_pickup(&"driftwood", 1, _at())
	assert_false(crabs.answer(TITA, K.CARRY))
	var sealed: WorldItem = session.spawn_pickup(&"coco", 1, _at())
	sealed.bundle = [InventorySlot.new()] as Array[InventorySlot]
	assert_false(crabs.answer(TITA, K.CARRY), "nor by a nudge")
	assert_true(session.anima.answer(session, TITA, Anima.Act.NUDGE, _at(), now_s).is_empty())


func test_the_living_laugh_once_in_a_while() -> void:
	_tita_is_a_crab()
	var meters := session.body(HOST).meters
	meters.morale = 40.0
	assert_true(crabs.answer(TITA, K.JOKE))
	assert_eq(meters.morale, 40.0 + tuning.laugh_animo)
	var bubble := crabs.looks[TITA].get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble)
	assert_true(tuning.jokes_es.has(bubble.text))
	assert_false(crabs.answer(TITA, K.JOKE), "not at once")
	now_s += tuning.joke_every_s
	assert_true(crabs.answer(TITA, K.JOKE))
	assert_eq(meters.morale, 40.0 + tuning.laugh_animo, "funny, but only the first one lifts")
	now_s += tuning.laugh_every_s
	session.body(HOST).position = HOME + Vector2(0.0, 7.5 * TILE)
	assert_true(crabs.answer(TITA, K.JOKE))
	assert_eq(meters.morale, 40.0 + tuning.laugh_animo, "too far to hear")


# el-letrero-vacio: with two friends dead, who was joking could not be told: the words stood right on the crab's name.
func test_what_it_says_stands_over_its_name() -> void:
	_tita_is_a_crab()
	assert_true(crabs.answer(TITA, K.JOKE))
	var look: CangrejoLook = crabs.looks[TITA]
	var bubble := look.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	for carried: StringName in [&"", &"coco"]:
		look.carry(carried)
		look._process(0.0)
		for _step: int in 12:
			bubble._process(1.0 / 60.0)
		var name_on_screen: Rect2 = look._name.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, look._name.size)
		assert_true(look._name.is_visible_in_tree())
		assert_lte(bubble.plate_rect().end.y, name_on_screen.position.y, "carrying '%s'" % carried)
		assert_gt(bubble.plate_rect().end.y, name_on_screen.position.y - 6.0, "right over it")


func test_it_warns_as_an_anima_does() -> void:
	_tita_is_a_crab()
	assert_false(crabs.answer(TITA, K.SNAP), "of nothing")
	session.spawn_creature(GameState.content.get_entry(&"creatures", &"raid_crab") as CreatureData, _at() + Vector2(48.0, 0.0))
	assert_true(crabs.answer(TITA, K.SNAP))
	assert_false(crabs.answer(TITA, K.SNAP), "on the ánima's own cooldown")


func test_it_goes_when_its_player_is_back_or_nobody_is_left_ashore() -> void:
	_tita_is_a_crab()
	session.body(TITA).meters.come_back(30.0, 50.0)
	crabs.step(0.2)
	assert_false(crabs.has(TITA), "a person again")
	session.body(TITA).meters._die(DeathCause.OTHER)
	assert_true(crabs.answer(TITA, K.COME, HOST))
	session.body(HOST).left_island = true
	crabs.step(0.2)
	assert_false(crabs.has(TITA), "ashore only")


# A whole line, clear of the corners of the screen.
func _reads(line: String) -> void:
	assert_false(line.contains("%"), line)
	assert_lt(ThemeDB.get_project_theme().default_font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x, 400.0, line)


func test_the_keys_and_the_view() -> void:
	_party([TITA])
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, HOST, false)
	hud.refresh()
	var keys := hud.get_node(NodePath(AnimaControl.NODE_NAME)) as AnimaControl
	session.body(HOST).meters._die(DeathCause.OTHER)
	hud.spectate.update()
	assert_false(keys.as_crab())
	for locale: String in ["es", "en"]:
		_reads(keys.returns_text(HudText.load_default(), locale))
	assert_true(crabs.answer(HOST, K.COME, TITA))
	crabs.step(0.2)
	assert_true(keys.as_crab())
	keys._step_crab(0.1, true)
	hud.spectate.update()
	assert_eq(hud.spectate.crab, crabs.looks[HOST])
	assert_true(crabs.looks[HOST].camera.is_current(), "the view goes with the crab")
	hud.refresh_watching()
	session.spawn_pickup(&"coco", 1, crabs._crabs[HOST].at)
	assert_true(keys.ask(Anima.Act.POINT), "the same key carries")
	crabs.step(0.2)
	assert_true(crabs.carries(HOST))
	for locale: String in ["es", "en"]:
		_reads(keys.hint_text(InputLabels.Device.KEYBOARD, HudText.load_default(), locale))
	crabs.answer(HOST, K.GO)
	crabs.step(0.2)
	keys._step_crab(0.1, true)
	await wait_process_frames(2)
	hud.spectate.update()
	assert_true(session.body(TITA).camera.is_current(), "and back to the friend")
