extends GutTest
## a-dos-pantallas: what the diary of a screen keeps, and two games that keep to the same frame.

const PORT: int = 25991

var _now_s: float = 0.0


func _recorder() -> ScreenRecorder:
	var made := ScreenRecorder.new()
	made.clock = func() -> float: return _now_s
	made.island = func() -> int: return 2
	return made


func _label(words: String, of: Node, called: String = "Line") -> Label:
	var label := Label.new()
	label.name = called
	label.text = words
	of.add_child(label)
	return label


func before_each() -> void:
	_now_s = 10.0


func test_a_text_is_written_once_while_it_stays_whatever_its_number_says() -> void:
	var box: Node = add_child_autofree(Node.new())
	var line: Label = _label("Arma la balsa: 0/3 sogas", box)
	var diary := _recorder()
	diary.look(box)
	_now_s = 14.0
	line.text = "Arma la balsa: 1/3 sogas"
	diary.look(box)
	assert_eq(diary.rows.size(), 1, "the same words with another number")
	assert_eq(diary.rows[0]["text"], "Arma la balsa: 0/3 sogas")
	assert_almost_eq(float(diary.rows[0]["stays"]), 4.0, 0.001, "how long it has stayed")
	line.text = "Lleva to' pa' la balsa"
	diary.look(box)
	assert_eq(diary.rows.size(), 2, "other words")
	assert_eq(diary.rows[1]["island"], 2)


func test_a_text_cut_for_a_moment_is_the_same_and_later_it_is_another() -> void:
	var box: Node = add_child_autofree(Node.new())
	var line: Label = _label("Ya viene la turbonada", box)
	var diary := _recorder()
	diary.look(box)
	line.visible = false
	_now_s = 12.0
	diary.look(box)
	line.visible = true
	_now_s = 13.0
	diary.look(box)
	assert_eq(diary.rows.size(), 1, "back in three seconds")
	line.visible = false
	diary.look(box)
	line.visible = true
	_now_s = 60.0
	diary.look(box)
	assert_eq(diary.rows.size(), 2, "said again a minute later")


func test_what_cannot_be_seen_or_is_only_a_number_is_left_out() -> void:
	var box: Node = add_child_autofree(Node.new())
	_label("oculto", box, "Hidden").visible = false
	_label("casi no se ve", box, "Faint").modulate.a = 0.1
	var bars := Node.new()
	bars.name = "Bars"
	box.add_child(bars)
	_label("Sed", bars)
	_label("Esto sí", box, "Shown")
	var diary := _recorder()
	diary.look(box)
	assert_eq(diary.rows.map(func(row: Dictionary) -> String: return row["text"]), ["Esto sí"])


func test_two_games_keep_to_the_same_frame_and_hear_each_other() -> void:
	var host := InStep.hosted(PORT)
	var guest := InStep.joined(PORT)
	var far: Array[int] = [0]
	var other := Thread.new()
	other.start(func() -> void:
		for i: int in 40:
			if i == 5:
				guest.say({"do": "wave"})
			guest.step({"n": i}))
	for i: int in 40:
		if i % 10 == 0:
			OS.delay_msec(5)
		assert_true(host.step({"n": i * 2}), "frame %d" % i)
		far[0] = maxi(far[0], host.frame - host.theirs)
	other.wait_to_finish()
	assert_lte(far[0], InStep.LEAD, "never farther ahead than that")
	assert_eq(host.inbox.size(), 1)
	assert_eq(host.inbox[0].get("do", ""), "wave")
	host.hang_up()
	assert_false(host.step({}), "nobody is held by a game that is over")
	guest.hang_up()


# --- what every screen shows -------------------------------------------------------------------------

# `text` without what somebody in it says or wrote.
func _told(text: String) -> String:
	return RegEx.create_from_string("«[^»]*»|\"[^\"]*\"").sub(text, "", true)


# Whoever stands on the other beach reads it too: it is not them who took the cans.
func test_what_came_of_a_set_piece_says_you_to_nobody() -> void:
	var you := RegEx.create_from_string("(?i)(?<!\\p{L})(te|tú|tu|tus|ti|contigo|you|your|yours|you're|you've)(?!\\p{L})")
	var read: int = 0
	for id: StringName in GameState.content.list_ids(&"set_pieces"):
		for choice: ChoiceData in (GameState.content.get_entry(&"set_pieces", id) as SetPieceData).choices:
			for text: String in [choice.outcome_es, choice.outcome_en]:
				read += int(not text.is_empty())
				assert_null(you.search(_told(text)), "%s: %s" % [id, text])
	assert_gt(read, 30, "the outcomes were read")


# One friend missing is no "los que faltan", and under a friend's name nobody is told that the chicken was them.
func test_an_ending_and_a_death_speak_of_whoever_it_was() -> void:
	for id: StringName in GameState.content.list_ids(&"dialogue"):
		if not String(id).begins_with("ending_"):
			continue
		for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", id) as DialogueData).states:
			for line: DialogueLineData in state.lines:
				assert_false(line.text_es.contains("los que faltan"), "%s: %s" % [line.id, line.text_es])
				assert_false(line.text_en.contains("the ones who are missing"), "%s: %s" % [line.id, line.text_en])
	var deaths := DeathLines.from_catalog(GameState.content, &"death_one_liners")
	for line: DialogueLineData in deaths.pool(&"raid_crab"):
		assert_null(RegEx.create_from_string("(?i)(?<!\\p{L})(tú|you)(?!\\p{L})").search(line.text_es + " " + line.text_en), line.text_es)


func test_who_had_died_before_the_guard_came_was_sent_nowhere() -> void:
	var shown := RunSummary.new()
	shown.ending_id = DataEnums.Ending.DEVUELTO
	shown.entries = [{"peer": 1, "dead": false}, {"peer": 2, "dead": true}] as Array[Dictionary]
	assert_eq(SummaryScreen.heading_for(shown, 1), SummaryScreen.RETURNED_HEADING)
	assert_eq(SummaryScreen.heading_for(shown, 2), SummaryScreen.ENDED_HEADING)
	shown.entries = [{"peer": 1, "dead": false}] as Array[Dictionary]
	assert_eq(SummaryScreen.heading_for(shown, 1), SummaryScreen.RETURNED_HEADING, "alone, as ever")
