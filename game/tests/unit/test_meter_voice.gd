extends GutTest
## meter-voices, ui-shell "Spoken meter lines": the lines are content (meter_voices.tres, three or
## more per meter and step, Spanish and English), MeterVoice says a step once when the wellness
## falls below it, keeps quiet through wobbling, the cooldown and the repeat time, and takes the
## variants in turn; and with exactly 1 player, offline, the line shows over the player.

const PATH: String = "res://resources/dialogue/meter_voices.tres"
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const T: DataEnums.Meter = DataEnums.Meter.THIRST
const H: DataEnums.Meter = DataEnums.Meter.HUNGER

var settings_path: String = UserTmp.path("test_meter_voice_settings.cfg")


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _tuning() -> MeterVoiceTuning:
	var tuning := MeterVoiceTuning.new()
	tuning.thresholds = PackedInt32Array([50, 25])
	tuning.rearm_margin = 8.0
	tuning.cooldown_s = 20.0
	tuning.repeat_s = 90.0
	tuning.settle_s = 0.0
	return tuning


func _full() -> Dictionary[DataEnums.Meter, float]:
	var values: Dictionary[DataEnums.Meter, float] = {}
	for meter: DataEnums.Meter in MeterVoice.METERS:
		values[meter] = 100.0
	return values


func _with(meter: DataEnums.Meter, value: float, base: Dictionary[DataEnums.Meter, float] = _full()) -> Dictionary[DataEnums.Meter, float]:
	var values: Dictionary[DataEnums.Meter, float] = base.duplicate()
	values[meter] = value
	return values


func test_the_lines_are_content_in_both_languages() -> void:
	var data := load(PATH) as DialogueData
	assert_not_null(data)
	assert_eq(data.id, &"meter_voices")
	assert_eq(data.kind, DialogueData.Kind.METER_VOICES)
	var tuning := load(MeterVoices.TUNING_PATH) as MeterVoiceTuning
	assert_not_null(tuning)
	assert_eq(Array(tuning.thresholds), [50, 25])
	var lines := DeathLines.from_dialogue(data)
	var ids: Dictionary[StringName, bool] = {}
	for meter: DataEnums.Meter in MeterVoice.METERS:
		for threshold: int in tuning.thresholds:
			var key := MeterVoice.key(meter, threshold)
			assert_gte(lines.count(key), 8, "eight or more variants for %s" % key)
			for nth: int in lines.count(key):
				var line := lines.line_for(key, 0, nth)
				assert_false(ids.has(line.id), "the id %s is used once" % line.id)
				ids[line.id] = true
				assert_eq(line.speaker_id, &"player")
				assert_false(line.text_es.strip_edges().is_empty(), "%s in Spanish" % line.id)
				assert_false(line.text_en.strip_edges().is_empty(), "%s in English" % line.id)
				assert_lte(line.text_es.length(), 80, "%s is short" % line.id)
				assert_ne(DeathLines.text(line, "en"), DeathLines.text(line, "es"), "%s is translated" % line.id)
	assert_eq(DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID).count(&"thirst_50"), lines.count(&"thirst_50"), "the catalog finds the file")


func test_keys_and_wellness() -> void:
	assert_eq(MeterVoice.key(DataEnums.Meter.THIRST, 50), &"thirst_50")
	assert_eq(MeterVoice.key(DataEnums.Meter.HEAT, 25), &"heat_25")
	var meters := SurvivalMeters.new()
	autofree(meters)
	meters.heat = 80.0
	meters.morale = 30.0
	assert_eq(MeterVoice.wellness(meters, DataEnums.Meter.HEAT), 20.0, "Calor counts down from 100")
	assert_eq(MeterVoice.wellness(meters, DataEnums.Meter.MORALE), 30.0)
	assert_eq(MeterVoice.read(meters).size(), 6)


func test_a_step_is_said_once_and_wobbling_says_nothing() -> void:
	var voice := MeterVoice.new(_tuning())
	assert_eq(voice.observe(_full(), false, 0.1), &"")
	assert_eq(voice.observe(_with(T, 50.0), false, 0.1), &"", "at the step is not below it")
	assert_eq(voice.observe(_with(T, 49.0), false, 0.1), &"thirst_50")
	for step: int in 400:
		var value: float = 51.0 if step % 2 == 0 else 49.0
		assert_eq(voice.observe(_with(T, value), false, 1.0), &"", "wobbling around 50 at %d s" % step)
	assert_eq(voice.said_counts[&"thirst_50"], 1)


func test_it_is_said_again_only_after_climbing_past_the_margin_and_the_repeat_time() -> void:
	var voice := MeterVoice.new(_tuning())
	assert_eq(voice.observe(_with(T, 40.0), false, 0.1), &"thirst_50")
	assert_eq(voice.observe(_with(T, 57.0), false, 30.0), &"", "57 is not past 50 + 8")
	assert_eq(voice.observe(_with(T, 40.0), false, 30.0), &"")
	assert_eq(voice.observe(_with(T, 60.0), false, 1.0), &"", "re-armed")
	assert_eq(voice.observe(_with(T, 40.0), false, 1.0), &"", "62 s after the last: inside the repeat time")
	assert_eq(voice.observe(_with(T, 40.0), false, 30.0), &"thirst_50", "said once the repeat time is over")
	assert_eq(voice.said_counts[&"thirst_50"], 2)


func test_the_cooldown_holds_the_next_line_and_says_it_after() -> void:
	var voice := MeterVoice.new(_tuning())
	assert_eq(voice.observe(_with(T, 40.0), false, 0.1), &"thirst_50")
	var both := _with(H, 45.0, _with(T, 40.0))
	assert_eq(voice.observe(both, false, 5.0), &"", "5 s after a line")
	assert_eq(voice.observe(both, false, 10.0), &"", "15 s after a line")
	assert_eq(voice.observe(both, false, 6.0), &"hunger_50", "said once 20 s have passed")
	assert_eq(voice.observe(both, false, 60.0), &"", "and only once")


func test_a_held_line_is_dropped_if_the_meter_recovers() -> void:
	var voice := MeterVoice.new(_tuning())
	assert_eq(voice.observe(_with(T, 40.0), false, 0.1), &"thirst_50")
	assert_eq(voice.observe(_with(H, 45.0, _with(T, 40.0)), false, 5.0), &"")
	assert_eq(voice.observe(_with(H, 80.0, _with(T, 40.0)), false, 30.0), &"", "hunger is fine again")


func test_falling_through_both_steps_says_the_lower_one_only() -> void:
	var voice := MeterVoice.new(_tuning())
	voice.observe(_full(), false, 0.1)
	assert_eq(voice.observe(_with(DataEnums.Meter.HEALTH, 20.0), false, 0.1), &"health_25")
	assert_eq(voice.observe(_with(DataEnums.Meter.HEALTH, 20.0), false, 200.0), &"", "health_50 is covered")
	assert_eq(voice.observe(_with(DataEnums.Meter.HEALTH, 40.0), false, 200.0), &"", "40 is still under 50 + 8")


func test_the_lower_step_goes_first_then_the_worse_meter() -> void:
	var voice := MeterVoice.new(_tuning())
	var values := _with(H, 30.0, _with(T, 20.0, _with(DataEnums.Meter.MORALE, 10.0)))
	assert_eq(voice.observe(values, false, 0.1), &"morale_25")
	assert_eq(voice.observe(values, false, 21.0), &"thirst_25")
	assert_eq(voice.observe(values, false, 21.0), &"hunger_50")


func test_quiet_holds_a_line_and_the_first_values_only_settle() -> void:
	var voice := MeterVoice.new(_tuning())
	assert_eq(voice.observe(_with(T, 40.0), true, 0.1), &"", "cannot speak now")
	assert_eq(voice.observe(_with(T, 40.0), false, 0.1), &"thirst_50", "said once they can")
	var tuning := _tuning()
	tuning.settle_s = 1.0
	var joined := MeterVoice.new(tuning)
	assert_eq(joined.observe(_with(T, 40.0), false, 0.5), &"", "already low when first seen")
	assert_eq(joined.observe(_with(T, 40.0), false, 100.0), &"", "and never said for that")
	assert_eq(joined.observe(_with(T, 20.0), false, 0.1), &"thirst_25", "the next step down is said")


func test_variants_come_in_turn_and_never_twice_running() -> void:
	for pick_seed: int in [0, 7, -3, 123456789]:
		var last: int = -1
		var seen: Dictionary[int, bool] = {}
		for nth: int in 9:
			var index: int = MeterVoice.variant(pick_seed, nth, 3)
			assert_between(index, 0, 2)
			assert_ne(index, last, "seed %d, saying %d" % [pick_seed, nth])
			last = index
			seen[index] = true
		assert_eq(seen.size(), 3, "every variant is used")
		assert_eq(MeterVoice.variant(pick_seed, 4, 3), MeterVoice.variant(pick_seed, 4, 3), "the same on every peer")
	assert_eq(MeterVoice.variant(5, 0, 0), -1)
	var lines := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
	assert_ne(lines.line_for(&"heat_50", 11, 0).id, lines.line_for(&"heat_50", 11, 1).id)


func _shell() -> GameShell:
	NetManager.start_solo()
	WeatherManager.stop()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(90.0)
	return shell


func test_a_solo_player_says_the_line_over_their_own_head() -> void:
	var shell := _shell()
	var voices := shell.hud.meter_voices
	assert_not_null(voices)
	if voices == null:
		return
	var body := shell.session.body(1)
	await wait_process_frames(2)
	voices.tick(voices.tuning.settle_s + 0.1)
	assert_null(body.get_node_or_null(^"SpeechBubble"), "nothing to say with full meters")
	watch_signals(voices)
	body.meters.thirst = 45.0
	await wait_process_frames(3)
	assert_signal_emit_count(voices, "line_spoken", 1)
	var bubble := body.get_node_or_null(^"SpeechBubble") as SpeechBubble
	assert_not_null(bubble, "the line is over the player")
	if bubble == null:
		return
	var lines := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
	var expected := lines.line_for(&"thirst_50", voices.first_of(voices.lines, &"thirst_50", body), 0)
	assert_eq(bubble.text, expected.text_es, "Spanish first, the one the set starts at this run")
	assert_eq(bubble.show_s, voices.tuning.show_s)
	assert_eq(bubble.label.autowrap_mode, TextServer.AUTOWRAP_WORD_SMART, "a long line wraps")
	assert_eq(get_signal_parameters(voices, "line_spoken")[1], &"thirst_50")
	# Wobbling around the step, and a second meter inside the cooldown: nothing more.
	body.meters.thirst = 52.0
	await wait_process_frames(2)
	body.meters.thirst = 45.0
	body.meters.hunger = 40.0
	await wait_process_frames(3)
	assert_signal_emit_count(voices, "line_spoken", 1)
	# After the cooldown, with the first bubble gone, the held hunger line is said.
	bubble.free()
	voices.tick(voices.tuning.cooldown_s)
	assert_signal_emit_count(voices, "line_spoken", 2)
	assert_eq(get_signal_parameters(voices, "line_spoken")[1], &"hunger_50")


func test_no_line_under_a_screen_or_while_down() -> void:
	var shell := _shell()
	var voices := shell.hud.meter_voices
	var body := shell.session.body(1)
	await wait_process_frames(2)
	voices.tick(voices.tuning.settle_s + 0.1)
	watch_signals(voices)
	shell.hud.set_screen_shown(true)
	body.meters.morale = 40.0
	await wait_process_frames(3)
	assert_signal_emit_count(voices, "line_spoken", 0, "held under a screen")
	shell.hud.set_screen_shown(false)
	await wait_process_frames(3)
	assert_signal_emit_count(voices, "line_spoken", 1, "said once the screen is gone")
