extends GutTest
## otra-planilla (guardacostas-stealth "A capture told in other words") with exactly 1 player, offline (no
## hosting, no port, no second peer), through the real shell: the first capture sounds as it always did; the
## next one of the run, and the first of the next run, say each part in words that player has not heard, until
## all were said; and the other words never change what a capture does, or what decides it.

const SCENES: Array[StringName] = [&"beat_la_captura", &"beat_captura_us"]
const SANDBAR: StringName = &"sandbar"
const COAST: StringName = &"coast_cay"
## Said to somebody he has never met, or for one thing the run did (Marisol, the dinghy, Caridad's letter).
const ONCE: Array[String] = ["captura_chalupa_no_singular", "captura_chalupa_open_singular", "captura_marisol_open",
	"captura_open_1", "captura_open_plural_1", "captura_trato_pagado_singular", "captura_trato_sobre"]

var rig: PeopleRig
var shell: GameShell
var keeper: CaptureScene
var lines: Array[StringName] = []


func before_each() -> void:
	rig = PeopleRig.new(self, "test_otra_planilla_solo")
	rig.before()
	lines = []


func after_each() -> void:
	if RunSave.enabled:
		RunSave.new(Perfil.path_beside(rig.settings_path)).forget()
		RunSave.enabled = false
	rig.after()


func _start() -> void:
	shell = rig.shell()
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_true(shell.session.multiplayer.get_peers().is_empty(), "no second peer")
	_listen()


func _listen() -> void:
	keeper = CaptureScene.of(shell.session)
	keeper.line_changed.connect(func() -> void: lines.append(keeper.current_line_id))


# The line of `said` that begins with `part` and the way it came in, "" with none.
func _way(said: Array[StringName], part: String) -> String:
	for id: StringName in said:
		if String(id).begins_with(part):
			return String(id)
	return ""


# A soldier's capture of the lone player, brought by smoke, played to its end: the ids of its lines.
func _captured() -> Array[StringName]:
	lines = []
	var body := shell.session.body(CoopSession.HOST_ID)
	CaptureRules.capture(body, body, (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol)
	keeper._brought_by = &"smoke"
	keeper.on_captured(body, null)
	await wait_process_frames(2)
	assert_true(keeper.playing, "the scene plays")
	for i: int in 40:
		if not keeper.playing:
			break
		keeper.skip()
	await wait_process_frames(3)
	return lines.duplicate()


func _end_run() -> void:
	RecuerdosKeeper.of(shell.session).close_run(RunSummary.new())
	shell.free()
	shell = null


# The ways each part of `scene` can be told: its entries by state, priority and conditions, in the file's order.
func _parts(scene: DialogueData) -> Dictionary[String, Array]:
	var out: Dictionary[String, Array] = {}
	for entry: DialogueStateData in scene.states:
		var ids := PackedStringArray()
		for condition: ConditionData in entry.conditions:
			ids.append(str(condition.get_instance_id()))
		var key: String = "%s %d %s" % [entry.state, entry.priority, ",".join(ids)]
		if not out.has(key):
			out[key] = []
		out[key].append(entry)
	return out


# gente-con-memoria: from the second island, so there is a cay before to be sent back to.
func _start_on_the_coast() -> void:
	_start()
	await _go_to_the_coast()


func _go_to_the_coast() -> void:
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	shell.session.run_record.clear_flag(&"ya_hay_acta")


func test_solo_each_capture_of_a_run_and_the_next_runs_first_are_told_in_other_words() -> void:
	await _start_on_the_coast()
	var first := await _captured()
	assert_eq(first, [&"captura_open_1", &"captura_open_2", &"captura_act_singular_acta", &"captura_found_smoke",
		&"captura_return_singular", &"captura_return_acta", &"captura_puerto"] as Array[StringName], "the first one as it always was")
	assert_eq(shell.island.layout.id, SANDBAR)
	var second := await _captured()
	assert_eq(second[0], &"captura_open_again", "caught again: he says so")
	assert_true(second.has(&"captura_act_singular_b_acta"), "another report: %s" % [second])
	assert_true(second.has(&"captura_found_smoke_b"))
	var third := await _captured()
	assert_eq(third[0], &"captura_open_again_b", "and the third time, in other words")
	assert_true(third.has(&"captura_act_singular_c_acta"))
	assert_true(third.has(&"captura_found_smoke_c"))
	assert_true(second.has(&"captura_aqui_singular") and third.has(&"captura_aqui_singular_b"), "twice on one island: %s %s" % [second, third])
	_end_run()
	# The next run: Rodríguez knows the face, and nothing of what he reads out is what was read last.
	await _start_on_the_coast()
	var next := await _captured()
	assert_eq(next[0], &"captura_open_otra_vez_singular", "he knows them from the run before")
	assert_true(next.has(&"captura_act_singular_acta"), "every way of the report was heard: the one heard longest ago")
	assert_true(next.has(&"captura_found_smoke"))
	assert_true(next.has(&"captura_return_singular_b"), "sent back in words not heard yet: %s" % [next])
	assert_true(next.has(&"captura_return_b_acta"))
	_end_run()
	await _start_on_the_coast()
	var last := await _captured()
	assert_eq(last[0], &"captura_open_otra_vez_singular_b")
	assert_true(last.has(&"captura_act_singular_b_acta"))
	assert_true(last.has(&"captura_return_singular_d"), "a third way of being sent back: %s" % [last])


# A run left for later and gone on with remembers what its captures said.
func test_solo_a_capture_after_a_pause_is_told_in_other_words() -> void:
	RunSave.enabled = true
	_start()
	var first := await _captured()
	assert_eq(_way(first, "captura_act_"), "captura_act_singular_acta")
	assert_true(RunSaveKeeper.of(shell.session).leave(), "left for later")
	shell.back_to_title()
	await wait_process_frames(2)
	assert_true(shell.go_on_solo(), "and gone on with")
	await wait_process_frames(4)
	_listen()
	var second := await _captured()
	assert_eq(second[0], &"captura_open_again")
	assert_eq(_way(second, "captura_act_"), "captura_act_singular_b_acta", "%s" % [second])
	assert_eq(_way(second, "captura_found_"), "captura_found_smoke_b")


# However many times: the report, how they were found and being left there never come twice running.
func test_solo_eight_captures_on_one_island_never_repeat_the_one_before() -> void:
	_start()
	var before: Array[StringName] = await _captured()
	for time: int in 7:
		var now := await _captured()
		for part: String in ["captura_open_", "captura_act_", "captura_found_", "captura_aqui_"]:
			assert_ne(_way(now, part), "", "capture %d says it" % (time + 2))
			assert_ne(_way(now, part), _way(before, part), "capture %d" % (time + 2))
		before = now


# The car is at the bottom of the sea: the next capture of the run has nothing to say about it.
func test_solo_the_car_is_sunk_once() -> void:
	await _start_on_the_coast()
	var record := shell.session.run_record
	record.set_flag(&"almendron_a_bordo")
	var sunk := await _captured()
	assert_ne(_way(sunk, "captura_car_"), "", "caught with the car: %s" % [sunk])
	assert_true(record.has_flag(&"almendron_hundido"))
	await _go_to_the_coast()
	var raft := await _captured()
	assert_eq(_way(raft, "captura_car_"), "", "on a raft: %s" % [raft])
	assert_eq(_way(raft, "captura_return_"), "captura_return_singular_b", "sent back in words the car's capture did not use")


func test_the_other_words_change_nothing_a_capture_does() -> void:
	for id: StringName in SCENES:
		var scene := GameState.content.get_entry(&"dialogue", id) as DialogueData
		var parts := _parts(scene)
		for key: String in parts:
			var plain := parts[key][0] as DialogueStateData
			assert_false(_is_other(plain), "%s %s: the plain way comes first" % [id, key])
			for way: DialogueStateData in parts[key]:
				assert_eq(way.next_state, plain.next_state, "%s %s leads to the same part" % [id, key])
				assert_eq(way.on_enter_effects, plain.on_enter_effects, "%s %s does the same" % [id, key])


# What a returning player meets in every run has at least two ways; the act and being sent back, three.
func test_every_part_a_returning_player_meets_has_another_way() -> void:
	var once: Array[String] = []
	for id: StringName in SCENES:
		var parts := _parts(GameState.content.get_entry(&"dialogue", id) as DialogueData)
		for key: String in parts:
			if (parts[key][0] as DialogueStateData).lines.is_empty():
				continue
			if parts[key].size() == 1:
				once.append(String(((parts[key][0] as DialogueStateData).lines[0]).id))
			if key.begins_with("act ") or key.begins_with("found_"):
				assert_eq(parts[key].size(), 3, "%s %s has three ways" % [id, key])
	once.sort()
	assert_eq(once, ONCE)


# One player or several: whichever the party, every way says something, and says the same number of things.
func test_every_way_speaks_to_one_player_and_to_several() -> void:
	for id: StringName in SCENES:
		var parts := _parts(GameState.content.get_entry(&"dialogue", id) as DialogueData)
		for key: String in parts:
			if (parts[key][0] as DialogueStateData).lines.is_empty():
				continue
			for size: int in [1, 4]:
				var counts: Array[int] = []
				for way: DialogueStateData in parts[key]:
					counts.append(_said_to(way, size))
				assert_gt(counts.min(), 0, "%s %s speaks to %d: %s" % [id, key, size, counts])


func test_every_new_line_fits_the_panel_in_both_languages() -> void:
	for id: StringName in SCENES:
		for entry: DialogueStateData in (GameState.content.get_entry(&"dialogue", id) as DialogueData).states:
			for line: DialogueLineData in entry.lines:
				for text: String in [line.text_es, line.text_en]:
					assert_false(text.is_empty(), "%s in both languages" % line.id)
					assert_lte(ScenePanel.wrap_count(text), ScenePanel.MAX_LINES, "%s fits: %s" % [line.id, text])


# How many of `way`'s lines a party of `size` hears, by its lines' party-size conditions.
func _said_to(way: DialogueStateData, size: int) -> int:
	var count: int = 0
	for line: DialogueLineData in way.lines:
		var heard: bool = true
		for condition: ConditionData in line.conditions:
			if condition.kind == ConditionData.Kind.PLAYERS_AT_LEAST:
				heard = heard and ((size >= int(condition.amount)) != condition.negate)
		if heard:
			count += 1
	return count


func _is_other(entry: DialogueStateData) -> bool:
	var id: String = String(entry.lines[0].id).trim_suffix("_acta") if not entry.lines.is_empty() else ""
	return id.ends_with("_b") or id.ends_with("_c") or id.ends_with("_d")
