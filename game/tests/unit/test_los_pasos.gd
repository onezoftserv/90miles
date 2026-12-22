extends GutTest
## los-pasos (guardacostas-stealth "Pisadas"): a step on land sounds like the ground under it, one foot
## and then the other, at the gait's level. One offline player throughout.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const T := DataEnums.Terrain
const Move := MovementStep.Move
const TILE: float = 16.0

var ground: GridTerrain
var cues: PatrolCues
var body: PlayerBody
## Each placed one-shot: [id, db, pan, pitch].
var placed: Array[Array] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	placed.clear()
	AudioManager.sfx_placed.connect(_on_placed)
	ground = GridTerrain.new()
	ground.default_terrain = T.BEACH
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.spawn_points = [Vector2(TILE / 2.0, TILE / 2.0)] as Array[Vector2]
	add_child_autofree(session)
	session.start()
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	cues = PatrolCues.new()
	add_child_autofree(cues)
	cues.set_process(false)
	cues.bind(session, CoopSession.HOST_ID)


func after_each() -> void:
	AudioManager.sfx_placed.disconnect(_on_placed)
	WeatherManager.stop()
	NetManager.leave()


func _on_placed(id: StringName, db_offset: float, pan: float, pitch: float) -> void:
	placed.append([id, db_offset, pan, pitch])


# Two steps east as `movement` over ground that is all `kind`.
func _two_steps(kind: T, movement: Move) -> void:
	placed.clear()
	ground.default_terrain = kind
	body.movement_state = movement
	for i: int in 20:
		body.global_position += Vector2(TILE / 10.0, 0.0)
		AudioManager.reset_guard()
		cues.step(1.0 / 60.0)


func test_every_ground_has_a_step_the_bank_can_play() -> void:
	var tuning := load(PatrolCueTuning.STANDARD_PATH) as PatrolCueTuning
	assert_eq(tuning.problems(), PackedStringArray())
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	for kind: T in DataEnums.Terrain.values() as Array[T]:
		if TerrainQuery.is_water(kind):
			assert_false(tuning.ground_cue_ids.has(kind), "water is swum, not walked")
			continue
		var sound: SoundData = bank.entry(tuning.ground_cue(kind))
		assert_not_null(sound, "terrain %d plays %s" % [kind, tuning.ground_cue(kind)])
		assert_false(sound.loop)
	for kind: T in [T.BEACH, T.DUNE] as Array[T]:
		assert_eq(tuning.ground_cue(kind), &"footstep", "sand keeps its step")
	assert_eq(tuning.ground_cue(T.ROTTEN_DECK), &"step_steel", "the freighter's rusty plates ring among her planks")


func test_a_solo_player_hears_the_ground_they_walk_on() -> void:
	var heard: Dictionary[T, StringName] = {}
	for kind: T in [T.BEACH, T.ROCK, T.SCRUB, T.MANGROVE, T.REEF_FLAT, T.WRECK_INTERIOR, T.STEEL_DECK] as Array[T]:
		_two_steps(kind, Move.WALK)
		assert_between(placed.size(), 2, 3, "one step a stride on terrain %d" % kind)
		heard[kind] = placed[0][0]
		assert_eq(placed[1][0], placed[0][0], "both feet on the same ground")
	var different: Dictionary[StringName, bool] = {}
	for kind: T in heard:
		different[heard[kind]] = true
	assert_eq(different.size(), heard.size(), "sand, rock, brush, mud, reef, planks and steel all differ: %s" % heard)


func test_one_foot_and_then_the_other_and_the_gait_sets_the_level() -> void:
	var tuning: PatrolCueTuning = cues.tuning
	var levels: Array[float] = []
	for movement: Move in [Move.CROUCH, Move.WALK, Move.RUN] as Array[Move]:
		_two_steps(T.ROCK, movement)
		var firm: Array = placed[0] if placed[0][3] == 1.0 else placed[1]
		var other: Array = placed[1] if placed[0][3] == 1.0 else placed[0]
		assert_almost_eq(other[3] as float, tuning.other_foot_pitch, 0.0001, "the other foot is lower")
		assert_almost_eq((firm[1] as float) + tuning.other_foot_db, other[1] as float, 0.0001, "and softer")
		levels.append(firm[1])
	assert_lt(levels[0], levels[1], "crouched is softer than walking")
	assert_lt(levels[1], levels[2], "and running louder")
	assert_eq(cues.ring.pulse_count(), 0, "no patrol, no ripple")


func test_the_steps_write_nothing() -> void:
	_two_steps(T.MANGROVE, Move.WALK)
	var at: Vector2 = body.global_position
	var before: Array = [body.movement_state, body.stealth_state, body.meters.energy, body.meters.thirst]
	for i: int in 30:
		cues.step(1.0 / 60.0)
	assert_eq(body.global_position, at)
	assert_eq([body.movement_state, body.stealth_state, body.meters.energy, body.meters.thirst], before)
