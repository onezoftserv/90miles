extends GutTest
## una-mata-no-es-el-sol (survival-meters "A burn is said") with exactly 1 player, offline, through the
## real shell: a night touch of guao is said as a plant's burn and never as the sun's, a noon's burn as the
## sun's, and with sábila in the bag either names the sábila.

const SUNBURN := DataEnums.Status.SUNBURN
const GUAO: StringName = &"guao"

var rig: PeopleRig = PeopleRig.new(self, "test_una_mata_no_es_el_sol_solo")
var body: PlayerBody = null
var voices: MeterVoices = null


func before_each() -> void:
	rig.before()


func after_each() -> void:
	rig.after()


func _ashore() -> void:
	var shell := rig.shell(7)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	body = shell.session.body(1)
	body.set_physics_process(false)
	voices = shell.hud.meter_voices
	voices.set_process(false)
	voices.held = false
	voices.tick(voices.tuning.settle_s + 0.1)
	watch_signals(voices)


# The key said on this frame, or "".
func _said() -> StringName:
	var bubble := body.get_node_or_null(^"SpeechBubble")
	if bubble != null:
		bubble.free()
	var before: int = get_signal_emit_count(voices, "line_spoken")
	voices.tick(0.1)
	if get_signal_emit_count(voices, "line_spoken") == before:
		return &""
	return get_signal_parameters(voices, "line_spoken")[1]


func _touch_guao() -> void:
	var guao := GameState.content.get_entry(&"items", GUAO) as ItemData
	for effect: EffectData in guao.pickup_effects:
		EffectApplier.apply(effect, body, null)
	assert_true(body.meters.has_status(SUNBURN), "it burns")


func test_solo_a_plant_burns_in_its_own_words() -> void:
	_ashore()
	_touch_guao()
	assert_eq(_said(), MeterVoices.SAP_KEY)
	assert_eq(_said(), &"", "once")
	body.meters.set_status(SUNBURN, false)
	assert_eq(_said(), &"")
	body.meters.set_status(SUNBURN, true)
	assert_almost_eq(body.meters.burn_left_s, body.meters.tuning.sunburn_s, 1.0, "a day of sun burn")
	assert_eq(_said(), MeterVoices.BURNT_KEY, "the sun's, in the sun's")
	body.meters.set_status(SUNBURN, false)
	_said()
	body.inventory.add(&"aloe", 1)
	_touch_guao()
	assert_eq(_said(), &"cure_aloe")


func test_solo_an_old_sun_burn_is_not_blamed_on_a_plant_when_the_run_goes_on() -> void:
	_ashore()
	body.meters.set_status(SUNBURN, true)
	assert_eq(_said(), MeterVoices.BURNT_KEY)
	body.meters.burn_left_s = body.meters.tuning.sunburn_s * 0.3
	# The run taken up again has a new HUD, and it has said nothing yet.
	voices = MeterVoices.new()
	voices.set_process(false)
	add_child_autofree(voices)
	voices.bind(CoopSession.of(body))
	voices.held = false
	watch_signals(voices)
	voices.tick(voices.tuning.settle_s + 0.1)
	for _tick: int in 5:
		assert_eq(_said(), &"", "it was said when it began")
	body.meters.set_status(SUNBURN, false)
	_said()
	_touch_guao()
	assert_eq(_said(), MeterVoices.SAP_KEY)


func test_the_plant_s_words_never_blame_the_sun_nor_name_the_plant() -> void:
	_ashore()
	var said: int = 0
	for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", MeterVoices.CONTENT_ID) as DialogueData).states:
		if state.state != MeterVoices.SAP_KEY:
			continue
		for line: DialogueLineData in state.lines:
			said += 1
			assert_string_contains(line.text_es, "mata")
			assert_string_contains(line.text_en.to_lower(), "plant")
			for text: String in [line.text_es, line.text_en]:
				assert_false(text.to_lower().contains("sombra") or text.to_lower().contains("shade"), text)
				assert_false(text.to_lower().contains(String(GUAO)), "nobody has named it yet: %s" % text)
	assert_eq(said, 4)
