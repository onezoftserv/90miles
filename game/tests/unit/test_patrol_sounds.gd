extends GutTest
## patrol-sounds (specs/patrol-cues): the pure rules of the stepped landing warning and of Pisadas,
## the ripple, the numbers in res://resources/patrol_cue_tuning.tres and AudioManager.play_sfx_at.
## The end to end checks with exactly 1 player offline are in test_patrol_sounds_solo.gd.

const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const BOAT: CreatureData = preload("res://resources/creatures/patrol_boat.tres")
const Move := MovementStep.Move

var tuning: PatrolCueTuning
var bank: SoundBank
var no_senses: Array[DataEnums.Sense] = []
var no_sight: Array[DataEnums.Sense] = [DataEnums.Sense.SIGHT]


func before_each() -> void:
	tuning = load(PatrolCueTuning.STANDARD_PATH) as PatrolCueTuning
	bank = load(SoundBank.STANDARD_PATH) as SoundBank


# --- the numbers ------------------------------------------------------------------------------------

func test_the_tuning_loads_with_three_or_four_rising_steps_and_no_problems() -> void:
	assert_not_null(tuning)
	assert_eq(tuning.problems(), PackedStringArray())
	assert_between(tuning.step_count(), 3, 4)
	for i: int in range(1, tuning.step_count()):
		assert_gt(tuning.step_fractions[i], tuning.step_fractions[i - 1], "step %d comes later" % i)
		assert_gt(tuning.step_level_db(i), tuning.step_level_db(i - 1), "step %d is louder" % i)
		assert_true(tuning.step_pitch_scale(i) >= tuning.step_pitch_scale(i - 1), "step %d is no lower" % i)


func test_every_cue_the_tuning_names_is_a_one_shot_of_the_sound_bank() -> void:
	var ids: Array[StringName] = [tuning.land_cue_id, tuning.water_cue_id]
	for i: int in tuning.step_count():
		ids.append(tuning.step_cue(i))
	for id: StringName in ids:
		var entry: SoundData = bank.entry(id)
		assert_not_null(entry, "%s is in the bank" % id)
		if entry != null:
			assert_false(entry.loop, "%s is a one-shot" % id)
			assert_eq(entry.bus, SoundData.Bus.SFX)


func test_problems_name_steps_out_of_order_and_a_step_that_is_not_louder() -> void:
	var broken := PatrolCueTuning.new()
	broken.step_fractions = PackedFloat32Array([0.0, 0.6, 0.4])
	broken.step_db = PackedFloat32Array([-10.0, -12.0, -3.0])
	var problems: String = "\n".join(broken.problems())
	assert_string_contains(problems, "step 2 does not come after step 1")
	assert_string_contains(problems, "step 1 is not louder than step 0")


# --- the landing warning ----------------------------------------------------------------------------

func test_the_step_is_the_last_fraction_the_row_has_passed() -> void:
	var fractions := PackedFloat32Array([0.0, 0.35, 0.65, 0.88])
	assert_eq(LandingWarning.step_at(0.0, fractions), 0, "the first step sounds as the dinghy sets out")
	assert_eq(LandingWarning.step_at(0.34, fractions), 0)
	assert_eq(LandingWarning.step_at(0.35, fractions), 1)
	assert_eq(LandingWarning.step_at(0.7, fractions), 2)
	assert_eq(LandingWarning.step_at(1.0, fractions), 3)
	assert_eq(LandingWarning.step_at(0.1, PackedFloat32Array([0.2, 0.5, 0.8])), LandingWarning.NO_STEP)


func test_a_step_is_panned_to_the_side_the_landing_is_on() -> void:
	var full_px: float = tuning.pan_full_tiles * 16.0
	assert_almost_eq(LandingWarning.pan(Vector2(full_px, 0.0), tuning), tuning.pan_max, 0.0001, "east is right")
	assert_almost_eq(LandingWarning.pan(Vector2(-full_px * 3.0, 40.0), tuning), -tuning.pan_max, 0.0001, "west is left, clamped")
	assert_almost_eq(LandingWarning.pan(Vector2(0.0, -200.0), tuning), 0.0, 0.0001, "straight ahead is the middle")
	assert_gt(LandingWarning.pan(Vector2(full_px / 2.0, 0.0), tuning), 0.0)
	assert_lt(LandingWarning.pan(Vector2(full_px / 2.0, 0.0), tuning), tuning.pan_max)


func test_only_a_squad_rowing_in_has_a_step() -> void:
	var boat := Creature.new()
	autofree(boat)
	boat.dinghy_t = 0.5
	boat.state_id = PatrolRoute.State.DOCKED
	boat.squad_state = PatrolRoute.Squad.ASHORE
	assert_eq(LandingWarning.step_of(boat, tuning), LandingWarning.NO_STEP, "ashore: the warning is over")
	boat.squad_state = PatrolRoute.Squad.ROWING_OUT
	assert_eq(LandingWarning.step_of(boat, tuning), LandingWarning.NO_STEP, "rowing out is no warning")
	boat.squad_state = PatrolRoute.Squad.ROWING_IN
	assert_eq(LandingWarning.step_of(boat, tuning), 1)
	boat.state_id = PatrolRoute.State.LAP
	assert_eq(LandingWarning.step_of(boat, tuning), LandingWarning.NO_STEP)


# --- pisadas: the patrol's own number ---------------------------------------------------------------

func test_the_reach_of_a_movement_is_the_boats_water_radius_only_while_swimming_or_floating() -> void:
	assert_eq(PatrolTriggers.movement_reach_tiles(Move.SWIM, 6.0, no_senses), 6.0)
	assert_eq(PatrolTriggers.movement_reach_tiles(Move.FLOAT, 6.0, no_senses), 6.0)
	for quiet: Move in [Move.DIVE, Move.WALK, Move.RUN, Move.CROUCH, Move.CRAWL, Move.DRAGGED]:
		assert_eq(PatrolTriggers.movement_reach_tiles(quiet, 6.0, no_senses), PatrolTriggers.NO_REACH, "move %d" % quiet)
	assert_eq(PatrolTriggers.movement_reach_tiles(Move.SWIM, 6.0, no_sight), PatrolTriggers.NO_REACH, "fog")


func test_the_boats_water_rule_spots_exactly_inside_the_reach_the_cue_shows() -> void:
	var triggers := PatrolTriggers.new()
	triggers.use_numbers_of(BOAT.patrol)
	for movement: Move in [Move.SWIM, Move.FLOAT, Move.DIVE, Move.WALK, Move.RUN, Move.CROUCH]:
		for senses: Array[DataEnums.Sense] in [no_senses, no_sight]:
			var heard: StepNoise.Heard = StepNoise.heard(movement, [BOAT.patrol] as Array[PatrolData], senses)
			var inside: bool = triggers.water_spots(movement, Vector2(heard.reach_tiles - 0.01, 0.0), Vector2.ZERO, senses, true)
			var outside: bool = triggers.water_spots(movement, Vector2(heard.reach_tiles + 0.01, 0.0), Vector2.ZERO, senses, true)
			assert_eq(inside, heard.reach_tiles > 0.0, "move %d: a boat just inside the ring spots, or there is no ring" % movement)
			assert_false(outside, "move %d: a boat just outside the ring does not" % movement)


func test_heard_follows_the_patrols_data_not_a_table_of_its_own() -> void:
	var patrol: PatrolData = BOAT.patrol.duplicate() as PatrolData
	var swim: StepNoise.Heard = StepNoise.heard(Move.SWIM, [patrol] as Array[PatrolData], no_senses)
	assert_eq(swim.reach_tiles, patrol.water_spot_radius_tiles)
	assert_almost_eq(swim.loudness, patrol.water_spot_radius_tiles / patrol.noise_alert_min_radius_tiles, 0.0001)
	patrol.water_spot_radius_tiles = 3.0
	patrol.noise_alert_min_radius_tiles = 12.0
	var retuned: StepNoise.Heard = StepNoise.heard(Move.SWIM, [patrol] as Array[PatrolData], no_senses)
	assert_eq(retuned.reach_tiles, 3.0, "a retuned boat changes the ring")
	assert_almost_eq(retuned.loudness, 0.25, 0.0001, "and the level")
	var walk: StepNoise.Heard = StepNoise.heard(Move.WALK, [patrol] as Array[PatrolData], no_senses)
	assert_eq(walk.reach_tiles, 0.0)
	assert_eq(walk.loudness, 0.0)


func test_with_no_patrol_nothing_carries_and_with_two_the_longer_reach_wins() -> void:
	var none: StepNoise.Heard = StepNoise.heard(Move.SWIM, [] as Array[PatrolData], no_senses)
	assert_eq(none.reach_tiles, 0.0)
	var near: PatrolData = BOAT.patrol.duplicate() as PatrolData
	near.water_spot_radius_tiles = 2.0
	var far: PatrolData = BOAT.patrol.duplicate() as PatrolData
	far.water_spot_radius_tiles = 9.0
	far.noise_alert_min_radius_tiles = 9.0
	var both: StepNoise.Heard = StepNoise.heard(Move.SWIM, [near, far] as Array[PatrolData], no_senses)
	assert_eq(both.reach_tiles, 9.0)
	assert_eq(both.loudness, 1.0)


func test_the_level_runs_from_quiet_to_loud_with_the_loudness() -> void:
	assert_almost_eq(StepNoise.level_db(0.0, tuning), tuning.quiet_db, 0.0001)
	assert_almost_eq(StepNoise.level_db(1.0, tuning), tuning.loud_db, 0.0001)
	assert_gt(StepNoise.level_db(0.75, tuning), StepNoise.level_db(0.25, tuning))
	assert_eq(StepNoise.loudness_of(4.0, 0.0), 1.0, "a boat that answers any noise")


# --- the ripple -------------------------------------------------------------------------------------

func test_a_ripple_grows_to_its_reach_and_goes() -> void:
	var ring := NoiseRing.new()
	ring.tuning = tuning
	add_child_autofree(ring)
	ring.set_process(false)
	ring.pulse(0.0)
	assert_eq(ring.pulse_count(), 0, "a movement nobody picks up draws nothing")
	ring.pulse(96.0)
	assert_eq(ring.pulse_count(), 1)
	assert_eq(ring.pulse_radius(0), 0.0, "it starts at the feet")
	ring.advance(tuning.ring_s / 2.0)
	assert_almost_eq(ring.pulse_radius(0), 48.0, 0.01)
	assert_eq(ring.pulse_reach(0), 96.0)
	ring.advance(tuning.ring_s / 2.0 + 0.01)
	assert_eq(ring.pulse_count(), 0, "gone when it reaches its edge")
	assert_true(ring.show_behind_parent, "under the player's sprite")


# --- the audio service ------------------------------------------------------------------------------

func _manager() -> Node:
	var manager: Node = MANAGER_SCRIPT.new()
	manager.bank = bank
	add_child_autofree(manager)
	watch_signals(manager)
	return manager


func test_a_placed_sound_plays_on_the_side_bus_with_its_pan_level_and_pitch() -> void:
	var manager: Node = _manager()
	manager.play_sfx_at(&"oar_stroke", -6.0, -0.5, 1.0)
	assert_signal_emitted_with_parameters(manager, "sfx_played", [&"oar_stroke"])
	assert_signal_emitted_with_parameters(manager, "sfx_placed", [&"oar_stroke", -6.0, -0.5, 1.0])
	var voice: AudioStreamPlayer = manager.last_voice()
	assert_eq(voice.bus, AudioBuses.SFX_PAN)
	assert_almost_eq(AudioBuses.panner().pan, -0.5, 0.0001)
	assert_almost_eq(voice.volume_db, bank.entry(&"oar_stroke").volume_db - 6.0, 0.001)
	var side: int = AudioServer.get_bus_index(AudioBuses.SFX_PAN)
	assert_eq(AudioServer.get_bus_send(side), AudioBuses.SFX, "the side bus feeds Efectos, under the volume setting")
	AudioBuses.panner()
	var names: Array[String] = []
	for i: int in AudioServer.bus_count:
		names.append(AudioServer.get_bus_name(i))
	assert_eq(names.count(String(AudioBuses.SFX_PAN)), 1, "made once")


func test_a_centred_sound_stays_on_efectos_and_takes_its_pitch() -> void:
	var manager: Node = _manager()
	manager.play_sfx_at(&"footstep", -18.0, 0.0, 2.0)
	var voice: AudioStreamPlayer = manager.last_voice()
	assert_eq(voice.bus, AudioBuses.SFX)
	var spread: float = bank.entry(&"footstep").pitch_spread
	assert_between(voice.pitch_scale, 2.0 * (1.0 - spread) - 0.001, 2.0 * (1.0 + spread) + 0.001)
	manager.play_sfx(&"pickup")
	assert_eq(manager.last_voice().bus, AudioBuses.SFX, "a plain one-shot is never on the side bus")


func test_a_placed_sound_the_bank_does_not_list_or_inside_its_guard_reports_nothing() -> void:
	var manager: Node = _manager()
	manager.play_sfx_at(&"no_such_sound", 0.0, 1.0)
	assert_signal_not_emitted(manager, "sfx_placed")
	manager.clock = func() -> float: return 50.0
	manager.play_sfx_at(&"oar_stroke", 0.0, 1.0)
	var first: AudioStreamPlayer = manager.last_voice()
	manager.play_sfx_at(&"oar_stroke", 0.0, -1.0)
	assert_signal_emit_count(manager, "sfx_placed", 1, "the repeat guard holds")
	assert_eq(manager.last_voice(), first)
