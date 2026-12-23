extends GutTest
## el-humito (ui-shell "Smoke inland"): the smoke of the people a player has not met, at the edge of the
## view. With exactly 1 player, offline, on a bare session, and with a host and a client over ENet, each
## with its own smoke.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const NPC_SCENE: PackedScene = preload("res://scenes/npc/npc.tscn")
const TILE: float = 16.0
const HOME: Vector2 = Vector2(400.0, 400.0)

var tuning: SmokeSignTuning = SmokeSignTuning.standard()
var session: CoopSession
var body: PlayerBody
var smoke: SmokeSigns
var net: NetHarness = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(100.0)
	_weather(&"calm")


func after_each() -> void:
	Letra.size = Letra.Size.NORMAL
	_weather(&"calm")
	if net != null:
		net.teardown()
		net = null
	WeatherManager.stop()
	NetManager.leave()


func _weather(id: StringName) -> void:
	WeatherManager.sky.weather.current = GameState.content.get_entry(&"weather", id) as WeatherData


func _solo() -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	add_child_autofree(session)
	session.start()
	await wait_process_frames(2)
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	body.global_position = HOME
	smoke = _smoke_of(session, 1)


func _smoke_of(of_session: CoopSession, peer: int) -> SmokeSigns:
	var made := SmokeSigns.new()
	made.session = of_session
	made.local_peer = peer
	var player := of_session.body(peer)
	# The view is centred on its player, as the camera has it.
	var view: Transform2D = player.get_global_transform_with_canvas() * player.global_transform.affine_inverse()
	made.to_hud = func(point: Vector2) -> Vector2: return view.affine_inverse() * point - player.global_position + SiteArrow.CENTRE
	add_child_autofree(made)
	return made


func _person(of_session: CoopSession, id: StringName, at: Vector2) -> NpcBody:
	var npc := NPC_SCENE.instantiate() as NpcBody
	npc.setup(GameState.content.get_entry(&"npcs", id) as NpcData, null)
	of_session.add_child(npc)
	npc.global_position = at
	return npc


func test_solo_smoke_points_at_the_nearest_person_not_met() -> void:
	await _solo()
	smoke.tick(0.1)
	assert_false(smoke.shown(), "nobody on the island, no smoke")
	var far := _person(session, &"ramon", HOME + Vector2(60.0, 0.0) * TILE)
	var near := _person(session, &"garrido", HOME - Vector2(40.0, 0.0) * TILE)
	smoke.tick(0.1)
	assert_true(smoke.shown())
	assert_eq(smoke.unmet(), [near, far] as Array[NpcBody])
	assert_almost_eq(smoke.smoke_rect().position.x, SiteArrow.FRAME.position.x, 1.0, "at the west edge")
	assert_true(SmokeSigns.FRAME.encloses(smoke.smoke_rect()))
	assert_eq(smoke.direction(), Vector2i(-1, 0), "with an arrow that points there")
	assert_true(smoke.smoke_rect().encloses(smoke.window_rect().grow(SmokeSigns.ARROW_OUT_PX)), "and room for it")
	# In view but far: no smoke needed, and not met yet.
	body.global_position = near.global_position + Vector2(15.0, 0.0) * TILE
	smoke.tick(0.1)
	assert_false(smoke.shown())
	assert_true(smoke.unmet().has(near))
	# Close by: met, and the next smoke is the other's.
	body.global_position = near.global_position + Vector2(3.0, 0.0) * TILE
	smoke.tick(0.1)
	assert_eq(smoke.unmet(), [far] as Array[NpcBody])
	assert_true(smoke.shown())
	assert_gt(smoke.smoke_rect().position.x, SiteArrow.CENTRE.x, "east now")
	body.global_position = far.global_position
	smoke.tick(0.1)
	assert_false(smoke.shown(), "everybody met")
	body.global_position = HOME
	smoke.tick(0.1)
	assert_false(smoke.shown(), "and it does not come back")


func test_solo_people_together_share_one_smoke() -> void:
	await _solo()
	var at: Vector2 = HOME + Vector2(50.0, 0.0) * TILE
	for i: int in 3:
		_person(session, [&"suset", &"yamile", &"turista"][i], at + Vector2(float(i) * 2.0, 0.0) * TILE)
	assert_eq(smoke.unmet().size(), 3)
	body.global_position = at - Vector2(4.0, 0.0) * TILE
	smoke.tick(0.1)
	assert_eq(smoke.unmet().size(), 0, "one visit meets the camp")


func test_solo_who_hides_makes_none_and_blind_weather_hides_it() -> void:
	await _solo()
	_person(session, &"el_chino", HOME + Vector2(40.0, 0.0) * TILE)
	smoke.tick(0.1)
	assert_false(smoke.shown(), "El Chino is hiding from the launch")
	_person(session, &"ramon", HOME + Vector2(40.0, 8.0) * TILE)
	smoke.tick(0.1)
	assert_true(smoke.shown())
	for id: StringName in [&"squall", &"neblina"]:
		_weather(id)
		smoke.tick(0.1)
		assert_false(smoke.shown(), String(id))
	_weather(&"calm")
	smoke.held = true
	smoke.tick(0.1)
	assert_false(smoke.shown(), "a screen is up")
	smoke.held = false
	smoke.tick(0.1)
	assert_true(smoke.shown())


func test_solo_it_keeps_off_the_windows_and_the_player_remarks_once_an_island() -> void:
	await _solo()
	_person(session, &"ramon", HOME - Vector2(0.0, 40.0) * TILE)
	smoke.tick(0.1)
	var free: Rect2 = smoke.smoke_rect()
	var card := Rect2(200.0, 44.0, 240.0, 90.0)
	assert_true(card.intersects(free))
	smoke.avoid = func() -> Array[Rect2]: return [card] as Array[Rect2]
	smoke.tick(0.1)
	assert_true(smoke.shown())
	assert_false(card.intersects(smoke.smoke_rect()), "beside the libreta's card, not under it")
	assert_eq(smoke.lines_said, 0)
	smoke.tick(tuning.line_delay_s)
	assert_eq(smoke.lines_said, 1)
	assert_true(body.has_node(NodePath(CoopSession.BUBBLE_NAME)), "in the player's own bubble")
	smoke.tick(tuning.line_delay_s)
	assert_eq(smoke.lines_said, 1)


func test_each_peer_has_its_own_smoke() -> void:
	net = NetHarness.new(self)
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var id: int = net.peer_id(client)
	var hosts := _smoke_of(host, 1)
	var clients := _smoke_of(client, id)
	_person(host, &"ramon", host.body(1).global_position + Vector2(40.0, 0.0) * TILE)
	_person(client, &"ramon", client.body(1).global_position + Vector2(40.0, 0.0) * TILE)
	hosts.tick(0.1)
	clients.tick(0.1)
	assert_eq(hosts.unmet().size(), 1, "only its own session's person")
	assert_true(hosts.shown() and clients.shown())
	hosts._meet(hosts.unmet()[0], hosts.unmet())
	hosts.tick(0.1)
	clients.tick(0.1)
	assert_false(hosts.shown(), "the host met him")
	assert_true(clients.shown(), "the client has not")


## el-humo-se-ve: the loop is whole and turns, with 1 player, offline.
func test_solo_the_smoke_is_a_loop_of_its_own_cells() -> void:
	await _solo()
	var tuning: SmokeSignTuning = smoke.tuning
	assert_eq(float(tuning.sheet.get_height()), tuning.size_px.y)
	assert_eq(fmod(float(tuning.sheet.get_width()), tuning.size_px.x), 0.0, "whole cells")
	_person(session, &"ramon", HOME + Vector2(60.0, 0.0) * TILE)
	var seen: Dictionary[int, bool] = {}
	for i: int in 24:
		smoke.tick(tuning.cell_s * 0.5)
		seen[smoke.cell()] = true
	assert_eq(seen.size(), int(tuning.sheet.get_width() / tuning.size_px.x), "each of them shows")
	assert_eq(smoke.window_rect().size, tuning.size_px + Vector2.ONE * 2.0 * SmokeSigns.PAD_PX, "drawn at its own size")


# lejos-de-la-boca: hung from the raft arrow's band, the sign stood on the player's head and stepped aside each time
# they spoke.
func test_solo_the_sign_stays_up_and_does_not_move_when_the_player_speaks() -> void:
	await _solo()
	_person(session, &"ramon", HOME - Vector2(0.0, 40.0) * TILE)
	session.show_bubble(body, "Una sombra plana enterrá en el bajo: una raya. Arrastra los pies y no la pises, que eso sí duele.")
	var bubble := body.get_node(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	await wait_process_frames(2)
	smoke.tick(0.1)
	var alone: Rect2 = smoke.smoke_rect()
	assert_eq(smoke.direction(), Vector2i(0, -1))
	assert_eq(alone.position.y, SmokeSigns.FRAME.position.y, "right under the rows at the top")
	var plate: Rect2 = bubble.screen_rect()
	assert_gt(plate.size.y, 40.0, "four rows of it")
	assert_almost_eq(plate.get_center().x, SiteArrow.CENTRE.x, 1.0, "over the player's head, in the middle of the view")
	smoke.avoid = func() -> Array[Rect2]: return [plate] as Array[Rect2]
	smoke.tick(0.0)
	assert_eq(smoke.smoke_rect(), alone)
	assert_false(plate.intersects(smoke.window_rect()))


# With large letters four rows reach into the band: the sign to the north starts beside them, before anybody speaks.
func test_solo_the_sign_does_not_move_for_large_words_either() -> void:
	Letra.size = Letra.Size.LARGE
	await _solo()
	_person(session, &"ramon", HOME - Vector2(0.0, 40.0) * TILE)
	session.show_bubble(body, "Una sombra plana enterrá en el bajo: una raya. Arrastra los pies y no la pises.")
	var bubble := body.get_node(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	await wait_process_frames(2)
	smoke.tick(0.1)
	var alone: Rect2 = smoke.smoke_rect()
	assert_true(alone.has_area())
	assert_eq(alone.position.y, SmokeSigns.FRAME.position.y, "still right under the rows at the top")
	var plate: Rect2 = bubble.screen_rect()
	assert_eq(roundi((bubble.label.size.y - SpeechBubble.TOP_ROOM_PX) / Letra.row_px()), 4, "four rows of it")
	assert_lt(plate.position.y, alone.end.y, "as high as the sign")
	assert_true(SmokeSigns.LARGE_WORDS.encloses(plate.intersection(Rect2(0.0, 0.0, 640.0, 180.0))), str(plate))
	smoke.avoid = func() -> Array[Rect2]: return [plate] as Array[Rect2]
	smoke.tick(0.0)
	assert_eq(smoke.smoke_rect(), alone)
	assert_false(plate.intersects(alone))
