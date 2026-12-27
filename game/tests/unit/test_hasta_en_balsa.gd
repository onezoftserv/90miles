extends GutTest
## hasta-en-balsa: what the people of a run say holds where they say it. Ramón closes a talk with the favours of
## the island he stands on; under Garrido's eye he still minds the red tide; Caridad knows a Maestro she has met;
## the señora has her stories for whoever comes back; Marisol refuses a swim as a swim. With exactly 1 player,
## offline, no port. The old man aboard a raft is in test_tomas_solo.gd, the pill in test_alfredo_solo.gd.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const RAMON: StringName = &"ramon"
const GARRIDO: StringName = &"garrido"
const CARIDAD: StringName = &"caridad"
const SENORA: StringName = &"senora_del_cayo"
const MARISOL: StringName = &"marisol"
const TRAP: StringName = &"ramon_la_nasa"
const TRAPS: StringName = &"ramon_las_nasas"
const HIS_REEF: int = 3

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_hasta_en_balsa")
	rig.before()


func after_each() -> void:
	rig.after()


func _npc(id: StringName) -> NpcData:
	return GameState.content.get_entry(&"npcs", id) as NpcData


func _player() -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	body.player_input.enabled = false
	PeopleRig.empty_hands(body)
	return body


func _dialogue(id: StringName) -> DialogueData:
	return GameState.content.get_entry(&"dialogue", _npc(id).dialogue_id) as DialogueData


# --- ramon ---------------------------------------------------------------------------------------------

func test_solo_ramon_closes_with_no_favour_of_another_island() -> void:
	var body := _player()
	var talk := NpcTalk.create(_npc(RAMON), GameState.content, 5)
	talk.set_done(TRAP, true)
	talk.set_done(TRAPS, true)
	talk.talk(1, true, body)
	var there: Array = talk.talk(1, false, body)["lines"]
	assert_string_starts_with(String(there[-1]), "ramon_las_nasas_after_", "on the reef of the traps, the traps and their boat")
	talk.set_not_here([TRAPS] as Array[StringName])
	for at: int in 4:
		var here: Array = talk.talk(1, false, body)["lines"]
		assert_string_starts_with(String(here[-1]), "ramon_la_nasa_after_", "elsewhere what holds on any cay")


func test_the_last_island_lays_no_traps() -> void:
	assert_true(FavourLays.laid_elsewhere(_npc(RAMON), null).has(TRAPS), "so on the last island the traps are another island's")


func test_solo_under_garridos_eye_he_still_minds_the_red_tide() -> void:
	var data := InspectorData.of(GARRIDO)
	var run_seed: int = -1
	for at: int in range(1, 200):
		if data.turns_up(at, GARRIDO):
			run_seed = at
			break
	assert_gt(run_seed, 0)
	var shell: GameShell = rig.shell(run_seed)
	await rig.go_to(shell, HIS_REEF)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_true(NpcKeeper.of(shell.session).inspectors.watching(RAMON))
	shell.session.run_record.set_flag(MareaRoja.FLAG)
	PeopleRig.talk(shell, RAMON)
	shell.session.body(1).inventory.add(&"driftwood", 2)
	var heard: Array[StringName] = PeopleRig.talk(shell, RAMON)
	assert_true(heard.has(&"ramon_watched_ramon_la_nasa_done_2_roja"), "not one bite of it here: %s" % [heard])
	assert_false(heard.has(&"ramon_watched_ramon_la_nasa_done_2"), "and never 'eat it before he looks'")


# --- caridad, the señora, marisol ------------------------------------------------------------------------

func test_solo_caridad_knows_a_maestro_she_has_met() -> void:
	var talk := NpcTalk.create(_npc(CARIDAD), GameState.content, 5)
	var body := _player()
	body.background_id = &"maestro"
	assert_eq(talk.state_lines(NpcTalk.GREET, 1, body)[0], &"caridad_greet_maestro_1", "a colleague, met for the first time")
	body.known_by = {CARIDAD: 1}
	var again: StringName = talk.state_lines(NpcTalk.GREET, 1, body)[0]
	assert_true(String(again).begins_with("caridad_greet_") and not String(again).begins_with("caridad_greet_maestro"), "she does not introduce herself twice: %s" % again)
	assert_ne(again, &"caridad_greet_1")


func test_solo_the_senora_has_her_stories_for_whoever_comes_back() -> void:
	var greets: int = 0
	for state: DialogueStateData in _dialogue(SENORA).states:
		if not (state.state in [&"greet", &"noticias"]):
			continue
		greets += 1
		assert_eq(state.choices.size(), 3, "%s ends with the three stories" % state.lines[-1].id)
	assert_gt(greets, 3, "a first meeting, the old acquaintance's and the news")
	var talk := NpcTalk.create(_npc(SENORA), GameState.content, 5)
	var body := _player()
	body.known_by = {SENORA: 1}
	var line: StringName = talk.state_lines(NpcTalk.GREET, 1, body)[-1]
	assert_true(String(line).contains("otra_vez"), "%s" % line)
	assert_eq(NpcChoices.offered(talk, line, body).size(), 3, "sold to an old acquaintance as to a stranger")


func test_marisol_refuses_a_swim_as_a_swim() -> void:
	var swim := GameState.content.get_entry(&"routes", &"binoculars_swim") as RouteData
	assert_false(CompanionKeeper.may_ride(_npc(MARISOL).companion, swim, 1, CompanionState.starting(_npc(MARISOL))))
	var own: DialogueStateData = null
	for state: DialogueStateData in _dialogue(MARISOL).states:
		if state.state == &"refuse_binoculars_swim":
			own = state
	assert_not_null(own, "what she says to a swim")
	if own == null:
		return
	for line: DialogueLineData in own.lines:
		assert_string_contains(line.text_es, "balsa")
		assert_false(line.text_es.to_lower().contains("montarme"), "nobody asked her to climb on anything")
