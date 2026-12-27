extends GutTest
## te-llevan-preso for a host and a client over ENet on localhost (NetHarness): the client draws the arrest from what the
## host's state says, with nothing new sent.
## - guardacostas-stealth "The arrest is seen to its end": everybody caught is out of play and drawn on both screens, and
##   the client sees them led where the host leads them.
## - art-pass "Whoever is in a guard's boat sits in it" and ui-shell "Spectating a teammate": a friend who is taken stays
##   in the dinghy, on their own screen and on the other's, until it is at the launch, then sits on its deck; only then
##   does the one who was taken watch a teammate.
## - And what two readers found after it: a word said in the scene is read once; no name and no arrow stays with the body
##   that waits on the beach; whoever is dead already sees the arrest too; the last one to come to the boat is in it on
##   their own screen; and with somebody on each of two launches the view is on the one that took this player.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const HELP: int = 5
const TIMEOUT_S: float = 6.0
const TILE: float = 16.0
const STEP_S: float = 0.05
const LANDING: Vector2i = Vector2i(9, 5)
const BOAT_CELL: Vector2i = Vector2i(20, 5)

var net: NetHarness
var patrol: PatrolData
var huds: Array[RunHud] = []


func before_each() -> void:
	net = NetHarness.new(self)
	patrol = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	for hud: RunHud in huds:
		if is_instance_valid(hud):
			hud.free()
	huds.clear()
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


func _hud(session: CoopSession) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	huds.append(hud)
	hud.bind(session, net.peer_id(session), false)
	return hud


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


# --- what two readers found -------------------------------------------------------------------------

# Both players in their soldier's hands, the captain's scene on both screens.
func _catch_all(pair: Array[CoopSession], by: Node2D, but: Array[int] = []) -> void:
	for peer: int in [CoopSession.HOST_ID, net.peer_id(pair[1])]:
		if not but.has(peer):
			CaptureRules.capture(pair[0].body(peer), by, patrol)
			CaptureScene.of(pair[0]).on_captured(pair[0].body(peer), null)
	assert_true(await wait_until(func() -> bool: return CaptureScene.of(pair[0]).playing and CaptureScene.of(pair[1]).playing, TIMEOUT_S), "the captain speaks on both")


func test_what_is_said_in_the_scene_is_read_once() -> void:
	var pair := await _pair()
	var id: int = net.peer_id(pair[1])
	var shown: Array[RunHud] = [_hud(pair[0]), _hud(pair[1])]
	await _catch_all(pair, _boats(pair)[0])
	for speaker: CoopSession in pair:
		speaker.say(HELP)
	for index: int in 2:
		for peer: int in [CoopSession.HOST_ID, id]:
			var marks: PartyMarks = shown[index].party_marks
			assert_true(await wait_until(func() -> bool: return marks.shout_of(peer, false) != null, TIMEOUT_S), "said on both screens")
			if marks.shout_of(peer, false) == null:
				return
			shown[index].refresh()
			assert_true(marks.shout_of(peer, false).plate.has_area(), "over the captain's window")
			var bubble := pair[index].body(peer).get_node(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
			assert_false(bubble.is_visible_in_tree(), "and not over the empty beach too")


func test_no_name_and_no_arrow_stays_where_a_friend_was_rowed_away_from() -> void:
	var pair := await _pair()
	var id: int = net.peer_id(pair[1])
	var hud := _hud(pair[0])
	var boats := _boats(pair)
	var landing: Vector2 = IslandLayout.cell_center(LANDING)
	var friend := pair[0].body(id)
	friend.meters.health = 70.0
	CaptureRules.capture(friend, boats[0], patrol)
	friend.seat_captive(landing)
	_draw(boats, 1.0)
	var tag := friend.get_node(NodePath(RunHud.TAG_NAME)) as NameTag
	tag.refresh()
	assert_true(tag.visible, "hurt, and still to be freed: their name is over them")
	assert_true(hud.teammate_pointers.targets().has(id))
	CaptureScene.of(pair[0]).on_rowed_out([friend] as Array[PlayerBody], landing)
	_say(boats, PatrolRoute.State.DOCKED, PatrolRoute.Squad.ROWING_OUT)
	for i: int in range(10, 0, -1):
		for boat: Creature in boats:
			boat.dinghy_t = i / 10.0
		_draw(boats, STEP_S)
		tag.refresh()
		assert_true(friend.is_visible_in_tree() and friend.led_away)
		assert_false(tag.visible, "they are in the boat, not where their body waits")
		assert_false(tag.over.visible, "nor is its layer")
		assert_false(hud.teammate_pointers.targets().has(id), "and no arrow leads there")
	IslandArrival.land(friend, landing, pair[0].terrain)
	tag.refresh()
	assert_true(tag.visible, "back with the party, hurt as they were")
	assert_true(hud.teammate_pointers.targets().has(id))


func test_whoever_is_dead_already_sees_the_arrest_too() -> void:
	var pair := await _pair()
	var id: int = net.peer_id(pair[1])
	var stage: CaptureStage = _hud(pair[1]).capture_stage
	var boats := _boats(pair)
	var landing: Vector2 = IslandLayout.cell_center(LANDING)
	pair[0].body(CoopSession.HOST_ID).global_position = landing
	var dead := pair[0].body(id)
	dead.global_position = landing + Vector2(-380.0, 230.0)
	dead.meters.dead = true
	var lies := func() -> bool: return pair[1].body(id).meters.dead and pair[1].body(id).global_position.distance_to(dead.global_position) < 4.0
	assert_true(await wait_until(lies, TIMEOUT_S), "dead on their own screen, far from the beach")
	await _catch_all(pair, boats[0], [id] as Array[int])
	assert_false(pair[1].body(id).led_away, "nobody takes the dead")
	stage.tick(1.0)
	var framed: Vector2 = CaptureStage.framed_px(boats[1]) + Vector2(0.0, CaptureStage.FRAME_LIFT_PX)
	assert_almost_eq(stage.view_px, framed, Vector2(0.51, 0.51), "the boat and its landing, not their own body")


# The host has the last one in the boat as it pushes off; on their own screen they are still a step from the hull, on
# whichever side they came by. What the host's state says can also come before its word.
func test_the_last_one_to_the_boat_is_in_it_on_their_own_screen() -> void:
	var pair := await _pair()
	var id: int = net.peer_id(pair[1])
	var boats := _boats(pair)
	var landing: Vector2 = IslandLayout.cell_center(LANDING)
	var captive := pair[0].body(id)
	var theirs := pair[1].body(id)
	var soldier := Node2D.new()
	pair[0].entities.add_child(soldier)
	for from: Vector2 in [Vector2(0.0, -17.0), Vector2(0.0, 17.0), Vector2(-17.0, 0.0)] as Array[Vector2]:
		for state_first: bool in [false, true]:
			_say(boats, PatrolRoute.State.DOCKED, PatrolRoute.Squad.ASHORE)
			for boat: Creature in boats:
				boat.dinghy_t = 1.0
			captive.global_position = landing + from
			soldier.global_position = landing + from
			CaptureRules.capture(captive, soldier, patrol)
			assert_true(await wait_until(func() -> bool: return theirs.captive and theirs.global_position.distance_to(landing + from) < 1.0, TIMEOUT_S), "led up to it")
			_draw(boats, STEP_S)
			if state_first:
				captive.set_captive(false)
				captive.taken = true
				assert_true(await wait_until(func() -> bool: return theirs.taken, TIMEOUT_S))
				CaptureScene.of(pair[0]).take_out_of_play.rpc(id)
			else:
				captive.seat_captive(landing)
				CaptureScene.of(pair[0]).on_rowed_out([captive] as Array[PlayerBody], landing)
			var what: String = "from %s, %s" % [from, "the state first" if state_first else "the word first"]
			assert_true(await wait_until(func() -> bool: return theirs.left_island, TIMEOUT_S), what)
			_say(boats, PatrolRoute.State.DOCKED, PatrolRoute.Squad.ROWING_OUT)
			# The first the guest hears of the row, it is well under way.
			for i: int in range(8, 0, -1):
				for boat: Creature in boats:
					boat.dinghy_t = i / 10.0
				_draw([boats[1]] as Array[Creature], 0.2)
				assert_true(theirs.led_away, "still in the picture, %s" % what)
				var rider := BoatRider.of(theirs)
				assert_true(rider != null and rider.is_visible_in_tree() and rider.get_parent() is DinghyLook, "in the boat, %s" % what)
				assert_false(SpectateView.wants_to_watch(theirs, false), "their view stays with them")
			_say(boats, PatrolRoute.State.LAP, PatrolRoute.Squad.NONE)
			_draw(boats, 1.0)
			assert_false(theirs.led_away, "and at the launch it is over")
			assert_true(SpectateView.wants_to_watch(theirs, false))
			for session: CoopSession in pair:
				IslandArrival.land(session.body(id), landing, session.terrain)
			_draw(boats, STEP_S)
			assert_null(BoatRider.of(theirs))
			assert_true(await wait_until(func() -> bool: return not theirs.taken and not theirs.captive, TIMEOUT_S))


# Nobody is kept in a picture that has no boat for them: players stole the dinghy, or the cutter took them at sea.
func test_whoever_is_taken_with_no_dinghy_out_is_out_of_the_picture_at_once() -> void:
	var pair := await _pair()
	var id: int = net.peer_id(pair[1])
	var boats := _boats(pair)
	var landing: Vector2 = IslandLayout.cell_center(LANDING)
	for boat: Creature in boats:
		boat.dinghy_stolen = true
	var captive := pair[0].body(id)
	CaptureRules.capture(captive, boats[0], patrol)
	captive.seat_captive(landing)
	assert_true(await wait_until(func() -> bool: return pair[1].body(id).captive and pair[1].body(id).global_position.distance_to(landing) < 4.0, TIMEOUT_S))
	_draw(boats, STEP_S)
	CaptureScene.of(pair[0]).on_rowed_out([captive] as Array[PlayerBody], landing)
	assert_true(await wait_until(func() -> bool: return pair[1].body(id).left_island, TIMEOUT_S))
	for session: CoopSession in pair:
		assert_false(session.body(id).led_away)
		assert_false(session.body(id).visible)


# A dinghy that lies ashore has nobody whom the cutter took out at sea, on whichever word of it a guest hears first.
func test_whoever_is_taken_at_sea_sits_in_no_dinghy_ashore() -> void:
	var pair := await _pair()
	var id: int = net.peer_id(pair[1])
	var boats := _boats(pair)
	_draw(boats, STEP_S)
	var rammed := pair[0].body(id)
	for session: CoopSession in pair:
		var routes := IslandRoutes.new()
		routes.name = &"Routes"
		session.add_child(routes)
		routes.departed[id] = &"raft"
		assert_true(session.has_left(id))
	rammed.taken = true
	assert_true(await wait_until(func() -> bool: return pair[1].body(id).taken, TIMEOUT_S))
	CaptureScene.of(pair[0]).take_out_of_play.rpc(id)
	assert_true(await wait_until(func() -> bool: return pair[1].body(id).left_island, TIMEOUT_S))
	assert_false(pair[1].body(id).led_away)
	_draw(boats, STEP_S)
	assert_null(BoatRider.of(pair[1].body(id)))


func test_the_view_is_on_the_boat_that_took_this_player_whoever_sits_on_another() -> void:
	var pair := await _pair()
	var id: int = net.peer_id(pair[1])
	var boats := _boats(pair)
	var host := pair[0]
	var own := host.body(CoopSession.HOST_ID)
	own.global_position = IslandLayout.cell_center(LANDING)
	CaptureRules.capture(own, boats[0], patrol)
	# Another launch sails by, nearer, with the friend it pulled out of the water on its deck.
	var other := Creature.make(boats[0].data)
	other.name = "Creature92"
	host.entities.add_child(other)
	other.set_physics_process(false)
	other.position = own.global_position + Vector2(40.0, 0.0)
	other.state_id = PatrolRoute.State.LAP
	var friend := host.body(id)
	friend.global_position = other.global_position
	CaptureRules.capture(friend, other, patrol, true)
	(other.get_node(^"PatrolLook") as PatrolLook).step(STEP_S)
	assert_not_null(BoatRider.of(friend), "aboard")
	assert_same(CaptureStage.nearest_boat(host, own), boats[0], "the one whose squad has this player")
	assert_same(CaptureStage.nearest_boat(host, friend), other, "and for the friend theirs, though its squad is not the one ashore")


# The word that it is there comes to a guest some frames before its place does: it shows from there on, sailing in from the
# sea off that place and not off the one where it waited, its dinghy on the water beside it.
func test_a_guest_who_hears_that_the_launch_is_there_before_where_sees_it_come_from_the_sea() -> void:
	var pair := await _pair()
	var theirs: Creature = _boats(pair)[1]
	var one: Array[Creature] = [theirs]
	var deck := theirs.get_node(^"PatrolLook") as PatrolLook
	var squad := theirs.get_node(^"SquadLook") as SquadLook
	_say(one, PatrolRoute.State.AWAY, PatrolRoute.Squad.NONE)
	theirs.dinghy_t = 0.0
	# Where its lap begins, the sea is to the west; where it was called to, to the east.
	theirs.position = IslandLayout.cell_center(Vector2i(-30, 5))
	theirs.net_position = theirs.position
	theirs._followed = true
	_draw(one, 1.0)
	assert_false(deck.hull.visible)
	theirs.route_t += 50.0
	theirs.net_position = IslandLayout.cell_center(BOAT_CELL)
	_say(one, PatrolRoute.State.DOCKED, PatrolRoute.Squad.ROWING_IN)
	for i: int in 4:
		_draw(one, STEP_S)
		assert_false(deck.hull.visible, "nothing where it waited")
		assert_false(squad.dinghy != null and squad.dinghy.visible, "nor its dinghy")
	theirs.position = IslandLayout.cell_center(BOAT_CELL)
	var last: float = INF
	for i: int in 40:
		_draw(one, STEP_S)
		theirs.dinghy_t = i / 100.0
		if i == 0:
			assert_eq(deck.modulate.a, 0.0, "not there yet")
			assert_gt(deck.position.x, 60.0, "off to the open sea")
			assert_gt((squad.dinghy.global_position - theirs.global_position - deck.position).length(), 8.0, "beside it, not on it")
		assert_between(deck.position.x, 0.0, last, "in from there")
		last = deck.position.x
		assert_true(GroundLook.is_water(theirs, squad.dinghy.global_position), "its dinghy on the water")
	assert_eq(deck.position, Vector2.ZERO)


func test_the_launch_that_saw_a_raft_sails_in_on_a_guests_screen_too() -> void:
	var on_the_sandbar := func(session: CoopSession) -> void: session.terrain = IslandLayout.build(SANDBAR).terrain
	var host := net.add_host(on_the_sandbar)
	var client := await net.join(on_the_sandbar)
	assert_not_null(client)
	net.silence_input()
	var spawner := CreatureSpawner.new()
	spawner.name = SandbarIsland.CREATURES_NAME
	host.add_child(spawner)
	spawner.setup(host, SANDBAR)
	spawner.world.weather_override = GameState.content.get_entry(&"weather", &"calm") as WeatherData
	spawner.spawn_permanent()
	var boat: Creature = spawner.creatures(&"patrol_boat")[0]
	(boat.brain as PatrolRoute).set_clock(patrol.horizon_warning_s + patrol.route_lap_s + 5.0)
	var theirs := func() -> Creature: return client.entities.get_node_or_null(NodePath(boat.name)) as Creature
	assert_true(await wait_until(func() -> bool: return theirs.call() != null and (theirs.call() as Creature).state_name() == &"AWAY", TIMEOUT_S))
	await wait_seconds(0.5)
	var drawn: Creature = theirs.call()
	var deck := drawn.get_node(^"PatrolLook") as PatrolLook
	var squad := drawn.get_node(^"SquadLook") as SquadLook
	assert_false(deck.hull.visible)
	host.body(CoopSession.HOST_ID).global_position = IslandLayout.cell_center(IslandLayout.build(SANDBAR).solo_spawn)
	(boat.brain as PatrolRoute).launch_seen(host.body(CoopSession.HOST_ID))
	assert_eq(boat.state_name(), &"DOCKED")
	assert_gt(boat.position.distance_to(drawn.position), 4.0 * TILE, "it was far off")
	var last: Vector2 = Vector2.INF
	var seen: int = 0
	var from: int = Time.get_ticks_msec()
	# Until it is there, however few pictures a second a busy machine draws.
	while last != boat.position and Time.get_ticks_msec() - from < int(TIMEOUT_S * 3000.0):
		await wait_process_frames(1)
		if not deck.hull.visible or deck.modulate.a == 0.0:
			continue
		seen += 1
		if last == Vector2.INF:
			assert_gt(deck.global_position.distance_to(boat.position), 40.0, "first seen far out")
			assert_lt(deck.modulate.a, 1.0)
		else:
			assert_lt(deck.global_position.distance_to(last), 40.0, "and never simply somewhere else")
		last = deck.global_position
		assert_true(GroundLook.is_water(drawn, deck.global_position), "over water all the way")
		if squad.dinghy != null and squad.dinghy.visible and squad.dinghy.modulate.a > 0.0 and drawn.dinghy_t < 0.2:
			assert_lt(squad.dinghy.global_position.distance_to(deck.global_position), 7.0 * TILE, "its dinghy at its side")
			assert_true(GroundLook.is_water(drawn, squad.dinghy.global_position), "on the water")
	assert_gt(seen, 5)
	assert_eq(last, boat.position, "and there at last")


# The launch goes with its island in the same instant: whoever was on the rope beside its dinghy is nobody's rider.
func test_whoever_was_led_to_a_boat_that_is_gone_is_seen_through_houses_on_both_screens() -> void:
	var pair := await _pair()
	var id: int = net.peer_id(pair[1])
	var boats := _boats(pair)
	var captive := pair[0].body(id)
	captive.global_position = IslandLayout.cell_center(LANDING) + Vector2(0.0, -20.0)
	CaptureRules.capture(captive, boats[0], patrol)
	assert_true(await wait_until(func() -> bool: return pair[1].body(id).captive and pair[1].body(id).global_position.distance_to(captive.global_position) < 1.0, TIMEOUT_S))
	_draw(boats, STEP_S)
	for index: int in 2:
		var led := pair[index].body(id)
		assert_null(BoatRider.of(led), "not in it yet")
		assert_true(led.is_in_group(BoatAfloat.RIDES))
		boats[index].free()
		assert_false(led.is_in_group(BoatAfloat.RIDES))


# The dinghy of a session that ends can outlive a player it was waiting for.
func test_a_dinghy_forgets_a_player_who_is_gone() -> void:
	var pair := await _pair()
	var boats := _boats(pair)
	_draw(boats, STEP_S)
	var dinghy: DinghyLook = (boats[0].get_node(^"SquadLook") as SquadLook).dinghy
	var gone := PlayerBody.new()
	dinghy._comers.append(gone)
	gone.free()
	dinghy.hide_dinghy()
	assert_eq(dinghy._comers.size(), 0)
