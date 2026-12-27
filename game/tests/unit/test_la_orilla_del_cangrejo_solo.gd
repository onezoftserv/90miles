extends GutTest
## la-orilla-del-cangrejo (audio "A crab has the music of the beach", "Place beds stop off the island and never change the
## simulation", "A real threat starts the danger stem") with exactly 1 player, offline: a shark that is dead is no danger,
## and a lone player who died hears no beach. Then with two more bodies in the same offline session: whoever died and
## walks as a crab hears the beach it walks on, though the friend its player had watched is at sea. Sound only.

const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const DANGER: DangerMusicTuning = preload("res://resources/danger_music_tuning.tres")
const ISLAND: IslandSoundTuning = preload("res://resources/island_sounds.tres")
const T := DataEnums.Terrain
const P := DataEnums.DayPhase
const TILE: float = 16.0
const STEP_S: float = 0.1
const HOST: int = CoopSession.HOST_ID
## The friend who sails, and the one who stays ashore.
const TITA: int = 2
const PAPO: int = 3

## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var loops: Dictionary[StringName, float] = {}
	var shots: Array[StringName] = []

	func play_sfx(id: StringName, _db: float = 0.0) -> void:
		shots.append(id)

	func play_sfx_at(id: StringName, _db: float = 0.0, _pan: float = 0.0, _pitch: float = 1.0, _take: int = -1) -> void:
		shots.append(id)

	func has_loop(id: StringName) -> bool:
		return bank.entry(id) != null and bank.entry(id).loop

	func set_loop_level(id: StringName, level: float) -> void:
		loops[id] = level

	func set_loop_pan(_id: StringName, _pan: float) -> void:
		pass

	func loop_pan(_id: StringName) -> float:
		return 0.0


var ear: Ear
var session: CoopSession
var phase: DataEnums.DayPhase = P.DAY


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(240.0)
	phase = P.DAY
	ear = Ear.new()
	add_child_autofree(ear)


func after_each() -> void:
	if is_instance_valid(session):
		session.watched = null
	WeatherManager.stop()
	NetManager.leave()


# A beach whose sea lies from the 62nd tile on, with `players` on it, held still.
func _beach(players: int) -> void:
	var ground := GridTerrain.new()
	ground.default_terrain = T.BEACH
	ground.fill_rect(Rect2i(62, -40, 40, 80), T.SHALLOWS)
	session = CrossingRig.make_session(self, players)
	session.terrain = ground
	for peer: int in session.peer_ids():
		session.body(peer).terrain = ground
		session.body(peer).set_physics_process(false)


# This peer's player died and watches Tita; Papo stands by the sea at `papo`, and Tita sails if `sailed`.
func _dead_beside(papo: Vector2, sailed: bool) -> void:
	_beach(3)
	session.body(PAPO).position = papo
	if sailed:
		CrossingRig.launch_on(session, &"raft", [TITA] as Array[int], 100.0, 60.0)
	session.body(HOST).meters.dead = true
	session.watched = session.body(TITA)


# This peer's player walks as a crab beside Papo from now on.
func _walk_as_a_crab() -> void:
	var crabs := Cangrejos.of(session)
	crabs.set_physics_process(false)
	assert_true(crabs.answer(HOST, Cangrejos.Ask.COME, PAPO))
	crabs.step(0.0)
	# la-tropa-entera: whoever they had been watching, it is this shore's clocks they go by.
	session.body(PAPO).left_island = true
	assert_false(session.view_off_island(HOST), "its feet are on this sand")
	session.body(PAPO).left_island = false
	assert_true(EarSpot.as_crab(session, HOST))


func _beds() -> MonteAmbience:
	var air := MonteAmbience.new()
	air.audio = ear
	air.phase_source = func() -> DataEnums.DayPhase: return phase
	add_child_autofree(air)
	air.set_process(false)
	air.bind(session, HOST)
	return air


func _shark(at_s: float) -> Crossing:
	return CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(at_s, CrossingBeat.Kind.SHARK_PASS)])


# The small shark that the rules keep for the pass, with its own look drawn once, as in the game.
func _kill_the_shark(crossing: Crossing) -> void:
	for i: int in 50:
		CrossingRig.run(crossing, STEP_S)
		CrossingSharks.of(crossing).step(STEP_S)
	var stands: Creature = CrossingSharks.of(crossing).shown(0).creature
	assert_not_null(stands, "the rules keep an animal for the pass")
	if stands == null:
		return
	(stands.get_node(^"Look") as CreatureLook).step(STEP_S)
	assert_true(DangerMusic.shark_near(crossing, DANGER), "until then it comes for them")
	stands.struck(9999.0, crossing.body_of(HOST))
	await wait_process_frames(2)


func test_solo_a_killed_shark_is_no_threat_any_more() -> void:
	var crossing := _shark(6.0)
	await _kill_the_shark(crossing)
	assert_true(CrossingSharks.of(crossing).shown(0).felled)
	assert_false(crossing.shooed.has(0), "nobody shooed it")
	assert_false(DangerMusic.shark_near(crossing, DANGER))


func test_solo_the_tiger_that_turned_is_no_threat_any_more() -> void:
	var crossing := _shark(6.0)
	crossing.boss_pass = 0
	await _kill_the_shark(crossing)
	assert_true(CrossingSharks.of(crossing).shown(0).driven)
	assert_false(DangerMusic.shark_near(crossing, DANGER))


func test_solo_whoever_died_alone_hears_no_beach() -> void:
	_beach(1)
	session.body(HOST).position = Vector2(60.0, 0.5) * TILE
	var air := _beds()
	assert_gt(ear.loops[&"surf"], 0.0, "beside the sea")
	session.body(HOST).meters.dead = true
	air.step()
	assert_eq(ear.loops[&"surf"], 0.0)


func test_a_crab_hears_the_surf_of_its_beach_though_the_friend_it_watched_sailed() -> void:
	_dead_beside(Vector2(60.0, 0.5) * TILE, true)
	var air := _beds()
	assert_eq(ear.loops[&"surf"], 0.0, "a ghost hears with the friend at sea")
	_walk_as_a_crab()
	air.step()
	assert_gt(ear.loops[&"surf"], 0.0)


func test_the_beds_are_read_from_the_crabs_tile_and_not_the_friends() -> void:
	_dead_beside(Vector2(60.0, 0.5) * TILE, false)
	session.body(TITA).position = Vector2(0.5, 0.5) * TILE
	var air := _beds()
	assert_eq(ear.loops[&"surf"], 0.0, "the friend is far from the sea")
	_walk_as_a_crab()
	air.step()
	assert_gt(ear.loops[&"surf"], 0.0, "the crab is not")
	assert_eq(EarSpot.cell(session, HOST), Vector2i((Vector2(EarSpot.at(session, HOST)) / TILE).floor()))


func test_a_crab_hears_the_fire_the_nightfall_and_the_hurricane_of_its_beach() -> void:
	_dead_beside(Vector2(20.5, 0.5) * TILE, true)
	var recipe := GameState.content.get_entry(&"recipes", &"fire") as RecipeData
	var fire := session.spawn_structure(recipe, session.body(PAPO).position + Vector2(2.0, 0.0) * TILE) as Fire
	fire.set_physics_process(false)
	fire.roast.set_physics_process(false)
	var weather: Array[StringName] = [&"brisa"]
	var sounds := IslandSounds.new()
	sounds.out.audio = ear
	sounds.phase_source = func() -> DataEnums.DayPhase: return phase
	sounds.weather_source = func() -> StringName: return weather[0]
	sounds.pending_source = func() -> StringName: return &""
	add_child_autofree(sounds)
	sounds.set_process(false)
	sounds.bind(session, HOST)
	assert_eq(ear.loops.get(ISLAND.fire_id, 0.0), 0.0, "a ghost hears with the friend at sea")
	_walk_as_a_crab()
	for i: int in ceili((ISLAND.settle_s + 0.5) / STEP_S):
		sounds.step(STEP_S)
	assert_gt(ear.loops[ISLAND.fire_id], 0.0)
	assert_eq(ear.shots, [] as Array[StringName], "what the beach held already is no news")
	phase = P.NIGHT
	sounds.step(STEP_S)
	assert_eq(ear.shots, [ISLAND.night_id] as Array[StringName])
	weather[0] = ISLAND.storm_ids[0]
	sounds.step(STEP_S)
	assert_eq(ear.loops[ISLAND.storm_howl_id], 1.0)


func test_a_crab_hears_the_radio_of_the_camp_beside_it() -> void:
	_dead_beside(Vector2(20.5, 0.5) * TILE, true)
	var bench := Workbench.new()
	bench.position = session.body(PAPO).position + Vector2(TILE, 0.0)
	session.add_child(bench)
	var recorder: Node = MANAGER_SCRIPT.new()
	add_child_autofree(recorder)
	var radio := WorkRadio.new()
	radio.audio = recorder
	radio.danger_state = DangerState.new()
	radio.patrol_source = func() -> float: return 0.0
	radio.phase_source = func() -> DataEnums.DayPhase: return phase
	add_child_autofree(radio)
	radio.set_process(false)
	radio.bind(session, HOST)
	radio.note_work(bench.global_position)
	assert_true(radio.working())
	assert_eq(radio.level_now(), 0.0, "a ghost hears with the friend at sea")
	_walk_as_a_crab()
	assert_gt(radio.level_now(), 0.0)


func test_a_crab_hears_the_song_of_its_beach_and_not_the_one_aboard() -> void:
	_dead_beside(Vector2(20.5, 0.5) * TILE, true)
	for peer: int in [TITA, PAPO]:
		session.body(peer).background_id = &"musico"
	var music := SaborMusic.new()
	music.audio = ear
	add_child_autofree(music)
	music.set_process(false)
	music.bind(session, HOST)
	Sabor.of(session.body(TITA)).song_id = &"son"
	assert_eq(music.heard_loop(), &"song_son", "a ghost hears the one aboard")
	_walk_as_a_crab()
	assert_eq(music.heard_loop(), &"", "the crab does not")
	Sabor.of(session.body(PAPO)).song_id = &"bolero"
	assert_eq(music.heard_loop(), &"song_bolero")
	session.body(PAPO).position += Vector2(200.0, 0.0) * TILE
	assert_eq(music.heard_loop(), &"", "too far from the crab")
