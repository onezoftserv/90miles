extends GutTest
## la-mar-con-lo-suyo (audio "The patrol left behind is not heard at sea", "What to dodge is heard coming", "A rope is
## heard to tighten", "The vessel is heard") with exactly 1 player, offline: no boat of the island's on the raft, and the
## cutter still; the sticks ahead told once, and only those that will hit; the rock louder in a squall; a rope higher at
## each pull; the launch and the skiff with their motor. Then, in one session with no network, a friend ashore, a dead
## player who hears with a friend or as a crab, and two pairs of hands. Sound only.

const SEA: SeaSoundTuning = preload("res://resources/sea_sounds.tres")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const K := CrossingBeat.Kind
const HOST: int = CoopSession.HOST_ID
const MATE: int = 2
const TITA: int = 3
const STEP_S: float = CrossingRig.STEP_S
const MOTOR: StringName = &"patrol_motor"
const JET: StringName = &"jetski_motor"
const NEWS: Array[StringName] = [&"patrol_alert", &"patrol_calm", &"sea_open", &"sea_shut", &"rowed_off"]
## The ways off an island that are drawn with a motor (tools/art/vessels.py).
const MOTORED: Dictionary[StringName, StringName] = {
	&"wreck_repair": &"almendron_motor", &"esquife": &"lancha_motor", &"almendron": &"almendron_motor", &"bote_familia": &"lancha_motor",
	&"fishing_boat": &"lancha_motor", &"esperanza_ii": &"lancha_motor", &"esperanza_nasas": &"lancha_motor",
}


## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var levels: Dictionary[StringName, float] = {}
	var pans: Dictionary[StringName, float] = {}
	## Each one-shot: [id, db, pan, pitch, take, guard].
	var shots: Array[Array] = []

	func has_loop(id: StringName) -> bool:
		return bank.entry(id) != null and bank.entry(id).loop

	func set_loop_level(id: StringName, level: float) -> void:
		levels[id] = level

	func set_loop_pan(id: StringName, pan: float) -> void:
		pans[id] = pan

	func loop_pan(id: StringName) -> float:
		return pans.get(id, 0.0)

	func play_sfx(id: StringName, db: float = 0.0, take: int = -1, guard: StringName = &"") -> void:
		shots.append([id, db, 0.0, 1.0, take, guard])

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, pitch: float = 1.0, take: int = -1, guard: StringName = &"") -> void:
		shots.append([id, db, pan, pitch, take, guard])

	func stop_loops() -> void:
		levels.clear()

	func level(id: StringName) -> float:
		return levels.get(id, 0.0)

	func of(id: StringName) -> Array[Array]:
		return shots.filter(func(shot: Array) -> bool: return shot[0] == id)

	func count(id: StringName) -> int:
		return of(id).size()


var ear: Ear
var run: RunSounds
var signs: SeaSigns
var hull: SeaSounds
var sky: StringName = &"clear"


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	sky = &"clear"
	ear = Ear.new()
	add_child_autofree(ear)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# --- helpers --------------------------------------------------------------------------------------

func _hear_the_run(session: CoopSession) -> void:
	run = RunSounds.new()
	run.audio = ear
	add_child_autofree(run)
	run.set_process(false)
	run.bind(session, HOST)
	run.step(0.0)
	ear.shots.clear()


func _hear_the_sea(crossing: Crossing) -> void:
	signs = SeaSigns.new()
	signs.weather_source = func() -> StringName: return sky
	hull = SeaSounds.new()
	for node: Node in [signs, hull]:
		(node.get(&"out") as CueOut).audio = ear
		add_child_autofree(node)
		node.set_process(false)
		node.call(&"bind", crossing.session(), HOST)
	ear.shots.clear()


# `seconds` of the crossing, heard at every step.
func _ride(crossing: Crossing, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		CrossingRig.run(crossing, STEP_S)
		signs.step(STEP_S)
		hull.step(STEP_S)


func _raft(beats: Array[RefCounted] = [], riders: int = 1, length_s: float = 90.0) -> Crossing:
	var crossing := CrossingRig.make(self, &"raft", riders, 400.0, length_s, beats)
	_hear_the_sea(crossing)
	return crossing


# The riders `peers` leave the island on the raft, as its routes tell every peer.
func _sail(session: CoopSession, peers: Array[int], beats: Array[RefCounted] = []) -> Crossing:
	var routes := session.get_node_or_null(^"Routes") as IslandRoutes
	if routes == null:
		routes = IslandRoutes.new()
		routes.name = "Routes"
		session.add_child(routes)
	for peer: int in peers:
		routes.departed[peer] = &"raft"
	return CrossingRig.launch_on(session, &"raft", peers, 400.0, 60.0, beats)


# A boat of the island's that is only a motor beyond the horizon, `warned` of its warning gone.
func _boat(session: CoopSession, id: StringName = &"patrol_boat", warned: float = 0.8) -> Creature:
	var boat := session.spawn_creature(GameState.content.get_entry(&"creatures", id) as CreatureData, Vector2(200.0, 0.0))
	boat.set_physics_process(false)
	boat.state_id = PatrolRoute.State.HORIZON
	boat.route_t = boat.data.patrol.horizon_warning_s * warned
	return boat


# The boat calls out: it saw somebody, or it goes on its way.
func _calls(boat: Creature, state: PatrolRoute.State) -> void:
	boat.state_id = state
	boat.alert_serial += 1


func _news() -> int:
	return ear.shots.filter(func(shot: Array) -> bool: return NEWS.has(shot[0])).size()


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		run.step(STEP_S)


# --- the patrol of the island left behind ---------------------------------------------------------

func test_solo_on_the_raft_no_boat_of_the_island_is_heard() -> void:
	var session := CrossingRig.make_session(self, 1)
	_boat(session)
	_boat(session, &"jet_ski")
	_hear_the_run(session)
	assert_gt(ear.level(MOTOR), 0.3, "ashore it swells beyond the horizon")
	assert_gt(ear.level(JET), 0.3)
	var crossing := _sail(session, [HOST] as Array[int])
	assert_eq(Crossing.ridden_by(session, HOST), crossing)
	run.step(STEP_S)
	assert_eq([ear.level(MOTOR), ear.level(JET)], [0.0, 0.0], "out at sea nobody waits for them")
	_run(5.0)
	assert_eq([ear.level(MOTOR), ear.level(JET)], [0.0, 0.0])


func test_solo_what_the_boats_call_meanwhile_is_not_heard_at_sea_nor_at_the_landing() -> void:
	var session := CrossingRig.make_session(self, 1)
	var boat := _boat(session)
	_hear_the_run(session)
	_run(3.0)
	var crossing := _sail(session, [HOST] as Array[int])
	_run(1.0)
	ear.shots.clear()
	for state: PatrolRoute.State in [PatrolRoute.State.ALERT_LOCK, PatrolRoute.State.AWAY, PatrolRoute.State.ALERT_LOCK]:
		_calls(boat, state)
		_run(3.0)
	assert_eq(_news(), 0, "it saw somebody else, or thought so")
	crossing.free()
	(session.get_node(^"Routes") as IslandRoutes).departed.clear()
	session.body(HOST).global_position = Vector2.ZERO
	assert_false(session.off_island(HOST), "ashore again, with the same boat about")
	_run(3.0)
	assert_eq(_news(), 0, "nothing old bursts out")
	assert_gt(ear.level(MOTOR), 0.0, "and the boat is a boat again")
	_calls(boat, PatrolRoute.State.AWAY)
	_run(3.0)
	assert_eq(ear.count(&"patrol_calm"), 1, "its next call is news")


func test_solo_an_all_clear_called_as_they_land_is_not_heard_ashore() -> void:
	# It comes a moment after the call (que-la-musica-respire), and by then the player may be on land.
	var session := CrossingRig.make_session(self, 1)
	var boat := _boat(session)
	_hear_the_run(session)
	var crossing := _sail(session, [HOST] as Array[int])
	_run(1.0)
	_calls(boat, PatrolRoute.State.AWAY)
	_run(STEP_S)
	crossing.free()
	(session.get_node(^"Routes") as IslandRoutes).departed.clear()
	assert_false(session.off_island(HOST))
	_run(3.0)
	assert_eq(_news(), 0)


func test_solo_the_cutter_has_the_motor_to_itself() -> void:
	var session := CrossingRig.make_session(self, 1)
	_boat(session, &"patrol_boat", 0.95)
	var crossing := _sail(session, [HOST] as Array[int], [CrossingBeat.create(20.0, K.CUTTER, 0, CrossingBeat.Side.EAST)] as Array[RefCounted])
	_hear_the_run(session)
	var lead_s: float = crossing.cutter.tuning.lead_s
	CrossingRig.run(crossing, 20.0 - lead_s - 1.0)
	run.step(STEP_S)
	assert_eq(ear.level(MOTOR), 0.0, "nothing comes yet, so nothing is heard to come")
	CrossingRig.run(crossing, 1.0 + lead_s * 0.5)
	run.step(STEP_S)
	var called: float = ear.level(MOTOR)
	assert_almost_eq(called, CutterSwell.level(crossing, run.bank), 0.001, "the cutter's own, and nothing over it")
	assert_gt(called, 0.0)
	assert_gt(ear.loop_pan(MOTOR), 0.0, "and from its side")
	CrossingRig.run(crossing, lead_s * 0.5)
	run.step(STEP_S)
	assert_gt(ear.level(MOTOR), called)


func test_a_friend_at_sea_takes_nobodys_boat_away() -> void:
	var session := CrossingRig.make_session(self, 2)
	var boat := _boat(session)
	_hear_the_run(session)
	_sail(session, [MATE] as Array[int])
	_run(0.5)
	assert_gt(ear.level(MOTOR), 0.3, "who stays ashore still has it coming")
	_run(3.0)
	_calls(boat, PatrolRoute.State.ALERT_LOCK)
	_run(0.5)
	assert_eq(ear.count(&"patrol_alert"), 1)


func test_the_dead_hear_the_boats_of_whoever_they_watch() -> void:
	for mate_at_sea: bool in [false, true]:
		ear.levels.clear()
		var session := CrossingRig.make_session(self, 2)
		_boat(session)
		var at_sea: int = MATE if mate_at_sea else HOST
		_sail(session, [at_sea] as Array[int])
		_hear_the_run(session)
		assert_eq(ear.level(MOTOR) > 0.0, mate_at_sea, "alive, with one's own ears")
		session.body(HOST).meters.dead = true
		session.watched = session.body(MATE)
		run.step(STEP_S)
		assert_eq(ear.level(MOTOR) > 0.0, not mate_at_sea, "dead, with the friend's")


func test_whoever_walks_as_a_crab_hears_the_boats_ashore_though_the_friend_they_watched_sailed() -> void:
	var session := CrossingRig.make_session(self, 3)
	var ground := GridTerrain.new()
	ground.default_terrain = DataEnums.Terrain.BEACH
	session.body(3).terrain = ground
	var boat := _boat(session)
	session.body(HOST).meters.dead = true
	session.watched = session.body(MATE)
	_sail(session, [MATE] as Array[int])
	_hear_the_run(session)
	var cues := PatrolCues.new()
	cues.audio = ear
	add_child_autofree(cues)
	cues.set_process(false)
	cues.bind(session, HOST)
	assert_eq(_landing(cues, boat), 0, "a ghost hears with the friend at sea")
	_run(0.5)
	assert_eq(ear.level(MOTOR), 0.0)
	var crabs := Cangrejos.of(session)
	crabs.set_physics_process(false)
	assert_true(crabs.answer(HOST, Cangrejos.Ask.COME, MATE), "whoever they ask to go to")
	crabs.step(0.0)
	assert_true(crabs.has(HOST), "it comes up beside the one who stayed")
	assert_eq(session.watched, session.body(MATE))
	_run(0.5)
	assert_gt(ear.level(MOTOR), 0.3, "the boat is coming there")
	_run(3.0)
	_calls(boat, PatrolRoute.State.ALERT_LOCK)
	_run(0.5)
	assert_eq(ear.count(&"patrol_alert"), 1)
	assert_gt(_landing(cues, boat), 0, "and its squad rows in")
	session.watched = null


# The steps heard of `boat`'s squad as it rows in; then it is again a motor beyond the horizon.
func _landing(cues: PatrolCues, boat: Creature) -> int:
	var before: int = ear.shots.size()
	boat.state_id = PatrolRoute.State.DOCKED
	boat.squad_state = PatrolRoute.Squad.ROWING_IN
	for t: float in [0.0, 0.3, 0.6, 0.9]:
		boat.dinghy_t = t
		cues.step(STEP_S)
	boat.squad_state = PatrolRoute.Squad.NONE
	boat.state_id = PatrolRoute.State.HORIZON
	return ear.shots.size() - before


func test_whoever_waits_on_the_next_shore_hears_none_and_whoever_the_squad_took_hears_its_boat() -> void:
	var session := CrossingRig.make_session(self, 1)
	_boat(session)
	_hear_the_run(session)
	var me := session.body(HOST)
	me.left_island = true
	run.step(STEP_S)
	assert_eq(ear.level(MOTOR), 0.0, "landed already, with nobody left to watch")
	me.taken = true
	run.step(STEP_S)
	assert_gt(ear.level(MOTOR), 0.0, "aboard that boat")
	_sail(session, [HOST] as Array[int])
	run.step(STEP_S)
	assert_eq(ear.level(MOTOR), 0.0, "taken by the cutter, out at sea")


# Whoever is taken watches a friend at once, and that friend may be out at sea.
func test_whoever_is_rowed_off_hears_it_though_the_friend_they_watch_is_at_sea() -> void:
	var session := CrossingRig.make_session(self, 3)
	var boat := _boat(session)
	_hear_the_run(session)
	_run(3.0)
	_sail(session, [MATE] as Array[int])
	for taken: int in [HOST, TITA]:
		ear.shots.clear()
		boat.squad_state = PatrolRoute.Squad.ASHORE
		_run(0.2)
		session.body(taken).taken = true
		session.body(taken).left_island = true
		session.watched = session.body(MATE)
		_run(0.2)
		assert_eq(ear.level(MOTOR), 0.0, "the friend's sea has no motor of the island's")
		boat.squad_state = PatrolRoute.Squad.NONE
		_calls(boat, PatrolRoute.State.LAP)
		_run(2.0)
		assert_eq(ear.count(&"rowed_off"), 1 if taken == HOST else 0, "their own boat goes, and not somebody else's, peer %d" % taken)
		assert_eq(_news(), 1 if taken == HOST else 0, "and nothing else of the island")
	session.watched = null


# --- the sticks and the rock ahead ----------------------------------------------------------------

func test_every_number_and_sound_is_in_the_tuning() -> void:
	assert_eq(SEA.problems(), PackedStringArray())
	var broken := SEA.duplicate() as SeaSoundTuning
	broken.sticks_ahead_id = &"nada"
	broken.haul_tight_pitch = broken.haul_slack_pitch
	broken.rock_from_squall = broken.rock_from - 0.1
	broken.sticks_least_s = 0.0
	assert_eq(broken.problems().size(), 4)
	# What a pull climbs is more than the bank moves it by chance, or it is not heard to climb.
	var haul := ear.bank.entry(SEA.rope_haul_id)
	var spread: float = haul.pitch_spread
	haul.pitch_spread = 0.06
	assert_eq(SEA.problems().size(), 1, "the spread it had before")
	haul.pitch_spread = spread
	broken = SEA.duplicate() as SeaSoundTuning
	broken.haul_every_s = broken.haul_together_s
	assert_eq(broken.problems().size(), 1, "pulls so close that each climbs next to nothing")
	var entry := ear.bank.entry(SEA.sticks_ahead_id)
	assert_eq(entry.take_count(), 0, "a signal has one take")
	assert_ne(entry.caption_es, ear.bank.entry(SEA.hit_sticks_id).caption_es, "one is ahead and the other on the hull")


func test_solo_sticks_ahead_are_told_once_and_then_they_hit() -> void:
	var crossing := _raft([CrossingBeat.create(20.0, K.DEBRIS, 2)])
	_ride(crossing, 20.0 - crossing.tuning.hazard_lead_s - 0.5)
	assert_eq(ear.count(SEA.sticks_ahead_id), 0, "not on the sea yet")
	_ride(crossing, 1.0)
	assert_eq(ear.count(SEA.sticks_ahead_id), 1, "with time to paddle")
	var shot: Array = ear.of(SEA.sticks_ahead_id)[0]
	assert_almost_eq(float(shot[1]), 0.0, 0.01)
	assert_gt(float(shot[2]), 0.0, "from the east")
	assert_eq(ear.level(SEA.rock_ahead_id), 0.0, "and it is no rock")
	_ride(crossing, crossing.tuning.hazard_lead_s + 1.0)
	assert_eq(ear.count(SEA.sticks_ahead_id), 1, "once for each lot")
	assert_eq(ear.count(SEA.hit_sticks_id), 1, "nobody paddled")


func test_solo_sticks_that_go_by_and_weeds_say_nothing() -> void:
	var crossing := _raft([CrossingBeat.create(15.0, K.DEBRIS, 4), CrossingBeat.create(25.0, K.DEBRIS, 0, CrossingBeat.SARGASSUM)])
	_ride(crossing, 30.0)
	assert_eq(ear.count(SEA.sticks_ahead_id), 0)


func test_solo_whoever_paddles_into_their_way_is_told_then() -> void:
	var crossing := _raft([CrossingBeat.create(15.0, K.DEBRIS, 4), CrossingBeat.create(40.0, K.DEBRIS, 4)])
	_ride(crossing, 12.0)
	assert_eq(ear.count(SEA.sticks_ahead_id), 0, "they were going by")
	crossing.steer.position = 4.0
	_ride(crossing, STEP_S)
	assert_eq(ear.count(SEA.sticks_ahead_id), 1)
	# The second lot, steered into at the last: the blow is about to say it.
	_ride(crossing, 40.0 - SEA.sticks_least_s - crossing.elapsed_s + STEP_S)
	assert_eq(ear.count(SEA.sticks_ahead_id), 1)
	crossing.steer.position = 4.0
	_ride(crossing, SEA.sticks_least_s)
	assert_eq(ear.count(SEA.sticks_ahead_id), 1, "too late to be a warning")


func test_solo_nobody_without_a_deck_is_told_of_sticks() -> void:
	for broken: bool in [true, false]:
		var crossing := _raft([CrossingBeat.create(20.0, K.DEBRIS, 0)])
		_ride(crossing, 10.0)
		if broken:
			crossing.integrity.hit(crossing.integrity.maximum)
		else:
			crossing.throw_in(HOST)
			CrossingRig.put_beside_deck(crossing, crossing.body_of(HOST), 40.0)
		_ride(crossing, 7.0)
		assert_eq(ear.count(SEA.sticks_ahead_id), 0, "broken: %s" % broken)


func test_whoever_comes_in_as_they_are_near_hears_nothing_old() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 400.0, 60.0, [CrossingBeat.create(20.0, K.DEBRIS, 0), CrossingBeat.create(35.0, K.DEBRIS, 0)] as Array[RefCounted])
	CrossingRig.run(crossing, 17.0)
	_hear_the_sea(crossing)
	_ride(crossing, 2.0)
	assert_eq(ear.count(SEA.sticks_ahead_id), 0)
	_ride(crossing, 14.0)
	assert_eq(ear.count(SEA.sticks_ahead_id), 1, "and hears the next")


func test_solo_the_rock_starts_louder_in_a_squall() -> void:
	for id: StringName in [&"clear", &"squall"]:
		sky = id
		var crossing := _raft([CrossingBeat.create(20.0, K.ROCK, 0)])
		_ride(crossing, 20.0 - crossing.tuning.hazard_lead_s + STEP_S)
		var first: float = ear.level(SEA.rock_ahead_id)
		assert_almost_eq(first, SEA.rock_from_squall if id == &"squall" else SEA.rock_from, 0.03, String(id))
		_ride(crossing, crossing.tuning.hazard_lead_s - 0.5)
		assert_gt(ear.level(SEA.rock_ahead_id), 0.9, "and as loud at the last in both")
		assert_eq(ear.count(SEA.sticks_ahead_id), 0, "a rock is no stick")


func test_solo_the_sticks_are_a_warning_and_not_a_rattle() -> void:
	# The first crossing and a late one as the host really rolls them, with nobody at the paddle all the way.
	var crossing := CrossingRig.make(self, &"raft", 1, 400.0, 60.0)
	for way: Array in [[1, DataEnums.DistanceBand.COAST, 0.4, 2.0], [8, DataEnums.DistanceBand.MID, 2.0, 5.5]]:
		var told: int = 0
		var seconds: float = 0.0
		for seed_value: int in 40:
			var plan := CrossingRig.rolled(&"raft", way[0], seed_value, 1, way[1])
			seconds += plan.length_s
			for item: RefCounted in plan.events:
				if (item as CrossingBeat).kind == K.DEBRIS and CrossingCourse.hits(crossing, item as CrossingBeat):
					told += 1
		gut.p("leaving island %d: sticks told %.1f times in %.0f s" % [way[0], told / 40.0, seconds / 40.0])
		assert_between(told / 40.0, float(way[2]), float(way[3]))


# --- the ropes ------------------------------------------------------------------------------------

func _take(crossing: Crossing, peer: int, index: int) -> void:
	var body := crossing.body_of(peer)
	body.global_position = crossing.ropes.spot_of(crossing, index)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	crossing.ropes.pull(crossing, peer, index)


func _let_go(crossing: Crossing, peer: int) -> void:
	crossing.body_of(peer).intent = MoveIntent.new()
	crossing.ropes.let_go(crossing, peer)


func test_solo_a_rope_is_heard_higher_at_every_pull() -> void:
	var crossing := _raft()
	_take(crossing, HOST, 1)
	_ride(crossing, crossing.ropes.tuning.alone_s + 1.0)
	var pulls: Array[Array] = ear.of(SEA.rope_haul_id)
	assert_gte(pulls.size(), 6)
	var takes: Dictionary[int, bool] = {}
	for at: int in pulls.size():
		takes[int(pulls[at][4])] = true
		assert_almost_eq(float(pulls[at][1]), 0.0, 0.01, "one's own, as it is")
		if at > 0:
			assert_gt(float(pulls[at][3]), float(pulls[at - 1][3]), "pull %d" % at)
	# Asked by its number: with none (-1) AudioManager gives another each time.
	assert_eq(takes.keys(), [1 % (ear.bank.entry(SEA.rope_haul_id).take_count() + 1)], "one rope is one voice: its takes are not all tuned alike")
	assert_lt(float(pulls[0][3]), SEA.haul_slack_pitch + 0.02, "slack at first")
	assert_gt(float(pulls[-1][3]), SEA.haul_tight_pitch - 0.045, "nearly fast at the last")
	assert_eq(ear.count(SEA.rope_tight_id), 1, "and then the knot")


func test_solo_a_rope_let_go_goes_on_where_it_was() -> void:
	var crossing := _raft()
	_take(crossing, HOST, 0)
	_ride(crossing, 4.0)
	_let_go(crossing, HOST)
	var left: float = float(ear.of(SEA.rope_haul_id)[-1][3])
	_ride(crossing, 3.0)
	ear.shots.clear()
	_take(crossing, HOST, 0)
	_ride(crossing, 0.3)
	assert_gte(float(ear.of(SEA.rope_haul_id)[0][3]), left, "what was pulled stays pulled")
	_let_go(crossing, HOST)
	ear.shots.clear()
	_take(crossing, HOST, 2)
	_ride(crossing, 0.3)
	assert_lt(float(ear.of(SEA.rope_haul_id)[0][3]), left, "another rope starts slack")


func test_two_ropes_at_once_are_both_heard_and_ones_own_in_front() -> void:
	var crossing := _raft([], 3)
	_take(crossing, MATE, 0)
	_take(crossing, HOST, 2)
	_ride(crossing, 5.0)
	var by_rope: Dictionary[StringName, Array] = {}
	var takes: Dictionary[StringName, int] = {}
	for shot: Array in ear.of(SEA.rope_haul_id):
		by_rope.get_or_add(shot[5], []).append(float(shot[1]))
		takes[shot[5]] = int(shot[4])
	assert_eq([takes.get(&"rope_haul_0"), takes.get(&"rope_haul_2")], [0, 2], "each its own voice")
	assert_eq(by_rope.size(), 2, "each counts its own repeats, or one would hide the other: %s" % [by_rope.keys()])
	var loud: Array = by_rope[&"rope_haul_2"]
	var soft: Array = by_rope[&"rope_haul_0"]
	assert_almost_eq(float(loud[0]), 0.0, 0.01, "one's own rope, though it is not the first in the list")
	assert_almost_eq(float(soft[0]), SEA.mate_db + SEA.haul_other_db, 0.5)
	assert_almost_eq(absf(loud.size() - soft.size()), 0.0, 1.0)


func test_with_no_rope_of_ones_own_the_first_is_the_one_in_front() -> void:
	var crossing := _raft([], 3)
	_take(crossing, MATE, 1)
	_take(crossing, 3, 3)
	_ride(crossing, 0.5)
	var dbs: Array = ear.of(SEA.rope_haul_id).map(func(shot: Array) -> float: return shot[1])
	assert_eq(dbs.size(), 2)
	assert_almost_eq(float(dbs[0]), SEA.mate_db, 0.5)
	assert_almost_eq(float(dbs[1]), SEA.mate_db + SEA.haul_other_db, 0.5)


func test_two_hands_on_one_rope_are_quicker_and_no_softer() -> void:
	var crossing := _raft([], 2)
	_take(crossing, MATE, 1)
	_take(crossing, HOST, 1)
	_ride(crossing, crossing.ropes.tuning.together_s + 0.5)
	var pulls: Array[Array] = ear.of(SEA.rope_haul_id)
	assert_gte(pulls.size(), 3)
	for at: int in pulls.size():
		assert_almost_eq(float(pulls[at][1]), 0.0, 0.01, "one's own hands are on it")
		if at > 0:
			assert_gt(float(pulls[at][3]), float(pulls[at - 1][3]))


# --- the launch and the skiff ---------------------------------------------------------------------

func test_every_way_off_drawn_with_a_motor_sounds_of_one() -> void:
	for id: StringName in MOTORED:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		assert_not_null(route.ride_voice, String(id))
		if route.ride_voice != null:
			assert_eq(route.ride_voice.sound_id, MOTORED[id], String(id))
			assert_true(ear.has_loop(route.ride_voice.sound_id))
		assert_ne(route.launch_sound_id, &"launch_raft", "%s is no raft of planks" % id)
	for id: StringName in [&"raft", &"tarp_sail", &"gulf_stream", &"chalupa", &"bote_remos"]:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		assert_eq(route.launch_sound_id, &"launch_raft", "%s has no motor" % id)


func test_solo_the_launch_and_the_skiff_ride_with_their_motor_until_they_sink() -> void:
	for id: StringName in [&"wreck_repair", &"esquife"]:
		ear.levels.clear()
		var session := CrossingRig.make_session(self, 1)
		hull = SeaSounds.new()
		hull.out.audio = ear
		add_child_autofree(hull)
		hull.set_process(false)
		hull.bind(session, HOST)
		ear.shots.clear()
		var crossing := CrossingRig.launch_on(session, id, [HOST] as Array[int], 160.0, 60.0)
		for i: int in 20:
			CrossingRig.run(crossing, STEP_S)
			hull.step(STEP_S)
		var motor: StringName = MOTORED[id]
		assert_eq(ear.count(&"motor_catch"), 1, "it catches once: %s" % id)
		assert_eq(ear.count(&"launch_raft"), 0)
		assert_almost_eq(ear.level(motor), 1.0, 0.01, "and goes on")
		crossing.integrity.hit(crossing.integrity.maximum)
		CrossingRig.run(crossing, STEP_S)
		hull.step(STEP_S)
		assert_eq(ear.level(motor), 0.0, "under water it is quiet")
