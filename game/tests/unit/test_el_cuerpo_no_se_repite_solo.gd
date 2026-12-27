extends GutTest
## el-cuerpo-no-se-repite (ui-shell "Spoken meter lines") with exactly 1 player, offline (no hosting, no port, no
## second peer), through the real shell: what a body says of its heat, thirst and tiredness goes on, in the next
## run, where the last one left it; a run left for later goes on too; and a burn or a wound that comes back is
## said in other words.

const S := DataEnums.Status
const CONTENT: StringName = MeterVoices.CONTENT_ID
## What nearly every run says once or more, and the fewest ways it has.
const EVERY_RUN: Dictionary[StringName, int] = {&"heat_50": 14, &"heat_25": 14, &"energy_50": 14, &"energy_25": 12,
	&"thirst_50": 10, &"burnt": 8, &"sunstroke": 8, &"swim_first": 6, &"bleeding": 5, &"stung": 5, &"winded": 5}
const LONGEST: int = 85

var rig: PeopleRig
var shell: GameShell
var voices: MeterVoices
var body: PlayerBody
var said: Array[StringName] = []


func before_each() -> void:
	rig = PeopleRig.new(self, "test_el_cuerpo_no_se_repite_solo")
	rig.before()
	said = []


func after_each() -> void:
	if RunSave.enabled:
		RunSave.new(Perfil.path_beside(rig.settings_path)).forget()
		RunSave.enabled = false
	rig.after()


func _start(run_seed: int = 7) -> void:
	shell = rig.shell(run_seed)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_true(shell.session.multiplayer.get_peers().is_empty(), "no second peer")
	_listen()


func _listen() -> void:
	body = shell.session.body(CoopSession.HOST_ID)
	body.set_physics_process(false)
	voices = shell.hud.meter_voices
	voices.set_process(false)
	voices.held = false
	voices.tick(voices.tuning.settle_s + 0.1)
	voices.line_spoken.connect(func(_peer: int, _key: StringName, line: StringName) -> void: said.append(line))


# The line said on a frame, "" for none.
func _said() -> StringName:
	var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME))
	if bubble != null:
		bubble.free()
	said = []
	voices.tick(0.1)
	return said[0] if not said.is_empty() else &""


# The line for thirst at half, `times` times: it is drunk away between one and the next.
func _thirsty(times: int) -> Array[StringName]:
	var out: Array[StringName] = []
	for time: int in times:
		body.meters.thirst = 100.0
		voices.tick(voices.tuning.repeat_s + 1.0)
		body.meters.thirst = 45.0
		out.append(_said())
	return out


func _end_run() -> void:
	RecuerdosKeeper.of(shell.session).close_run(RunSummary.new())
	shell.free()
	shell = null


func _ids(key: StringName, from: int, count: int) -> Array[StringName]:
	var out: Array[StringName] = []
	for nth: int in count:
		out.append(DeathLines.from_catalog(GameState.content, CONTENT).line_for(key, from, nth).id)
	return out


func test_solo_the_next_run_goes_on_where_this_one_stopped() -> void:
	_start(7)
	assert_eq(_thirsty(4), _ids(&"thirst_50", 0, 4), "the first run, in the order they are written")
	_end_run()
	_start(8)
	assert_eq(_thirsty(4), _ids(&"thirst_50", 4, 4), "the next one goes on, whatever its seed")
	_end_run()
	_start(8)
	assert_eq(_thirsty(4), _ids(&"thirst_50", 8, 4), "and comes round to the first when all were said")


func test_solo_a_run_left_for_later_goes_on() -> void:
	RunSave.enabled = true
	_start()
	assert_eq(_thirsty(2), _ids(&"thirst_50", 0, 2))
	assert_true(RunSaveKeeper.of(shell.session).leave(), "left for later")
	shell.back_to_title()
	await wait_process_frames(2)
	assert_true(shell.go_on_solo(), "and gone on with")
	await wait_process_frames(4)
	_listen()
	assert_eq(_thirsty(2), _ids(&"thirst_50", 2, 2))


func test_solo_a_run_given_up_was_read_all_the_same() -> void:
	_start(7)
	assert_eq(_thirsty(2), _ids(&"thirst_50", 0, 2))
	shell.hud.pause_menu.abandon_confirmed.emit()
	await wait_process_frames(2)
	shell.start_solo()
	await wait_process_frames(2)
	_listen()
	assert_eq(_thirsty(2), _ids(&"thirst_50", 2, 2), "the next one does not start over")
	assert_eq(Perfil.load_from(Perfil.path_beside(rig.settings_path)).runs, 0, "and the run given up does not count")


func test_solo_a_new_run_over_the_kept_one_goes_on_too() -> void:
	RunSave.enabled = true
	_start()
	assert_eq(_thirsty(3), _ids(&"thirst_50", 0, 3))
	assert_true(RunSaveKeeper.of(shell.session).leave(), "left for later")
	var kept := Perfil.load_from(Perfil.path_beside(rig.settings_path))
	assert_eq(_start_of(kept, &"thirst_50"), 3, "whatever is played next, a party's run too, goes on from there")
	shell.back_to_title()
	await wait_process_frames(2)
	shell.start_solo()
	await wait_process_frames(2)
	_listen()
	assert_eq(_thirsty(2), _ids(&"thirst_50", 3, 2), "and another begun over it")


# A crash leaves the run in its file and nothing in the profile; a new run begun at once takes its place.
func test_solo_a_new_run_over_one_cut_short_goes_on_too() -> void:
	RunSave.enabled = true
	_start()
	assert_eq(_thirsty(3), _ids(&"thirst_50", 0, 3))
	assert_true(RunSaveKeeper.of(shell.session).save(), "as it is every few seconds")
	assert_eq(_start_of(Perfil.load_from(Perfil.path_beside(rig.settings_path)), &"thirst_50"), 0, "the profile knows nothing of it")
	shell.back_to_title()
	await wait_process_frames(2)
	shell.start_solo()
	await wait_process_frames(2)
	_listen()
	assert_eq(_thirsty(2), _ids(&"thirst_50", 3, 2))


# A run says about four lines of a set in a row, so it starts where the four that follow are the least read: a guest
# in a friend's run reads from the second line on, and alone the next day goes on after the fifth.
func test_a_set_starts_where_the_lines_that_follow_were_not_read() -> void:
	var lines := DeathLines.from_catalog(GameState.content, CONTENT)
	var most: int = lines.count(&"heat_50")
	var once: int = lines.count(&"swim_first")
	var perfil := Perfil.new()
	assert_eq(_start_of(perfil, &"heat_50"), 0, "a new profile reads them as they are written")
	perfil.keep_heard(PackedStringArray(_ids(&"heat_50", 1, 4)))
	assert_eq(_start_of(perfil, &"heat_50"), 5, "after a night as a guest")
	perfil.keep_heard(PackedStringArray(_ids(&"heat_50", 5, most - 5)))
	assert_eq(_start_of(perfil, &"heat_50"), 0)
	for run: int in 2 * once:
		assert_eq(_start_of(perfil, &"swim_first"), run % once, "one said once a run goes through them all, run %d" % run)
		perfil.keep_heard(PackedStringArray(_ids(&"swim_first", run, 1)))


func _start_of(perfil: Perfil, key: StringName) -> int:
	var turns := VoiceTurns.next(CONTENT, VoiceTurns.place_in(perfil), GameState.content)
	return VoiceTurns.start_of(turns, CONTENT, CONTENT, key, GameState.content)


func test_each_player_has_a_count_of_their_own() -> void:
	var state: Dictionary = {}
	var turn := func(slot: int, key: StringName) -> int: return VoiceTurns.turn(state, slot, CONTENT, CONTENT, key, GameState.content)
	assert_eq([turn.call(0, &"burnt"), turn.call(0, &"burnt"), turn.call(0, &"stung"), turn.call(3, &"burnt"), turn.call(3, &"burnt")], [0, 1, 0, 0, 1])
	assert_eq((CoopSession.checked_world_state(state)[VoiceTurns.COUNTS_KEY] as PackedByteArray), state[VoiceTurns.COUNTS_KEY], "a joiner takes them")
	VoiceTurns.forget(state, 0, CONTENT, GameState.content)
	assert_eq([turn.call(0, &"burnt"), turn.call(3, &"burnt")], [0, 3], "whoever takes the place of one who left starts anew, and their friend steps over what they said (la-tropa-entera)")
	assert_eq([turn.call(9, &"burnt"), turn.call(-1, &"burnt"), turn.call(0, &"no_such_set")], [0, 0, 0])
	var unspoken: Dictionary = {}
	VoiceTurns.forget(unspoken, 0, CONTENT, GameState.content)
	assert_eq(unspoken, {}, "with nothing said there is nothing to forget, nor to tell a joiner")
	for wrong: Variant in [null, "2", 3]:
		state[VoiceTurns.COUNTS_KEY] = wrong
		assert_eq(turn.call(1, &"burnt"), 0, str(wrong))


# The host's memory chooses for the party, so a set only a friend speaks from has to move on too.
func test_what_a_friend_says_is_read_here() -> void:
	_start()
	shell.session._add_player(2)
	var friend := shell.session.body(2)
	assert_not_null(friend)
	friend.set_physics_process(false)
	voices.tick(voices.tuning.settle_s + 0.1)
	friend.meters.set_status(S.SUNBURN, true)
	said = []
	voices.tick(0.1)
	assert_eq(said, _ids(&"burnt", VoiceTurns.apart(friend.look_slot, voices.lines.count(&"burnt")), 1))
	var bubble := friend.get_node(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	bubble._process(SpeechBubble.read_s(bubble.text))
	assert_true(RecuerdosKeeper.of(shell.session).heard().has(String(said[0])), "kept with what this player read")
	var slot: int = friend.look_slot
	shell.session._add_player(3)
	var newcomer := shell.session.body(3)
	newcomer.set_physics_process(false)
	newcomer.look_slot = slot
	voices.tick(0.1)
	friend.free()
	voices.tick(0.1)
	assert_eq(VoiceTurns.turn(shell.session.world_state, slot, CONTENT, CONTENT, &"burnt", GameState.content), 1, "somebody else in that place keeps the count")
	newcomer.free()
	voices.tick(0.1)
	assert_eq(VoiceTurns.turn(shell.session.world_state, slot, CONTENT, CONTENT, &"burnt", GameState.content), 0, "whoever comes in their place starts anew")


# A wound says one line a time, and its second time in a run was word for word the first.
func test_solo_what_comes_back_is_said_in_other_words() -> void:
	_start()
	body.inventory.add(&"aloe", 1)
	var lines: Array[StringName] = []
	for time: int in 3:
		body.meters.set_status(S.BLEEDING, true)
		lines.append(_said())
		body.meters.set_status(S.BLEEDING, false)
		_said()
	assert_eq(lines, _ids(&"cure_aloe", 0, 3))
	body.inventory.remove_id(&"aloe", 1)
	lines = []
	for time: int in 3:
		body.meters.set_status(S.SUNBURN, true)
		lines.append(_said())
		body.meters.set_status(S.SUNBURN, false)
		_said()
	assert_eq(lines, _ids(&"burnt", 0, 3))


func test_solo_a_background_with_its_own_voice_goes_on_too() -> void:
	var perfil := Perfil.new()
	var voice: StringName = VoiceTurns.dialogues(CONTENT, GameState.content)[1]
	var own := DeathLines.from_catalog(GameState.content, voice)
	perfil.keep_heard([String(own.line_for(&"heat_50", 0, 0).id)])
	var turns := VoiceTurns.next(CONTENT, VoiceTurns.place_in(perfil), GameState.content)
	assert_eq(VoiceTurns.start_of(turns, CONTENT, voice, &"heat_50", GameState.content), 1, "his own slogans")
	assert_eq(VoiceTurns.start_of(turns, CONTENT, CONTENT, &"heat_50", GameState.content), 0, "not everybody's")


func test_solo_a_run_with_no_word_from_a_host_starts_at_its_seed() -> void:
	_start(7)
	var own := DeathLines.from_catalog(GameState.content, CONTENT)
	assert_eq(voices.first_of(voices.lines, &"thirst_50", body), 0)
	for wrong: Variant in [null, "2", 3, PackedByteArray()]:
		shell.session.world_state[VoiceTurns.STATE_KEY] = wrong
		assert_eq(voices.first_of(voices.lines, &"thirst_50", body), 7, str(wrong))
	shell.session.world_state[VoiceTurns.STATE_KEY] = PackedByteArray([255])
	assert_not_null(own.line_for(&"thirst_50", voices.first_of(voices.lines, &"thirst_50", body), 0), "any number is a line")


func test_what_every_run_says_has_many_ways() -> void:
	var lines := DeathLines.from_catalog(GameState.content, CONTENT)
	for key: StringName in EVERY_RUN:
		assert_gte(lines.count(key), EVERY_RUN[key], String(key))
	var data := GameState.content.get_entry(&"dialogue", CONTENT) as DialogueData
	var ids: Dictionary[StringName, bool] = {}
	var texts: Dictionary[String, bool] = {}
	for state: DialogueStateData in data.states:
		if not String(state.state).ends_with("_hint"):
			assert_gte(state.lines.size(), 3, "%s: three ways or more" % state.state)
		for line: DialogueLineData in state.lines:
			assert_false(ids.has(line.id), "%s: one id a line" % line.id)
			ids[line.id] = true
			for text: String in [line.text_es, line.text_en]:
				assert_false(text.is_empty() or texts.has(text), "%s: %s" % [line.id, text])
				texts[text] = true
			if not String(state.state).ends_with("_hint"):
				assert_lte(line.text_es.length(), LONGEST, String(line.id))
			for word: String in PeopleRig.TEXTBOOK:
				assert_false((" %s " % line.text_es.to_lower()).contains(word), "%s: %s" % [line.id, word])


# A heat line is advice: it names the roof or the water, and a cure's line names the cure.
func test_the_new_ways_still_say_what_to_do() -> void:
	var lines := DeathLines.from_catalog(GameState.content, CONTENT)
	var names: Dictionary[StringName, String] = {
		&"heat_50": "(techo|agua|chapuzón|remojarme|sombrero)", &"heat_25": "(techo|agua|sombra)", &"burnt": "(sábila|techo)",
		&"sunstroke": "(techo)", &"poisoned": "(noni)", &"bleeding": "(sábila)", &"stung": "(sábila)",
		&"cure_aloe": "(sábila)", &"cure_noni": "(noni)", &"bleeding_in_water": "(sábila)", &"thirst_0": "(sed|seca)",
		&"hunger_0": "(hambre|barriga)",
	}
	for key: StringName in names:
		var named := RegEx.create_from_string("(?i)" + names[key])
		for nth: int in lines.count(key):
			var line := lines.line_for(key, 0, nth)
			assert_not_null(named.search(line.text_es), "%s: %s" % [line.id, line.text_es])


# lo-que-no-cupo: a friend's line that found no room on this screen was not read here, so it may still come.
func test_a_friends_line_nobody_could_read_does_not_count_as_heard() -> void:
	_start()
	var papo := CoopSession.PLAYER_SCENE.instantiate() as PlayerBody
	papo.name = "2"
	shell.session.players.add_child(papo)
	papo.set_physics_process(false)
	shell.session._bodies[2] = papo
	voices.tick(voices.tuning.settle_s + 0.1)
	await wait_process_frames(2)
	for hidden: bool in [true, false]:
		var at: Vector2 = shell.hud.meters.panel_rect().get_center() if hidden else shell.hud.world_to_hud(body.get_global_transform_with_canvas().origin)
		papo.global_position += at - shell.hud.world_to_hud(papo.get_global_transform_with_canvas().origin)
		said = []
		papo.meters.thirst = 100.0
		voices.tick(voices.tuning.repeat_s + 1.0)
		papo.meters.thirst = 45.0
		voices.tick(0.1)
		assert_eq(said.size(), 1, "Papo is thirsty")
		var bubble := papo.get_node(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
		assert_eq(bubble.tucked, hidden)
		assert_false(RecuerdosKeeper.of(shell.session).heard().has(String(said[0])), "not at the first picture")
		bubble._process(SpeechBubble.read_s(bubble.text) * 0.7)
		assert_eq(RecuerdosKeeper.of(shell.session).heard().has(String(said[0])), not hidden)
		bubble.free()


# que-cuadre: what this screen has yet to show, read from the voices themselves.
func test_what_waits_for_a_window_has_yet_to_be_said() -> void:
	_start()
	_said()
	assert_false(shell.session.yet_to_say.call(body), "nothing to say")
	voices.held = true
	body.meters.thirst = 45.0
	voices.tick(0.1)
	assert_true(shell.session.yet_to_say.call(body), "it waits for the window")
	voices.held = false
	assert_ne(_said(), &"")
	assert_true(shell.session.yet_to_say.call(body), "and while it is read")
	body.get_node(NodePath(CoopSession.BUBBLE_NAME)).free()
	voices.tick(0.1)
	assert_false(shell.session.yet_to_say.call(body), "said")
