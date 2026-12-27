extends GutTest
## cuando-toca-el-agua ashore (audio "A fall is heard as the body reaches the water", "Wading is walked", "What is slapped
## down or thrown is heard to land when it is seen to", "Every animal has a voice of its own", "Places are heard", "The
## tide is heard", "A friend who swims is heard"; guardacostas-stealth "Pisadas") with exactly 1 player, offline, in a run
## started from the shell; and with a friend in the same session where one is heard. The sea's side of it is in
## test_cuando_toca_el_agua_solo.gd. Sound only.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const HANDS: HandSoundTuning = preload("res://resources/hand_sounds.tres")
const BEASTS: CreatureSoundTuning = preload("res://resources/creature_sounds.tres")
const COMPANY: CompanySoundTuning = preload("res://resources/company_sounds.tres")
const PISADAS: PatrolCueTuning = preload("res://resources/patrol_cue_tuning.tres")
const FLARE: String = "res://assets/audio/sfx/flare_throw.wav"
const T := DataEnums.Terrain
const Move := MovementStep.Move
const STEP_S: float = 1.0 / 60.0
const TILE: float = 16.0
const HOST: int = CoopSession.HOST_ID
const MATE: int = 2
const SHARKS: Array[StringName] = [&"reef_shark", &"tiburon_toro", &"el_tigre", &"cornuda"]
const NONE: Array[StringName] = []

## Stands in for the AudioManager: what was asked for, and when.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var now_s: float = 0.0
	## Each one-shot: [id, db, pan, second].
	var shots: Array[Array] = []

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db, 0.0, now_s])

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, _pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		shots.append([id, db, pan, now_s])

	func set_loop_level(_id: StringName, _level: float) -> void:
		pass

	func set_loop_pan(_id: StringName, _pan: float) -> void:
		pass

	func loop_pan(_id: StringName) -> float:
		return 0.0

	func of(id: StringName) -> Array[Array]:
		return shots.filter(func(shot: Array) -> bool: return shot[0] == id)

	func count(id: StringName) -> int:
		return of(id).size()

	func at(id: StringName) -> float:
		return float(of(id)[0][3]) if count(id) > 0 else -1.0

	func ids() -> Array[StringName]:
		var found: Array[StringName] = []
		for shot: Array in shots:
			found.append(shot[0])
		return found


var settings_path: String = UserTmp.path("test_cuando_toca_el_agua_isla_solo.cfg")
var shell: GameShell
var session: CoopSession
var body: PlayerBody
var ear: Ear
var hands: HandSounds
var company: CompanySounds
var cues: PatrolCues
var beasts: CreatureSounds
var world: WorldSounds


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	ear = Ear.new()
	add_child_autofree(ear)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	session = shell.session
	body = session.body(HOST)
	_still(body)
	shell.island.with_creatures = false
	await wait_physics_frames(2)
	for node: Node in session.entities.get_children():
		if node is Creature:
			node.free()
	hands = shell.hud.get_node("HandSounds") as HandSounds
	company = shell.hud.get_node("CompanySounds") as CompanySounds
	cues = shell.hud.get_node("PatrolCues") as PatrolCues
	beasts = shell.hud.get_node("CreatureSounds") as CreatureSounds
	world = shell.hud.get_node("WorldSounds") as WorldSounds
	hands.out.audio = ear
	company.out.audio = ear
	cues.audio = ear
	beasts.audio = ear
	world.audio = ear
	for node: Node in _ears():
		node.set_process(false)
	_run(0.2)
	ear.shots.clear()


func after_each() -> void:
	AudioManager.stop_loops()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _ears() -> Array[Node]:
	return [hands, company, cues, beasts, world]


func _still(who: PlayerBody) -> void:
	who.player_input.enabled = false
	who.auto_advance = false
	who.set_physics_process(false)
	(who.get_node(^"Look") as PlayerLook).set_process(false)


func _water(who: PlayerBody) -> BodyWater:
	return (who.get_node(^"Look") as PlayerLook).water


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		ear.now_s += STEP_S
		for node: Node in _ears():
			node.call(&"step", STEP_S)


# --- the ground under somebody --------------------------------------------------------------------

# Columns of ground from west to east: each starts at its own.
func _ground(columns: Dictionary) -> GridTerrain:
	var grid := GridTerrain.new()
	grid.default_terrain = T.DEEP
	for from: int in columns:
		grid.fill_rect(Rect2i(from, 0, 40 - from, 12), columns[from])
	return grid


func _stand(who: PlayerBody, on: GridTerrain, column: float, drawn: bool = true) -> void:
	who.terrain = on
	who.global_position = Vector2(column, 5.5) * TILE
	who.net.landed(who.position)
	who.movement_state = Move.WALK
	for i: int in 3 if drawn else 0:
		(who.get_node(^"Look") as PlayerLook).step(STEP_S)
	_run(0.2)
	ear.shots.clear()


# `who` goes east at `px_s` for `seconds`, in the state their ground gives; drawn unless `drawn` is false.
func _go(who: PlayerBody, px_s: float, seconds: float, drawn: bool = true) -> void:
	_way(who, Vector2(px_s, 0.0), seconds, drawn)


func _way(who: PlayerBody, px_s: Vector2, seconds: float, drawn: bool = true) -> void:
	for i: int in roundi(seconds / STEP_S):
		who.global_position += px_s * STEP_S
		who.movement_state = Move.SWIM if TerrainQuery.is_water(who.terrain.terrain_at(who.cell())) else Move.WALK
		if drawn:
			(who.get_node(^"Look") as PlayerLook).step(STEP_S)
		_run(STEP_S)


# A patrol boat that hears whoever is in the water within 6 tiles (its data), held still beside this island.
func _patrol() -> Creature:
	var data := GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData
	var boat := session.spawn_creature(data, session.to_local(body.global_position) + Vector2(20.0 * TILE, 0.0))
	boat.set_physics_process(false)
	return boat


# `who` goes by their own legs (or fins) for `seconds`: the rules, then their picture, then the ears.
func _live(who: PlayerBody, intent: MoveIntent, seconds: float, drawn: bool = true) -> void:
	who.intent = intent
	for i: int in roundi(seconds / STEP_S):
		who.advance(STEP_S)
		if drawn:
			(who.get_node(^"Look") as PlayerLook).step(STEP_S)
		_run(STEP_S)


func _friend() -> PlayerBody:
	session._add_player(MATE)
	var friend: PlayerBody = session.body(MATE)
	_still(friend)
	friend.global_position = body.global_position
	_run(maxf(COMPANY.settle_s, HANDS.settle_s) + 0.2)
	ear.shots.clear()
	return friend


# --- off the edge ----------------------------------------------------------------------------------

func test_solo_off_a_cliff_the_splash_comes_as_they_reach_the_water_and_off_a_rock_there_is_none() -> void:
	for kind: DataEnums.Terrain in [T.CLIFF, T.ROCK, T.BEACH]:
		_stand(body, _ground({0: kind, 6: T.DEEP}), 5.7)
		var seen: Array[float] = []
		var plunged := func(_at: Vector2, _hard: bool) -> void: seen.append(ear.now_s)
		_water(body).plunged.connect(plunged)
		_go(body, 40.0, 2.0)
		_water(body).plunged.disconnect(plunged)
		if kind != T.CLIFF:
			assert_eq(ear.count(HANDS.fall_in_id), 0, "%s: they step in" % T.keys()[kind])
			continue
		assert_eq(seen.size(), 1)
		assert_eq(ear.count(HANDS.fall_in_id), 1, "%s" % [ear.shots])
		assert_almost_eq(ear.at(HANDS.fall_in_id), seen[0], STEP_S * 1.5, "in the frame of the picture")
		assert_eq(float(ear.of(HANDS.fall_in_id)[0][1]), 0.0, "their own")


func test_solo_a_fall_that_is_told_is_heard_once_drawn_or_not() -> void:
	for drawn: bool in [true, false]:
		_stand(body, _ground({0: T.CLIFF, 6: T.DEEP}), 5.9)
		var from_s: float = ear.now_s
		body.fell.emit()
		_go(body, 40.0, 2.0, drawn)
		assert_eq(ear.count(HANDS.fall_in_id), 1, "drawn: %s" % drawn)
		if not drawn:
			assert_almost_eq(ear.at(HANDS.fall_in_id) - from_s, HANDS.splash_late_s, STEP_S * 2.0)
	# A guest's word of the fall can come after the picture of it.
	_stand(body, _ground({0: T.CLIFF, 6: T.DEEP}), 5.9)
	_go(body, 40.0, 0.5)
	assert_eq(ear.count(HANDS.fall_in_id), 1)
	body.fell.emit()
	_go(body, 40.0, 2.0)
	assert_eq(ear.count(HANDS.fall_in_id), 1, "one fall")


func test_solo_over_the_edge_with_crouch_held_is_one_splash_and_no_dive() -> void:
	_run(HANDS.settle_s + 0.2)
	for drawn: bool in [true, false]:
		_stand(body, _ground({0: T.CLIFF, 6: T.DEEP}), 5.6)
		body.meters.energy = 100.0
		var seen: Array[float] = []
		var plunged := func(_at: Vector2, _hard: bool) -> void: seen.append(ear.now_s)
		_water(body).plunged.connect(plunged)
		_live(body, MoveIntent.create(Vector2.RIGHT, false, true), 2.0, drawn)
		_water(body).plunged.disconnect(plunged)
		assert_eq(body.movement_state, Move.DIVE, "they are under water from the edge on")
		assert_eq([ear.count(HANDS.fall_in_id), ear.count(HANDS.dive_id)], [1, 0], "drawn: %s, one sound for one fall: %s" % [drawn, ear.shots])
		if drawn:
			assert_eq(seen.size(), 1, "the fall is seen")
			assert_almost_eq(ear.at(HANDS.fall_in_id), seen[0], STEP_S * 1.5, "in the frame of the picture")
		# And up again as after any dive.
		_live(body, MoveIntent.new(), 1.0, drawn)
		assert_eq(ear.count(HANDS.surface_id), 1)
		_live(body, MoveIntent.create(Vector2.ZERO, false, true), 0.5, drawn)
		assert_eq([ear.count(HANDS.fall_in_id), ear.count(HANDS.dive_id)], [1, 1], "a dive of their own is one")


func test_solo_whoever_steps_in_off_a_rock_and_dives_is_heard_to_dive() -> void:
	# No splash is heard there that could say it for them, however soon they duck.
	_run(HANDS.settle_s + 0.2)
	for held_from_s: float in [0.0, 0.1]:
		_stand(body, _ground({0: T.ROCK, 6: T.DEEP}), 5.9)
		body.meters.energy = 100.0
		_live(body, MoveIntent.create(Vector2.RIGHT), held_from_s)
		_live(body, MoveIntent.create(Vector2.RIGHT, false, true), 1.0)
		assert_eq([ear.count(HANDS.fall_in_id), ear.count(HANDS.dive_id)], [0, 1], "from %.1f s on: %s" % [held_from_s, ear.shots])
		_live(body, MoveIntent.new(), 1.0)


func test_solo_nobody_swims_or_walks_through_the_air() -> void:
	_stand(body, _ground({0: T.CLIFF, 6: T.DEEP}), 5.9)
	var seen: Array[float] = []
	_water(body).plunged.connect(func(_at: Vector2, _hard: bool) -> void: seen.append(ear.now_s))
	# Fast enough for a whole stroke on the way down.
	assert_gt(96.0 * WaterTuning.standard().cliff_s, PISADAS.stroke_tiles * TILE)
	_go(body, 96.0, 1.5)
	assert_eq(seen.size(), 1)
	assert_gt(ear.count(PISADAS.water_cue_id), 0, "in the water they swim")
	assert_gte(ear.at(PISADAS.water_cue_id), seen[0], "and not over it: %s" % [ear.shots])
	assert_eq(ear.count(PISADAS.step_wading_sound_id), 0)


func test_solo_nothing_splashes_over_a_fall_that_was_the_last() -> void:
	_stand(body, _ground({0: T.CLIFF, 6: T.DEEP}), 5.9)
	body.fell.emit()
	body.downed = true
	_run(2.0)
	assert_eq(ear.count(HANDS.fall_in_id), 0)


func test_a_friend_off_a_cliff_is_heard_softer() -> void:
	var friend := _friend()
	var ground := _ground({0: T.CLIFF, 6: T.DEEP})
	_stand(body, ground, 4.5)
	_stand(friend, ground, 5.7)
	_go(friend, 40.0, 2.0)
	assert_eq(ear.count(HANDS.fall_in_id), 1, "%s" % [ear.shots])
	assert_lt(float(ear.of(HANDS.fall_in_id)[0][1]), 0.0)


func test_a_friend_makes_no_stroke_in_the_air() -> void:
	var friend := _friend()
	var ground := _ground({0: T.CLIFF, 6: T.DEEP})
	_stand(body, ground, 5.0)
	_stand(friend, ground, 5.9)
	assert_gt(96.0 * WaterTuning.standard().cliff_s, COMPANY.swim_stride_tiles * TILE)
	_go(friend, 96.0, 1.2)
	assert_eq(ear.count(HANDS.fall_in_id), 1)
	assert_gt(ear.count(PISADAS.water_cue_id), 0, "%s" % [ear.shots])
	assert_gte(ear.at(PISADAS.water_cue_id), ear.at(HANDS.fall_in_id))
	assert_eq(ear.count(PISADAS.step_wading_sound_id), 0)


# --- by the shore ----------------------------------------------------------------------------------

func test_solo_whoever_wades_walks_and_whoever_swims_strokes() -> void:
	_stand(body, _ground({0: T.BEACH, 4: T.SHALLOWS, 14: T.DEEP}), 3.8)
	while not _water(body).passage.wading():
		_go(body, 48.0, STEP_S)
	_go(body, 48.0, 0.2)
	ear.shots.clear()
	# Along the beach, the water to their knees.
	for way: float in [48.0, -48.0, 48.0]:
		_way(body, Vector2(0.0, way), 1.2)
		assert_true(_water(body).passage.wading())
	var waded: float = 48.0 * 3.6 / TILE
	assert_eq(ear.count(PISADAS.water_cue_id), 0, "no stroke while they are on their feet: %s" % [ear.shots])
	assert_between(ear.count(PISADAS.step_wading_sound_id), floori(waded / PISADAS.stride_tiles) - 1, ceili(waded / PISADAS.stride_tiles), "one a stride")
	var feet: Dictionary[float, bool] = {}
	for shot: Array in ear.of(PISADAS.step_wading_sound_id):
		feet[float(shot[1])] = true
	assert_eq(feet.size(), 2, "one foot and then the other")
	# And out.
	while _water(body).passage.wading():
		_go(body, 48.0, STEP_S)
	ear.shots.clear()
	_go(body, 48.0, 2.0)
	assert_eq(ear.count(PISADAS.step_wading_sound_id), 0)
	assert_gt(ear.count(PISADAS.water_cue_id), 1, "out there they swim")


func test_solo_what_gives_them_away_is_what_it_was() -> void:
	var boat: PatrolData = _patrol().data.patrol
	assert_eq([boat.water_spot_radius_tiles, boat.noise_alert_min_radius_tiles], [6.0, 8.0])
	# The same way along the beach: walked by the figure on its feet, and by a body whose figure is not there.
	var ripples: Array[Array] = []
	for drawn: bool in [true, false]:
		if not drawn:
			body.get_node(^"Look").free()
		_stand_in_the_shallows(drawn)
		var pulses: Array[float] = []
		var steps: int = 0
		for i: int in roundi(2.0 / STEP_S):
			var before: int = cues.ring.pulse_count()
			_way(body, Vector2(0.0, 48.0), STEP_S, drawn)
			steps = ear.count(PISADAS.step_wading_sound_id) + ear.count(PISADAS.water_cue_id)
			if cues.ring.pulse_count() > before:
				pulses.append(cues.ring.pulse_reach(before))
			assert_eq(pulses.size(), steps, "a ripple with each")
		assert_eq(cues.heard_now().loudness, 0.75, "to the rules they swim, as before")
		ripples.append(pulses)
		assert_eq(ear.count(PISADAS.water_cue_id if drawn else PISADAS.step_wading_sound_id), 0)
	for pulses: Array in ripples:
		assert_gt(pulses.size(), 3)
		for reach: float in pulses:
			assert_almost_eq(reach, 6.0 * TILE, 0.01, "as far as the boat hears a swimmer, on their feet or not")


# In water to their knees, with the shore beside them, and nothing heard or rippling.
func _stand_in_the_shallows(drawn: bool = true) -> void:
	_stand(body, _ground({0: T.BEACH, 4: T.SHALLOWS, 14: T.DEEP}), 3.8, drawn)
	_go(body, 48.0, 0.4, drawn)
	if drawn:
		assert_true(_water(body).passage.wading())
	cues.ring.advance(10.0)
	ear.shots.clear()


# How loud `id` is in the game at `db` over its own level: the loudest twentieth of a second of its file, as the mix
# measures it (tools/audio/mix.py), and its level in the bank.
func _loudness_db(id: StringName, db: float) -> float:
	var sound: SoundData = ear.bank.entry(id)
	var raw: PackedByteArray = FileAccess.get_file_as_bytes(sound.file)
	var window: int = roundi(float(raw.decode_u32(24)) * 0.05)
	var best: float = 0.0
	var sum: float = 0.0
	for index: int in (raw.size() - 44) / 2:
		var sample: float = float(raw.decode_s16(44 + index * 2)) / 32768.0
		sum += sample * sample
		if index % window == window - 1:
			best = maxf(best, sum / float(window))
			sum = 0.0
	return linear_to_db(sqrt(best)) + sound.volume_db + db


func test_solo_near_a_patrol_a_wet_step_is_as_loud_as_the_stroke_it_stands_for() -> void:
	_patrol()
	_stand_in_the_shallows()
	_way(body, Vector2(0.0, 48.0), 2.0)
	var stroke: float = _loudness_db(PISADAS.water_cue_id, StepNoise.level_db(cues.heard_now().loudness, PISADAS))
	assert_gt(ear.count(PISADAS.step_wading_sound_id), 3)
	for shot: Array in ear.of(PISADAS.step_wading_sound_id):
		assert_almost_eq(_loudness_db(PISADAS.step_wading_sound_id, float(shot[1])), stroke, 0.25, "either foot, to the ear and not only on paper")
	# Where nobody is there to hear them it is a walker's step, and the other foot is softer.
	for node: Node in session.entities.get_children():
		if node is Creature:
			node.free()
	ear.shots.clear()
	_way(body, Vector2(0.0, -48.0), 2.0)
	var levels: Array[float] = []
	for shot: Array in ear.of(PISADAS.step_wading_sound_id):
		levels.append(float(shot[1]))
	levels.sort()
	assert_eq([levels[0], levels[-1]], [PISADAS.walk_db + PISADAS.other_foot_db, PISADAS.walk_db])


func test_solo_whoever_stands_still_in_the_shallows_takes_no_step() -> void:
	_patrol()
	_stand_in_the_shallows()
	body.movement_state = Move.FLOAT
	var ripples: int = 0
	for i: int in roundi(5.0 / STEP_S):
		cues.ring.advance(STEP_S)
		var before: int = cues.ring.pulse_count()
		(body.get_node(^"Look") as PlayerLook).step(STEP_S)
		_run(STEP_S)
		ripples += maxi(cues.ring.pulse_count() - before, 0)
	assert_true(_water(body).passage.wading(), "on their feet all the while")
	assert_eq(ear.ids(), NONE, "their feet do not move and nobody swims")
	assert_eq(ripples, floori(5.0 / PISADAS.still_ripple_s), "but they are seen all the same, and the ripple says so")
	# Out of their depth they tread water, as before.
	_stand(body, _ground({0: T.DEEP}), 6.0)
	body.movement_state = Move.FLOAT
	_run(5.0)
	assert_eq(ear.count(PISADAS.water_cue_id), floori(5.0 / PISADAS.still_ripple_s))


func test_solo_a_fast_screen_hears_the_same_steps() -> void:
	# It draws two pictures and more for each step of the simulation, and in those between nobody moves.
	for between: int in [0, 1, 3]:
		_stand(body, _ground({0: T.BEACH}), 3.0)
		for i: int in roundi(2.0 / STEP_S):
			_way(body, Vector2(0.0, 48.0), STEP_S)
			for still: int in between:
				cues.step(STEP_S / float(between + 1))
		assert_between(ear.shots.size(), 5, 7, "six tiles, %d still pictures between: %s" % [between, ear.ids()])
	# And whoever stops, stops: the next stride is a whole one.
	_stand(body, _ground({0: T.BEACH}), 3.0)
	for i: int in 6:
		_way(body, Vector2(0.0, 48.0), 0.8 * PISADAS.stride_tiles * TILE / 48.0)
		_run(PISADAS.stopped_s + 0.1)
	assert_eq(ear.shots.size(), 0)


func test_solo_with_no_figure_the_water_is_swum() -> void:
	_stand(body, _ground({0: T.BEACH, 4: T.SHALLOWS}), 6.0)
	body.get_node(^"Look").free()
	_go(body, 48.0, 1.5, false)
	assert_gt(ear.count(PISADAS.water_cue_id), 0)
	assert_eq(ear.count(PISADAS.step_wading_sound_id), 0)


func test_a_friend_who_wades_is_heard_walking() -> void:
	var friend := _friend()
	var ground := _ground({0: T.BEACH, 4: T.SHALLOWS, 14: T.DEEP})
	_stand(body, ground, 3.0)
	_stand(friend, ground, 4.6)
	_way(friend, Vector2(0.0, 48.0), 1.2)
	_way(friend, Vector2(0.0, -48.0), 1.2)
	assert_gt(ear.count(PISADAS.step_wading_sound_id), 1, "%s" % [ear.shots])
	assert_eq(ear.count(PISADAS.water_cue_id), 0)
	assert_lte(float(ear.of(PISADAS.step_wading_sound_id)[0][1]), COMPANY.friend_db + 0.01, "softer than one's own")
	_stand(friend, ground, 16.0)
	_go(friend, 48.0, 0.3)
	ear.shots.clear()
	body.global_position = friend.global_position
	_go(friend, 48.0, 1.5)
	assert_gt(ear.count(PISADAS.water_cue_id), 0, "out of their depth they swim")
	assert_eq(ear.count(PISADAS.step_wading_sound_id), 0)


# --- a shark off the beach -------------------------------------------------------------------------

func test_every_shark_has_jaws_and_no_rush_of_the_states() -> void:
	for id: StringName in SHARKS:
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		assert_eq(data.bite_sound_id, &"jaws_snap", id)
		assert_false(data.state_sound_ids.values().has(BEASTS.lunge_id), "%s: its rush is heard as it is drawn" % id)
	for problems: PackedStringArray in [BEASTS.problems(), HANDS.problems(), PISADAS.problems(), (load("res://resources/sea_sounds.tres") as SeaSoundTuning).problems()]:
		assert_eq(problems, PackedStringArray())


func test_solo_a_shark_rushes_and_bites_as_it_is_drawn_to() -> void:
	for id: StringName in [&"reef_shark", &"tiburon_toro", &"el_tigre"]:
		var rig := CreatureRig.make(self)
		body.terrain = rig.terrain
		body.global_position = CreatureRig.center(Vector2i(18, 15))
		body.movement_state = Move.SWIM
		body.meters.set_status(DataEnums.Status.BLEEDING, true)
		var data := (GameState.content.get_entry(&"creatures", id) as CreatureData).duplicate() as CreatureData
		data.circle_time_s = Vector2(3.0, 3.0)
		var shark := rig.creature(id, Vector2i(21, 15), data)
		# The session's own, for it is the session's that are heard.
		shark.reparent(session.entities)
		shark.set_physics_process(false)
		var look := shark.get_node(^"Look") as CreatureLook
		look.set_process(false)
		_run(STEP_S * 2.0)
		ear.shots.clear()
		var lunged: Array[float] = []
		var bit: Array[float] = []
		look.swim.lunged.connect(func(_at: Vector2) -> void: lunged.append(ear.now_s))
		look.snapped.connect(func() -> void: bit.append(ear.now_s))
		var brain := shark.brain as PatrolCircleStrike
		var after_s: float = 0.0
		for step: int in 60 * 10:
			shark.advance(STEP_S)
			look.step(STEP_S)
			_run(STEP_S)
			after_s += STEP_S if brain.strikes > 0 else 0.0
			if after_s > 1.0:
				break
		assert_eq([lunged.size(), bit.size()], [1, 1], "%s is seen to rush and to bite" % id)
		assert_eq([ear.count(BEASTS.lunge_id), ear.count(&"jaws_snap")], [1, 1], "%s: %s" % [id, ear.shots])
		if lunged.size() == 1 and bit.size() == 1:
			assert_almost_eq(ear.at(BEASTS.lunge_id), lunged[0], STEP_S * 1.5)
			assert_almost_eq(ear.at(&"jaws_snap"), bit[0], STEP_S * 1.5)
		shark.free()
		_run(STEP_S)
		ear.shots.clear()


func test_solo_a_bite_that_is_not_seen_is_heard_once_all_the_same() -> void:
	var data := GameState.content.get_entry(&"creatures", &"reef_shark") as CreatureData
	var shark := session.spawn_creature(data, session.to_local(body.global_position) + Vector2(3.0 * TILE, 0.0))
	shark.set_physics_process(false)
	(shark.get_node(^"Look") as CreatureLook).set_process(false)
	var names: Array[StringName] = []
	names.assign(shark.brain.names())
	shark.state_id = names.find(&"CIRCLE")
	_run(0.1)
	ear.shots.clear()
	shark.state_id = names.find(&"RETREAT")
	_run(BEASTS.bite_late_s * 0.5)
	assert_eq(ear.ids(), NONE)
	_run(1.0)
	assert_eq(ear.ids(), [&"jaws_snap"] as Array[StringName])


# --- the dominoes and the flare --------------------------------------------------------------------

func test_solo_each_tile_is_heard_as_it_is_slapped_down_and_none_between() -> void:
	var table := DominoTable.furnish(session)
	table.set_process(false)
	body.rest_state = PlayerBody.REST_TABLE
	var slaps: Array[float] = []
	table.slapped.connect(func() -> void: slaps.append(ear.now_s))
	var washed_s: float = 0.0
	for i: int in roundi(70.0 / STEP_S):
		table.step(STEP_S)
		_run(STEP_S)
		washed_s += STEP_S if table.washing() else 0.0
	assert_true(table.visible)
	assert_gt(washed_s, 0.5, "they washed them once")
	var tile: StringName = DominoTuning.standard().voice.sound_id
	assert_gt(slaps.size(), DominoTable.LINE.size())
	var heard: Array[float] = []
	for shot: Array in ear.of(tile):
		heard.append(float(shot[3]))
	# The table is drawn before the ears run, in the same frame.
	assert_eq(heard.size(), slaps.size(), "one for each tile")
	for index: int in mini(heard.size(), slaps.size()):
		assert_almost_eq(heard[index], slaps[index], STEP_S * 1.5)


func test_solo_a_game_nobody_draws_still_clacks_now_and_then() -> void:
	var table: Node = session.get_node_or_null(NodePath(DominoTable.NODE_NAME))
	if table != null:
		table.free()
	(session.get_node(DominoNight.REST_NAME) as RestKeeper)._states[HOST] = RestKeeper.State.DOMINO
	_run(20.0)
	var voice: PlaceVoice = DominoTuning.standard().voice
	assert_between(ear.count(voice.sound_id), floori(20.0 / voice.gap_max_s) - 1, ceili(20.0 / voice.gap_min_s))


func test_a_flare_is_heard_to_land_when_it_is_seen_to() -> void:
	var raw: PackedByteArray = FileAccess.get_file_as_bytes(FLARE)
	assert_gt(raw.size(), 44)
	var rate: int = raw.decode_u32(24)
	# Where the sound below a few hundred hertz jumps up the most: the thump. The cap (under a tenth of a second) aside.
	var low: float = 0.0
	var lower: float = 0.0
	var share: float = 1.0 - exp(-TAU * 260.0 / float(rate))
	var block: int = rate / 100
	var power := PackedFloat32Array()
	var sum: float = 0.0
	for index: int in (raw.size() - 44) / 2:
		low += (float(raw.decode_s16(44 + index * 2)) / 32768.0 - low) * share
		lower += (low - lower) * share
		sum += lower * lower
		if index % block == block - 1:
			power.append(sum)
			sum = 0.0
	var best: int = 10
	for index: int in range(10, power.size()):
		if power[index] > power[best]:
			best = index
	var starts: int = best
	while starts > 10 and power[starts - 1] > power[best] * 0.1:
		starts -= 1
	assert_almost_eq(float(starts) / 100.0, FlareLook.FLIGHT_S, 0.05, "it lands with its picture")


# --- the tide --------------------------------------------------------------------------------------

const TIDES: Array[StringName] = [&"tide_flood", &"tide_ebb", &"tide_surge", &"big_splash"]


func _keeper() -> TideKeeper:
	var keeper: TideKeeper = TideKeeper.of(session)
	keeper.set_physics_process(false)
	return keeper


# The clock goes on `seconds` as every peer reads it, a tenth at a time.
func _pass_by(keeper: TideKeeper, seconds: float) -> void:
	for i: int in roundi(seconds * 10.0):
		session.climate.time_of_day_s += 0.1
		keeper.step()
		ear.now_s += 0.1
		world.step(0.1)


func _tides() -> Array[Array]:
	return ear.shots.filter(func(shot: Array) -> bool: return TIDES.has(shot[0]))


# Low tide, `seconds` before the water turns, and nothing heard yet.
func _before_the_flood(keeper: TideKeeper, seconds: float) -> void:
	for i: int in 4:
		if keeper.low and keeper.next_turn_in_s() > seconds:
			break
		session.climate.time_of_day_s += keeper.next_turn_in_s() + 1.0
		keeper.step()
	session.climate.time_of_day_s += keeper.next_turn_in_s() - seconds
	keeper.step()
	world.step(0.1)
	_pass_by(keeper, 0.5)
	ear.shots.clear()


func test_solo_the_flood_is_heard_as_its_edge_starts_and_not_again_at_the_turn() -> void:
	var keeper := _keeper()
	body.global_position = IslandLayout.cell_center(WorldSounds.tidal_cells(keeper)[0])
	_before_the_flood(keeper, 12.0)
	assert_true(keeper.low)
	var turns_at: float = ear.now_s + keeper.next_turn_in_s()
	_pass_by(keeper, 20.0)
	assert_false(keeper.low, "it came in")
	assert_eq(_tides().size(), 1, "%s" % [ear.shots])
	assert_eq(ear.count(&"tide_flood"), 1)
	assert_almost_eq(turns_at - ear.at(&"tide_flood"), TideCreep.TURN_S, 0.35, "while there is time to move")
	# The ebb is what it was: at its turn, once, and never before.
	ear.shots.clear()
	session.climate.time_of_day_s += keeper.next_turn_in_s() - 10.0
	keeper.step()
	_pass_by(keeper, 9.5)
	assert_eq(_tides(), [] as Array[Array], "nobody tells of an ebb")
	_pass_by(keeper, 5.0)
	assert_true(keeper.low)
	assert_eq(ear.count(&"tide_ebb"), 1)
	assert_eq(_tides().size(), 1)


func test_solo_the_king_tide_speaks_alone_and_before_it_is_there() -> void:
	var keeper := _keeper()
	var cells: Array[Vector2i] = WorldSounds.tidal_cells(keeper)
	body.global_position = IslandLayout.cell_center(cells[0])
	if keeper.flood.is_empty():
		keeper.flood = cells.duplicate()
	session.run_record.set_flag(MareaViva.FLAG)
	assert_true(keeper.king_flag())
	session.climate.time_of_day_s += fposmod(keeper.viva.from_s - keeper.time_s(), DayClock.DAY_S) - 12.0
	keeper.step()
	world.step(0.1)
	_pass_by(keeper, 0.5)
	assert_true(keeper.low, "the day's own flood is due with it")
	ear.shots.clear()
	var comes_at: float = ear.now_s + 11.5
	_pass_by(keeper, 20.0)
	assert_true(keeper.king)
	assert_false(keeper.low)
	assert_eq([ear.count(&"tide_surge"), ear.count(&"tide_flood")], [1, 0], "the great one alone: %s" % [ear.shots])
	assert_almost_eq(comes_at - ear.at(&"tide_surge"), TideCreep.TURN_S, 0.35)
	# Under it the day's own tide turns and says nothing, up to the frame in which it goes.
	ear.shots.clear()
	var turned: int = 0
	var was: bool = keeper.low
	for i: int in 9000:
		_pass_by(keeper, 0.1)
		turned += int(keeper.low != was)
		was = keeper.low
		if not keeper.king:
			break
	assert_false(keeper.king)
	assert_gt(turned, 0, "the day's tide went on under it")
	assert_eq(ear.count(&"tide_ebb"), 1, "%s" % [ear.shots])
	assert_eq(_tides().size(), 1)


func test_solo_whoever_stands_in_the_chamber_is_caught_at_the_turn() -> void:
	var keeper := _keeper()
	keeper.chamber.append(body.cell())
	_before_the_flood(keeper, 9.0)
	_pass_by(keeper, 4.0)
	assert_eq(ear.count(BEASTS.tide_caught_id), 0, "not while it only comes")
	_pass_by(keeper, 8.0)
	assert_eq(ear.count(BEASTS.tide_caught_id), 1)


func test_solo_whoever_comes_as_the_water_climbs_hears_it_arrive() -> void:
	var keeper := _keeper()
	body.global_position = IslandLayout.cell_center(WorldSounds.tidal_cells(keeper)[0])
	_before_the_flood(keeper, 9.0)
	session.climate.time_of_day_s += 6.0
	keeper.step()
	world = WorldSounds.new()
	world.audio = ear
	add_child_autofree(world)
	world.set_process(false)
	world.bind(session, HOST)
	world.step(0.1)
	assert_eq(ear.count(&"tide_flood"), 0, "what was on its way already is not told late")
	_pass_by(keeper, 8.0)
	assert_eq(_tides().size(), 1, "%s" % [ear.shots])
	assert_eq(ear.count(&"tide_flood"), 1)


func test_solo_each_step_over_the_last_bar_is_heard_as_it_starts() -> void:
	var keeper := _keeper()
	keeper.bar_floods = true
	keeper.rings.clear()
	for ring: int in 8:
		keeper.rings[body.cell() + Vector2i(ring, 0)] = ring
	keeper.deepest_ring = 7
	keeper.bar_limit_s = 360.0
	world.step(0.1)
	ear.shots.clear()
	var steps: int = keeper.bar_steps()
	var told: Array[float] = []
	for step: int in steps:
		var in_s: float = keeper.next_bar_step_in_s()
		assert_gt(in_s, TideCreep.TURN_S)
		keeper.advance_bar(in_s - TideCreep.TURN_S - 1.0)
		world.step(0.1)
		var heard: int = ear.count(&"tide_surge")
		assert_eq(heard, step, "step %d: nothing yet" % (step + 1))
		for i: int in roundi((TideCreep.TURN_S + 4.0) * 10.0):
			keeper.advance_bar(0.1)
			world.step(0.1)
			if ear.count(&"tide_surge") > heard and told.size() == step:
				told.append(keeper.next_bar_step_in_s())
		assert_eq(ear.count(&"tide_surge"), step + 1, "step %d, once" % (step + 1))
	for left_s: float in told:
		assert_almost_eq(left_s, TideCreep.TURN_S, 0.5)
	assert_almost_eq(float(ear.of(&"tide_surge")[-1][1]), BEASTS.tide_last_db, 0.001, "the last is the loudest")


# Another thread's reader, 2026-12-27: the island stays until the crossing is over, and its tide goes on.
func _last_bar(keeper: TideKeeper) -> void:
	keeper.bar_floods = true
	keeper.rings.clear()
	for ring: int in 8:
		keeper.rings[body.cell() + Vector2i(ring, 0)] = ring
	keeper.deepest_ring = 7
	keeper.bar_limit_s = 360.0
	world.step(0.1)
	ear.shots.clear()


func _next_step(keeper: TideKeeper) -> void:
	keeper.advance_bar(keeper.next_bar_step_in_s() - TideCreep.TURN_S - 1.0)
	for i: int in roundi((TideCreep.TURN_S + 2.0) * 10.0):
		keeper.advance_bar(0.1)
		world.step(0.1)


func test_solo_the_bar_left_behind_is_not_heard_at_sea() -> void:
	var keeper := _keeper()
	_last_bar(keeper)
	_next_step(keeper)
	assert_eq(ear.count(&"tide_surge"), 1, "ashore it is told")
	body.left_island = true
	world.step(0.1)
	_next_step(keeper)
	assert_eq(ear.count(&"tide_surge"), 1, "and at sea it is not: %s" % [ear.shots])
	keeper.surge_level = 2
	world.step(0.1)
	keeper.surge_level = 0
	world.step(0.1)
	assert_eq([ear.count(&"tide_surge"), ear.count(&"tide_ebb")], [1, 0], "nor what a hurricane does to it")
	body.left_island = false


func test_solo_the_step_that_carries_the_raft_off_is_heard_by_who_goes_with_it() -> void:
	var keeper := _keeper()
	_last_bar(keeper)
	# One that nobody could foresee, in the very frame in which the raft goes.
	body.left_island = true
	keeper.bar_step += 1
	world.step(0.1)
	assert_eq(ear.count(&"tide_surge"), 1)
	keeper.bar_step += 1
	world.step(0.1)
	assert_eq(ear.count(&"tide_surge"), 1, "and from then on none")
	body.left_island = false


# --- nothing changed -------------------------------------------------------------------------------

func test_listening_changes_nothing() -> void:
	_stand(body, _ground({0: T.CLIFF, 4: T.SHALLOWS, 8: T.DEEP}), 3.7)
	var before: Array = [body.meters.value(DataEnums.Meter.HEALTH), body.meters.value(DataEnums.Meter.ENERGY), session.get_child_count(), session.climate.time_of_day_s]
	body.fell.emit()
	_go(body, 48.0, 2.0)
	var at: Vector2 = body.global_position
	_run(2.0)
	assert_eq(body.global_position, at)
	assert_eq([body.meters.value(DataEnums.Meter.HEALTH), body.meters.value(DataEnums.Meter.ENERGY), session.get_child_count(), session.climate.time_of_day_s], before)
