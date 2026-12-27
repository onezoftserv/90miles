extends GutTest
## la-ultima-lectura (npcs-dialogue "The most heard lines take turns", "The blue raft in his own words each time",
## "Rain is caught in a tarp", "Met in the hurricane, he says his name", "The swim of the crew is not all she has to
## say", "A quarrel comes in rounds"), with exactly 1 player, offline (no hosting, no port, no second peer): what is
## heard in every run is said in more than one way, and nobody says what is not so.

const PAPO: StringName = &"papo"
const MARISOL: StringName = &"marisol"
const CHINO: StringName = &"el_chino"
const TANIA: StringName = &"tania"
const RAMON: StringName = &"ramon"
const MOTOR_PEOPLE: StringName = &"los_del_motor"
const BOAT: StringName = &"patrol_boat"
const FAVOUR: StringName = &"turista_el_coco_done"
const MATES: Array[StringName] = [&"papo", &"dayana", &"el_chino", &"alfredo", &"marisol", &"tania", &"tomas", &"yusnavy", &"yunior", &"ramon"]
const TILE: float = 16.0
## A round of the quarrel: three pairs and a last word.
const ROUND: int = 7

var rig: PeopleRig
var shell: GameShell
var body: PlayerBody
var keeper: NpcKeeper


func before_each() -> void:
	rig = PeopleRig.new(self, "test_la_ultima_lectura_gente_solo")
	rig.before()


func after_each() -> void:
	SetPieceSites.hold_off()
	rig.after()


func _open() -> void:
	shell = rig.shell()
	body = shell.session.body(1)
	keeper = NpcKeeper.of(shell.session)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_true(shell.session.multiplayer.get_peers().is_empty(), "no second peer")


func _states(file: StringName, named: StringName) -> Array[DialogueStateData]:
	var found: Array[DialogueStateData] = []
	for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", file) as DialogueData).states:
		if state.state == named:
			found.append(state)
	return found


func _of_mate(id: StringName, named: StringName) -> DialogueStateData:
	return _states(StringName("%s_talk" % id), named)[0]


func _slot(id: StringName, named: StringName, slot: StringName) -> Array[DialogueLineData]:
	return _of_mate(id, named).lines.filter(func(line: DialogueLineData) -> bool: return line.slot == slot)


func _new_talk(id: StringName) -> NpcTalk:
	return NpcTalk.create(GameState.content.get_entry(&"npcs", id) as NpcData, GameState.content)


func _with(id: StringName) -> CompanionKeeper.Member:
	keeper.talk_of(id)
	keeper.companions._join(id, body.global_position + Vector2(TILE, 0.0))
	return keeper.companions.members[id]


func _talk(id: StringName) -> Array[StringName]:
	var mate := keeper.companions.body_of(id)
	body.held_slot = -1
	body.global_position = mate.global_position + Vector2(8.0, 0.0)
	keeper.last_heard = []
	mate.interactable.use(body)
	var heard: Array[StringName] = keeper.last_heard.duplicate()
	keeper.panel.close()
	return heard


# The lone player hands companion `id` a cooked fish that leaves it hungry; what it answers.
func _bite(member: CompanionKeeper.Member) -> StringName:
	member.state.hunger = 1.0
	var mate := keeper.companions.body_of(member.npc.id)
	PeopleRig.hold(body, &"fish_cooked")
	body.global_position = mate.global_position + Vector2(8.0, 0.0)
	mate.interactable.use(body)
	keeper.panel.close()
	return keeper.last_heard[0] if not keeper.last_heard.is_empty() else &""


func _boat(squad: PatrolRoute.Squad = PatrolRoute.Squad.NONE) -> Creature:
	var boat := shell.session.spawn_creature(GameState.content.get_entry(&"creatures", BOAT) as CreatureData, Vector2(8.0, 8.0))
	boat.set_physics_process(false)
	boat.state_id = PatrolRoute.State.LAP
	boat.squad_state = squad
	(boat.get_node(^"PatrolLook") as PatrolLook).set_process(false)
	return boat


# --- what is heard in every run -----------------------------------------------------------------------

func test_what_every_run_brings_up_has_another_way() -> void:
	for id: StringName in MATES:
		for named: StringName in [CompanionKeeper.FED_POCO, CompanionKeeper.GUARD_ASHORE]:
			var state := _of_mate(id, named)
			assert_eq(state.pick, DialogueStateData.Pick.CYCLE, "%s: %s by turns" % [id, named])
			assert_gte(state.lines.size(), 3 if named == CompanionKeeper.FED_POCO and id in [PAPO, MARISOL] else 2, "%s: %s" % [id, named])
		assert_gte(_slot(id, SeaTalkKeeper.SEA, SeaTalkKeeper.CUTTER).size(), 3, "%s: the cutter" % id)
		assert_gte(_slot(id, SeaTalkKeeper.SEA, SeaTalkKeeper.SQUALL).size(), 2, "%s: the squall" % id)


func test_solo_two_bites_in_a_row_are_not_answered_alike() -> void:
	_open()
	for id: StringName in [PAPO, MARISOL, CHINO] as Array[StringName]:
		var member := _with(id)
		var heard: Dictionary[StringName, bool] = {}
		for _bites: int in 3:
			var said: StringName = _bite(member)
			assert_true(String(said).begins_with("%s_fed_poco_" % id), "%s" % said)
			heard[said] = true
		assert_eq(heard.size(), 3, "%s: %s" % [id, heard.keys()])


func test_solo_the_next_landing_of_the_guard_is_whispered_in_other_words() -> void:
	_open()
	_with(PAPO)
	keeper.talk_of(PAPO).mark_met(body.get_instance_id())
	var boat := _boat(PatrolRoute.Squad.ASHORE)
	assert_eq(_talk(PAPO), [&"papo_guardia_en_tierra_1"] as Array[StringName])
	boat.squad_state = PatrolRoute.Squad.NONE
	keeper.companions._physics_process(0.1)
	boat.squad_state = PatrolRoute.Squad.ROWING_IN
	assert_eq(_talk(PAPO), [&"papo_guardia_en_tierra_2"] as Array[StringName])


func test_solo_a_favour_is_named_and_told_in_two_ways_aboard_too() -> void:
	_open()
	shell.session.run_record.set_flag(FAVOUR)
	var key: int = body.get_instance_id()
	for id: StringName in MATES:
		shell.session.run_record.set_flag(StringName("companion_%s_alive" % id))
		body.heard_before = {}
		var first := _new_talk(id).fresh_news(key, body)
		assert_eq(first.slot, &"favor", String(id))
		body.heard_before = {YaDicho.key_of(first.id): 1}
		var second := _new_talk(id).fresh_news(key, body)
		assert_eq(second.slot, &"favor", String(id))
		assert_ne(second.id, first.id, "%s has another way in the next run" % id)
	for id: StringName in [&"ramon_noticias_favor", &"alfredo_noticias_favor"] as Array[StringName]:
		var line := _new_talk(StringName(String(id).trim_suffix("_noticias_favor"))).line(id)
		assert_string_contains(line.text_es.to_lower(), "favor", "half an hour later: what did I do?")
		assert_string_contains(line.text_en.to_lower(), "favor")


func test_solo_ramon_asks_for_the_blue_raft_in_other_words_each_time() -> void:
	_open()
	var key: int = body.get_instance_id()
	var last: Array[StringName] = []
	body.known_by = {RAMON: 1}
	last.append(_new_talk(RAMON).state_lines(NpcTalk.GREET, key, body).back())
	shell.session.run_record.set_flag(&"ramon_junto_al_bote")
	last.append(_new_talk(RAMON).state_lines(NpcTalk.GREET, key, body).back())
	assert_eq(_new_talk(RAMON).state_lines(NpcTalk.GREET, key, body)[0], &"ramon_greet_bote_1", "by his boat")
	shell.session.run_record.flags.erase(&"ramon_junto_al_bote")
	body.known_by = {RAMON: 3}
	last.append(_new_talk(RAMON).state_lines(NpcTalk.GREET, key, body).back())
	assert_eq(last, [&"ramon_greet_otra_vez_3", &"ramon_greet_bote_otra_vez_2", &"ramon_greet_de_siempre_3"] as Array[StringName])
	for id: StringName in last:
		assert_string_contains(_new_talk(RAMON).line(id).text_es, "balsa azul", String(id))


func test_nobody_answers_the_rain_with_a_jug() -> void:
	var catcher := GameState.content.get_entry(&"recipes", &"rain_catcher") as RecipeData
	assert_true(catcher.inputs.has(&"tarp"), "what catches rain is a tarp")
	assert_false(catcher.inputs.has(&"plastic_jug"))
	var tarps: int = 0
	for id: StringName in GameState.content.list_ids(&"dialogue"):
		for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", id) as DialogueData).states:
			if state.state != NpcTalk.NEWS:
				continue
			for line: DialogueLineData in state.lines:
				if line.slot != &"turbonada":
					continue
				assert_false(line.text_es.to_lower().contains("pomo"), line.text_es)
				assert_false(line.text_en.to_lower().contains("jug"), line.text_en)
				assert_eq(line.text_es.to_lower().contains("lona"), line.text_en.to_lower().contains("tarp"), "%s: the same in both" % line.id)
				tarps += 1 if line.text_es.to_lower().contains("lona") else 0
	assert_gt(tarps, 15, "and most of them say what does")


func test_solo_whoever_never_mended_his_trap_is_taught_the_salt() -> void:
	_open()
	body.known_by = {RAMON: 1}
	var said: Array[StringName] = _new_talk(RAMON).state_lines(&"ramon_la_nasa_done", body.get_instance_id(), body)
	assert_eq(said[0], &"ramon_la_nasa_done_b_1")
	for id: StringName in said:
		var line := _new_talk(RAMON).line(id)
		assert_false(line.text_es.contains("ya te l") or line.text_es.contains("ya te sabes"), "met is not mended: %s" % line.text_es)
		assert_false(line.text_en.contains("already") or line.text_en.contains("by now"), line.text_en)
	assert_string_contains(_new_talk(RAMON).line(said.back()).text_es, "en su propia sal")


func test_solo_met_in_the_hurricane_papo_says_who_he_is() -> void:
	_open()
	var key: int = body.get_instance_id()
	body.climate.weather_id = &"huracan"
	var hello: Array[StringName] = _new_talk(PAPO).state_lines(NpcTalk.GREET, key, body)
	assert_eq(hello, [&"papo_greet_ciclon_1", &"papo_greet_ciclon_2"] as Array[StringName], "a stranger: the shout and his name")
	assert_string_starts_with(_new_talk(PAPO).line(&"papo_greet_ciclon_2").text_es, "Papo, mecánico.")
	assert_eq(_new_talk(PAPO).with_news(hello, key, body), hello)
	body.known_by = {PAPO: 1}
	assert_eq(_new_talk(PAPO).state_lines(NpcTalk.GREET, key, body), [&"papo_greet_ciclon_1"] as Array[StringName], "a friend: the shout")


func test_the_notebook_does_not_take_yunior_aboard() -> void:
	for line: DialogueLineData in _states(&"yunior_libreta", NpcKeeper.LIBRETA_STATE)[0].lines:
		assert_false(line.text_es.contains("cuando él grita"), "he may have stayed on his cay: %s" % line.text_es)


func test_solo_el_chino_gives_advice_and_not_an_order_for_now() -> void:
	var line := _new_talk(CHINO).line(&"el_chino_chat_2")
	assert_string_starts_with(line.text_es, "Cuando venga la lancha")
	assert_string_starts_with(line.text_en, "When the patrol boat comes")


func test_solo_tania_has_more_to_say_than_the_swim_of_the_crew() -> void:
	_open()
	_with(TANIA)
	keeper.talk_of(TANIA).mark_met(body.get_instance_id())
	shell.session.run_record.set_flag(FAVOUR)
	_boat().state_id = PatrolRoute.State.ANCHORED
	assert_eq(_talk(TANIA)[0], &"tania_noticias_favor", "her news come first")
	var swims: Dictionary[StringName, bool] = {}
	for _talks: int in 3:
		var heard := _talk(TANIA)
		assert_eq(heard.size(), 2, "a word of the boat, and her small talk: %s" % [heard])
		assert_true(String(heard[0]).begins_with("tania_forecast_anchored_"), String(heard[0]))
		assert_true(String(heard[1]).begins_with("tania_chat_"), String(heard[1]))
		swims[heard[0]] = true
	assert_eq(swims.size(), 3, "in three ways")


# --- the quarrel over the motor --------------------------------------------------------------------------

# The camp of the three with the motor, stepped by hand: the quarrel alone, the lone player beside it.
func _quarrel() -> Array:
	_open()
	await rig.go_to(shell, 3)
	var npc := (load("res://scenes/npc/npc.tscn") as PackedScene).instantiate() as NpcBody
	npc.data = GameState.content.get_entry(&"npcs", MOTOR_PEOPLE) as NpcData
	shell.session.add_child(npc)
	npc.global_position = body.global_position + Vector2(TILE, 0.0)
	return [BalserosKeeper.Camp.new(), npc]


# `seconds` go by at the camp, a tenth at a time; when each line was said, from now.
func _hear(camp: BalserosKeeper.Camp, npc: NpcBody, seconds: float) -> Array[float]:
	var data := BalserosData.of(MOTOR_PEOPLE)
	var at: Array[float] = []
	for tick: int in roundi(seconds * 10.0):
		var before: int = camp.argued
		keeper.balseros._step_argument(MOTOR_PEOPLE, data, camp, npc, 0.1)
		if camp.argued != before:
			at.append(tick * 0.1)
	return at


func test_a_round_is_three_pairs_and_a_last_word() -> void:
	var ways := _new_talk(MOTOR_PEOPLE).ways(BalserosData.of(MOTOR_PEOPLE).argue_state)
	assert_gte(ways.size(), 3)
	for way: DialogueStateData in ways:
		assert_eq(way.lines.size(), ROUND)


func test_solo_the_answer_comes_as_soon_as_the_question_is_read() -> void:
	var made := await _quarrel()
	var said := _hear(made[0], made[1], 6.0)
	assert_eq(said.size(), 2, "%s" % [said])
	assert_between(said[1] - said[0], CallWindows.MIN_S - 0.2, 5.0, "whoever walks past hears both halves")


func test_solo_a_round_and_then_some_peace() -> void:
	var made := await _quarrel()
	var data := BalserosData.of(MOTOR_PEOPLE)
	assert_gte(data.argue_rest_s, 40.0)
	var said := _hear(made[0], made[1], 90.0)
	assert_gt(said.size(), ROUND, "%s" % [said])
	assert_almost_eq(said[ROUND] - said[ROUND - 1], data.argue_rest_s, 0.3, "after the last word they rest")
	for turn: int in range(1, ROUND):
		assert_lte(said[turn] - said[turn - 1], data.argue_every_s + 0.3, "within the round they do not")


func test_solo_one_question_is_asked_again_once() -> void:
	var made := await _quarrel()
	var camp: BalserosKeeper.Camp = made[0]
	var data := BalserosData.of(MOTOR_PEOPLE)
	for round_at: int in [0, ROUND] as Array[int]:
		camp.argued = round_at + 5
		camp.argue_s = 0.0
		camp.argue_ago_s = 3.0 * data.argue_every_s
		var asked: Array[int] = []
		for _walks_past: int in 3:
			keeper.balseros._step_argument(MOTOR_PEOPLE, data, camp, made[1], 0.1)
			asked.append(camp.argued - 1 - round_at)
			camp.argue_s = 0.0
			camp.argue_ago_s = 3.0 * data.argue_every_s
		assert_eq(asked, [4, 6, 7] as Array[int], "the question again, and then on: never the same one a third time")


func test_solo_they_do_not_shout_over_a_talk() -> void:
	var made := await _quarrel()
	var ramon := GameState.content.get_entry(&"npcs", RAMON) as NpcData
	keeper.panel.play(ramon, [keeper.talk_of(RAMON).line(&"ramon_chat_1")] as Array[DialogueLineData])
	assert_true(OwnVoice.in_talk(shell.session))
	var far: float = BalserosData.of(MOTOR_PEOPLE).sight_tiles
	assert_false(keeper.balseros._has_ears_near(made[1], far), "so nobody is hailed either")
	assert_eq(_hear(made[0], made[1], 20.0).size(), 0, "somebody is talking to them")
	keeper.balseros.last_argued = &""
	keeper.balseros.bicker(String(MOTOR_PEOPLE), 0)
	assert_eq(keeper.balseros.last_argued, &"", "nor is it drawn over it when a friend is the one who listens")
	keeper.panel.close()
	assert_true(keeper.balseros._has_ears_near(made[1], far))
	assert_eq(_hear(made[0], made[1], 1.0).size(), 1, "and then they go on")


# --- the last sixteen runs ------------------------------------------------------------------------------------

# He has just fined them, or sent the boat after them, and does not introduce himself as to a stranger.
func test_solo_garrido_knows_whom_he_has_just_stopped() -> void:
	_open()
	for case: Array in [[InspectorKeeper.FINED_FLAG, &"garrido_greet_multa_1"], [InspectorKeeper.CALLED_FLAG, &"garrido_greet_fuga_1"]]:
		shell.session.run_record.set_flag(case[0])
		assert_eq(_new_talk(&"garrido").state_lines(NpcTalk.GREET, body.get_instance_id(), body)[0], case[1])
		shell.session.run_record.flags.erase(case[0])
	assert_eq(_new_talk(&"garrido").state_lines(NpcTalk.GREET, body.get_instance_id(), body)[0], &"garrido_greet_1", "whoever never met him is a stranger")


# Recruited with the squad ashore she stays dry, so what she fears is the next one.
func test_tania_fears_one_more_landing() -> void:
	for line: DialogueLineData in _states(&"tania_talk", &"join")[0].lines + _states(&"tania_talk", &"join")[1].lines:
		assert_false(line.text_es.contains("esembarcan"), line.text_es)


func test_solo_what_ends_an_errand_has_two_ways() -> void:
	var cured: DialogueStateData = _states(&"dayana_talk", &"cured")[0]
	assert_eq(cured.lines.size(), 2)
	assert_eq(cured.pick, 2, "one of them each time")
	assert_eq(_states(&"ramon_talk", &"esperanza_ii_greet").size(), 3, "by his boat, for a stranger and in two ways for a friend")
