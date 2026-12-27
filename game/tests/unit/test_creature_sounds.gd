extends GutTest
## la-bulla (specs/audio "Creature voices are data", "Placed world cues"): the pure rules and the
## data. Every sound a creature or the tuning names is a one-shot of the standard bank, every state
## a creature names is one of its brain's, and a cue is placed by its distance and side.

var tuning: CreatureSoundTuning
var bank: SoundBank


func before_each() -> void:
	tuning = CreatureSoundTuning.standard()
	bank = load(SoundBank.STANDARD_PATH) as SoundBank


func _one_shot(id: StringName, owner: String) -> void:
	var sound: SoundData = bank.entry(id)
	assert_not_null(sound, "%s: %s is in the sound bank" % [owner, id])
	if sound != null:
		assert_false(sound.loop, "%s: %s is a one-shot" % [owner, id])


func test_the_tuning_loads_and_names_bank_one_shots() -> void:
	assert_not_null(tuning)
	# 2026-12-23, change con-el-corazon-en-la-boca: a boat bailed out, one tied down and one lost have a sound of their own.
	for id: StringName in [tuning.default_hurt_id, tuning.swing_id, tuning.death_puff_id, tuning.boss_sting_id,
			tuning.boss_rage_id, tuning.carrier_freed_id, tuning.carrier_fed_id, tuning.stove_lit_id,
			tuning.repair_step_id, tuning.carrier_tied_id, tuning.washed_off_id]:
		_one_shot(id, "tuning")
	for route_id: StringName in tuning.sighting_sound_ids:
		assert_not_null(GameState.content.get_entry(&"routes", route_id), "%s is a route" % route_id)
		_one_shot(tuning.sighting_sound_ids[route_id], String(route_id))


func test_every_creature_sound_is_a_bank_one_shot_and_every_state_is_its_brains() -> void:
	var voiced: int = 0
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		for sound_id: StringName in [data.hurt_sound_id, data.windup_sound_id, data.death_sound_id]:
			if not sound_id.is_empty():
				_one_shot(sound_id, String(id))
		var brain: CreatureBrain = CreatureBrain.for_behavior(data.behavior)
		var names: Array[StringName] = []
		if brain != null:
			names.assign(brain.names())
		for state: StringName in data.state_sound_ids:
			# la-guardia-y-los-bichos: "FROM>TO" is one turn of its brain.
			for part: String in String(state).split(">"):
				assert_has(names, StringName(part), "%s's brain has the state %s" % [id, part])
			_one_shot(data.state_sound_ids[state], String(id))
		for state: StringName in data.state_loop_ids:
			assert_has(names, state, "%s's brain has the state %s" % [id, state])
			var loop: SoundData = bank.entry(data.state_loop_ids[state])
			assert_true(loop != null and loop.loop, "%s: %s is a loop of the bank" % [id, data.state_loop_ids[state]])
		if not data.hurt_sound_id.is_empty():
			voiced += 1
	assert_gte(voiced, 9, "the crabs, the sharks, the moray, the jellyfish, the picúas, the gull and the hutía are voiced")


func test_the_new_creatures_say_what_they_do() -> void:
	var expect: Dictionary = {
		&"morena": [&"RISE", &"moray_rise"],
		# 2026-12-27, change cuando-toca-el-agua: a shark's rush is heard as it is drawn (HunterSwim.lunged) and no state of
		# its brain says it any more: not its strike, nor its going off, which alone fall in one tick.
		&"reef_shark": [&"CIRCLE>RETREAT", &""],
		&"tiburon_toro": [&"STRIKE", &""],
		&"el_tigre": [&"DRIVEN_OFF", &"big_splash"],
		&"aguaviva": [&"REST", &"jelly_sting"],
		&"picua": [&"DART", &"picua_dart"],
	}
	for id: StringName in expect:
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		assert_eq(data.state_sound_ids.get(expect[id][0], &""), expect[id][1], "%s" % id)
	assert_eq((GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData).windup_sound_id, &"crab_click")
	assert_eq(tuning.lunge_id, &"shark_lunge")


func test_a_near_cue_plays_at_bank_level_and_a_far_one_fades_then_stops() -> void:
	var ear := Vector2(100.0, 100.0)
	var near: Vector2 = tuning.placement(ear + Vector2(0.0, 3.0 * CreatureSounds.TILE_PX), ear)
	assert_almost_eq(near.x, 0.0, 0.001, "within near_tiles: no fade")
	assert_almost_eq(near.y, 0.0, 0.001, "straight below: centred")
	var edge: Vector2 = tuning.placement(ear + Vector2(0.0, tuning.hear_tiles * CreatureSounds.TILE_PX), ear)
	assert_almost_eq(edge.x, tuning.far_db, 0.001, "at hear_tiles: far_db")
	assert_null(tuning.placement(ear + Vector2(0.0, (tuning.hear_tiles + 1.0) * CreatureSounds.TILE_PX), ear), "beyond: silent")


func test_a_cue_to_one_side_is_heard_from_that_side() -> void:
	var ear := Vector2.ZERO
	var right: Vector2 = tuning.placement(Vector2(tuning.pan_tiles * CreatureSounds.TILE_PX, 0.0), ear)
	var left: Vector2 = tuning.placement(Vector2(-4.0 * CreatureSounds.TILE_PX, 0.0), ear)
	assert_almost_eq(right.y, tuning.pan_max, 0.001)
	assert_lt(left.y, 0.0)
	assert_gt(left.y, -tuning.pan_max)
