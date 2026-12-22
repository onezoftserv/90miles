extends GutTest
## el-griterio data (specs/audio "People and places are heard"): every new cue names a one-shot that
## the sound bank holds. Who talks with what is la-habladera's (test_la_habladera).

const TUNING: CreatureSoundTuning = preload("res://resources/creature_sounds.tres")
const BANK: SoundBank = preload("res://resources/sound_bank.tres")


func _one_shot(id: StringName) -> void:
	var sound := BANK.entry(id)
	assert_not_null(sound, "the bank holds %s" % id)
	if sound != null:
		assert_false(sound.loop, "%s is a one-shot" % id)


func test_the_tuning_names_only_bank_one_shots() -> void:
	for id: StringName in [TUNING.swell_call_id, TUNING.swell_crash_id, TUNING.swell_swept_id,
			TUNING.motor_catch_id, TUNING.rite_id, TUNING.smoke_id, TUNING.trade_done_id,
			TUNING.trade_refused_id]:
		_one_shot(id)


func test_the_dogs_and_gulls_have_their_sounds() -> void:
	var stray := GameState.content.get_entry(&"creatures", &"stray_dog") as CreatureData
	assert_eq(stray.voice_sound_id, &"dog_bark", "the stray barks")
	_one_shot(stray.voice_sound_id)
	for id: StringName in [&"gull_colony", &"fisherman_dog"]:
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		assert_not_null(data.stir, "%s can be stirred" % id)
		assert_ne(data.stir.swarm_sound_id, &"", "%s is heard when stirred" % id)
		_one_shot(data.stir.swarm_sound_id)
