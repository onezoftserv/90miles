extends GutTest
## a-grito-limpio (npcs-dialogue "A shout in other words"), with exactly 1 player, offline: every shout of
## the people ashore has more than one way, as long as the plain one and short enough for its window; a
## player reads a new one in each run; a shout of several lines goes on in the way it started; a quarrel
## that is over starts another one; and a companion's hungry call is not the same first one every run.

const PIECE: StringName = &"balseros_camp"
const CAMP: StringName = &"otros_balseros"
const MOTOR: StringName = &"los_del_motor"
const EUSEBIO: StringName = &"eusebio"
const PAPO: StringName = &"papo"
const TILE: float = 16.0
const MAX_ROWS: int = 3
## Who shouts ashore. The first two speak like an office, on purpose.
const OFFICE: Array[StringName] = [&"fefa", &"garrido"]
const STREET: Array[StringName] = [&"eusebio", &"lancheros", &"lancheros_del_fardo", &"los_del_motor", &"otros_balseros", &"yoyo"]
const QUARREL: StringName = &"pelea"
const HAIL: StringName = &"call_hail"
## Heard once in many runs: two ways are enough.
const RARE: Array[StringName] = [&"call_storm", &"call_thieves", &"call_robbed", &"call_morning", &"call_rain"]

var rig: PeopleRig
var shell: GameShell


func before_each() -> void:
	rig = PeopleRig.new(self, "test_a_grito_limpio")
	rig.before()


func after_each() -> void:
	SetPieceSites.hold_off()
	rig.after()


func _talk(id: StringName) -> NpcTalk:
	return NpcTalk.create(GameState.content.get_entry(&"npcs", id) as NpcData, GameState.content)


func _open() -> NpcKeeper:
	shell = rig.shell()
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	return NpcKeeper.of(shell.session)


func _end_run() -> void:
	RecuerdosKeeper.of(shell.session).close_run(RunSummary.new())
	shell.free()
	shell = null


# The id of line `index` of what `who` shouts for `named` on this screen now.
func _shout(keeper: NpcKeeper, who: StringName, named: StringName, index: int = 0) -> String:
	var line := keeper.gritos.line(shell.session, keeper.talk_of(who), named, index)
	return String(line.id) if line != null else ""


func test_every_shout_ashore_has_other_ways() -> void:
	var seen: Dictionary[String, bool] = {}
	var shouts: int = 0
	for who: StringName in OFFICE + STREET:
		var talk := _talk(who)
		var named: Dictionary[StringName, bool] = {}
		for state: DialogueStateData in talk.dialogue.states:
			if String(state.state).begins_with("call_") or state.state == QUARREL:
				named[state.state] = true
		for each: StringName in named:
			shouts += 1
			var ways := talk.ways(each)
			assert_gte(ways.size(), 2 if RARE.has(each) else 3, "%s %s" % [who, each])
			for way: DialogueStateData in ways:
				assert_eq(way.lines.size(), ways[0].lines.size(), "%s %s: as many lines" % [who, each])
				assert_eq(way.pick, ways[0].pick)
				for line: DialogueLineData in way.lines:
					assert_eq(line.speaker_id, who)
					for text: String in [line.text_es, line.text_en]:
						assert_ne(text, "", String(line.id))
						assert_false(seen.has(text), "%s twice" % text)
						seen[text] = true
						assert_lte(CallWindows.rows(text).size(), MAX_ROWS, "%s: %s" % [line.id, text])
					for textbook: String in PeopleRig.TEXTBOOK if STREET.has(who) else [] as Array[String]:
						assert_false((" %s " % line.text_es).to_lower().contains(textbook), "%s says%s" % [line.id, textbook])
	# gente-con-memoria: and the balseros' friends, and what the motor people say as a squad lands and leaves.
	# la-ultima-lectura: Eusebio's on a later day and in a squall too.
	# un-si-es-un-si: and both crews' over an empty bag.
	assert_eq(shouts, 38, "read every one of them")


func test_solo_another_way_in_each_run_and_then_the_one_read_longest_ago() -> void:
	var read: Array[String] = []
	for run: int in 4:
		read.append(_shout(_open(), CAMP, HAIL))
		_end_run()
	assert_eq(read, ["otros_balseros_call_hail_1", "otros_balseros_call_hail_b_1", "otros_balseros_call_hail_c_1",
		"otros_balseros_call_hail_1"] as Array[String])


func test_solo_the_camp_hails_in_other_words_the_next_time() -> void:
	SetPieceSites.pin(PIECE, true)
	var heard: Array[String] = []
	for run: int in 2:
		var keeper := _open()
		keeper.balseros.set_physics_process(false)
		await rig.go_to(shell, 2)
		var body := shell.session.body(1)
		body.set_physics_process(false)
		WeatherManager.sky.start_at(120.0)
		WeatherManager.stop()
		body.global_position = keeper.body_of(CAMP).global_position + Vector2(TILE, 0.0)
		keeper.balseros.step(0.1)
		heard.append(String(keeper.last_call))
		_end_run()
	assert_eq(heard, ["otros_balseros_call_hail_1", "otros_balseros_call_hail_b_1"] as Array[String])


func test_solo_a_shout_nobody_reads_is_kept_for_later() -> void:
	var keeper := _open()
	shell.session.body(1).left_island = true
	for time: int in 2:
		assert_eq(_shout(keeper, CAMP, HAIL), "otros_balseros_call_hail_1", "at sea there is no window to read")
	shell.session.body(1).left_island = false
	assert_eq(_shout(keeper, CAMP, HAIL), "otros_balseros_call_hail_1")
	assert_eq(_shout(keeper, CAMP, HAIL), "otros_balseros_call_hail_b_1")


func test_solo_two_warnings_belong_together() -> void:
	for tag: String in ["", "b_", "c_"]:
		var keeper := _open()
		for warning: int in 2:
			assert_eq(_shout(keeper, EUSEBIO, &"call_tell", warning), "eusebio_call_tell_%s%d" % [tag, warning + 1])
		_end_run()


func test_solo_a_quarrel_that_is_over_starts_another() -> void:
	var keeper := _open()
	var said: Array[String] = []
	var expected: Array[String] = []
	for tag: String in ["", "b_", "c_"]:
		for turn: int in 7:
			expected.append("los_del_motor_pelea_%s%d" % [tag, turn + 1])
	for turn: int in expected.size():
		said.append(_shout(keeper, MOTOR, QUARREL, turn))
	assert_eq(said, expected)


func test_solo_a_companion_is_not_hungry_in_the_same_words_every_run() -> void:
	var read: Array[String] = []
	for run: int in 4:
		read.append(_shout(_open(), PAPO, CompanionKeeper.HUNGRY))
		_end_run()
	assert_eq(read, ["papo_hungry_1", "papo_hungry_2", "papo_hungry_3", "papo_hungry_4"] as Array[String])


func test_with_no_profile_the_words_are_the_plain_ones() -> void:
	var gritos := Gritos.new()
	assert_eq(gritos.line(null, _talk(EUSEBIO), &"call_tell", 0).id, &"eusebio_call_tell_1")
	assert_eq(gritos.line(null, _talk(EUSEBIO), &"call_tell", 1).id, &"eusebio_call_tell_2")
	assert_eq(gritos.line(null, _talk(PAPO), CompanionKeeper.HUNGRY, 2).id, &"papo_hungry_3", "lines that take turns still do")
	assert_null(gritos.line(null, _talk(EUSEBIO), &"no_such_state", 0))
