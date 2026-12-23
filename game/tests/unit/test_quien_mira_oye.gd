extends GutTest
## quien-mira-oye (audio "Whoever watches hears"), offline: whose ears a peer's sounds are heard with (EarSpot). Alone,
## always one's own, in death too. Dead in a party: those of the teammate on the screen, or of one's own crab. The
## party is an offline session with extra bodies (peer 1 is the local player). Sound only.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const TILE: float = 16.0
const T := DataEnums.Terrain

## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var shots: Array[Array] = []
	var loops: Dictionary[StringName, float] = {}

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db, 0.0])

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, _pitch: float = 1.0, _take: int = -1) -> void:
		shots.append([id, db, pan])

	func has_loop(id: StringName) -> bool:
		return bank.entry(id) != null and bank.entry(id).loop

	func set_loop_level(id: StringName, level: float) -> void:
		loops[id] = level

	func set_loop_pan(_id: StringName, _pan: float) -> void:
		pass

	func loop_pan(_id: StringName) -> float:
		return 0.0

	func ids() -> Array[StringName]:
		var list: Array[StringName] = []
		for shot: Array in shots:
			list.append(shot[0])
		shots.clear()
		return list


var ear: Ear
var session: CoopSession
var view: SpectateView
var ground: GridTerrain


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	ear = Ear.new()
	add_child_autofree(ear)
	# A beach whose sea lies 60 tiles to the east.
	ground = GridTerrain.new()
	ground.default_terrain = T.BEACH
	ground.fill_rect(Rect2i(62, -40, 40, 80), T.SHALLOWS)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# A run with this peer's player at the origin and a teammate at each of `spots`.
func _party(spots: Dictionary[int, Vector2] = {}) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	add_child_autofree(session)
	session.start()
	for peer_id: int in spots:
		session._add_player(peer_id)
		session.roster[peer_id] = "Papo"
	for peer_id: int in session.peer_ids():
		var player := session.body(peer_id)
		player.player_input.enabled = false
		player.set_physics_process(false)
		player.position = spots.get(peer_id, Vector2.ZERO)
	view = SpectateView.new()
	view.bind(session, CoopSession.HOST_ID, spots.is_empty())
	view.set_own(session.body(CoopSession.HOST_ID))
	view.update()


func _die() -> void:
	session.body(CoopSession.HOST_ID).meters.dead = true
	view.update()


func test_alone_the_ears_are_always_ones_own() -> void:
	_party()
	assert_eq(EarSpot.body(session, CoopSession.HOST_ID), session.body(CoopSession.HOST_ID))
	_die()
	assert_null(session.watched)
	assert_eq(EarSpot.body(session, CoopSession.HOST_ID), session.body(CoopSession.HOST_ID), "in death too")
	assert_eq(EarSpot.peer(session, CoopSession.HOST_ID), CoopSession.HOST_ID)
	assert_null(EarSpot.at(null, 1), "with no run there is nobody")


func test_the_dead_hear_what_is_around_the_one_they_watch() -> void:
	_party({2: Vector2(60.0, 0.0) * TILE})
	var out := CueOut.new()
	out.audio = ear
	out.bind(session, CoopSession.HOST_ID)
	out.place(&"dog_bark", Vector2(58.0, 0.0) * TILE)
	assert_eq(ear.shots.size(), 0, "alive, 58 tiles away is out of hearing")
	_die()
	assert_eq(session.watched, session.body(2))
	out.place(&"dog_bark", Vector2(58.0, 0.0) * TILE)
	assert_eq(ear.shots.size(), 1, "it barks beside the friend on the screen")
	assert_lt(float(ear.shots[0][2]), 0.0, "on the friend's left")
	out.place(&"dog_bark", Vector2(1.0, 0.0) * TILE)
	assert_eq(ear.shots.size(), 1, "and nothing from where one fell")


func test_the_place_and_its_tune_are_the_friends() -> void:
	_party({2: Vector2(60.0, 0.0) * TILE})
	var air := MonteAmbience.new()
	air.audio = ear
	air.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.DAY
	add_child_autofree(air)
	air.set_process(false)
	air.bind(session, CoopSession.HOST_ID)
	assert_eq(ear.loops[&"surf"], 0.0, "far from the sea")
	_die()
	air.step()
	assert_gt(ear.loops[&"surf"], 0.0, "the friend stands by it")
	var vitrola := Vitrola.new()
	add_child_autofree(vitrola)
	vitrola.set_process(false)
	vitrola.bind(session, CoopSession.HOST_ID)
	assert_ne(vitrola.place_now(), Vitrola.Place.NOWHERE, "the island's tunes go on")
	session.body(2).meters.dead = true
	view.update()
	air.step()
	assert_eq(ear.loops[&"surf"], 0.0, "with nobody left to watch")
	assert_eq(vitrola.place_now(), Vitrola.Place.NOWHERE)


func test_a_patrol_boats_motor_is_heard_where_it_is_watched() -> void:
	_party({2: Vector2(80.0, 0.0) * TILE})
	var boat := session.spawn_creature(GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData, Vector2(84.0, 0.0) * TILE)
	boat.set_physics_process(false)
	boat.state_id = PatrolRoute.State.LAP
	var run := RunSounds.new()
	run.audio = ear
	add_child_autofree(run)
	run.set_process(false)
	run.bind(session, CoopSession.HOST_ID)
	run._step_patrol()
	assert_eq(float(ear.loops.get(&"patrol_motor", 0.0)), 0.0, "alive, 84 tiles off")
	_die()
	run._step_patrol()
	assert_gt(float(ear.loops.get(&"patrol_motor", 0.0)), 0.0, "beside the friend on the screen")


func test_a_coconut_a_bolt_and_a_nest_are_heard_beside_the_friend() -> void:
	_party({2: Vector2(80.0, 0.0) * TILE})
	_die()
	var beside: Vector2 = Vector2(82.0, 0.0) * TILE
	var drops := CocoDrops.furnish(session, [] as Array[Palm], [] as Array[Vector2i], ground, 1)
	drops.set_physics_process(false)
	watch_signals(AudioManager)
	drops._cue(Vector2(2.0, 0.0) * TILE)
	assert_signal_not_emitted(AudioManager, "sfx_played", "where one fell")
	drops._cue(beside)
	assert_signal_emit_count(AudioManager, "sfx_played", 1)
	var nest := session.spawn_creature(GameState.content.get_entry(&"creatures", &"crab_nest") as CreatureData, beside)
	nest.set_physics_process(false)
	for look: Node in nest.find_children("*", "", true, false):
		if look is CreatureMood or look is CreatureTell:
			assert_true(look._on_screen(nest), "%s" % look.name)


func test_another_board_is_not_a_hit_on_this_one() -> void:
	var crossing := CrossingRig.make(self, &"tabla", 3, 60.0, 60.0)
	session = crossing.session()
	var sea := SeaSounds.new()
	sea.out.audio = ear
	add_child_autofree(sea)
	sea.set_process(false)
	session.watched = crossing.body_of(2)
	sea.bind(session, CoopSession.HOST_ID)
	assert_true(ear.ids().has(crossing.route.launch_sound_id), "they leave")
	crossing.vessel_of(3).value = 20.0
	session.watched = crossing.body_of(3)
	for i: int in 3:
		sea.step(0.1)
	assert_eq(ear.ids(), [] as Array[StringName], "nothing struck, and nobody leaves twice")
	session.watched = crossing.body_of(2)
	for i: int in 3:
		sea.step(0.1)
	assert_eq(ear.ids(), [] as Array[StringName], "and nothing was mended")
	session.watched = null


func test_the_ears_go_with_the_view_and_come_back() -> void:
	_party({2: Vector2(10.0, 0.0) * TILE, 3: Vector2(20.0, 0.0) * TILE})
	_die()
	assert_eq(EarSpot.peer(session, 1), 2, "the nearest first")
	view.cycle(1)
	assert_eq(EarSpot.peer(session, 1), 3)
	session.body(CoopSession.HOST_ID).meters.dead = false
	view.update()
	assert_null(session.watched)
	assert_eq(EarSpot.peer(session, 1), 1, "back on their feet")


func test_a_crab_hears_from_where_it_stands() -> void:
	_party({2: Vector2(60.0, 0.0) * TILE})
	_die()
	var crabs: Cangrejos = Cangrejos.of(session)
	crabs.set_physics_process(false)
	var crab := CangrejoLook.make(crabs.tuning, "Yuni", Vector2(55.0, 3.0) * TILE)
	crab.set_process(false)
	crabs.add_child(crab)
	crabs.looks[CoopSession.HOST_ID] = crab
	assert_eq(EarSpot.CRABS, NodePath(Cangrejos.NODE_NAME))
	assert_eq(EarSpot.at(session, CoopSession.HOST_ID), crab.global_position)
	assert_eq(EarSpot.body(session, CoopSession.HOST_ID), session.body(2), "the place it is in is still the friend's")
	crabs.looks.clear()


func test_a_friend_who_leaves_takes_nobodys_ears_along() -> void:
	_party({2: Vector2(60.0, 0.0) * TILE})
	_die()
	session.body(2).free()
	assert_eq(EarSpot.body(session, CoopSession.HOST_ID), session.body(CoopSession.HOST_ID))
