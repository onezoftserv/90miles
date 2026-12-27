extends GutTest
## te-llevan-preso for a host and a client over ENet on localhost (NetHarness): the client draws the arrest from what the
## host's state says, with nothing new sent.
## - guardacostas-stealth "The arrest is seen to its end": everybody caught is out of play and drawn on both screens, and
##   the client sees them led where the host leads them.
## - art-pass "Whoever is in a guard's boat sits in it" and ui-shell "Spectating a teammate": a friend who is taken stays
##   in the dinghy, on their own screen and on the other's, until it is at the launch, then sits on its deck; only then
##   does the one who was taken watch a teammate.

const TIMEOUT_S: float = 6.0
const TILE: float = 16.0
const STEP_S: float = 0.05
const LANDING: Vector2i = Vector2i(9, 5)
const BOAT_CELL: Vector2i = Vector2i(20, 5)

var net: NetHarness
var patrol: PatrolData


func before_each() -> void:
	net = NetHarness.new(self)
	patrol = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()
	WeatherManager.stop()


# A beach ten cells wide with the sea east of it, on both peers.
func _setup(session: CoopSession) -> void:
	var ground := GridTerrain.new()
	ground.default_terrain = DataEnums.Terrain.DEEP
	ground.fill_rect(Rect2i(-20, -20, 30, 60), DataEnums.Terrain.BEACH)
	session.terrain = ground


func _pair() -> Array[CoopSession]:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	return [host, client] as Array[CoopSession]


# The same patrol boat on both screens, its state set by hand, as the host's would come.
func _boats(pair: Array[CoopSession]) -> Array[Creature]:
	var made: Array[Creature] = []
	for session: CoopSession in pair:
		var boat := Creature.make(GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData)
		boat.name = "Creature91"
		boat.position = IslandLayout.cell_center(BOAT_CELL)
		session.entities.add_child(boat)
		boat.set_physics_process(false)
		boat.landing = LANDING
		boat.dinghy_t = 1.0
		for look: NodePath in [^"PatrolLook", ^"SquadLook"]:
			boat.get_node(look).set_process(false)
		made.append(boat)
	_say(made, PatrolRoute.State.DOCKED, PatrolRoute.Squad.ASHORE)
	return made


func _say(boats: Array[Creature], state: PatrolRoute.State, squad: PatrolRoute.Squad) -> void:
	for boat: Creature in boats:
		boat.state_id = state
		boat.squad_state = squad


func _draw(boats: Array[Creature], seconds: float) -> void:
	for i: int in maxi(1, roundi(seconds / STEP_S)):
		for boat: Creature in boats:
			(boat.get_node(^"PatrolLook") as PatrolLook).step(STEP_S)
			(boat.get_node(^"SquadLook") as SquadLook).step(STEP_S)


func test_a_friend_who_is_taken_stays_in_the_boat_until_it_is_at_the_launch_on_both_screens() -> void:
	var pair := await _pair()
	var id: int = net.peer_id(pair[1])
	var boats := _boats(pair)
	var landing: Vector2 = IslandLayout.cell_center(LANDING)
	var captive := pair[0].body(id)
	CaptureRules.capture(captive, boats[0], patrol)
	captive.seat_captive(landing)
	var there := func() -> bool: return pair[1].body(id).captive and pair[1].body(id).global_position.distance_to(landing) < 4.0
	assert_true(await wait_until(there, TIMEOUT_S), "seated on the client's screen too")
	_draw(boats, 1.0)
	for session: CoopSession in pair:
		var rider := BoatRider.of(session.body(id))
		assert_not_null(rider, "a figure of the dinghy")
		if rider == null:
			return
		assert_true(rider.get_parent() is DinghyLook)
	# The squad rows out while the host's player is free: the client's player is taken.
	CaptureScene.of(pair[0]).on_rowed_out([captive] as Array[PlayerBody], landing)
	assert_true(await wait_until(func() -> bool: return pair[1].body(id).left_island and pair[1].body(id).taken, TIMEOUT_S), "out of play on both")
	_say(boats, PatrolRoute.State.DOCKED, PatrolRoute.Squad.ROWING_OUT)
	for i: int in range(20, 0, -1):
		for boat: Creature in boats:
			boat.dinghy_t = i / 20.0
		_draw(boats, STEP_S)
		for session: CoopSession in pair:
			var gone := session.body(id)
			assert_true(gone.taken and gone.left_island, "out of play, as ever")
			assert_true(gone.led_away, "and in the picture, %d steps from the launch" % i)
			assert_not_null(BoatRider.of(gone))
			assert_true(BoatRider.of(gone) != null and BoatRider.of(gone).is_visible_in_tree())
		assert_false(SpectateView.wants_to_watch(pair[1].body(id), false), "their own view stays with them")
	for boat: Creature in boats:
		boat.dinghy_t = 0.0
	_say(boats, PatrolRoute.State.LAP, PatrolRoute.Squad.NONE)
	_draw(boats, 1.0)
	for session: CoopSession in pair:
		var gone := session.body(id)
		var rider := BoatRider.of(gone)
		assert_not_null(rider)
		assert_true(rider != null and rider.get_parent() is PatrolLook and rider.is_visible_in_tree(), "sat on the launch's deck")
		assert_false(gone.led_away)
		assert_false(gone.visible, "their body waits unseen, as before")
	assert_true(SpectateView.wants_to_watch(pair[1].body(id), false), "and now they watch their friend")
	# The launch sails: nobody is left behind in the picture.
	_say(boats, PatrolRoute.State.AWAY, PatrolRoute.Squad.NONE)
	_draw(boats, PatrolLook.SAIL_S + 0.5)
	for session: CoopSession in pair:
		assert_null(BoatRider.of(session.body(id)))
		assert_false(session.body(id).visible)


func test_the_whole_party_caught_is_drawn_and_led_on_both_screens() -> void:
	var pair := await _pair()
	var id: int = net.peer_id(pair[1])
	var soldier := Node2D.new()
	pair[0].entities.add_child(soldier)
	soldier.global_position = Vector2(2.0, 2.0) * TILE
	pair[0].body(id).global_position = soldier.global_position + Vector2(8.0, 0.0)
	pair[0].body(CoopSession.HOST_ID).global_position = soldier.global_position + Vector2(0.0, 8.0)
	assert_true(await wait_until(func() -> bool: return pair[1].body(id).global_position.distance_to(pair[0].body(id).global_position) < 4.0, TIMEOUT_S))
	for peer: int in [CoopSession.HOST_ID, id]:
		CaptureRules.capture(pair[0].body(peer), soldier, patrol)
		CaptureScene.of(pair[0]).on_captured(pair[0].body(peer), null)
	assert_true(await wait_until(func() -> bool: return CaptureScene.of(pair[0]).playing and CaptureScene.of(pair[1]).playing, TIMEOUT_S), "the captain speaks on both")
	for session: CoopSession in pair:
		for peer: int in [CoopSession.HOST_ID, id]:
			var caught := session.body(peer)
			assert_true(caught.left_island, "out of play")
			assert_eq(caught.collision_layer, 0)
			assert_true(caught.led_away and caught.visible, "and drawn")
	var from: Vector2 = pair[1].body(id).global_position
	for i: int in 90:
		soldier.global_position.x += 1.0
		await wait_physics_frames(1)
	var followed := func() -> bool: return pair[1].body(id).global_position.x > from.x + 3.0 * TILE
	assert_true(await wait_until(followed, TIMEOUT_S), "led on the client's own screen as the host leads them")
	assert_gt(pair[0].body(id).global_position.x, from.x + 3.0 * TILE)
