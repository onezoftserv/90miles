extends GutTest
## lo-que-te-cura (survival-meters "A wound is said") with exactly 1 player, offline, through the real
## shell: bleeding, a sting, poison and sunstroke are said once an island as they start, with what cures
## them; with the cure in the bag the line names it, each time; and every line set has its words, naming
## things that really cure.

const S := DataEnums.Status

var rig: PeopleRig = PeopleRig.new(self, "test_lo_que_te_cura_solo")
var body: PlayerBody = null
var voices: MeterVoices = null
var shell_session: CoopSession = null


func before_each() -> void:
	rig.before()


func after_each() -> void:
	rig.after()


func _ashore() -> void:
	var shell := rig.shell(7)
	shell_session = shell.session
	body = shell_session.body(1)
	body.set_physics_process(false)
	for i: int in body.inventory.slots.size():
		body.inventory.take_whole(i)
	voices = shell.hud.meter_voices
	voices.set_process(false)
	voices.held = false
	voices.tick(voices.tuning.settle_s + 0.1)
	_hush()
	watch_signals(voices)


func _hush() -> void:
	var bubble := body.get_node_or_null(^"SpeechBubble")
	if bubble != null:
		bubble.free()


# The key said on this frame, or "".
func _said() -> StringName:
	_hush()
	var before: int = get_signal_emit_count(voices, "line_spoken")
	voices.tick(0.1)
	if get_signal_emit_count(voices, "line_spoken") == before:
		return &""
	return get_signal_parameters(voices, "line_spoken")[1]


func test_solo_each_wound_is_said_once_an_island() -> void:
	_ashore()
	for row: Array in [[S.BLEEDING, &"bleeding"], [S.STUNG, &"stung"], [S.POISON, &"poisoned"]]:
		body.meters.set_status(row[0], true)
		assert_eq(_said(), row[1])
		assert_eq(_said(), &"", "the same wound says nothing more")
		body.meters.set_status(row[0], false)
		assert_eq(_said(), &"")
		body.meters.set_status(row[0], true)
		assert_eq(_said(), &"", "a second one on the same island is no news")
		body.meters.set_status(row[0], false)
		_said()
	body.meters.sunstroke = true
	assert_eq(_said(), MeterVoices.SUNSTROKE_KEY)


func test_solo_with_the_cure_in_the_bag_it_is_named_every_time() -> void:
	_ashore()
	body.inventory.add(&"aloe", 1)
	for time: int in 2:
		body.meters.set_status(S.BLEEDING, true)
		assert_eq(_said(), &"cure_aloe")
		body.meters.set_status(S.BLEEDING, false)
		_said()
	body.meters.set_status(S.POISON, true)
	assert_eq(_said(), &"poisoned", "aloe does nothing for poison")
	body.meters.set_status(S.POISON, false)
	_said()
	body.inventory.add(&"noni", 1)
	body.meters.set_status(S.POISON, true)
	assert_eq(_said(), &"", "a noni nobody has named is not given away")
	body.meters.set_status(S.POISON, false)
	_said()
	assert_true(IdentifyKeeper.of(shell_session).identify(&"noni"))
	body.meters.set_status(S.POISON, true)
	assert_eq(_said(), &"cure_noni")


func test_every_wound_and_cure_has_words_and_the_cures_cure() -> void:
	_ashore()
	for key: StringName in MeterVoices.WOUND_KEYS.keys() + MeterVoices.CURE_KEYS.values():
		assert_gt(voices.lines.count(key), 1, String(key))
	for id: StringName in MeterVoices.CURE_KEYS:
		body.inventory.add(id, 1)
		IdentifyKeeper.of(shell_session).identify(id)
	for status: DataEnums.Status in [S.BLEEDING, S.SUNBURN, S.STUNG]:
		assert_eq(MeterVoices.cure_key(body, status), &"cure_aloe")
	assert_eq(MeterVoices.cure_key(body, S.POISON), &"cure_noni")
