extends GutTest
## el-monte-suena (specs/audio "The surf comes from the shore", "Inland and lagoon beds follow the
## ground"; core-services "A loop can be heard from one side"), with exactly 1 player, offline (no
## hosting, no port, no second peer): the surf grows as a lone player nears the sea and is heard from the side the sea
## lies on, on its own side bus; growth around them brings the inland bed, lower at night; still
## water brings the lagoon; a dead player hears none; the real first island has a shore to find by
## ear from every side; and nothing of the run is written. The checks read what an AudioManager of
## the test's own was asked for, never an audio device.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const T := DataEnums.Terrain
const P := DataEnums.DayPhase

var session: CoopSession
var me: PlayerBody
var monte: MonteAmbience
var recorder: Node
var tuning: MonteTuning
var ground: GridTerrain
var phase: DataEnums.DayPhase = P.DAY


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	phase = P.DAY
	# A long beach: sea east of x = 40 and west of x = -40, growth around x = 0, y = 30, a pond at
	# (-20, 0).
	ground = GridTerrain.new()
	ground.fill_rect(Rect2i(40, -60, 40, 120), T.SHALLOWS)
	ground.fill_rect(Rect2i(-80, -60, 40, 120), T.DEEP)
	ground.fill_rect(Rect2i(-4, 26, 9, 9), T.SCRUB)
	ground.fill_rect(Rect2i(-21, -1, 3, 3), T.BRACKISH)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	me.set_physics_process(false)
	recorder = MANAGER_SCRIPT.new()
	add_child_autofree(recorder)
	monte = MonteAmbience.new()
	monte.audio = recorder
	monte.phase_source = func() -> DataEnums.DayPhase: return phase
	add_child_autofree(monte)
	monte.set_process(false)
	monte.bind(session, CoopSession.HOST_ID)
	tuning = monte.tuning


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _stand(cell: Vector2i) -> void:
	me.position = IslandLayout.cell_center(cell)
	monte.step()


func _surf() -> float:
	return recorder.loop_target(tuning.surf_id)


# --- the data --------------------------------------------------------------------------------------

func test_the_numbers_are_sound_and_the_loops_are_in_the_bank() -> void:
	assert_eq(tuning.problems(), PackedStringArray())
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	for id: StringName in [tuning.surf_id, tuning.monte_id, tuning.lagoon_id]:
		var sound: SoundData = bank.entry(id)
		assert_not_null(sound, "%s is in the bank" % id)
		assert_true(sound.loop, "%s loops" % id)
		assert_eq(sound.bus, SoundData.Bus.AMBIENCE, "%s is ambience" % id)
	assert_true(me.terrain == ground, "the listener stands on the test's ground")


# --- a loop heard from one side (core-services) ------------------------------------------------------

func test_a_side_asked_before_the_loop_plays_is_kept() -> void:
	watch_signals(recorder)
	recorder.set_loop_pan(&"surf", -0.5)
	assert_signal_emitted_with_parameters(recorder, "loop_pan_set", [&"surf", -0.5])
	assert_false(recorder.loop_playing(&"surf"), "a side starts nothing")
	recorder.set_loop_level(&"surf", 1.0)
	assert_eq(recorder.loop_player(&"surf").bus, AudioBuses.loop_pan_bus(&"surf"), "it starts on its own side bus")
	recorder.set_loop_pan(&"surf", -0.5)
	assert_signal_emit_count(recorder, "loop_pan_set", 1, "the same side again reports once")
	recorder.set_loop_level(&"monte", 1.0)
	assert_eq(recorder.loop_player(&"monte").bus, AudioBuses.AMBIENCE, "a loop never given a side stays on its bank bus")
	recorder.stop_loops()
	assert_eq(recorder.loop_pan(&"surf"), 0.0, "stopping every loop forgets the sides")


func test_a_one_shot_cannot_be_given_a_side() -> void:
	watch_signals(recorder)
	recorder.set_loop_pan(&"pickup", 1.0)
	recorder.set_loop_pan(&"pickup", 1.0)
	assert_signal_not_emitted(recorder, "loop_pan_set")
	assert_eq(recorder.warned_ids(), [&"pickup"] as Array[StringName], "it warns once")


# --- the ear, pure ------------------------------------------------------------------------------------

func test_the_ear_measures_the_sea_and_where_it_lies() -> void:
	var near_east: ShoreEar.Reading = ShoreEar.read(ground, Vector2i(37, 0), tuning)
	assert_eq(near_east.sea_tiles, 3.0)
	assert_gt(near_east.sea_lean.x, 0.5, "the sea lies east")
	assert_almost_eq(near_east.sea_lean.y, 0.0, 0.001, "neither north nor south")
	var near_west: ShoreEar.Reading = ShoreEar.read(ground, Vector2i(-39, 0), tuning)
	assert_eq(near_west.sea_tiles, 2.0)
	assert_lt(near_west.sea_lean.x, -0.5, "the sea lies west")
	var inland: ShoreEar.Reading = ShoreEar.read(ground, Vector2i(0, 0), tuning)
	assert_false(is_finite(inland.sea_tiles), "no sea within reach")
	assert_eq(inland.sea_lean, Vector2.ZERO)


func test_sea_all_round_pulls_nowhere() -> void:
	var islet := GridTerrain.new()
	islet.default_terrain = T.DEEP
	islet.fill_rect(Rect2i(-2, -2, 5, 5), T.BEACH)
	var reading: ShoreEar.Reading = ShoreEar.read(islet, Vector2i(0, 0), tuning)
	assert_eq(reading.sea_tiles, 3.0)
	assert_almost_eq(reading.sea_lean.length(), 0.0, 0.001)
	assert_eq(tuning.surf_pan(reading.sea_lean), 0.0, "heard from the middle")
	var east_edge: ShoreEar.Reading = ShoreEar.read(islet, Vector2i(2, 0), tuning)
	assert_gt(tuning.surf_pan(east_edge.sea_lean), 0.0, "at the east edge the near water is to the right")


func test_the_ear_measures_growth_and_still_water() -> void:
	var in_scrub: ShoreEar.Reading = ShoreEar.read(ground, Vector2i(0, 30), tuning)
	assert_eq(in_scrub.green_share, 1.0, "growth all round")
	var edge: ShoreEar.Reading = ShoreEar.read(ground, Vector2i(0, 23), tuning)
	assert_between(edge.green_share, 0.01, 0.99)
	assert_eq(ShoreEar.read(ground, Vector2i(0, 0), tuning).green_share, 0.0)
	assert_eq(ShoreEar.read(ground, Vector2i(-16, 0), tuning).lagoon_tiles, 3.0)
	assert_false(is_finite(ShoreEar.read(ground, Vector2i(20, 0), tuning).lagoon_tiles))


func test_the_levels_follow_the_reading() -> void:
	assert_eq(tuning.surf_at(INF), 0.0)
	assert_eq(tuning.surf_at(tuning.surf_near_tiles), tuning.surf_level)
	assert_eq(tuning.surf_at(tuning.surf_far_tiles), 0.0)
	assert_gt(tuning.surf_at(3.0), tuning.surf_at(6.0), "nearer is louder")
	assert_almost_eq(tuning.surf_pan(Vector2.RIGHT), tuning.pan_max, 0.001)
	assert_almost_eq(tuning.surf_pan(Vector2.LEFT), -tuning.pan_max, 0.001)
	assert_eq(tuning.surf_pan(Vector2.DOWN), 0.0)
	assert_eq(tuning.monte_at(1.0, false), tuning.monte_level)
	assert_lt(tuning.monte_at(1.0, true), tuning.monte_at(1.0, false), "lower at night")
	assert_gt(tuning.monte_at(1.0, true), 0.0)
	assert_eq(tuning.lagoon_at(INF), 0.0)
	assert_eq(tuning.lagoon_at(1.0), tuning.lagoon_level)


# --- solo ------------------------------------------------------------------------------------------

func test_solo_the_surf_grows_toward_the_sea_and_comes_from_its_side() -> void:
	_stand(Vector2i(0, 0))
	assert_eq(_surf(), 0.0, "inland: no surf")
	assert_false(recorder.loop_playing(tuning.surf_id))
	var last: float = 0.0
	for x: int in [30, 33, 36, 38]:
		_stand(Vector2i(x, 0))
		assert_gt(_surf(), last, "louder at x = %d" % x)
		last = _surf()
	assert_almost_eq(recorder.loop_pan(tuning.surf_id), tuning.pan_max, 0.001, "the sea is to the right")
	assert_eq(recorder.loop_player(tuning.surf_id).bus, AudioBuses.loop_pan_bus(tuning.surf_id), "on its own side bus")
	var bus: int = AudioServer.get_bus_index(AudioBuses.loop_pan_bus(tuning.surf_id))
	assert_eq(AudioServer.get_bus_send(bus), AudioBuses.AMBIENCE, "which sends to the ambience bus")
	assert_almost_eq((AudioServer.get_bus_effect(bus, 0) as AudioEffectPanner).pan, tuning.pan_max, 0.001)
	_stand(Vector2i(-38, 0))
	assert_gt(_surf(), 0.0)
	assert_almost_eq(recorder.loop_pan(tuning.surf_id), -tuning.pan_max, 0.001, "the sea is to the left")
	assert_eq(multiplayer.get_peers(), PackedInt32Array(), "no second peer")
	assert_true(session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer, "offline")


func test_the_night_does_not_take_the_surf() -> void:
	phase = P.NIGHT
	_stand(Vector2i(36, 0))
	assert_eq(_surf(), tuning.surf_at(4.0), "as loud in the dark")
	assert_gt(recorder.loop_pan(tuning.surf_id), 0.0)


func test_growth_brings_the_inland_bed_lower_at_night() -> void:
	_stand(Vector2i(0, 0))
	assert_eq(recorder.loop_target(tuning.monte_id), 0.0)
	_stand(Vector2i(0, 30))
	assert_eq(recorder.loop_target(tuning.monte_id), tuning.monte_level)
	phase = P.NIGHT
	monte.step()
	assert_almost_eq(recorder.loop_target(tuning.monte_id), tuning.monte_level * tuning.monte_night_factor, 0.001)


func test_still_water_brings_the_lagoon() -> void:
	_stand(Vector2i(0, 0))
	assert_eq(recorder.loop_target(tuning.lagoon_id), 0.0)
	_stand(Vector2i(-17, 0))
	assert_gt(recorder.loop_target(tuning.lagoon_id), 0.0)
	assert_eq(_surf(), 0.0, "still water is not the shore")


func test_a_dead_player_and_a_run_left_hear_none() -> void:
	_stand(Vector2i(37, 30))
	assert_gt(_surf(), 0.0)
	me.meters.dead = true
	monte.step()
	assert_eq(_surf(), 0.0)
	assert_eq(recorder.loop_target(tuning.monte_id), 0.0)
	me.meters.dead = false
	monte.step()
	assert_gt(_surf(), 0.0)
	remove_child(monte)
	assert_eq(_surf(), 0.0, "freed with the HUD, it leaves silence")
	add_child(monte)


func test_listening_writes_nothing_to_the_player() -> void:
	me.position = IslandLayout.cell_center(Vector2i(37, 0))
	var before: Array = [me.position, me.meters.thirst, me.meters.energy, me.meters.heat, me.inventory.to_net(), me.movement_state, me.stealth_state]
	for i: int in 30:
		monte.step()
	assert_eq([me.position, me.meters.thirst, me.meters.energy, me.meters.heat, me.inventory.to_net(), me.movement_state, me.stealth_state], before)


# --- the real first island ----------------------------------------------------------------------------

func test_the_first_islands_shore_is_found_by_ear_from_both_sides() -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	add_child_autofree(island)
	var land: Array[Vector2i] = []
	for y: int in range(-10, 80):
		for x: int in range(-10, 120):
			var kind: DataEnums.Terrain = island.terrain.terrain_at(Vector2i(x, y))
			if not TerrainQuery.is_water(kind):
				land.append(Vector2i(x, y))
	assert_gt(land.size(), 20, "the island has land")
	var heard: int = 0
	var left: int = 0
	var right: int = 0
	for cell: Vector2i in land:
		var reading: ShoreEar.Reading = ShoreEar.read(island.terrain, cell, tuning)
		if tuning.surf_at(reading.sea_tiles) > 0.0:
			heard += 1
		var pan: float = tuning.surf_pan(reading.sea_lean)
		if pan > 0.2:
			right += 1
		elif pan < -0.2:
			left += 1
	assert_eq(heard, land.size(), "the surf is heard from every tile of the sandbar")
	assert_gt(left, 0, "somewhere the sea is to the left")
	assert_gt(right, 0, "somewhere it is to the right")
