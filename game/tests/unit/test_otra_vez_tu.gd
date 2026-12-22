extends GutTest
## otra-vez-tu: everybody a player can meet again greets the face they know, in more than one way, and the
## way not heard yet comes first; whoever sells, charges or needs something still says so to an old face; a
## companion asks to come along in words of their own each time. With exactly 1 player, offline.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const RUN_SEED: int = 7
const TALK: String = "%s_talk"
## Who greets by the night's capture, not by a talk.
const NO_TALK: Array[StringName] = [&"rodriguez"]
## Words of the rule an old face must still be told, in every one of the greetings.
const STILL_SAID: Dictionary[StringName, String] = {
	&"yoyo": "tres piezas;sol toque el agua;batería",
	&"garrido": "angosta;en la mano;lancha",
	&"eusebio": "detallito;lancha;mano",
	&"otros_balseros": "cambia",
	&"senora_del_cayo": "gua;cuento",
	&"yunior": "gorra azul",
	&"rosita": "sogas;casa",
	&"fefa": "bombillo",
}


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	NetManager.leave()


func _dialogue(id: StringName) -> DialogueData:
	return GameState.content.get_entry(&"dialogue", StringName(TALK % id)) as DialogueData


func _knows(state: DialogueStateData) -> bool:
	return state.conditions.any(func(each: ConditionData) -> bool: return each.kind == ConditionData.Kind.RETURNING)


func _people() -> Array[StringName]:
	var found: Array[StringName] = []
	for id: StringName in GameState.content.list_ids(&"npcs"):
		if Conocidos.remembers(id) and not NO_TALK.has(id):
			found.append(id)
	return found


func _listener(id: StringName, runs: int, perfil: Perfil) -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	if runs > 0:
		body.known_by = {id: runs}
	body.heard_before = YaDicho.places(YaDicho.row(perfil))
	return body


func test_a_lone_player_meets_nobody_who_forgets_a_face() -> void:
	assert_eq(_people().size(), 25)
	for id: StringName in _people():
		var ways: int = 0
		for state: DialogueStateData in _dialogue(id).states:
			if state.state == NpcTalk.GREET and _knows(state):
				ways += 1
		assert_gte(ways, 2, "%s has more than one way to greet a face they know" % id)


func test_run_after_run_the_greeting_changes() -> void:
	for id: StringName in _people():
		var perfil := Perfil.new(UserTmp.path("test_otra_vez_tu.cfg"))
		var said: Array[String] = []
		for run: int in 4:
			var body := _listener(id, run, perfil)
			var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", id) as NpcData, GameState.content, RUN_SEED)
			var lines: Array[StringName] = talk.state_lines(NpcTalk.GREET, body.get_instance_id(), body)
			assert_gt(lines.size(), 0, "%s, run %d" % [id, run + 1])
			for line: StringName in lines:
				perfil.keep_heard(PackedStringArray([String(line)]))
			if run > 0:
				assert_ne(String(lines[0]), said[-1], "%s opens run %d with other words than the last" % [id, run + 1])
			said.append(String(lines[0]))
		assert_gte(said.size(), 4)


func test_the_rule_of_the_place_is_still_said_to_an_old_face() -> void:
	for id: StringName in STILL_SAID:
		for state: DialogueStateData in _dialogue(id).states:
			if state.state != NpcTalk.GREET or not _knows(state):
				continue
			var told: String = " ".join(PackedStringArray(state.lines.map(func(line: DialogueLineData) -> String: return line.text_es)))
			for word: String in STILL_SAID[id].split(";"):
				assert_true(told.contains(word), "%s, '%s': '%s'" % [id, word, told])


func test_a_companion_asks_in_other_words_the_next_run() -> void:
	var asked: int = 0
	for id: StringName in _people():
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		if npc.companion == null or id == &"ramon":
			continue
		asked += 1
		var perfil := Perfil.new(UserTmp.path("test_otra_vez_tu.cfg"))
		var talk := NpcTalk.create(npc, GameState.content, RUN_SEED)
		var first: StringName = talk.state_lines(CompanionKeeper.JOIN, _listener(id, 0, perfil).get_instance_id())[0]
		perfil.keep_heard(PackedStringArray([String(first)]))
		var second: StringName = talk.state_lines(CompanionKeeper.JOIN, _listener(id, 1, perfil).get_instance_id())[0]
		assert_ne(second, first, String(id))
		assert_eq(talk.entry_of(second).choices, talk.entry_of(first).choices, "%s: the same answers to give" % id)
	assert_eq(asked, 9)
