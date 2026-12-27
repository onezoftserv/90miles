extends GutTest
## gente-con-memoria (npcs-dialogue "People who remember this run", "A greeting true at any hour", "The motor
## people hush for the guard"; guardacostas-stealth "Capture outcome"; content-data "The island index
## condition"), with exactly 1 player, offline (no hosting, no port, no second peer), through the shell: nobody
## says good morning at night, El Loco reads the weather he is in, the balseros hail the one who brought the rope,
## the motor people go quiet while the guard is out, the smugglers know who was caught, Ramón knows who he met at
## his boat and in other runs, and Rodríguez has no cay to send back whoever is caught on the first one.

const COAST: StringName = &"coast_cay"
const RAMON: StringName = &"ramon"
const LOCO: StringName = &"el_loco"
const ROPE_PEOPLE: StringName = &"otros_balseros"
const MOTOR_PEOPLE: StringName = &"los_del_motor"
const SMUGGLERS: StringName = &"lancheros"
const ACTA: StringName = &"ya_hay_acta"
const TILE: float = 16.0
## Who travels with the party: their talk is written elsewhere.
const MATES: Array[StringName] = [&"alfredo", &"dayana", &"el_chino", &"marisol", &"papo", &"tania", &"tomas", &"yunior", &"yusnavy"]
## What a line says that is false at some hour.
const HOURS: Array[String] = ["buenos días", "buenas tardes", "buenas noches", "el día se va", "good morning", "good afternoon", "good evening", "good day", "good night"]
## The lobster that wished Ramón one, and the good night nobody went up to say: told, not said to the player.
const TOLD: Array[StringName] = [&"ramon_la_nasa_active_5", &"captura_trato_gorra"]
## The topics about now, which go before what is over and after a loss.
const LOSSES: Array[StringName] = [&"murio", &"companero_murio", &"volvio", &"rota", &"companero_quedo"]
const NOW: Array[StringName] = [&"huracan", &"cielo", &"turbonada", &"neblina", &"caloron"]
## Talk files with lines of this change, and who speaks them.
const FILES: Dictionary[StringName, StringName] = {&"ramon_talk": RAMON, &"el_loco_talk": LOCO, &"otros_balseros_talk": ROPE_PEOPLE,
	&"los_del_motor_talk": MOTOR_PEOPLE, &"lancheros_talk": SMUGGLERS}

var rig: PeopleRig
var shell: GameShell
var body: PlayerBody
var keeper: NpcKeeper
var group: BalserosKeeper
var capture: CaptureScene
var said: Array[StringName] = []


func before_each() -> void:
	rig = PeopleRig.new(self, "test_gente_con_memoria_solo")
	rig.before()
	said = []


func after_each() -> void:
	SetPieceSites.hold_off()
	rig.after()


func _open(run_seed: int = 7) -> void:
	shell = rig.shell(run_seed)
	body = shell.session.body(1)
	keeper = NpcKeeper.of(shell.session)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")


func _flag(id: StringName) -> void:
	shell.session.run_record.set_flag(id)


# What `id` says of `named` to the lone player, as if nothing had been said to them before.
func _says(id: StringName, named: StringName) -> Array[StringName]:
	var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", id) as NpcData, GameState.content)
	return talk.state_lines(named, body.get_instance_id(), body)


func _greets(id: StringName) -> Array[StringName]:
	return _says(id, NpcTalk.GREET)


func _state(file: StringName, of_state: StringName, at: int = 0) -> DialogueStateData:
	var found: Array[DialogueStateData] = []
	for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", file) as DialogueData).states:
		if state.state == of_state:
			found.append(state)
	return found[at] if at < found.size() else null


# lo-que-se-dice-y-lo-que-hay: a friend may have settled the quarrel before this player ever talks to them.
func test_whoever_meets_a_crew_whose_motor_runs_hears_no_quarrel() -> void:
	_open()
	assert_eq(_greets(MOTOR_PEOPLE)[0], &"los_del_motor_greet_1")
	_flag(&"motor_de_la_discordia_done")
	assert_eq(_greets(MOTOR_PEOPLE), [&"los_del_motor_greet_fixed_1"] as Array[StringName])


# --- the words -------------------------------------------------------------------------------------

func test_the_words_fit_where_they_are_said() -> void:
	for file: StringName in FILES:
		assert_gt(rig.check_dialogue(file, FILES[file]), 5, String(file))


func test_solo_nobody_ashore_says_good_morning_at_night() -> void:
	var looked: int = 0
	for id: StringName in GameState.content.list_ids(&"npcs"):
		if MATES.has(id):
			continue
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		var talk := GameState.content.get_entry(&"dialogue", npc.dialogue_id if not npc.dialogue_id.is_empty() else id) as DialogueData
		if talk == null:
			continue
		for state: DialogueStateData in talk.states:
			for line: DialogueLineData in state.lines:
				looked += 1
				if TOLD.has(line.id) or state.conditions.any(_is_an_hour) or line.conditions.any(_is_an_hour):
					continue
				for text: String in [line.text_es, line.text_en]:
					var low: String = text.to_lower()
					for word: String in HOURS:
						assert_false(low.contains(word), "%s: %s" % [line.id, text])
	assert_gt(looked, 400)


static func _is_an_hour(condition: ConditionData) -> bool:
	return condition.kind in [ConditionData.Kind.DAY_PHASE_IS, ConditionData.Kind.TIME_IN_PHASE, ConditionData.Kind.WEATHER_IS]


func test_solo_caridad_opens_a_door_and_not_the_sun() -> void:
	_open()
	var caridad := NpcTalk.create(GameState.content.get_entry(&"npcs", &"caridad") as NpcData, GameState.content)
	assert_string_starts_with(caridad.line(_greets(&"caridad")[0]).text_es, "Pase, pase, que esa puerta no cierra desde el ciclón.")
	body.known_by = {&"caridad": 1}
	assert_string_ends_with(caridad.line(_greets(&"caridad")[0]).text_es, "Pase, que la puerta tampoco ha aprendido a cerrar.")


func test_solo_el_loco_offers_what_the_sky_asks_for() -> void:
	_open()
	assert_eq(_greets(LOCO), [&"el_loco_greet_1", &"el_loco_greet_2", &"el_loco_greet_3"] as Array[StringName], "by day, shade")
	body.climate.phase = DataEnums.DayPhase.NIGHT
	assert_eq(_greets(LOCO), [&"el_loco_greet_noche_1", &"el_loco_greet_2", &"el_loco_greet_3"] as Array[StringName], "by night there is plenty")
	body.climate.weather_id = &"squall"
	assert_eq(_greets(LOCO), [&"el_loco_greet_turbonada_1", &"el_loco_greet_2", &"el_loco_greet_3"] as Array[StringName], "in a squall, a roof")
	body.known_by = {LOCO: 1}
	assert_eq(_greets(LOCO), [&"el_loco_greet_otra_vez_1", &"el_loco_greet_otra_vez_turbonada_2"] as Array[StringName], "and to a face he knows")
	body.climate.weather_id = &"clear"
	body.climate.phase = DataEnums.DayPhase.DAY
	assert_eq(_greets(LOCO)[1], &"el_loco_greet_otra_vez_2")


# --- the camps -------------------------------------------------------------------------------------

# On the coast cay with group `id` camped there, by day, the lone player out of everybody's sight.
func _camp(id: StringName, index: int = 2) -> void:
	SetPieceSites.pin(BalserosData.of(id).piece_id, true)
	_open()
	group = keeper.balseros
	group.set_physics_process(false)
	await rig.go_to(shell, index)
	body.set_physics_process(false)
	WeatherManager.sky.start_at(120.0)
	WeatherManager.stop()
	_away()


func _away() -> void:
	body.global_position = Vector2(-4000.0, -4000.0)


func _near(id: StringName) -> void:
	body.global_position = keeper.body_of(id).global_position + Vector2(TILE, 0.0)
	body.stealth_state = MovementStep.Stealth.VISIBLE


func test_solo_whoever_brought_the_rope_is_hailed_as_a_friend() -> void:
	await _camp(ROPE_PEOPLE)
	assert_string_starts_with(keeper.talk_of(ROPE_PEOPLE).line(&"otros_balseros_balseros_la_soga_offer_1").text_es, "Con la soga que tenemos, de un cayo al otro", "true of people who move")
	keeper.set_quest(String(ROPE_PEOPLE), true)
	_near(ROPE_PEOPLE)
	group.step(0.1)
	assert_eq(keeper.last_call, &"otros_balseros_call_friends_1")
	await rig.go_to(shell, 3)
	if keeper.body_of(ROPE_PEOPLE) == null:
		return
	_near(ROPE_PEOPLE)
	group.step(0.1)
	assert_eq(keeper.last_call, &"otros_balseros_call_friends_b_1", "in other words on the next cay")


func test_solo_a_robbery_and_a_storm_are_shouted_before_the_rope() -> void:
	await _camp(ROPE_PEOPLE)
	keeper.set_quest(String(ROPE_PEOPLE), true)
	assert_eq(group._hail(ROPE_PEOPLE, false), BalserosKeeper.CALL_FRIENDS)
	assert_eq(group._hail(ROPE_PEOPLE, true), BalserosKeeper.CALL_STORM, "the hurricane first")
	_flag(&"balseros_robados")
	assert_eq(group._hail(ROPE_PEOPLE, true), BalserosKeeper.CALL_THIEVES, "and a thief before anything")


func test_solo_whoever_talks_to_them_first_is_not_hailed_after() -> void:
	await _camp(ROPE_PEOPLE)
	PeopleRig.talk(shell, ROPE_PEOPLE)
	keeper.last_call = &""
	_near(ROPE_PEOPLE)
	group.step(0.1)
	assert_eq(keeper.last_call, &"", "they have met already")


func test_solo_the_rope_is_thanked_in_three_ways() -> void:
	_open()
	var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", ROPE_PEOPLE) as NpcData, GameState.content)
	assert_eq(talk.ways(&"balseros_la_soga_done").size(), 3)
	assert_eq(talk.ways(BalserosKeeper.CALL_FRIENDS).size(), 3)
	assert_eq(_says(ROPE_PEOPLE, &"balseros_la_soga_done"), [&"otros_balseros_balseros_la_soga_done_1", &"otros_balseros_balseros_la_soga_done_2"] as Array[StringName], "a first run reads the first")


func test_solo_the_motor_people_are_heard_out_before_they_argue() -> void:
	await _camp(MOTOR_PEOPLE)
	var data := BalserosData.of(MOTOR_PEOPLE)
	_near(MOTOR_PEOPLE)
	group.step(0.1)
	assert_eq(keeper.last_call, &"los_del_motor_call_hail_1")
	assert_eq(group.last_argued, &"", "the hail alone")
	group.step(CallWindows.MIN_S - 0.2)
	assert_eq(group.last_argued, &"", "while it is read")
	group.step(data.argue_every_s)
	assert_eq(group.last_argued, &"los_del_motor_pelea_1", "and then they go on")


func test_solo_the_motor_people_hush_while_the_guard_is_out() -> void:
	await _camp(MOTOR_PEOPLE)
	var data := BalserosData.of(MOTOR_PEOPLE)
	for state: StringName in [BalserosKeeper.CALL_SQUAD, BalserosKeeper.CALL_SQUAD_GONE, BalserosKeeper.CALL_FRIENDS]:
		assert_eq(keeper.talk_of(MOTOR_PEOPLE).ways(state).size(), 3, String(state))
	var boat := shell.session.spawn_creature(GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData, Vector2(8.0, 8.0))
	boat.set_physics_process(false)
	_near(MOTOR_PEOPLE)
	group.step(0.1)
	boat.squad_state = PatrolRoute.Squad.ROWING_IN
	assert_true(group.squad_out())
	group.step(0.1)
	assert_eq(keeper.last_call, &"los_del_motor_call_squad_1", "one line as it lands")
	keeper.last_call = &""
	boat.squad_state = PatrolRoute.Squad.ASHORE
	for turn: int in 4:
		group.step(data.argue_every_s)
	assert_eq(keeper.last_call, &"", "once a landing")
	assert_eq(group.last_argued, &"", "and not a word of the motor")
	boat.squad_state = PatrolRoute.Squad.NONE
	group.step(0.1)
	assert_eq(keeper.last_call, &"los_del_motor_call_squad_gone_1", "one once it is gone")
	group.step(0.1)
	assert_eq(group.last_argued, &"", "which is read too")
	group.step(data.argue_every_s)
	assert_eq(group.last_argued, &"los_del_motor_pelea_1", "whose fault it is, still open")
	boat.squad_state = PatrolRoute.Squad.ROWING_IN
	group.step(0.1)
	assert_eq(keeper.last_call, &"los_del_motor_call_squad_b_1", "the next landing in other words")
	_away()
	boat.squad_state = PatrolRoute.Squad.NONE
	keeper.last_call = &""
	group.step(0.1)
	assert_eq(keeper.last_call, &"", "nobody near, nothing shouted")


# --- the smugglers ---------------------------------------------------------------------------------

func test_solo_the_smugglers_tell_the_deal_whole_once_and_then_in_short() -> void:
	_open()
	var smugglers := keeper.smugglers
	smugglers.landed_for_s = 60.0
	var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", SMUGGLERS) as NpcData, GameState.content)
	smugglers.book_of(SMUGGLERS).mood = SmugglersKeeper.Mood.DEAL
	body.inventory.add(&"coco", 2)
	assert_eq((smugglers.talk(SMUGGLERS, body, talk)["lines"] as Array).size(), 4, "a stranger hears the whole deal")
	# Another island, or the same one after the guard: a new book, the same player.
	smugglers.island_ready()
	smugglers.book_of(SMUGGLERS).mood = SmugglersKeeper.Mood.DEAL
	assert_eq(smugglers.talk(SMUGGLERS, body, talk)["lines"], [&"lancheros_offer_b_1", &"lancheros_offer_b_2"] as Array[StringName], "the second time in short")
	smugglers.island_ready()
	smugglers.book_of(SMUGGLERS).mood = SmugglersKeeper.Mood.DEAL
	_flag(ACTA)
	assert_eq(smugglers.talk(SMUGGLERS, body, talk)["lines"], [&"lancheros_offer_acta_1", &"lancheros_offer_4"] as Array[StringName], "and the one the guard brought back is told so")
	assert_true(smugglers.book_of(SMUGGLERS).heard.has(1), "each of them is the offer: the next talk pays")


func test_solo_whoever_heard_the_deal_on_another_run_hears_it_in_short() -> void:
	_open()
	body.heard_before = {YaDicho.key_of(&"lancheros_offer_1"): 1}
	assert_eq(_says(SMUGGLERS, SmugglersKeeper.OFFER), [&"lancheros_offer_b_1", &"lancheros_offer_b_2"] as Array[StringName])


func test_solo_a_second_robbery_comes_with_other_words() -> void:
	_open()
	var smugglers := keeper.smugglers
	smugglers.landed_for_s = 60.0
	var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", SMUGGLERS) as NpcData, GameState.content)
	var said: Array[StringName] = []
	for time: int in 3:
		smugglers.island_ready()
		smugglers.book_of(SMUGGLERS).mood = SmugglersKeeper.Mood.ROB
		var lines: Array[StringName] = smugglers.talk(SMUGGLERS, body, talk)["lines"]
		assert_eq(lines.size(), 1, "one line a robbery")
		said.append_array(lines)
	assert_eq(said, [&"lancheros_rob_talk_1", &"lancheros_rob_talk_2", &"lancheros_rob_talk_3"] as Array[StringName])


# --- Ramón -----------------------------------------------------------------------------------------

func test_solo_ramon_at_his_boat_knows_who_he_knows() -> void:
	_open()
	assert_eq(_says(RAMON, &"esperanza_ii_greet")[0], &"ramon_esperanza_ii_greet_1", "a stranger is told his name")
	body.known_by = {RAMON: 1}
	assert_eq(_says(RAMON, &"esperanza_ii_greet")[0], &"ramon_esperanza_ii_greet_b_1", "a face from another run is not")


func test_solo_the_nails_turned_up_after_the_boat() -> void:
	_open()
	_flag(&"ramon_junto_al_bote")
	assert_eq(_greets(RAMON), [&"ramon_greet_bote_1", &"ramon_greet_4", &"ramon_greet_5"] as Array[StringName], "they met at the boat this run")
	body.known_by = {RAMON: 2}
	assert_eq(_greets(RAMON), [&"ramon_greet_bote_1", &"ramon_greet_bote_otra_vez_2"] as Array[StringName], "and in others")
	_flag(&"rode_with_ramon")
	assert_eq(_greets(RAMON)[0], &"ramon_greet_rode_1", "who rode with him talks of the trip")
	body.inventory.add(&"foto_del_hijo", 1)
	shell.session.run_record.clear_flag(&"rode_with_ramon")
	assert_eq(_greets(RAMON)[0], &"ramon_greet_photo_1", "his son's photo before anything")


func test_solo_a_talk_by_the_boat_is_remembered_and_a_talk_before_it_too() -> void:
	var run_seed: int = 0
	for candidate: int in range(1, 41):
		if run_seed == 0 and IslandRoutes.offered_ids(IslandSource.resolve(COAST, 2, candidate)["layout"]).has(&"esperanza_ii"):
			run_seed = candidate
	_open(run_seed)
	await rig.go_to(shell, 2)
	assert_false(shell.session.run_record.has_flag(&"ramon_junto_al_bote"))
	assert_eq(PeopleRig.talk(shell, RAMON)[0], &"ramon_esperanza_ii_greet_1")
	assert_true(shell.session.run_record.has_flag(&"ramon_junto_al_bote"), "the run remembers it")
	# Whoever met him by his traps and is brought back to the cove is no stranger there.
	keeper.skippers._met.clear()
	keeper.talk_of(RAMON).mark_met(body.get_instance_id())
	assert_eq(PeopleRig.talk(shell, RAMON), [&"ramon_esperanza_ii_greet_b_1", &"ramon_esperanza_ii_greet_b_2", &"ramon_esperanza_ii_greet_b_3"] as Array[StringName])


func test_solo_ramon_sends_nobody_to_a_guard_post_that_is_not_there() -> void:
	_open()
	assert_eq(_says(RAMON, &"esperanza_ii_chat"), [&"ramon_esperanza_ii_chat_1"] as Array[StringName], "the guard post")
	var variant := _state(&"ramon_talk", &"esperanza_ii_chat", 1)
	assert_eq(variant.lines[0].id, &"ramon_esperanza_ii_chat_caserio_1", "the three houses")
	assert_eq(variant.conditions.size(), 1)
	assert_eq(variant.conditions[0].kind, ConditionData.Kind.CHAIN_VARIANT_IS)
	assert_eq(variant.conditions[0].ref_id, &"caserio")
	for line: DialogueLineData in variant.lines:
		assert_false(line.text_es.contains("garita"), String(line.id))


func test_solo_ramon_teaches_the_salt_once() -> void:
	_open()
	assert_eq(_says(RAMON, &"ramon_la_nasa_done").size(), 4, "a stranger learns it")
	body.known_by = {RAMON: 1}
	assert_eq(_says(RAMON, &"ramon_la_nasa_done"), [&"ramon_la_nasa_done_b_1", &"ramon_la_nasa_done_b_2", &"ramon_la_nasa_done_b_3"] as Array[StringName])


func test_solo_the_fourth_meeting_is_an_old_friend() -> void:
	_open()
	for id: StringName in [RAMON, &"fefa", &"tito", &"caridad", &"mirta", LOCO]:
		body.known_by = {id: 2}
		assert_string_contains(String(_greets(id)[0]), "_otra_vez_", "the third meeting with %s" % id)
		body.known_by = {id: 3}
		assert_string_contains(String(_greets(id)[0]), "_de_siempre_", "the fourth")
	var known: int = 0
	for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", &"beat_la_captura") as DialogueData).states:
		for condition: ConditionData in state.conditions:
			if condition.kind == ConditionData.Kind.RETURNING and condition.amount > 1.0:
				known += 1
				assert_eq(condition.amount, 3.0, "Rodríguez counts as they do")
	assert_gt(known, 0)
	var lasts: Array[StringName] = []
	for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", &"ramon_talk") as DialogueData).states:
		if state.state == NpcTalk.GREET and state.conditions.size() == 1 and state.conditions[0].kind == ConditionData.Kind.RETURNING and state.conditions[0].amount < 2.0:
			lasts.append(state.lines.back().id)
	assert_eq(lasts, [&"ramon_greet_otra_vez_3", &"ramon_greet_otra_vez_b_3"] as Array[StringName], "the blue raft, asked in two ways")


# --- Ramón aboard ----------------------------------------------------------------------------------

func test_solo_ramon_aboard_has_more_to_say_and_says_the_last_stretch_last() -> void:
	_open()
	_flag(&"companion_ramon_alive")
	var chat := _state(&"ramon_talk", NpcTalk.CHAT, 1)
	assert_eq(chat.lines.size(), 8)
	for line: DialogueLineData in chat.lines:
		assert_ne(line.id, &"ramon_chat_companion_1", "not on the way")
	assert_eq(ConditionCheck.journey_index_of(body), 1)
	assert_ne(_says(RAMON, NpcTalk.CHAT)[0], &"ramon_chat_companion_1", "the first cay is not the last stretch")
	var last := _state(&"ramon_talk", NpcTalk.CHAT, 2)
	assert_eq(last.lines[0].id, &"ramon_chat_companion_1")
	assert_eq(last.lines.size(), 9)
	assert_eq(last.conditions[1].kind, ConditionData.Kind.ISLAND_INDEX_AT_LEAST)
	assert_eq(roundi(last.conditions[1].amount), Journey.island_count(), "the last cay")
	assert_eq(_state(&"ramon_talk", &"hungry").lines.size(), 7)
	assert_eq(_state(&"ramon_talk", &"fed_poco").lines.size(), 2, "la-ultima-lectura: and a bite is not always answered alike")


func test_solo_what_happens_now_is_told_before_what_is_over() -> void:
	_open()
	var topics: Array[StringName] = []
	for line: DialogueLineData in _state(&"ramon_talk", NpcTalk.NEWS).lines:
		if topics.is_empty() or topics.back() != line.slot:
			assert_false(topics.has(line.slot), "%s stands together" % line.slot)
			topics.append(line.slot)
	assert_eq(topics.slice(0, LOSSES.size()), LOSSES, "a loss first")
	assert_eq(topics.slice(LOSSES.size(), LOSSES.size() + NOW.size()), NOW, "then now")
	var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", RAMON) as NpcData, GameState.content)
	_flag(&"balseros_la_soga_done")
	body.climate.weather_id = &"huracan"
	assert_eq(talk.fresh_news(1, body).id, &"ramon_noticias_huracan", "the hurricane before an old favour")
	_flag(&"alguien_murio")
	assert_eq(talk.fresh_news(1, body).id, &"ramon_noticias_murio", "and nothing before the dead")


func test_solo_ramon_was_there_when_they_were_written_up() -> void:
	_open()
	_flag(ACTA)
	var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", RAMON) as NpcData, GameState.content)
	assert_eq(talk.fresh_news(1, body).id, &"ramon_noticias_acta", "ashore he heard of it")
	_flag(&"companion_ramon_caught")
	assert_eq(talk.fresh_news(1, body).id, &"ramon_noticias_acta_juntos", "aboard he has a form of his own")


# --- the capture -----------------------------------------------------------------------------------

func _with_the_captain() -> void:
	_open()
	WeatherManager.sky.weather.rolls_enabled = false
	capture = CaptureScene.of(shell.session)
	capture.line_changed.connect(func() -> void: said.append(capture.current_line_id))
	await wait_physics_frames(2)


# The lone player is caught, on the island or, with `at` a cutter, at sea, and hears the scene out.
func _caught(at: CaptureScene.Backdrop = CaptureScene.Backdrop.ISLAND) -> void:
	said.clear()
	CaptureRules.capture(body, body, (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol)
	capture.on_captured(body, null)
	if at != CaptureScene.Backdrop.ISLAND:
		capture.play_next(&"", at)
	await wait_process_frames(2)
	var guard: int = 0
	while capture.playing and guard < 40:
		capture.skip()
		guard += 1
	await wait_physics_frames(3)


func test_solo_caught_on_the_first_cay_there_is_no_cay_before() -> void:
	await _with_the_captain()
	await _caught()
	assert_true(said.has(&"captura_primer_cayo_singular"), "%s" % [said])
	assert_false(said.any(func(id: StringName) -> bool: return String(id).begins_with("captura_return_singular") or String(id).contains("plural")), "%s" % [said])
	assert_eq(said.slice(-2), [&"captura_return_acta", &"captura_puerto"] as Array[StringName], "the act, and then he is off to port")
	assert_eq(shell.travel.history.current_index(), 1, "the same first cay")
	assert_true(shell.session.run_record.has_flag(ACTA))
	await _caught()
	assert_true(said.has(&"captura_aqui_singular"), "the second time he writes nothing")


func test_solo_caught_at_sea_after_the_first_cay_there_is_one() -> void:
	await _with_the_captain()
	await _caught(CaptureScene.Backdrop.CUBAN_CUTTER)
	assert_true(said.has(&"captura_return_singular"), "%s" % [said])
	assert_true(shell.session.run_record.has_flag(CaptureScene.SEA_FLAG))
	shell.travel.travel(COAST)
	await wait_physics_frames(3)
	await _caught()
	assert_false(shell.session.run_record.has_flag(CaptureScene.SEA_FLAG), "ashore again")
	assert_true(said.any(func(id: StringName) -> bool: return String(id).begins_with("captura_return_singular")), "and from the second cay he sends them back")
	assert_eq(shell.travel.history.current_index(), 1)


func test_solo_the_captain_leaves_for_port_last_on_every_return() -> void:
	var returns: int = 0
	for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", &"beat_la_captura") as DialogueData).states:
		if state.state != &"outcome" or not CaptureScene.goes_back(state):
			continue
		returns += 1
		assert_string_starts_with(String(state.lines.back().id), "captura_puerto", "%s" % state.lines[0].id)
		assert_string_ends_with(String(state.lines[-2].id), "_acta", "the act before it")
	assert_eq(returns, 10, "every way back")


func test_solo_only_the_first_cay_has_no_cay_before() -> void:
	var before: Array[String] = ["cayo de antes", "cay you came from", "last cay"]
	for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", &"beat_la_captura") as DialogueData).states:
		var first_cay: bool = state.conditions.any(func(each: ConditionData) -> bool: return each.kind == ConditionData.Kind.ISLAND_INDEX_AT_LEAST and each.negate)
		var goes_back: bool = state.state == &"outcome" and CaptureScene.goes_back(state) and not first_cay
		for line: DialogueLineData in state.lines:
			for words: String in before:
				if line.text_es.to_lower().contains(words) or line.text_en.to_lower().contains(words):
					assert_true(goes_back, "%s names a cay that may not be there" % line.id)


func test_solo_the_island_index_is_a_condition() -> void:
	_open()
	var second := ConditionData.new()
	second.kind = ConditionData.Kind.ISLAND_INDEX_AT_LEAST
	second.amount = 2.0
	assert_false(ConditionCheck.holds(second, body), "the first cay")
	await rig.go_to(shell, 2)
	assert_true(ConditionCheck.holds(second, body), "the second")
	second.amount = 3.0
	assert_false(ConditionCheck.holds(second, body))
	var nowhere := PlayerBody.new()
	assert_eq(ConditionCheck.journey_index_of(nowhere), -1, "no run, no island")
	nowhere.free()
