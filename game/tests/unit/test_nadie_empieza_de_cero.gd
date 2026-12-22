extends GutTest
## nadie-empieza-de-cero: what people told a player in the runs before is the last thing they say again. A rotating
## list starts at a line that player has not heard, or at the one heard longest ago; of several ways to say
## one state, the one not heard plays; the profile keeps the lines, each once and up to a bound. With exactly
## 1 player, offline; every profile is a scratch file, wiped.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RAMON: StringName = &"ramon"
const RUN_SEED: int = 7

var settings_path: String = UserTmp.path("test_nadie_empieza_de_cero_settings.cfg")
var perfil_path: String = UserTmp.path("test_nadie_empieza_de_cero_perfil.cfg")


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path), perfil_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	return shell


# A body of its own that heard `lines` in the runs before, in that order.
func _listener(lines: Array[StringName]) -> PlayerBody:
	var body := PlayerBody.new()
	autofree(body)
	_heard(body, lines)
	return body


func _heard(body: PlayerBody, lines: Array[StringName]) -> void:
	var row := PackedInt32Array()
	for id: StringName in lines:
		row.append(YaDicho.key_of(id))
	body.heard_before = YaDicho.places(row)


func _line(id: StringName) -> DialogueLineData:
	var made := DialogueLineData.new()
	made.id = id
	return made


func _state(named: StringName, ids: Array[StringName], pick: DialogueStateData.Pick, conditions: Array[ConditionData] = [], priority: int = 0) -> DialogueStateData:
	var made := DialogueStateData.new()
	made.state = named
	made.pick = pick
	made.priority = priority
	made.conditions = conditions
	for id: StringName in ids:
		made.lines.append(_line(id))
	return made


func _talk(states: Array[DialogueStateData]) -> NpcTalk:
	var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", RAMON) as NpcData, GameState.content, RUN_SEED)
	talk.dialogue = DialogueData.new()
	talk.dialogue.states = states
	return talk


func _said(talk: NpcTalk, state: StringName, body: PlayerBody, times: int) -> Array[StringName]:
	var out: Array[StringName] = []
	for i: int in times:
		out.append_array(talk.state_lines(state, body.get_instance_id(), body))
	return out


# --- which line plays -------------------------------------------------------------------------------

func test_a_rotating_list_starts_at_what_the_player_has_not_heard() -> void:
	var talk := _talk([_state(NpcTalk.CHAT, [&"a", &"b", &"c", &"d"], DialogueStateData.Pick.CYCLE)])
	assert_eq(_said(talk, NpcTalk.CHAT, _listener([]), 5), [&"a", &"b", &"c", &"d", &"a"] as Array[StringName], "a first run hears the list as written")
	assert_eq(_said(talk, NpcTalk.CHAT, _listener([&"a", &"b"]), 5), [&"c", &"d", &"a", &"b", &"c"] as Array[StringName])
	assert_eq(_said(talk, NpcTalk.CHAT, _listener([&"c", &"a", &"d", &"b"]), 4), [&"c", &"a", &"d", &"b"] as Array[StringName], "all heard: the one heard longest ago")


func test_the_same_words_in_a_sequence_stay_in_order() -> void:
	var talk := _talk([_state(NpcTalk.GREET, [&"a", &"b", &"c"], DialogueStateData.Pick.SEQUENCE)])
	assert_eq(_said(talk, NpcTalk.GREET, _listener([&"a"]), 1), [&"a", &"b", &"c"] as Array[StringName])


func test_of_several_ways_to_say_it_the_one_not_heard_plays() -> void:
	var talk := _talk([
		_state(NpcTalk.GREET, [&"plain"], DialogueStateData.Pick.SEQUENCE),
		_state(NpcTalk.CHAT, [&"other"], DialogueStateData.Pick.SEQUENCE),
		_state(NpcTalk.GREET, [&"second", &"second_2"], DialogueStateData.Pick.SEQUENCE),
		_state(NpcTalk.GREET, [&"third"], DialogueStateData.Pick.SEQUENCE),
	])
	assert_eq(_said(talk, NpcTalk.GREET, _listener([]), 1), [&"plain"] as Array[StringName], "nothing heard: file order")
	assert_eq(_said(talk, NpcTalk.GREET, _listener([&"plain"]), 1), [&"second", &"second_2"] as Array[StringName])
	assert_eq(_said(talk, NpcTalk.GREET, _listener([&"plain", &"second"]), 1), [&"third"] as Array[StringName])
	assert_eq(_said(talk, NpcTalk.GREET, _listener([&"second", &"third", &"plain"]), 1), [&"second", &"second_2"] as Array[StringName], "all heard: longest ago")


func test_another_reason_to_speak_is_not_another_way_to_say_it() -> void:
	var seen := ConditionData.new()
	seen.kind = ConditionData.Kind.RETURNING
	seen.ref_id = RAMON
	var old := seen.duplicate() as ConditionData
	old.amount = 2.0
	var talk := _talk([
		_state(NpcTalk.GREET, [&"seen_a"], DialogueStateData.Pick.SEQUENCE, [seen], 1),
		_state(NpcTalk.GREET, [&"old"], DialogueStateData.Pick.SEQUENCE, [old], 1),
		_state(NpcTalk.GREET, [&"seen_b"], DialogueStateData.Pick.SEQUENCE, [seen], 1),
	])
	var body := _listener([&"seen_a"])
	body.known_by = {RAMON: 5}
	assert_eq(_said(talk, NpcTalk.GREET, body, 1), [&"seen_b"] as Array[StringName], "the same conditions, not heard")
	_heard(body, [&"seen_b", &"seen_a"])
	assert_eq(_said(talk, NpcTalk.GREET, body, 1), [&"seen_b"] as Array[StringName], "never the one that waits for something else")


func test_what_the_moment_asks_for_still_comes_first() -> void:
	var talk := _talk([
		_state(NpcTalk.GREET, [&"plain"], DialogueStateData.Pick.SEQUENCE),
		_state(NpcTalk.GREET, [&"news"], DialogueStateData.Pick.SEQUENCE, [], 5),
	])
	assert_eq(_said(talk, NpcTalk.GREET, _listener([&"news"]), 1), [&"news"] as Array[StringName], "a heard line of more weight beats an unheard one of less")


func test_two_players_each_start_by_their_own_past() -> void:
	var talk := _talk([_state(NpcTalk.CHAT, [&"a", &"b", &"c"], DialogueStateData.Pick.CYCLE)])
	var veteran := _listener([&"a", &"b"])
	var newcomer := _listener([])
	assert_eq(_said(talk, NpcTalk.CHAT, veteran, 1), [&"c"] as Array[StringName])
	assert_eq(_said(talk, NpcTalk.CHAT, newcomer, 1), [&"a"] as Array[StringName])
	assert_eq(_said(talk, NpcTalk.CHAT, veteran, 1), [&"a"] as Array[StringName])


# --- the profile ------------------------------------------------------------------------------------

func test_the_profile_keeps_each_line_once_and_the_last_heard_at_the_end() -> void:
	var perfil := Perfil.new(perfil_path)
	perfil.keep_heard(PackedStringArray(["a", "b", "", "c"]))
	perfil.keep_heard(PackedStringArray(["a"]))
	perfil.save()
	var kept := Perfil.load_from(perfil_path)
	assert_eq(kept.heard_lines, PackedStringArray(["b", "c", "a"]))
	assert_true(kept.read_lines.is_empty(), "the libreta's own list is another")
	var many := PackedStringArray()
	for i: int in YaDicho.MAX_LINES + 20:
		many.append("line_%d" % i)
	kept.keep_heard(many)
	assert_eq(kept.heard_lines.size(), YaDicho.MAX_LINES)
	assert_eq(kept.heard_lines[-1], "line_%d" % (YaDicho.MAX_LINES + 19))
	assert_eq(YaDicho.places(YaDicho.row(kept)).size(), YaDicho.MAX_LINES)


func test_no_two_lines_of_the_game_share_a_number() -> void:
	var seen: Dictionary[int, StringName] = {}
	for id: StringName in GameState.content.list_ids(&"dialogue"):
		for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", id) as DialogueData).states:
			for line: DialogueLineData in state.lines:
				var number: int = YaDicho.key_of(line.id)
				assert_gt(number, 0, String(line.id))
				if seen.has(number):
					assert_eq(seen[number], line.id, "one number, one line")
				seen[number] = line.id
	assert_gt(seen.size(), 1000)


# --- a run and the next one -------------------------------------------------------------------------

func test_ramon_goes_on_where_he_left_off_in_the_next_run() -> void:
	var shell := _shell()
	assert_true(shell.session.body(1).heard_before.is_empty(), "a first run has heard nothing")
	for id: StringName in [&"coast_cay", &"reef_traps"] as Array[StringName]:
		shell.travel.travel(id)
		await wait_process_frames(2)
	var npcs := NpcKeeper.of(shell.session)
	var ramon := npcs.body_of(RAMON)
	assert_not_null(ramon, "on the first reef")
	if ramon == null:
		return
	shell.session.body(1).global_position = ramon.global_position + Vector2(0.0, 8.0)
	var said: Array[StringName] = []
	npcs.heard.connect(func(_id: StringName, lines: Array[StringName], _first: bool) -> void: said.append_array(lines))
	for i: int in 3:
		ramon.interactable.use(shell.session.body(1))
		npcs.panel.close()
	assert_gt(said.size(), 0)
	LibretaKeeper.close(shell.session, RunSummary.new())
	var kept := Perfil.load_from(Perfil.path_beside(settings_path))
	for id: StringName in said:
		assert_true(kept.heard_lines.has(String(id)), "%s is kept" % id)
	shell.free()
	NetManager.leave()
	NetManager.start_solo()
	var body := _shell().session.body(1)
	assert_eq(body.heard_before.size(), kept.heard_lines.size(), "it comes along")
	var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", RAMON) as NpcData, GameState.content, RUN_SEED)
	assert_false(said.has(_said(talk, NpcTalk.CHAT, body, 1)[0]), "a line he has not told yet")


func test_five_runs_of_talk_with_ramon_do_not_repeat_before_the_list_is_through() -> void:
	var perfil := Perfil.new(perfil_path)
	var states: Array[DialogueStateData] = (GameState.content.get_entry(&"dialogue", &"ramon_talk") as DialogueData).states
	var pool: int = 0
	for state: DialogueStateData in states:
		if state.state == NpcTalk.CHAT and state.conditions.is_empty():
			pool = state.lines.size()
	assert_gt(pool, 3)
	var told: Array[StringName] = []
	while told.size() + 2 <= pool:
		var body := _listener([])
		body.heard_before = YaDicho.places(YaDicho.row(perfil))
		var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", RAMON) as NpcData, GameState.content, RUN_SEED)
		var now: Array[StringName] = []
		for i: int in 2:
			now.append_array(talk.state_lines(NpcTalk.CHAT, body.get_instance_id()))
		for id: StringName in now:
			assert_false(told.has(id), "%s was told in another run" % id)
			perfil.keep_heard(PackedStringArray([String(id)]))
		told.append_array(now)
