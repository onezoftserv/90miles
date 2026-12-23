extends GutTest
## sin-gasolina (spec "Taken captives") over ENet on localhost (NetHarness): a player the coast guard rowed
## away is set ashore again after a while, on every peer, with the empty bag they were left; not while
## nobody free is on the island, nor with a squad ashore. Solo is never rowed away.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 6.0
const SOON_S: float = 0.4

var net: NetHarness
var patrol: PatrolData


func before_each() -> void:
	net = NetHarness.new(self)
	patrol = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.with_creatures = false
	session.get_parent().add_child(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.furnish(session)
	var travel := IslandTravel.new()
	travel.name = "Travel"
	session.add_child(travel)
	travel.setup(session, island)


func _travel(session: CoopSession) -> IslandTravel:
	return session.get_node("Travel") as IslandTravel



func _pair() -> Array[CoopSession]:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	return [host, client] as Array[CoopSession]



func _landing(session: CoopSession) -> Vector2:
	return IslandLayout.cell_center(_travel(session).island.built.landing_cells()[0])


# The host's copy of `peer`'s body is captured, seated on the landing and rowed out with.
func _take(host: CoopSession, peer: int) -> PlayerBody:
	var captive := host.body(peer)
	CaptureRules.capture(captive, host.body(CoopSession.HOST_ID), patrol)
	captive.seat_captive(_landing(host))
	CaptureScene.of(host).on_rowed_out([captive] as Array[PlayerBody], _landing(host))
	return captive


func _soon(host: CoopSession) -> SinGasolina:
	var keeper := SinGasolina.of(host)
	keeper.tuning = keeper.tuning.duplicate() as SinGasolinaTuning
	keeper.tuning.wait_s = SOON_S
	return keeper


func test_a_player_rowed_away_is_set_ashore_again_on_every_peer() -> void:
	var pair := await _pair()
	var host := pair[0]
	var client := pair[1]
	var id: int = net.peer_id(client)
	_soon(host)
	var said: Array[int] = []
	SinGasolina.of(client).set_ashore.connect(func(peer_id: int, _nth: int, _jabita: bool) -> void: said.append(peer_id))
	host.body(id).inventory.add(&"rope", 2)
	host.body(CoopSession.HOST_ID).position = _landing(host)
	host.body(id).meters.thirst = 5.0
	host.body(id).meters.hunger = 90.0
	_take(host, id)
	assert_true(await wait_until(func() -> bool: return SinGasolina.of(client).waits(client.body(id)), TIMEOUT_S), "their own screen counts")
	assert_true(await wait_until(func() -> bool: return not client.body(id).left_island and not said.is_empty(), TIMEOUT_S), "ashore on the client")
	assert_eq(said, [id] as Array[int])
	for session: CoopSession in pair:
		var body := session.body(id)
		assert_false(body.left_island)
		assert_true(await wait_until(func() -> bool: return not body.taken, TIMEOUT_S), "free on every screen")
		assert_true(body.visible)
		assert_gt(body.collision_layer, 0, "solid again")
		assert_has(_travel(session).island.built.landing_cells(), body.cell(), "on the landing beach")
		assert_false(SinGasolina.of(session).waits(body))
	assert_almost_eq(host.body(id).meters.thirst, SinGasolinaTuning.standard().thirst_to, 2.0, "they gave them water")
	assert_almost_eq(host.body(id).meters.hunger, 90.0, 2.0, "and took nothing from who had eaten")
	assert_ne(host.body(id).cell(), host.body(CoopSession.HOST_ID).cell(), "not on top of their friend")
	assert_eq(host.body(id).inventory.count_id(&"rope"), 0, "with the bag they were left")
	for item: StringName in SinGasolinaTuning.standard().jabita:
		assert_eq(host.body(id).inventory.count_id(item), SinGasolinaTuning.standard().jabita[item], "and the jabita: %s" % item)
		assert_true(await wait_until(func() -> bool: return client.body(id).inventory.count_id(item) > 0, TIMEOUT_S), "%s, on their own screen" % item)
	assert_true(CaptureRules.is_free(CaptureRules.member_of(host.body(id), false)))
	# They can be caught, and let go, again.
	_take(host, id)
	assert_true(await wait_until(func() -> bool: return said.size() == 2, TIMEOUT_S), "a second time too")
	assert_eq(host.body(id).inventory.count_id(&"milordo"), 0, "one jabita an island: being caught is no way to shop")
	SinGasolina.of(host).on_new_island()
	_take(host, id)
	assert_true(await wait_until(func() -> bool: return said.size() == 3, TIMEOUT_S))
	assert_gt(host.body(id).inventory.count_id(&"milordo"), 0, "another island, another jabita")


# donde-se-metio: whoever plays on reads where their friend is and when they are back.
func test_the_crew_list_says_who_was_caught_and_for_how_long() -> void:
	var pair := await _pair()
	var host := pair[0]
	var id: int = net.peer_id(pair[1])
	var hud := (load("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(host, CoopSession.HOST_ID, false)
	assert_eq(RunHud.state_word(host.body(id), false), "")
	CaptureRules.capture(host.body(id), host.body(CoopSession.HOST_ID), patrol)
	assert_eq(RunHud.state_word(host.body(id), false), TeammateBlock.TAKEN_WORD, "tied up on the island")
	_take(host, id)
	assert_true(await wait_until(func() -> bool: return SinGasolina.of(host).left_s(host.body(id)) > 0.0, TIMEOUT_S))
	hud.refresh()
	var block := hud.teammates_panel.find_children("*", "TeammateBlock", true, false)[0] as TeammateBlock
	assert_string_starts_with(block.state, "Presa ", "seat 2 has a woman's look of its own")
	assert_string_ends_with(block.state, " s")
	assert_eq(block.state_label.theme_type_variation, &"AlertLabel")
	assert_lte(block.state_label.get_global_rect().end.x, hud.teammates_panel.get_global_rect().end.x, "inside the window")


func test_nobody_is_set_down_where_no_friend_can_stand_with_them() -> void:
	var host := net.add_host(_setup)
	var first := await net.join(_setup)
	var second := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	_soon(host)
	var taken: int = net.peer_id(first)
	var friend: int = net.peer_id(second)
	# The host's player waits on the next shore, the other friend lies downed: so nobody free is on the island.
	IslandArrival.hold(host.body(CoopSession.HOST_ID))
	host.body(friend).meters.health = 0.0
	await wait_physics_frames(3)
	assert_true(host.body(friend).meters.downed)
	_take(host, taken)
	await wait_seconds(SOON_S * 2.0)
	assert_true(host.body(taken).left_island, "nobody free on the island: they wait on")
	assert_eq(SinGasolina.of(host).left_s(host.body(taken)), 0.0, "though the time is up")
	host.body(friend).meters.revive()
	assert_true(await wait_until(func() -> bool: return not host.body(taken).left_island, TIMEOUT_S), "a friend on their feet: ashore")


func test_who_lands_with_the_party_waits_no_more() -> void:
	var pair := await _pair()
	var host := pair[0]
	var client := pair[1]
	var id: int = net.peer_id(client)
	_take(host, id)
	assert_true(await wait_until(func() -> bool: return SinGasolina.of(client).waits(client.body(id)), TIMEOUT_S))
	assert_gt(SinGasolina.of(client).left_s(client.body(id)), 30.0, "the real wait is about a minute")
	for session: CoopSession in pair:
		IslandArrival.land(session.body(id), _landing(session), session.body(id).terrain)
	await wait_seconds(0.3)
	for session: CoopSession in pair:
		IslandArrival.hold(session.body(id))
		assert_false(SinGasolina.of(session).waits(session.body(id)), "a rider on the next shore is not waiting for the coast guard")


func test_somebody_who_joins_meanwhile_sees_them_set_ashore_too() -> void:
	var pair := await _pair()
	var host := pair[0]
	var id: int = net.peer_id(pair[1])
	_soon(host)
	SinGasolina.of(host).tuning.wait_s = 3.0
	_take(host, id)
	var late := await net.join(_setup)
	assert_not_null(late)
	assert_true(await wait_until(func() -> bool: return late.body(id) != null and SinGasolina.of(late).waits(late.body(id)), TIMEOUT_S), "the newcomer knows who waits")
	assert_true(await wait_until(func() -> bool: return not late.body(id).left_island and late.body(id).visible, TIMEOUT_S), "and sees them ashore")


func test_one_player_alone_is_never_rowed_away() -> void:
	var solo := net.add_host(_setup)
	assert_true(await net.settle())
	net.silence_input()
	_soon(solo)
	var body := _take(solo, CoopSession.HOST_ID)
	assert_false(body.taken, "a lone captive is the whole party: the scene, not the boat")
	await wait_seconds(SOON_S * 2.0)
	assert_false(SinGasolina.of(solo).waits(body))


func test_the_lines_are_said_in_both_languages() -> void:
	var words := SinGasolinaTuning.standard()
	assert_eq(words.self_es.size(), words.self_en.size())
	assert_eq(words.others_es.size(), words.others_en.size())
	assert_eq(words.gone_es.size(), words.gone_en.size())
	for nth: int in words.gone_es.size():
		assert_string_contains(words.of_gone(nth, "Papo", "es"), "Papo")
		assert_string_contains(words.of_gone(nth, "Papo", "en"), "Papo")
	assert_ne(words.of_jabita("es"), words.of_jabita("en"))
	assert_string_contains(words.of_waiting(80.2, "es"), "1:21")
	assert_string_contains(words.of_waiting(5.0, "en"), "0:05")
	assert_eq(words.of_waiting(0.0, "es"), words.soon_line[0])
	for nth: int in words.others_es.size():
		assert_string_contains(words.of_them(nth, "Papo", "es"), "Papo")
		assert_string_contains(words.of_them(nth, "Papo", "en"), "Papo")
