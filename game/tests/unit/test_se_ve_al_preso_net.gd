extends GutTest
## se-ve-al-preso for a host and a client over ENet on localhost (NetHarness): the client draws all of it from what the
## host's state says, with nothing new sent, and a step behind it.
## - art-pass "Captives are led on their feet": the captive is off the soldier on both screens, on the same side.
## - art-pass "The launch comes from the open sea": who first sees the dinghy half way sees it on the way it
##   has on the host's screen.
## - art-pass "Whoever is in a guard's boat sits in it": a friend who is freed gets out over the same side on both.
## - art-pass "The squad comes ashore in its boat": over a covered landing the crew gets in one by one on both, also
##   where the soldiers are gone before the word that they leave has come.

const TIMEOUT_S: float = 6.0
const TILE: float = 16.0
const STEP_S: float = 0.05
const LANDING: Vector2i = Vector2i(9, 5)

var net: NetHarness
var patrol: PatrolData
var ground: DataEnums.Terrain = DataEnums.Terrain.BEACH


func before_each() -> void:
	net = NetHarness.new(self)
	ground = DataEnums.Terrain.BEACH
	patrol = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()
	WeatherManager.stop()


# The same ground everywhere, and the deep sea from row 7 on down.
func _setup(session: CoopSession) -> void:
	var all := GridTerrain.new()
	all.default_terrain = ground
	all.fill_rect(Rect2i(-40, 7, 100, 60), DataEnums.Terrain.DEEP)
	session.terrain = all


func _pair() -> Array[CoopSession]:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	return [host, client] as Array[CoopSession]


# The same creature on both screens, its state set by hand, as the host's would come.
func _both(pair: Array[CoopSession], id: StringName, serial: int, at: Vector2) -> Array[Creature]:
	var made: Array[Creature] = []
	for session: CoopSession in pair:
		var creature := Creature.make(GameState.content.get_entry(&"creatures", id) as CreatureData)
		creature.name = "Creature%d" % serial
		creature.position = at
		session.entities.add_child(creature)
		creature.set_physics_process(false)
		made.append(creature)
	return made


# A launch off the beach, south of the landing, its squad ashore; its drawing is stepped by hand.
func _boats(pair: Array[CoopSession], cell: Vector2i = Vector2i(9, 12)) -> Array[Creature]:
	var boats := _both(pair, &"patrol_boat", 91, IslandLayout.cell_center(cell))
	for boat: Creature in boats:
		boat.facing = Vector2.RIGHT
		boat.landing = LANDING
		boat.dinghy_t = 1.0
		for look: NodePath in [^"PatrolLook", ^"SquadLook"]:
			boat.get_node(look).set_process(false)
	_say(boats, PatrolRoute.Squad.ASHORE)
	return boats


func _say(boats: Array[Creature], squad: PatrolRoute.Squad, dinghy_t: float = -1.0) -> void:
	for boat: Creature in boats:
		boat.state_id = PatrolRoute.State.DOCKED
		boat.squad_state = squad
		if dinghy_t >= 0.0:
			boat.dinghy_t = dinghy_t


func _squad(boat: Creature) -> SquadLook:
	return boat.get_node(^"SquadLook") as SquadLook


func _draw(boats: Array[Creature], seconds: float = STEP_S) -> void:
	for i: int in maxi(1, roundi(seconds / STEP_S)):
		for boat: Creature in boats:
			(boat.get_node(^"PatrolLook") as PatrolLook).step(STEP_S)
			_squad(boat).step(STEP_S)


func _look(body: PlayerBody) -> PlayerLook:
	return body.get_node(^"Look") as PlayerLook


func test_a_captive_is_led_clear_of_the_soldier_on_both_screens() -> void:
	var pair := await _pair()
	for peer: int in [net.peer_id(pair[1]), CoopSession.HOST_ID]:
		var soldiers := _both(pair, &"shore_soldier", 70 + mini(peer, 2), Vector2(4.0 + mini(peer, 2) * 4.0, -20.0) * TILE)
		for soldier: Creature in soldiers:
			soldier.state_id = SearchCapture.State.ESCORT
		pair[0].body(peer).global_position = pair[0].to_global(soldiers[0].position + Vector2(0.0, -8.0))
		CaptureRules.capture(pair[0].body(peer), soldiers[0], patrol)
		assert_true(await wait_until(func() -> bool: return pair[1].body(peer).captive, TIMEOUT_S))
		# South, down the picture, where the soldier would hide them.
		for i: int in 110:
			for soldier: Creature in soldiers:
				soldier.position.y += 1.0
			await wait_physics_frames(1)
		var off: Array[Vector2] = []
		for index: int in 2:
			var body := pair[index].body(peer)
			var figure: Vector2 = _look(body).sprite.global_position
			off.append(figure - soldiers[index].global_position)
			assert_eq(CaptiveLook.leader_of(body), soldiers[index])
			assert_gt(absf(off[index].x), 11.0, "to one side of him on screen %d: %s" % [index, off[index]])
			assert_almost_eq(CaptiveLook.hands_of(body), figure + CaptiveLook.TIED_HANDS, Vector2(1.5, 1.5), "tied by the hands that are drawn")
			assert_almost_eq(body.global_position + PlayerLook.off_of(body), figure, Vector2(1.5, 1.5), "with what is written over them")
			assert_true(soldiers[index].get_node(^"SquadLook").get("rope_to") != Vector2.INF)
		assert_eq(signf(off[0].x), signf(off[1].x), "the same side on both")
		for soldier: Creature in soldiers:
			soldier.state_id = SearchCapture.State.SEARCH
		CaptureRules.release(pair[0].body(peer))
		for index: int in 2:
			var look := _look(pair[index].body(peer))
			assert_true(await wait_until(func() -> bool: return look.acts.captive.apart_px == Vector2.ZERO, TIMEOUT_S), "let go, they are where their body is")


func test_who_sees_the_dinghy_only_half_way_sees_it_on_the_same_way() -> void:
	var pair := await _pair()
	var boats := _boats(pair)
	var hosts: Array[Creature] = [boats[0]]
	_say(boats, PatrolRoute.Squad.NONE, 0.0)
	_draw(hosts, 0.5)
	var hull: Rect2 = (boats[0].get_node(^"PatrolLook") as PatrolLook).lies_in(boats[0])
	assert_true(hull.has_area())
	_say(boats, PatrolRoute.Squad.ROWING_IN)
	for i: int in 101:
		_say(boats, PatrolRoute.Squad.ROWING_IN, i / 100.0)
		# The guest comes in the middle of it.
		_draw(boats if i >= 50 else hosts)
		assert_false(hull.has_point(_squad(boats[0]).dinghy_px - boats[0].position), "round the launch, step %d" % i)
		if i >= 50:
			assert_eq(_squad(boats[1]).dinghy_px, _squad(boats[0]).dinghy_px, "the same on both, step %d" % i)
			assert_eq(_squad(boats[1]).dinghy.mirrored, _squad(boats[0]).dinghy.mirrored)
	_say(boats, PatrolRoute.Squad.ASHORE)
	_draw(boats)
	for i: int in range(100, -1, -1):
		_say(boats, PatrolRoute.Squad.ROWING_OUT, i / 100.0)
		_draw(boats)
		assert_eq(_squad(boats[1]).dinghy_px, _squad(boats[0]).dinghy_px)
		assert_false(hull.has_point(_squad(boats[1]).dinghy_px - boats[1].position), "and out again, step %d" % i)


func test_a_friend_who_is_freed_gets_out_over_the_same_side_on_both_screens() -> void:
	var pair := await _pair()
	var boats := _boats(pair)
	var landing: Vector2 = IslandLayout.cell_center(LANDING)
	for peer: int in [net.peer_id(pair[1]), CoopSession.HOST_ID]:
		var captive := pair[0].body(peer)
		captive.global_position = pair[0].to_global(landing)
		CaptureRules.capture(captive, boats[0], patrol)
		captive.seat_captive(landing)
		assert_true(await wait_until(func() -> bool: return pair[1].body(peer).captive and pair[1].body(peer).position.distance_to(landing) < 4.0, TIMEOUT_S))
		_draw(boats, 1.0)
		for session: CoopSession in pair:
			assert_not_null(BoatRider.of(session.body(peer)), "seated")
		CaptureRules.release(captive)
		assert_true(await wait_until(func() -> bool: return not pair[1].body(peer).captive, TIMEOUT_S))
		_draw(boats, STEP_S)
		for session: CoopSession in pair:
			assert_not_null(BoatRider.of(session.body(peer)), "still on the way over the side")
		_draw(boats, 0.6)
		await wait_process_frames(4)
		var at: Array[Vector2] = []
		for index: int in 2:
			var body := pair[index].body(peer)
			assert_null(BoatRider.of(body))
			assert_true(_look(body).is_visible_in_tree())
			at.append(_look(body).sprite.global_position - _squad(boats[index]).dinghy.global_position)
			assert_false(DinghyLook.BLOCKS.has_point(at[index]), "beside the hull on screen %d, at %s" % [index, at[index]])
			assert_true(body.is_in_group(BoatAfloat.RIDES), "and it does not open round them")
		assert_almost_eq(at[0], at[1], Vector2(4.0, 4.0), "the same place on both")
		# They walk off up the beach.
		for i: int in 24:
			captive.global_position.y -= 3.0
			await wait_physics_frames(1)
		for session: CoopSession in pair:
			var body := session.body(peer)
			assert_true(await wait_until(func() -> bool: return not body.is_in_group(BoatAfloat.RIDES) and _look(body).acts.captive.apart_px == Vector2.ZERO, TIMEOUT_S), "and are where their body is")


func test_two_in_the_dinghy_keep_their_seats_when_one_is_freed() -> void:
	var pair := await _pair()
	var boats := _boats(pair)
	var landing: Vector2 = IslandLayout.cell_center(LANDING)
	var peers: Array[int] = [CoopSession.HOST_ID, net.peer_id(pair[1])]
	for peer: int in peers:
		var captive := pair[0].body(peer)
		CaptureRules.capture(captive, boats[0], patrol)
		captive.seat_captive(landing)
	assert_true(await wait_until(func() -> bool: return peers.all(func(peer: int) -> bool: return pair[1].body(peer).captive and pair[1].body(peer).position.distance_to(landing) < 4.0), TIMEOUT_S))
	_draw(boats, 1.0)
	for freed: int in peers:
		var stays: int = peers[1 - peers.find(freed)]
		var sat: Array[Vector2] = []
		for session: CoopSession in pair:
			assert_not_null(BoatRider.of(session.body(freed)), "both are seated")
			sat.append(BoatRider.of(session.body(stays)).position)
		CaptureRules.release(pair[0].body(freed))
		assert_true(await wait_until(func() -> bool: return not pair[1].body(freed).captive, TIMEOUT_S))
		_draw(boats)
		for session: CoopSession in pair:
			# hasta-la-lancha: whoever sits in it stands on neither side.
			assert_eq(BoatRider.of(session.body(freed)).out_by, Vector2i.DOWN, "over the near side")
		for i: int in 16:
			_draw(boats)
			for index: int in 2:
				assert_eq(BoatRider.of(pair[index].body(stays)).position, sat[index], "the other one stays where they sit, screen %d, step %d" % [index, i])
		for session: CoopSession in pair:
			assert_null(BoatRider.of(session.body(freed)), "out of it")
		# Caught again, they get the seat that is free, and not the other's.
		CaptureRules.capture(pair[0].body(freed), boats[0], patrol)
		pair[0].body(freed).seat_captive(landing)
		assert_true(await wait_until(func() -> bool: return pair[1].body(freed).captive, TIMEOUT_S))
		_draw(boats, 1.0)
		for index: int in 2:
			var again := BoatRider.of(pair[index].body(freed))
			assert_not_null(again)
			assert_gt(again.position.distance_to(sat[index]), 8.0, "nobody sits on anybody, screen %d" % index)


func test_two_on_the_launchs_deck_keep_their_places_when_one_goes() -> void:
	var pair := await _pair()
	var boats := _boats(pair)
	var peers: Array[int] = [CoopSession.HOST_ID, net.peer_id(pair[1])]
	for peer: int in peers:
		pair[0].body(peer).global_position = pair[0].to_global(boats[0].position)
		CaptureRules.capture(pair[0].body(peer), boats[0], patrol, true)
	assert_true(await wait_until(func() -> bool: return peers.all(func(peer: int) -> bool: return pair[1].body(peer).captive_aboard and pair[1].body(peer).position.distance_to(boats[0].position) < 4.0), TIMEOUT_S))
	_draw(boats, 1.0)
	var sat: Array[Vector2] = []
	for session: CoopSession in pair:
		assert_not_null(BoatRider.of(session.body(peers[0])), "both sit on the deck")
		sat.append(BoatRider.of(session.body(peers[1])).position)
	CaptureRules.release(pair[0].body(peers[0]))
	assert_true(await wait_until(func() -> bool: return not pair[1].body(peers[0]).captive, TIMEOUT_S))
	_draw(boats, 0.5)
	for index: int in 2:
		assert_null(BoatRider.of(pair[index].body(peers[0])))
		assert_eq(BoatRider.of(pair[index].body(peers[1])).position, sat[index], "the other one stays where they sit, screen %d" % index)


func test_the_crew_gets_in_one_by_one_over_a_covered_landing_on_both_screens() -> void:
	ground = DataEnums.Terrain.SHALLOWS
	var pair := await _pair()
	var boats := _boats(pair)
	var landing: Vector2 = IslandLayout.cell_center(LANDING)
	var squads: Array[Array] = []
	for index: int in patrol.squad_size:
		var soldiers := _both(pair, &"shore_soldier", 80 + index, landing + Vector2(-20.0 + 20.0 * index, -30.0))
		squads.append(soldiers)
		for soldier: Creature in soldiers:
			soldier.state_id = SearchCapture.State.RETURN
			soldier.get_node(^"SquadLook").set_process(false)
	for i: int in 60:
		_draw(boats)
		for soldiers: Array[Creature] in squads:
			for soldier: Creature in soldiers:
				soldier.position = soldier.position.move_toward(landing, 2.0)
				_squad(soldier).step(STEP_S)
				# Where they stand at the hull is what is asked of them on each screen.
				assert_eq(CreatureLook.offset_of(soldier), _squad(soldier).position)
	for soldiers: Array[Creature] in squads:
		for soldier: Creature in soldiers:
			assert_gt(_squad(soldier).position.length(), 12.0, "at the hull's side")
			soldier.free()
	# The guest's soldiers are gone before the word that they leave.
	var sat: Array[Array] = [[], []]
	for i: int in 24:
		if i == 0:
			_say([boats[0]] as Array[Creature], PatrolRoute.Squad.ROWING_OUT)
		else:
			_say(boats, PatrolRoute.Squad.ROWING_OUT, 1.0 - i * 0.004)
		_draw(boats)
		for index: int in 2:
			var crew: DinghyCrew = _squad(boats[index]).dinghy.crew
			if crew == null:
				continue
			var now: int = crew.lives.filter(func(life: PersonLife) -> bool: return String(life.animation).begins_with("sit")).size()
			if sat[index].is_empty() or sat[index][-1] != now:
				sat[index].append(now)
	assert_eq(sat[0], [0, 1, 2, 3], "one after another on the host's screen")
	assert_eq(sat[1], [0, 1, 2, 3], "and on the guest's")
