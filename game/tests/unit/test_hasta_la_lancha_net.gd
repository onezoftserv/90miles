extends GutTest
## hasta-la-lancha for a host and its clients over ENet on localhost (NetHarness): the arrest is right to its last step
## for everybody. The launch, its squad and the island are the real ones where the rules decide (`_launch_out`); where only
## the drawing does, the same boat stands on both screens with its state set by hand (`_boats`).
## - guardacostas-stealth "The launch waits for the scene": it lies still on every screen and not only on the host's, also
##   with a friend it took before on its deck; another boat sails on.
## - "Whoever the squad took is in its boat for every peer": who joins in the middle sees them in the dinghy or on the deck,
##   captive or taken before, and in no other boat.
## - "Capture staging": whoever is down or dead sees the boat that has somebody, of two launches too.
## - art-pass "One rope, to the soldier who leads", also where nobody says who that is.
## - "Taken captives", ui-shell "Words from out of view": the word that a friend was taken is read by one who is being
##   rowed away; no arrow and no bubble over the beach they were taken from.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const HELP: int = 5
const TIMEOUT_S: float = 8.0
const TILE: float = 16.0
const STEP_S: float = 0.05
const LONG_S: float = 0.2
const LANDING: Vector2i = Vector2i(9, 5)
const BOAT_CELL: Vector2i = Vector2i(20, 5)

var net: NetHarness
var patrol: PatrolData
var spawner: CreatureSpawner
var huds: Array[RunHud] = []


func before_each() -> void:
	net = NetHarness.new(self)
	patrol = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	spawner = null
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	for hud: RunHud in huds:
		if is_instance_valid(hud):
			hud.free()
	huds.clear()
	net.teardown()
	WeatherManager.stop()


# The real sandbar with its travel, as a run has it.
func _island(session: CoopSession) -> void:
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


# A beach ten cells wide with the sea east of it.
func _beach(session: CoopSession) -> void:
	var ground := GridTerrain.new()
	ground.default_terrain = DataEnums.Terrain.DEEP
	ground.fill_rect(Rect2i(-20, -20, 30, 60), DataEnums.Terrain.BEACH)
	session.terrain = ground


func _host(setup: Callable) -> CoopSession:
	var host := net.add_host(setup)
	_hold_words(host)
	return host


func _pair(setup: Callable) -> Array[CoopSession]:
	var host := _host(setup)
	var client := await net.join(setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	return [host, client] as Array[CoopSession]


# The captain's words wait for the test, however slow the machine is.
func _hold_words(host: CoopSession) -> void:
	CaptureScene.of(host).set_physics_process(false)


func _hud(session: CoopSession) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	huds.append(hud)
	hud.bind(session, net.peer_id(session), false)
	return hud


func _playing(session: CoopSession) -> bool:
	return CaptureScene.of(session).playing


# --- the real launch -----------------------------------------------------------------------------------

# The host's own boats off the sandbar by day, for `players` players, moved by the test alone.
func _spawn(host: CoopSession, players: int = 1) -> Array[Creature]:
	spawner = CreatureSpawner.new()
	spawner.name = SandbarIsland.CREATURES_NAME
	host.add_child(spawner)
	spawner.setup(host, SANDBAR)
	spawner.party_size = players
	spawner.set_physics_process(false)
	spawner.world.phase = DataEnums.DayPhase.DAY
	_weather(&"calm")
	spawner.spawn_permanent()
	for boat: Creature in spawner.creatures(&"patrol_boat"):
		boat.set_physics_process(false)
	return spawner.creatures(&"patrol_boat")


func _weather(id: StringName) -> void:
	spawner.world.weather_override = GameState.content.get_entry(&"weather", id) as WeatherData


func _brain(boat: Creature) -> PatrolRoute:
	return boat.brain as PatrolRoute


# `boat` on its lap with its squad ashore for the host's player, who is hidden again. Nobody else moves meanwhile.
func _land_squad(host: CoopSession, boat: Creature) -> void:
	for peer: int in host.peer_ids():
		host.body(peer).set_physics_process(false)
		host.body(peer).stealth_state = MovementStep.Stealth.SUBMERGED
	_brain(boat).set_clock(patrol.horizon_warning_s + 10.0)
	boat.advance(0.0)
	var body := host.body(CoopSession.HOST_ID)
	body.global_position = IslandLayout.cell_center(IslandLayout.build(SANDBAR).solo_spawn)
	_brain(boat).spot(body, &"sight")
	_run_until(boat, func() -> bool: return boat.squad_state == PatrolRoute.Squad.ASHORE)
	assert_eq(boat.squad_state, PatrolRoute.Squad.ASHORE)


# Steps `boat` and its squad until `done`; for a minute at most.
func _run_until(boat: Creature, done: Callable) -> bool:
	for i: int in 600:
		if done.call():
			return true
		_run(boat, 0.1)
	return done.call()


func _run(boat: Creature, delta: float) -> void:
	boat.advance(delta)
	for soldier: Creature in _brain(boat).soldiers.duplicate():
		if is_instance_valid(soldier) and not soldier.is_queued_for_deletion():
			soldier.set_physics_process(false)
			soldier.advance(delta)


# The squad of `boat` has caught `peer`'s player and sat them in its dinghy.
func _catch_and_seat(host: CoopSession, boat: Creature, peer: int) -> PlayerBody:
	var caught := host.body(peer)
	_brain(boat).capture(caught, _brain(boat).soldiers[0])
	_brain(boat).seat(caught)
	return caught


# The squad of `boat` has searched long enough for the ones who are free: it goes back to its dinghy now.
func _call_back(boat: Creature) -> void:
	_brain(boat).plan.advance(600.0)


func _rowing(boat: Creature, at_most: float) -> Callable:
	return func() -> bool: return boat.squad_state == PatrolRoute.Squad.ROWING_OUT and boat.dinghy_t <= at_most


func _home(boat: Creature) -> Callable:
	return func() -> bool: return boat.squad_state == PatrolRoute.Squad.NONE


func _theirs(session: CoopSession, boat: Creature) -> Creature:
	return session.entities.get_node_or_null(NodePath(boat.name)) as Creature


# Whether `session` draws `peer`'s player sat in a boat of its own copy of `boat`: in the dinghy, or on the deck.
func _sits(session: CoopSession, boat: Creature, peer: int, on_deck: bool) -> bool:
	var body := session.body(peer)
	var rider := BoatRider.of(body) if body != null else null
	if rider == null or not rider.is_visible_in_tree():
		return false
	var theirs: Creature = _theirs(session, boat)
	return theirs != null and theirs.is_ancestor_of(rider) and (rider.get_parent() is PatrolLook) == on_deck


# --- the launch lies still ------------------------------------------------------------------------------

func test_the_launch_lies_still_on_the_guests_screen_and_another_boat_sails_on() -> void:
	var pair := await _pair(_island)
	var host := pair[0]
	var client := pair[1]
	var id: int = net.peer_id(client)
	var boats := _spawn(host, 2)
	assert_eq(boats.size(), 2)
	var boat: Creature = boats[0]
	_land_squad(host, boat)
	_catch_and_seat(host, boat, id)
	_catch_and_seat(host, boat, CoopSession.HOST_ID)
	assert_true(await wait_until(func() -> bool: return _playing(host) and _playing(client), TIMEOUT_S), "the captain speaks on both")
	assert_true(_run_until(boat, _home(boat)), "rowed out")
	assert_eq(boat.state_name(), &"LAP")
	assert_true(await wait_until(func() -> bool: return _theirs(client, boat).state_name() == &"LAP", TIMEOUT_S))
	var theirs: Creature = _theirs(client, boat)
	assert_true(await wait_until(func() -> bool: return theirs.position.distance_to(boat.position) < 0.1 and absf(theirs.beam - boat.beam) < 0.1, TIMEOUT_S))
	# From here on the host's rules run in real time.
	boat.set_physics_process(true)
	var at: Vector2 = theirs.position
	var beam: float = theirs.beam
	var worst: Vector2 = Vector2.ZERO
	for i: int in 90:
		await wait_physics_frames(1)
		worst.x = maxf(worst.x, theirs.position.distance_to(at))
		worst.y = maxf(worst.y, absf(theirs.beam - beam))
	assert_eq(boat.position, at, "still where it lay on the host's")
	assert_lt(worst.x, 0.5, "and not a step from there on the guest's")
	assert_lt(worst.y, 0.5, "nor does its light go round")
	assert_true(_sits(client, boat, id, true), "with them on its deck")
	assert_true(_sits(client, boat, CoopSession.HOST_ID, true))
	# The other one has nobody: it goes on with its lap, and the guest sees it go.
	var other: Creature = boats[1]
	_brain(other).set_clock(patrol.horizon_warning_s + 5.0)
	other.advance(0.0)
	assert_eq(other.state_name(), &"LAP")
	var seen: Creature = _theirs(client, other)
	assert_true(await wait_until(func() -> bool: return seen.state_name() == &"LAP" and seen.position.distance_to(other.position) < 1.0, TIMEOUT_S))
	var from: Vector2 = seen.position
	other.set_physics_process(true)
	assert_true(await wait_until(func() -> bool: return other.position.distance_to(from) > 2.0 * TILE, TIMEOUT_S), "it sails on")
	other.set_physics_process(false)
	assert_true(await wait_until(func() -> bool: return seen.position.distance_to(other.position) < 1.0, TIMEOUT_S), "to the same place on both")


# The friend was rowed out, or pulled out of the water and handed over, while the other one was free.
func test_the_launch_with_a_friend_it_took_before_waits_too() -> void:
	for hauled: bool in [false, true] as Array[bool]:
		var pair := await _pair(_island)
		var host := pair[0]
		var id: int = net.peer_id(pair[1])
		var boat: Creature = _spawn(host)[0]
		var friend := host.body(id)
		_land_squad(host, boat)
		if hauled:
			_call_back(boat)
			assert_true(_run_until(boat, _home(boat)), "its squad found nobody")
			_brain(boat)._haul(friend)
			assert_true(_run_until(boat, func() -> bool: return friend.taken), "taken a while after")
		else:
			_catch_and_seat(host, boat, id)
			_call_back(boat)
			assert_true(_run_until(boat, _home(boat)), "rowed out")
		var what: String = "hauled aboard" if hauled else "rowed out"
		assert_true(friend.taken, "%s while the other one is free" % what)
		assert_true(_run_until(boat, func() -> bool: return boat.state_name() == &"LAP"))
		var sailed: Vector2 = boat.position
		_run(boat, 1.0)
		assert_gt(boat.position.distance_to(sailed), 8.0, "nobody speaks yet: it sails, %s" % what)
		# Now the last free one is lost some other way.
		host.body(CoopSession.HOST_ID).meters.dead = true
		CaptureScene.of(host).queue_check()
		assert_true(await wait_until(func() -> bool: return _playing(host) and _playing(pair[1]), TIMEOUT_S), "the captain speaks")
		var at: Vector2 = boat.position
		_weather(&"squall")
		for i: int in 300:
			_run(boat, LONG_S)
		assert_eq(boat.position, at, "it waits for the captain with the friend on its deck, %s" % what)
		assert_true(boat.view() != null and boat.state_name() == &"LAP", "in the picture, squall or not")
		# Over: nobody's boat waits for anything.
		CaptureScene.of(host).playing = false
		_run(boat, STEP_S)
		assert_ne(boat.state_name(), &"LAP", "the squall sends it off, %s" % what)
		# Out of sight it has put them down somewhere: when it comes round again its deck is empty and nobody is waited for.
		_weather(&"calm")
		_brain(boat).set_clock(patrol.horizon_warning_s + 5.0)
		assert_true(_run_until(boat, func() -> bool: return boat.state_name() == &"LAP"), "round again")
		CaptureScene.of(host).playing = true
		at = boat.position
		_run(boat, 1.0)
		assert_gt(boat.position.distance_to(at), 8.0, "a later lap waits for nobody")
		CaptureScene.of(host).playing = false
		net.teardown()
		net = NetHarness.new(self)


# --- who joins in the middle ----------------------------------------------------------------------------

func test_who_joins_during_the_scene_sees_the_captive_in_the_dinghy_and_on_the_deck() -> void:
	var host := _host(_island)
	await wait_process_frames(2)
	var boat: Creature = _spawn(host)[0]
	_land_squad(host, boat)
	_catch_and_seat(host, boat, CoopSession.HOST_ID)
	await wait_process_frames(2)
	assert_true(_playing(host))
	assert_true(_run_until(boat, _rowing(boat, 0.5)), "half way out")
	var early := await net.join(_island)
	assert_not_null(early)
	assert_true(await wait_until(func() -> bool: return _playing(early) and _theirs(early, boat) != null, TIMEOUT_S))
	assert_true(await wait_until(func() -> bool: return _sits(early, boat, CoopSession.HOST_ID, false), TIMEOUT_S), "sat in the dinghy that is on its way")
	var theirs := early.body(CoopSession.HOST_ID)
	assert_false((theirs.get_node(^"Look") as PlayerLook).visible, "and nobody stands on the empty beach")
	assert_true(BoatRider.of(theirs) != null and BoatRider.of(theirs).over >= 1.0, "they did not walk there over the water")
	assert_true(_run_until(boat, _home(boat)))
	assert_true(await wait_until(func() -> bool: return _sits(early, boat, CoopSession.HOST_ID, true), TIMEOUT_S), "and on to the deck")
	var late := await net.join(_island)
	assert_not_null(late)
	assert_true(await wait_until(func() -> bool: return _sits(late, boat, CoopSession.HOST_ID, true), TIMEOUT_S), "who comes later still sees them sit there at once")
	assert_eq((_theirs(late, boat).get_node(^"PatrolLook") as PatrolLook).riders.size(), 1, "and nobody else: the ones who joined were not caught")


func test_who_joins_while_a_friend_is_rowed_away_sees_them_too() -> void:
	var pair := await _pair(_island)
	var host := pair[0]
	var id: int = net.peer_id(pair[1])
	var boat: Creature = _spawn(host)[0]
	_land_squad(host, boat)
	var friend := _catch_and_seat(host, boat, id)
	_call_back(boat)
	assert_true(_run_until(boat, _rowing(boat, 0.5)), "half way out")
	assert_true(friend.taken, "the host is free: they are taken")
	assert_false(_playing(host))
	var early := await net.join(_island)
	assert_not_null(early)
	assert_true(await wait_until(func() -> bool: return early.body(id) != null and early.body(id).taken and _theirs(early, boat) != null, TIMEOUT_S))
	assert_true(await wait_until(func() -> bool: return _sits(early, boat, id, false), TIMEOUT_S), "in the dinghy")
	assert_false(early.body(id).led_away, "their body waits, as for whoever was taken before")
	assert_true(_run_until(boat, _home(boat)))
	assert_true(await wait_until(func() -> bool: return _sits(early, boat, id, true), TIMEOUT_S), "and on the deck")
	var late := await net.join(_island)
	assert_not_null(late)
	assert_true(await wait_until(func() -> bool: return late.body(id) != null and _sits(late, boat, id, true), TIMEOUT_S), "who comes later still sees them there")
	# Out of sight nobody is left in the picture, and the next lap brings nobody back.
	_brain(boat).set_clock(patrol.horizon_warning_s + patrol.route_lap_s + 1.0)
	boat.advance(0.0)
	assert_eq(boat.state_name(), &"AWAY")
	for session: CoopSession in [early, late] as Array[CoopSession]:
		assert_true(await wait_until(func() -> bool: return BoatRider.of(session.body(id)) == null, TIMEOUT_S), "gone with the launch")
	_brain(boat).set_clock(patrol.horizon_warning_s + 5.0)
	boat.advance(0.0)
	for session: CoopSession in [early, late] as Array[CoopSession]:
		assert_true(await wait_until(func() -> bool: return _theirs(session, boat).state_name() == &"LAP", TIMEOUT_S))
		await wait_process_frames(5)
		assert_null(BoatRider.of(session.body(id)), "they were put down somewhere meanwhile")


# --- the same boat on both screens, by hand --------------------------------------------------------------

func _made(session: CoopSession, id: StringName, serial: int, at: Vector2) -> Creature:
	var creature := Creature.make(GameState.content.get_entry(&"creatures", id) as CreatureData)
	creature.name = "Creature%d" % serial
	creature.position = at
	session.entities.add_child(creature)
	creature.set_physics_process(false)
	return creature


func _boats(sessions: Array[CoopSession], serial: int = 91, cell: Vector2i = BOAT_CELL) -> Array[Creature]:
	var made: Array[Creature] = []
	for session: CoopSession in sessions:
		var boat := _made(session, &"patrol_boat", serial, IslandLayout.cell_center(cell))
		boat.landing = LANDING
		boat.dinghy_t = 1.0
		for look: NodePath in [^"PatrolLook", ^"SquadLook"]:
			boat.get_node(look).set_process(false)
		made.append(boat)
	_say(made, PatrolRoute.State.DOCKED, PatrolRoute.Squad.ASHORE)
	return made


func _say(boats: Array[Creature], state: PatrolRoute.State, squad: PatrolRoute.Squad, dinghy_t: float = -1.0) -> void:
	for boat: Creature in boats:
		boat.state_id = state
		boat.squad_state = squad
		if dinghy_t >= 0.0:
			boat.dinghy_t = dinghy_t


func _draw(boats: Array[Creature], seconds: float = STEP_S) -> void:
	for i: int in maxi(1, roundi(seconds / STEP_S)):
		for boat: Creature in boats:
			(boat.get_node(^"PatrolLook") as PatrolLook).step(STEP_S)
			_squad(boat).step(STEP_S)


func _squad(boat: Creature) -> SquadLook:
	return boat.get_node(^"SquadLook") as SquadLook


# Caught on the host by `by`, and the captain hears of it.
func _caught(host: CoopSession, peer: int, by: Node2D, aboard: bool = false) -> void:
	CaptureRules.capture(host.body(peer), by, patrol, aboard)
	CaptureScene.of(host).on_captured(host.body(peer), null)


# With another launch off the same landing: whoever is caught sits in the boat that rowed them out, not in the one that
# sails by, also for a peer that only now sees either.
func test_nobody_is_sat_in_a_launch_that_did_not_take_them() -> void:
	var pair := await _pair(_beach)
	var client := pair[1]
	var landing: Vector2 = IslandLayout.cell_center(LANDING)
	_caught(pair[0], CoopSession.HOST_ID, pair[0].body(CoopSession.HOST_ID))
	pair[0].body(CoopSession.HOST_ID).seat_captive(landing)
	_caught(pair[0], net.peer_id(client), pair[0].body(CoopSession.HOST_ID))
	pair[0].body(net.peer_id(client)).global_position = landing + Vector2(-200.0, 0.0)
	var body := client.body(CoopSession.HOST_ID)
	assert_true(await wait_until(func() -> bool: return _playing(client) and body.captive and body.global_position.distance_to(landing) < 1.0, TIMEOUT_S))
	# One landed its squad here earlier and lies farther out now, another landed its own elsewhere and is nearer.
	for rows: bool in [true, false] as Array[bool]:
		var boat := _made(client, &"patrol_boat", 91, IslandLayout.cell_center(BOAT_CELL))
		var other := _made(client, &"patrol_boat", 92, IslandLayout.cell_center(BOAT_CELL + Vector2i(4, 0)))
		var near := _made(client, &"patrol_boat", 93, IslandLayout.cell_center(BOAT_CELL + Vector2i(-5, 6)))
		boat.landing = LANDING
		other.landing = LANDING
		near.landing = Vector2i(9, 25)
		var all: Array[Creature] = [other, near, boat]
		for one: Creature in all:
			for look: NodePath in [^"PatrolLook", ^"SquadLook"]:
				one.get_node(look).set_process(false)
		_say(all, PatrolRoute.State.LAP, PatrolRoute.Squad.NONE, 0.0)
		if rows:
			_say([boat] as Array[Creature], PatrolRoute.State.DOCKED, PatrolRoute.Squad.ROWING_OUT, 0.4)
		_draw(all, 0.2)
		var rider := BoatRider.of(body)
		assert_true(rider != null and boat.is_ancestor_of(rider), "in the boats of the one that rowed them out")
		assert_true(rider != null and (rider.get_parent() is DinghyLook) == rows, "in the dinghy that is rowed" if rows else "on its deck")
		assert_null(BoatRider.of(client.body(net.peer_id(client))), "and nobody who is not there")
		for one: Creature in all:
			one.free()
		assert_null(BoatRider.of(body))


# A friend who was taken sits on the deck of theirs, also while another launch's squad is ashore somewhere else; one who
# only now is led past the place where they were set down does not get on.
func test_a_friend_taken_before_sits_on_their_launch_while_another_squad_is_out() -> void:
	var pair := await _pair(_beach)
	var client := pair[1]
	var id: int = net.peer_id(client)
	var landing: Vector2 = IslandLayout.cell_center(LANDING)
	var friend := pair[0].body(id)
	CaptureRules.capture(friend, pair[0].body(CoopSession.HOST_ID), patrol)
	friend.seat_captive(landing)
	CaptureScene.of(pair[0]).on_rowed_out([friend] as Array[PlayerBody], landing)
	var theirs := client.body(id)
	assert_true(await wait_until(func() -> bool: return theirs.taken and theirs.left_island and theirs.global_position.distance_to(landing) < 1.0, TIMEOUT_S))
	var led := client.body(CoopSession.HOST_ID)
	led.global_position = landing
	led.set_captive(true)
	led.led_away = true
	var boat := _made(client, &"patrol_boat", 91, IslandLayout.cell_center(BOAT_CELL))
	var other := _made(client, &"patrol_boat", 92, IslandLayout.cell_center(BOAT_CELL + Vector2i(0, 10)))
	boat.landing = LANDING
	other.landing = LANDING + Vector2i(0, 10)
	other.dinghy_t = 1.0
	_say([boat] as Array[Creature], PatrolRoute.State.LAP, PatrolRoute.Squad.NONE, 0.0)
	_say([other] as Array[Creature], PatrolRoute.State.DOCKED, PatrolRoute.Squad.ASHORE)
	for one: Creature in [other, boat] as Array[Creature]:
		for look: NodePath in [^"PatrolLook", ^"SquadLook"]:
			one.get_node(look).set_process(false)
	_draw([other, boat] as Array[Creature], 0.2)
	var rider := BoatRider.of(theirs)
	assert_true(rider != null and rider.get_parent() == boat.get_node(^"PatrolLook"), "on the deck of the one that took them")
	assert_null(BoatRider.of(led), "and nobody who is only led past there")


# Players stole the dinghy and the last of them is lost: the squad goes aboard with no row, and who it holds with it.
func test_with_no_dinghy_to_row_the_captive_sits_on_the_deck_all_the_same() -> void:
	var pair := await _pair(_beach)
	var id: int = net.peer_id(pair[1])
	var boats := _boats(pair)
	var landing: Vector2 = IslandLayout.cell_center(LANDING)
	for boat: Creature in boats:
		boat.dinghy_stolen = true
	_draw(boats)
	pair[0].body(CoopSession.HOST_ID).meters.dead = true
	_caught(pair[0], id, boats[0])
	pair[0].body(id).seat_captive(landing)
	assert_true(await wait_until(func() -> bool: return _playing(pair[1]) and pair[1].body(id).captive and pair[1].body(id).global_position.distance_to(landing) < 1.0, TIMEOUT_S))
	_draw(boats)
	_say(boats, PatrolRoute.State.LAP, PatrolRoute.Squad.NONE, 0.0)
	_draw(boats, 0.2)
	for index: int in 2:
		var rider := BoatRider.of(pair[index].body(id))
		assert_true(rider != null and rider.get_parent() is PatrolLook, "nobody stands on the empty beach, screen %d" % index)


# art-pass "The launch comes from the open sea": who comes with the squad ashore sees its dinghy taken up at the hull's side
# as the others do (A8 of what two readers found; se-ve-al-preso has it so already).
func test_who_joins_with_the_squad_ashore_sees_the_dinghy_taken_up_at_the_side() -> void:
	var pair := await _pair(_beach)
	var boats := _boats(pair)
	var hosts: Array[Creature] = [boats[0]]
	_say(boats, PatrolRoute.State.DOCKED, PatrolRoute.Squad.NONE, 0.0)
	_draw(hosts, 0.5)
	for i: int in 21:
		_say(boats, PatrolRoute.State.DOCKED, PatrolRoute.Squad.ROWING_IN, i / 20.0)
		_draw(hosts)
	_say(boats, PatrolRoute.State.DOCKED, PatrolRoute.Squad.ASHORE, 1.0)
	_draw(boats)
	var hull: Rect2 = (boats[0].get_node(^"PatrolLook") as PatrolLook).lies_in(boats[0])
	assert_true(hull.has_area())
	for i: int in range(100, 0, -1):
		_say(boats, PatrolRoute.State.DOCKED, PatrolRoute.Squad.ROWING_OUT, i / 100.0)
		_draw(boats)
		assert_eq(_squad(boats[1]).dinghy_px, _squad(boats[0]).dinghy_px, "the same way on both, step %d" % i)
		assert_false(hull.has_point(_squad(boats[1]).dinghy_px - boats[1].position), "and never into the launch, step %d" % i)
	assert_lt(_squad(boats[1]).dinghy.modulate.a, 1.0, "taken up in steps")


# --- one rope --------------------------------------------------------------------------------------------

# The guest is not told who leads: whoever passes gets no second rope, and whoever went off with it by mistake lets go.
func test_there_is_one_rope_on_both_screens_and_in_the_end_the_right_ones() -> void:
	var pair := await _pair(_beach)
	var id: int = net.peer_id(pair[1])
	for saw_the_catch: bool in [true, false] as Array[bool]:
		var leads: Array[Creature] = []
		var passes: Array[Creature] = []
		var at := Vector2(-60.0, 40.0)
		for session: CoopSession in pair:
			leads.append(_made(session, &"shore_soldier", 71, at))
			passes.append(_made(session, &"shore_soldier", 72, at + Vector2(-60.0, 0.0)))
		var both: Array[Creature] = leads + passes
		for soldier: Creature in both:
			_squad(soldier).set_process(false)
			soldier.state_id = SearchCapture.State.RETURN
		var captive := pair[0].body(id)
		captive.global_position = at + Vector2(-8.0, 0.0)
		CaptureRules.capture(captive, leads[0], patrol)
		var theirs := pair[1].body(id)
		assert_true(await wait_until(func() -> bool: return theirs.captive and CaptiveLook.is_dragged(theirs) and theirs.global_position.distance_to(captive.global_position) < 1.0, TIMEOUT_S), "led on the guest's screen too")
		for soldier: Creature in leads:
			soldier.state_id = SearchCapture.State.ESCORT
			if saw_the_catch:
				_squad(soldier).step(STEP_S)
			soldier.state_id = SearchCapture.State.RETURN
		# The other one comes up from behind, is nearer than their own for a while, and goes on ahead.
		for soldier: Creature in passes:
			soldier.position = captive.global_position + Vector2(-2.0, 3.0)
		for i: int in 60:
			for soldier: Creature in leads:
				soldier.position.x += 0.8
			for soldier: Creature in passes:
				soldier.position.x += 2.4
			await wait_physics_frames(1)
			for index: int in 2:
				if i % 2 == 0:
					_squad(passes[index]).step(STEP_S)
					_squad(leads[index]).step(STEP_S)
				else:
					_squad(leads[index]).step(STEP_S)
					_squad(passes[index]).step(STEP_S)
				var ropes: int = 0
				for soldier: Creature in [leads[index], passes[index]] as Array[Creature]:
					ropes += 1 if _squad(soldier).rope_to != Vector2.INF else 0
				assert_lte(ropes, 1, "never two ropes on one captive, screen %d, step %d" % [index, i])
				if index == 0 or saw_the_catch:
					assert_eq(_squad(passes[index]).rope_to, Vector2.INF, "none to the one who only passes, screen %d, step %d" % [index, i])
		for index: int in 2:
			assert_ne(_squad(leads[index]).rope_to, Vector2.INF, "the one who leads has it, screen %d" % index)
			assert_same(CaptiveLook.leader_of(pair[index].body(id)), leads[index])
		CaptureRules.release(captive)
		for soldier: Creature in both:
			soldier.free()
		assert_true(await wait_until(func() -> bool: return not theirs.captive, TIMEOUT_S))


# Two caught side by side walk in one file, where the second soldier is the nearer one to the first captive: each captive
# has one rope, to their own soldier, on the way and once the squad is called back.
func test_two_who_are_led_in_one_file_have_a_rope_each_on_both_screens() -> void:
	var pair := await _pair(_beach)
	var peers: Array[int] = [net.peer_id(pair[1]), CoopSession.HOST_ID]
	for apart_px: float in [0.0, 2.0, 8.0, 14.0] as Array[float]:
		# By screen: the soldier of the first captive, and of the second.
		var soldiers: Array[Array] = []
		var at := Vector2(-60.0, 40.0)
		for session: CoopSession in pair:
			soldiers.append([_made(session, &"shore_soldier", 71, at), _made(session, &"shore_soldier", 72, at - Vector2(apart_px, 0.0))])
			for soldier: Creature in soldiers.back():
				_squad(soldier).set_process(false)
		for which: int in 2:
			var captive := pair[0].body(peers[which])
			var by := soldiers[0][which] as Creature
			captive.global_position = by.global_position - Vector2(8.0, 0.0)
			CaptureRules.capture(captive, by, patrol)
		for peer: int in peers:
			var theirs := pair[1].body(peer)
			assert_true(await wait_until(func() -> bool: return theirs.captive and CaptiveLook.is_dragged(theirs) and theirs.global_position.distance_to(pair[0].body(peer).global_position) < 1.0, TIMEOUT_S), "led on the guest's screen too")
		for state: SearchCapture.State in [SearchCapture.State.ESCORT, SearchCapture.State.RETURN] as Array[SearchCapture.State]:
			for i: int in 30:
				for screen: Array in soldiers:
					for soldier: Creature in screen:
						soldier.state_id = state
						soldier.position.x += 0.6
				await wait_physics_frames(1)
				for index: int in 2:
					# Whichever of them is drawn first.
					for turn: int in 2:
						_squad(soldiers[index][(i + turn) % 2]).step(STEP_S)
					for which: int in 2:
						var where: String = "%d px apart, screen %d, state %d, step %d, captive %d" % [apart_px, index, state, i, which]
						var own := soldiers[index][which] as Creature
						assert_ne(_squad(own).rope_to, Vector2.INF, "one rope each: " + where)
						if apart_px == 0.0 and index == 1:
							# Caught at one time on one spot: nothing tells a guest which is whose.
							assert_not_null(CaptiveLook.leader_of(pair[index].body(peers[which])), "somebody has them: " + where)
						else:
							assert_same(CaptiveLook.leader_of(pair[index].body(peers[which])), own, "to the one who leads them: " + where)
		for peer: int in peers:
			CaptureRules.release(pair[0].body(peer))
		for screen: Array in soldiers:
			for soldier: Creature in screen:
				soldier.free()
		assert_true(await wait_until(func() -> bool: return not pair[1].body(peers[0]).captive and not pair[1].body(peers[1]).captive, TIMEOUT_S))


# --- the view --------------------------------------------------------------------------------------------

func test_whoever_is_down_sees_the_arrest_and_not_the_place_where_they_lie() -> void:
	var pair := await _pair(_beach)
	var id: int = net.peer_id(pair[1])
	var stage: CaptureStage = _hud(pair[1]).capture_stage
	stage.set_process(false)
	var boats := _boats(pair)
	var landing: Vector2 = IslandLayout.cell_center(LANDING)
	pair[0].body(CoopSession.HOST_ID).global_position = landing
	var down := pair[0].body(id)
	down.global_position = landing + Vector2(-380.0, 230.0)
	down.meters.downed_time_left_s = 40.0
	down.meters.downed = true
	down.set_downed(true)
	var theirs := pair[1].body(id)
	assert_true(await wait_until(func() -> bool: return theirs.meters.downed and theirs.global_position.distance_to(down.global_position) < 4.0, TIMEOUT_S), "down on their own screen, far from the beach")
	_caught(pair[0], CoopSession.HOST_ID, boats[0])
	assert_true(await wait_until(func() -> bool: return _playing(pair[1]) and pair[1].body(CoopSession.HOST_ID).captive, TIMEOUT_S), "the captain speaks")
	assert_true(theirs.led_away and theirs.is_visible_in_tree(), "still drawn where they lie")
	stage.tick(1.0)
	var framed: Vector2 = CaptureStage.framed_px(boats[1]) + Vector2(0.0, CaptureStage.FRAME_LIFT_PX)
	assert_almost_eq(stage.view_px, framed, Vector2(0.51, 0.51), "the boat and its landing")
	# Whoever is the captive is held in the picture, as ever.
	var own: CaptureStage = _hud(pair[0]).capture_stage
	own.set_process(false)
	pair[0].body(CoopSession.HOST_ID).global_position = landing + Vector2(-380.0, 0.0)
	own._on_started()
	own.tick(1.0)
	assert_lte(absf(own.view_px.x - pair[0].body(CoopSession.HOST_ID).global_position.x), CaptureStage.KEEP_SIDE_PX + 8.0)


# One launch has its squad ashore and nobody in its hands; another pulls the last free one out of the water. Its word can
# come to the other peers after the scene has begun.
func test_whoever_is_dead_sees_the_launch_that_has_somebody_of_two() -> void:
	var pair := await _pair(_beach)
	var id: int = net.peer_id(pair[1])
	var stage: CaptureStage = _hud(pair[1]).capture_stage
	stage.set_process(false)
	var searching := _boats(pair)
	var hauls := _boats(pair, 92, BOAT_CELL + Vector2i(8, 10))
	for boat: Creature in hauls:
		boat.landing = Vector2i(-1, -1)
	_say(hauls, PatrolRoute.State.LAP, PatrolRoute.Squad.NONE, 0.0)
	var both: Array[Creature] = [searching[1], hauls[1]]
	_draw(both)
	var dead := pair[0].body(id)
	dead.global_position = IslandLayout.cell_center(LANDING)
	dead.meters.dead = true
	var theirs := pair[1].body(id)
	assert_true(await wait_until(func() -> bool: return theirs.meters.dead and theirs.global_position.distance_to(dead.global_position) < 4.0, TIMEOUT_S))
	var friend := pair[1].body(CoopSession.HOST_ID)
	pair[0].body(CoopSession.HOST_ID).global_position = hauls[0].position
	_caught(pair[0], CoopSession.HOST_ID, hauls[0], true)
	assert_true(await wait_until(func() -> bool: return _playing(pair[1]), TIMEOUT_S), "the captain speaks")
	# Nobody has said yet who was caught, and by whom.
	friend.set_captive(false)
	stage._on_started()
	stage.tick(STEP_S)
	assert_same(stage._boat, searching[1], "all there is to go by: a squad that is out")
	friend.set_captive(true, null, true)
	friend.global_position = hauls[1].position
	_draw(both, 1.0)
	assert_not_null(BoatRider.of(friend), "now they sit on the other one's deck")
	stage.tick(1.0)
	assert_same(stage._boat, hauls[1])
	assert_almost_eq(stage.view_px, CaptureStage.framed_px(hauls[1]) + Vector2(0.0, CaptureStage.FRAME_LIFT_PX), Vector2(0.51, 0.51), "the launch that took the last of them")
	assert_same(CaptureStage.nearest_boat(pair[1], theirs), hauls[1], "for whoever asks later as well")
	# One the squad leads comes before whoever sits on a deck: that is the one the captain is speaking to.
	friend.set_captive(false)
	friend.led_away = false
	_draw(both)
	friend.set_captive(true, null, false)
	friend.led_away = true
	assert_same(CaptureStage.nearest_boat(pair[1], theirs), searching[1])


# --- what is read ------------------------------------------------------------------------------------------

func test_who_is_rowed_away_reads_that_a_friend_was_taken() -> void:
	var pair := await _pair(_beach)
	var id: int = net.peer_id(pair[1])
	var hud := _hud(pair[1])
	var boats := _boats(pair)
	var landing: Vector2 = IslandLayout.cell_center(LANDING)
	var captive := pair[0].body(id)
	CaptureRules.capture(captive, boats[0], patrol)
	captive.seat_captive(landing)
	var theirs := pair[1].body(id)
	assert_true(await wait_until(func() -> bool: return theirs.captive and theirs.global_position.distance_to(landing) < 4.0, TIMEOUT_S))
	_draw(boats, 1.0)
	CaptureScene.of(pair[0]).on_rowed_out([captive] as Array[PlayerBody], landing)
	assert_true(await wait_until(func() -> bool: return theirs.taken and theirs.left_island, TIMEOUT_S))
	_say(boats, PatrolRoute.State.DOCKED, PatrolRoute.Squad.ROWING_OUT, 0.8)
	_draw(boats)
	assert_true(theirs.led_away)
	var row: HudNotice = hud.strip.notice
	row.show_line("Agarraron a Yuni.", 60.0, HudNotice.Priority.ALERT)
	row.show_rest("Nada que hacer aquí.")
	hud.strip._process(STEP_S)
	assert_true(row.is_visible_in_tree(), "on their way over the water they read it")
	assert_eq(row._rest, "", "and nothing of the beach they left")
	assert_false(hud.strip.visible, "their bag stays away")
	_say(boats, PatrolRoute.State.LAP, PatrolRoute.Squad.NONE, 0.0)
	_draw(boats, 1.0)
	assert_false(theirs.led_away)
	hud.strip.watching = false
	hud.strip._process(STEP_S)
	assert_false(row.visible, "sat on the launch and watching nobody yet, as before")


func test_no_arrow_is_over_the_beach_a_friend_who_is_down_was_taken_from() -> void:
	var pair := await _pair(_beach)
	var id: int = net.peer_id(pair[1])
	var hud := _hud(pair[0])
	var boats := _boats(pair)
	var landing: Vector2 = IslandLayout.cell_center(LANDING)
	pair[0].body(CoopSession.HOST_ID).global_position = landing + Vector2(-40.0, 0.0)
	var friend := pair[0].body(id)
	CaptureRules.capture(friend, boats[0], patrol)
	friend.seat_captive(landing)
	_draw(boats, 1.0)
	friend.meters.downed_time_left_s = 40.0
	friend.meters.downed = true
	friend.set_downed(true)
	assert_true(await wait_until(func() -> bool: return hud.body_tells.cue_on(id) and hud.body_tells.cue_points().size() == 1, TIMEOUT_S), "down in the dinghy ashore: go get them")
	CaptureScene.of(pair[0]).on_rowed_out([friend] as Array[PlayerBody], landing)
	_say(boats, PatrolRoute.State.DOCKED, PatrolRoute.Squad.ROWING_OUT, 0.6)
	_draw(boats)
	assert_true(friend.taken and friend.led_away and friend.is_visible_in_tree(), "in the boat")
	assert_eq(hud.body_tells.cue_points().size(), 0, "and nobody to go to on the beach")


func test_what_the_dead_say_in_the_scene_is_read_once() -> void:
	var pair := await _pair(_beach)
	var id: int = net.peer_id(pair[1])
	var shown: Array[RunHud] = [_hud(pair[0]), _hud(pair[1])]
	var boats := _boats(pair)
	var dead := pair[0].body(id)
	dead.meters.dead = true
	assert_true(await wait_until(func() -> bool: return pair[1].body(id).meters.dead, TIMEOUT_S))
	_caught(pair[0], CoopSession.HOST_ID, boats[0])
	assert_true(await wait_until(func() -> bool: return _playing(pair[0]) and _playing(pair[1]), TIMEOUT_S), "the captain speaks")
	pair[1].say(HELP)
	var over := func(session: CoopSession) -> SpeechBubble: return session.body(id).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	for index: int in 2:
		var marks: PartyMarks = shown[index].party_marks
		assert_true(await wait_until(func() -> bool: return marks.shout_of(id, false) != null and over.call(pair[index]) != null, TIMEOUT_S), "said on screen %d, on a plate over the captain's window" % index)
		var bubble: SpeechBubble = over.call(pair[index])
		if bubble == null:
			return
		bubble.set_process(false)
		bubble.refresh()
		assert_false(bubble.visible, "and no bubble over the beach where they lie, screen %d" % index)
	CaptureScene.of(pair[0]).end_scene.rpc()
	(over.call(pair[0]) as SpeechBubble).refresh()
	assert_true((over.call(pair[0]) as SpeechBubble).visible, "and over their head again after it")
