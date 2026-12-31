extends GutTest
## en-la-cosa (npcs-dialogue "A shout and the talk after it", "A need told once", "Now before then", "Caught
## together", "We made it together", "More to say on the trip"; ui-shell "A companion's death is told";
## endings-progression "A run given up was lived all the same"), with exactly 1 player, offline (no hosting, no
## port, no second peer): the companions know what they have just said, what is going on and who they are with.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RUN_SEED: int = 7
const CHINO: StringName = &"el_chino"
const PAPO: StringName = &"papo"
const TANIA: StringName = &"tania"
const YUNIOR: StringName = &"yunior"
const RAMON: StringName = &"ramon"
const REEF: StringName = &"reef_traps"
const ACTA: StringName = &"ya_hay_acta"
const FAVOUR: StringName = &"turista_el_coco_done"
const HURRICANE: StringName = &"huracan"
## Ramón's own talk file has the same rules in `en-la-cosa`'s sister change.
const MATES: Array[StringName] = [&"papo", &"dayana", &"el_chino", &"alfredo", &"marisol", &"tania", &"tomas", &"yusnavy", &"yunior", &"ramon"]
## What is going on this very moment, in the order it is said.
const NOW: Array[StringName] = [&"huracan", &"cielo", &"turbonada", &"neblina", &"caloron"]
const ON_THE_TRIP: int = 8
const PLAIN_CHATS: int = 4
const HUNGRY_WAYS: int = 7
const BITE_LETTERS: int = 120

var settings_path: String = UserTmp.path("test_en_la_cosa_solo_settings.cfg")
var shell: GameShell


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	RunSave.enabled = false
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	RunSave.new(Perfil.path_beside(settings_path)).forget()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path + end))


func _shell() -> GameShell:
	var made := SHELL_SCENE.instantiate() as GameShell
	made.settings_path = settings_path
	made.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(made)
	return made


func _open() -> PlayerBody:
	shell = _shell()
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	return body


func _keeper() -> NpcKeeper:
	return NpcKeeper.of(shell.session)


func _mates() -> CompanionKeeper:
	return _keeper().companions


func _flag(id: StringName) -> void:
	shell.session.run_record.set_flag(id)


func _with(id: StringName) -> CompanionKeeper.Member:
	_keeper().talk_of(id)
	_mates()._join(id, shell.session.body(1).global_position + Vector2(16.0, 0.0))
	return _mates().members[id]


# The lone player talks to companion `id`; the ids heard. The panel is closed again.
func _talk(id: StringName) -> Array[StringName]:
	var body := shell.session.body(1)
	var mate := _mates().body_of(id)
	body.held_slot = -1
	body.global_position = mate.global_position + Vector2(8.0, 0.0)
	_keeper().last_heard = []
	mate.interactable.use(body)
	var heard: Array[StringName] = _keeper().last_heard.duplicate()
	_keeper().panel.close()
	return heard


# The lone player hands companion `id` a cooked fish; what it answers.
func _feed(id: StringName) -> StringName:
	var body := shell.session.body(1)
	var mate := _mates().body_of(id)
	body.inventory.add(&"fish_cooked", 1)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == &"fish_cooked":
			body.held_slot = index
	body.global_position = mate.global_position + Vector2(8.0, 0.0)
	mate.interactable.use(body)
	_keeper().panel.close()
	return _keeper().last_heard[0] if not _keeper().last_heard.is_empty() else &""


func _tuning() -> CompanionBadgeTuning:
	return load(CompanionBadgeTuning.STANDARD_PATH) as CompanionBadgeTuning


# `member`'s hunger falls through the line this frame.
func _gets_hungry(member: CompanionKeeper.Member) -> void:
	member.state.hunger = _tuning().hunger_need_at + 0.01
	_mates()._physics_process(1.0)


func _states(id: StringName, named: StringName) -> Array[DialogueStateData]:
	var found: Array[DialogueStateData] = []
	for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", StringName("%s_talk" % id)) as DialogueData).states:
		if state.state == named:
			found.append(state)
	return found


func _topics(id: StringName) -> Array[StringName]:
	var found: Array[StringName] = []
	for line: DialogueLineData in _states(id, NpcTalk.NEWS)[0].lines:
		if not found.has(line.slot):
			found.append(line.slot)
	return found


func _new_talk(id: StringName) -> NpcTalk:
	return NpcTalk.create(GameState.content.get_entry(&"npcs", id) as NpcData, GameState.content, RUN_SEED)


# --- a shout and the talk after it ------------------------------------------------------------------

func test_what_a_companion_shouted_is_not_what_it_says_when_asked() -> void:
	_open()
	var member := _with(PAPO)
	_gets_hungry(member)
	assert_eq(_mates().last_call, &"papo_hungry_1", "over his head")
	assert_eq(_talk(PAPO), [&"papo_hungry_2"] as Array[StringName], "asked, he says it another way")


func test_the_next_shout_is_not_what_it_said_when_asked() -> void:
	_open()
	var member := _with(PAPO)
	member.calls = 2
	_gets_hungry(member)
	assert_eq(_mates().last_call, &"papo_hungry_3", "the third call of the run")
	assert_eq(_talk(PAPO), [&"papo_hungry_1"] as Array[StringName], "the first one not heard")
	assert_eq(_talk(PAPO)[0], &"papo_chat_companion_1", "and he has said it: on with the talk")


func test_it_holds_for_whoever_shouts_ashore() -> void:
	var body := _open()
	for id: StringName in [&"coast_cay", REEF] as Array[StringName]:
		shell.travel.travel(id)
		await wait_process_frames(2)
	assert_not_null(_keeper().body_of(RAMON), "on the first reef")
	_keeper().call_out(String(RAMON), String(NpcTalk.CHAT), 0)
	var shouted: StringName = _keeper().last_call
	assert_ne(shouted, &"")
	assert_ne(_keeper().talk_of(RAMON).state_lines(NpcTalk.CHAT, body.get_instance_id(), body)[0], shouted)


func test_at_sea_nobody_heard_it() -> void:
	var body := _open()
	_with(PAPO)
	body.left_island = true
	_keeper().note_call(_keeper().talk_of(PAPO), CompanionKeeper.HUNGRY, 0)
	body.left_island = false
	assert_eq(_keeper().talk_of(PAPO).state_lines(CompanionKeeper.HUNGRY, body.get_instance_id()), [&"papo_hungry_1"] as Array[StringName])


# --- hunger ------------------------------------------------------------------------------------------

func test_a_bite_is_not_a_meal_and_it_does_not_ask_twice() -> void:
	_open()
	var member := _with(PAPO)
	var line: float = _tuning().hunger_need_at
	var gain: float = CompanionVitals.food_gain(GameState.content.get_entry(&"items", &"fish_cooked") as ItemData)
	_gets_hungry(member)
	var calls: int = member.calls
	member.state.hunger = line + _tuning().hunger_rearm - gain
	assert_eq(_feed(PAPO), &"papo_fed_poco_1", "a bite: he waits for the main course")
	_gets_hungry(member)
	assert_eq(member.calls, calls, "hungry again at once: the badge says it, not he")
	member.state.hunger = line + _tuning().hunger_rearm - gain + 5.0
	assert_true(String(_feed(PAPO)).begins_with("papo_fed_"), "a meal")
	assert_ne(_keeper().last_heard[0], &"papo_fed_poco_1")
	_mates()._physics_process(CompanionKeeper.DOSE_AFTER_S)
	_gets_hungry(member)
	assert_eq(member.calls, calls + 1, "and now he may be hungry anew")


func test_each_has_a_word_for_a_bite_and_seven_for_hunger() -> void:
	for id: StringName in MATES:
		var bite := _states(id, CompanionKeeper.FED_POCO)
		assert_eq(bite.size(), 1, String(id))
		var hungry := _states(id, CompanionKeeper.HUNGRY)
		assert_eq(hungry.size(), 1, String(id))
		if bite.is_empty() or hungry.is_empty():
			continue
		assert_gte(hungry[0].lines.size(), HUNGRY_WAYS, String(id))
		for said: DialogueLineData in bite[0].lines + hungry[0].lines:
			assert_lte(said.text_es.length(), BITE_LETTERS, String(said.id))
			assert_lte(said.text_en.length(), BITE_LETTERS, String(said.id))


# --- more than their hunger --------------------------------------------------------------------------

func test_a_loss_comes_before_the_hunger_in_the_same_talk() -> void:
	_open()
	var member := _with(PAPO)
	_with(CHINO)
	_flag(ACTA)
	_mates()._lost_at_sea(_mates().members[CHINO])
	_keeper().news._look_round()
	assert_true(shell.session.run_record.has_flag(NewsKeeper.MATE_DIED_FLAG))
	member.state.hunger = 20.0
	assert_eq(_talk(PAPO), [&"papo_noticias_companero_murio", &"papo_hungry_1"] as Array[StringName], "first who is missing, then the soup")


func test_a_need_just_told_leaves_room_for_the_rest() -> void:
	_open()
	var member := _with(PAPO)
	_flag(ACTA)
	member.state.hunger = 20.0
	assert_eq(_talk(PAPO), [&"papo_hungry_1"] as Array[StringName], "the need first: an old paper can wait")
	assert_true(String(_talk(PAPO)[0]).begins_with("papo_noticias_acta"), "he said he is hungry: now the news")
	assert_true(String(_talk(PAPO)[0]).begins_with("papo_chat_"), "and small talk")
	member.state.hunger = 20.0
	_mates()._physics_process(CompanionKeeper.NEED_AGAIN_S + 0.1)
	member.state.hunger = 20.0
	assert_eq(_talk(PAPO), [&"papo_hungry_2"] as Array[StringName], "a good while later he asks again")


# --- a death is told ---------------------------------------------------------------------------------

func _notice() -> String:
	shell.hud.mate_watch.step()
	return shell.hud.notice.shown_text()


func test_a_death_is_told_once_and_three_deaths_in_three_ways() -> void:
	_open()
	for id: StringName in [PAPO, CHINO, TANIA] as Array[StringName]:
		_with(id)
	var watch := shell.hud.mate_watch
	var seen: Array[StringName] = []
	for id: StringName in [PAPO, CHINO, TANIA] as Array[StringName]:
		shell.hud.notice.clear()
		_mates()._died(_mates().members[id])
		var text: String = _notice()
		var name_es: String = (GameState.content.get_entry(&"npcs", id) as NpcData).get_display_name("es")
		assert_string_contains(text, name_es)
		assert_false(text.contains("%s"), text)
		assert_lte(HudNotice.rows_of(text).size(), 2, "it fits the row: %s" % text)
		assert_eq(watch.waiting.size(), 0, "told")
		seen.append(watch.told.back())
		# la-tropa-entera: read, or it would be said once more.
		watch.step(HudNotice.read_s(text))
	assert_eq(seen, [&"se_nos_fue_1", &"se_nos_fue_2", &"se_nos_fue_3"] as Array[StringName])
	watch.step()
	assert_eq(watch.told.size(), 3, "each once")


func test_it_waits_until_the_player_can_read_it() -> void:
	var body := _open()
	_with(PAPO)
	_with(CHINO)
	var watch := shell.hud.mate_watch
	_mates()._died(_mates().members[CHINO])
	body.rest_state = PlayerBody.REST_SLEEP
	assert_eq(_notice(), "", "not over closed eyes")
	body.rest_state = RestKeeper.State.AWAKE
	var clear: Callable = watch.covered
	watch.covered = func() -> bool: return true
	assert_eq(_notice(), "", "nor over a black screen")
	watch.covered = clear
	var mate := _mates().body_of(PAPO)
	body.held_slot = -1
	body.global_position = mate.global_position + Vector2(8.0, 0.0)
	mate.interactable.use(body)
	assert_true(_keeper().panel.is_open())
	assert_eq(_notice(), "", "nor over a talk")
	_keeper().panel.close()
	body.left_island = true
	assert_eq(_notice(), "", "nor out at sea")
	body.left_island = false
	# al-caido-lo-suyo: "eat and drink something" is no word for whoever cannot get up: with friends `downed`, alone in a
	# last stand.
	body.meters.downed = true
	assert_eq(_notice(), "", "nor on the ground")
	body.meters.downed = false
	body.meters.last_stand = true
	assert_eq(_notice(), "", "nor on the ground alone")
	body.meters.last_stand = false
	assert_string_contains(_notice(), "Se nos fue El Chino", "now")


func test_whoever_died_reads_it_in_words_for_up_there() -> void:
	var body := _open()
	_with(PAPO)
	_with(CHINO)
	var watch := shell.hud.mate_watch
	watch.waiting.append(CHINO)
	body.meters.set_block_signals(true)
	body.meters.dead = true
	body.meters.set_block_signals(false)
	assert_eq(_notice(), "Se nos fue El Chino. Hazle un huequito ahí arriba, que viene con cuentos.")
	assert_eq(watch.told, [&"se_nos_fue_arriba_1"] as Array[StringName])
	assert_eq(GameState.content.get_entry(&"dialogue", &"se_nos_fue").states[1].lines.size(), 3, "three ways of them, as for the living")


func test_a_death_on_the_way_is_told_on_the_beach_and_an_old_one_to_nobody() -> void:
	var body := _open()
	_with(PAPO)
	body.left_island = true
	_mates()._lost_at_sea(_mates().members[PAPO])
	assert_eq(_notice(), "")
	body.left_island = false
	assert_string_contains(_notice(), "Papo")
	watch_signals(shell.session)
	_mates().receive_member(String(TANIA), CompanionKeeper.Where.GONE, EndingRoleData.NpcEndState.DIED, PackedInt32Array(), false)
	assert_signal_not_emitted(shell.session, "companion_died", "she died before this player came")


func test_a_loss_is_mourned_by_people_who_are_awake() -> void:
	var body := _open()
	_with(PAPO)
	_with(CHINO)
	var news := _keeper().news
	news.island_ready()
	_mates()._lost_at_sea(_mates().members[CHINO])
	body.rest_state = PlayerBody.REST_SLEEP
	for i: int in 3:
		news._physics_process(NewsKeeper.MOURN_S)
	assert_eq(_mates().last_call, &"", "nobody hears it asleep")
	body.rest_state = RestKeeper.State.AWAKE
	news._physics_process(NewsKeeper.FIRST_S)
	assert_eq(_mates().last_call, &"", "and the quiet while is lived awake")
	news._physics_process(NewsKeeper.MOURN_S)
	assert_eq(_mates().last_call, &"papo_noticias_companero_murio")


# --- what is going on now ----------------------------------------------------------------------------

func test_tania_knows_when_the_boat_is_already_there() -> void:
	_open()
	_with(TANIA)
	var boat := shell.session.spawn_creature(GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData, Vector2(8.0, 8.0))
	boat.set_physics_process(false)
	boat.route_t = 150.0
	boat.state_id = 0
	assert_true(String(_talk(TANIA)[0]).begins_with("tania_forecast_soon_"), "on its way")
	boat.state_id = 2
	assert_eq(_talk(TANIA), [&"tania_forecast_here_1"] as Array[StringName], "here")
	assert_eq(_talk(TANIA), [&"tania_forecast_here_2"] as Array[StringName])


func test_papo_shouts_hello_in_the_hurricane() -> void:
	var body := _open()
	var key: int = body.get_instance_id()
	body.climate.weather_id = HURRICANE
	var talk := _new_talk(PAPO)
	var hello: Array[StringName] = talk.state_lines(NpcTalk.GREET, key, body)
	assert_eq(hello, [&"papo_greet_ciclon_1", &"papo_greet_ciclon_2"] as Array[StringName], "la-ultima-lectura: a stranger hears who he is")
	body.known_by = {PAPO: 5}
	body.landed_with = {PAPO: 2}
	hello = talk.state_lines(NpcTalk.GREET, key, body)
	assert_eq(hello, [&"papo_greet_ciclon_1"] as Array[StringName], "an old friend: no time for more")
	assert_eq(talk.with_news(hello, key, body), hello, "and he does not say it twice")
	body.climate.weather_id = &"calm"
	assert_ne(talk.state_lines(NpcTalk.GREET, key, body), hello)


func test_everybody_notices_the_hurricane_before_anything_old() -> void:
	var body := _open()
	for flag: StringName in [ACTA, FAVOUR]:
		_flag(flag)
	body.climate.weather_id = HURRICANE
	for id: StringName in MATES:
		var talk := _new_talk(id)
		var line := talk.fresh_news(body.get_instance_id(), body)
		assert_not_null(line, String(id))
		if line == null:
			continue
		assert_eq(line.id, StringName("%s_noticias_huracan" % id))
		talk.mark_told(line, body.get_instance_id())
		line = talk.fresh_news(body.get_instance_id(), body)
		assert_true(line == null or line.slot != &"cielo", "%s: it is here, it is not coming" % id)


func test_losses_then_now_then_the_rest() -> void:
	for id: StringName in MATES:
		var topics := _topics(id)
		assert_eq(topics.slice(0, NpcTalk.LOSSES.size()), NpcTalk.LOSSES, "%s: who is missing first" % id)
		assert_eq(topics.slice(NpcTalk.LOSSES.size(), NpcTalk.LOSSES.size() + NOW.size()), NOW, "%s: then what is going on" % id)
		assert_true(topics.has(&"acta") and topics.has(&"favor"), String(id))


# --- caught together ---------------------------------------------------------------------------------

func test_who_was_caught_with_the_party_does_not_tell_it_as_hearsay() -> void:
	var body := _open()
	var key: int = body.get_instance_id()
	_flag(ACTA)
	assert_eq(_new_talk(CHINO).fresh_news(key, body).id, &"el_chino_noticias_acta", "he heard about it")
	_with(CHINO)
	_with(PAPO)
	assert_eq(_new_talk(CHINO).fresh_news(key, body).id, &"el_chino_noticias_acta", "he joined after it")
	_mates()._carry_all(true)
	assert_true(shell.session.run_record.has_flag(&"companion_el_chino_caught"))
	assert_eq(_new_talk(CHINO).fresh_news(key, body).id, &"el_chino_noticias_acta_c", "he was there")
	for id: StringName in [PAPO, TANIA, YUNIOR, &"yusnavy"] as Array[StringName]:
		_flag(StringName(CompanionKeeper.CAUGHT_FLAG % id))
		var said: Dictionary[StringName, bool] = {}
		for line: DialogueLineData in _states(id, NpcTalk.NEWS)[0].lines:
			if line.slot == &"acta" and ConditionCheck.all_hold(line.conditions, body):
				said[line.id] = true
		assert_gte(said.size(), 2, "%s still has two ways" % id)
		assert_true(said.has(StringName("%s_noticias_acta_c" % id)), "%s was there" % id)


func test_solo_every_companion_has_two_ways_to_tell_a_capture_there_or_not() -> void:
	var body := _open()
	_flag(ACTA)
	for caught: bool in [false, true]:
		for id: StringName in MATES:
			if caught:
				_flag(StringName(CompanionKeeper.CAUGHT_FLAG % id))
			var ways: int = 0
			for line: DialogueLineData in _states(id, NpcTalk.NEWS)[0].lines:
				ways += int(line.slot == &"acta" and ConditionCheck.all_hold(line.conditions, body))
			assert_gte(ways, 2, "%s, caught too: %s" % [id, caught])


func test_a_favour_has_two_ways_for_those_who_opened_alike() -> void:
	var body := _open()
	_flag(FAVOUR)
	for id: StringName in [&"marisol", &"alfredo", &"el_chino", &"tomas"] as Array[StringName]:
		var first := _new_talk(id).fresh_news(body.get_instance_id(), body)
		assert_eq(first.id, StringName("%s_noticias_favor" % id))
		assert_false(first.text_es.begins_with("Hiciste un favor"), first.text_es)
		body.heard_before = {YaDicho.key_of(first.id): 1}
		assert_eq(_new_talk(id).fresh_news(body.get_instance_id(), body).id, StringName("%s_noticias_favor_b" % id), "the next run")
		body.heard_before = {}


# --- we made it together -----------------------------------------------------------------------------

func test_who_landed_with_the_player_says_so_once() -> void:
	var body := _open()
	var key: int = body.get_instance_id()
	for id: StringName in MATES:
		body.heard_before = {}
		body.known_by = {id: 5}
		body.landed_with = {}
		var known: Array[StringName] = _new_talk(id).state_lines(NpcTalk.GREET, key, body)
		body.landed_with = {id: 1}
		var hello: Array[StringName] = _new_talk(id).state_lines(NpcTalk.GREET, key, body)
		assert_eq(hello, [StringName("%s_greet_llegamos_1" % id)] as Array[StringName], String(id))
		body.heard_before = {YaDicho.key_of(hello[0]): 1}
		assert_eq(_new_talk(id).state_lines(NpcTalk.GREET, key, body), known, "%s: told, on to the greeting of an old friend" % id)


func test_the_profile_brings_the_landings_and_a_saved_run_keeps_them() -> void:
	RunSave.enabled = true
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	perfil.add_count(Perfil.NPC_LANDED_COUNT % PAPO, 2)
	perfil.add_count(Perfil.NPC_LANDED_COUNT % "nobody", 2)
	perfil.save()
	shell = _shell()
	shell.start_solo()
	assert_eq(shell.session.body(1).landed_with, {PAPO: 2} as Dictionary[StringName, int])
	var body := shell.session.body(1)
	var member := _with(PAPO)
	member.state.hunger = _tuning().hunger_need_at + _tuning().hunger_rearm
	member.hunger_said = true
	assert_eq(_keeper().talk_of(PAPO).state_lines(CompanionKeeper.HUNGRY, body.get_instance_id()), [&"papo_hungry_1"] as Array[StringName])
	# A run is kept as it stood on arriving: over to the next island, with him aboard.
	_mates().body_of(PAPO).global_position = body.global_position + Vector2(8.0, 0.0)
	_mates().board(GameState.content.get_entry(&"routes", &"raft") as RouteData, body.global_position, [body] as Array[PlayerBody])
	shell.travel.travel(shell.travel.next_id())
	await wait_process_frames(3)
	assert_true(RunSaveKeeper.of(shell.session).leave())
	shell.back_to_title()
	await wait_process_frames(2)
	# Whatever the profile has learned meanwhile, the run goes on as it was.
	perfil = Perfil.load_from(Perfil.path_beside(settings_path))
	perfil.add_count(Perfil.NPC_LANDED_COUNT % PAPO, 1)
	perfil.save()
	assert_true(shell.go_on_solo())
	await wait_process_frames(2)
	body = shell.session.body(1)
	assert_eq(body.landed_with, {PAPO: 2} as Dictionary[StringName, int])
	assert_true(_mates().members[PAPO].hunger_said, "he has already asked")
	assert_eq(_keeper().talk_of(PAPO).state_lines(CompanionKeeper.HUNGRY, body.get_instance_id()), [&"papo_hungry_2"] as Array[StringName], "and goes on where he was")
	shell._end_run()


# cabos-de-los-textos: hungry with the guard on the beach he kept quiet, and they left before he could say so.
func test_what_the_guard_kept_him_from_shouting_is_shouted_in_a_run_gone_on_with() -> void:
	RunSave.enabled = true
	shell = _shell()
	shell.start_solo()
	var body := shell.session.body(1)
	var member := _with(PAPO)
	member.state.hunger = _tuning().hunger_need_at - 5.0
	member.hunger_said = true
	member.hunger_waits = true
	member.quiet_s = 0.0
	_mates().body_of(PAPO).global_position = body.global_position + Vector2(8.0, 0.0)
	_mates().board(GameState.content.get_entry(&"routes", &"raft") as RouteData, body.global_position, [body] as Array[PlayerBody])
	shell.travel.travel(shell.travel.next_id())
	await wait_process_frames(3)
	assert_true(RunSaveKeeper.of(shell.session).leave())
	shell.back_to_title()
	await wait_process_frames(2)
	assert_true(shell.go_on_solo())
	_mates().last_call = &""
	await wait_physics_frames(3)
	assert_string_starts_with(String(_mates().last_call), "papo_hungry_")
	assert_false(_mates().members[PAPO].hunger_waits, "once")
	shell._end_run()


# --- a run given up ----------------------------------------------------------------------------------

func _met_in_profile(id: StringName) -> int:
	return Perfil.load_from(Perfil.path_beside(settings_path)).count_of(Conocidos.COUNT_KEY % id)


func test_a_run_given_up_was_met_all_the_same_and_once() -> void:
	_open()
	for id: StringName in [&"coast_cay", REEF] as Array[StringName]:
		shell.travel.travel(id)
		await wait_process_frames(2)
	var body := shell.session.body(1)
	var ramon := _keeper().body_of(RAMON)
	assert_not_null(ramon, "on the first reef")
	if ramon == null:
		return
	body.global_position = ramon.global_position + Vector2(0.0, 8.0)
	ramon.interactable.use(body)
	_keeper().panel.close()
	assert_eq(_met_in_profile(RAMON), 0, "not yet")
	var recuerdos := RecuerdosKeeper.of(shell.session)
	recuerdos.keep_people()
	recuerdos.keep_people()
	assert_eq(recuerdos.perfil.count_of(Conocidos.COUNT_KEY % RAMON), 1, "however many times it is given up")
	assert_true(recuerdos._new_people().has(RAMON), "and the summary of a guest who comes back still calls him new")
	shell._abandon()
	assert_eq(_met_in_profile(RAMON), 1)
	await wait_process_frames(2)
	NetManager.leave()
	NetManager.start_solo()
	assert_eq(_open().known_by, {RAMON: 1} as Dictionary[StringName, int], "the next run he knows the face")


func test_a_kept_run_that_another_replaces_was_lived_too() -> void:
	RunSave.enabled = true
	shell = _shell()
	shell.start_solo()
	RecuerdosKeeper.of(shell.session).met(RAMON)
	assert_true(RunSaveKeeper.of(shell.session).leave())
	shell.back_to_title()
	await wait_process_frames(2)
	assert_eq(_met_in_profile(RAMON), 0, "it may still go on")
	shell.start_solo()
	assert_eq(shell.session.body(1).known_by, {RAMON: 1} as Dictionary[StringName, int])
	await wait_process_frames(2)
	shell._end_run()


## One player at this keyboard, back in a host's run that was counted as it stood when the host went.
func test_a_guest_who_came_back_and_gives_up_counts_once() -> void:
	_open()
	var recuerdos := RecuerdosKeeper.of(shell.session)
	var key: String = Conocidos.COUNT_KEY % RAMON
	recuerdos.met(RAMON)
	recuerdos.perfil.add_count(key)
	recuerdos.perfil.run_log.push_front({"run": RunKind.run_id(shell.session), Perfil.LOG_CUT: true, Perfil.LOG_PAID: {Perfil.PAID_COUNTS: {key: 1}}})
	recuerdos.keep_people()
	assert_eq(recuerdos.perfil.count_of(key), 1)


# --- more to say on the trip -------------------------------------------------------------------------

func test_on_the_trip_they_have_eight_more_things_to_say_and_only_there() -> void:
	var body := _open()
	var key: int = body.get_instance_id()
	for id: StringName in MATES:
		var ashore := _new_talk(id)
		for i: int in PLAIN_CHATS + 1:
			assert_false(_on_trip(ashore.state_lines(NpcTalk.CHAT, key, body)[0]), "%s, a stranger" % id)
		_with(id)
		var aboard := _new_talk(id)
		var heard: Array[StringName] = []
		# Ramón's plain ones speak of the wait on his own cay: aboard he leaves them there.
		for i: int in ON_THE_TRIP + (0 if id == RAMON else PLAIN_CHATS):
			heard.append(aboard.state_lines(NpcTalk.CHAT, key, body)[0])
		assert_eq(heard.filter(_on_trip).size(), ON_THE_TRIP, "%s: all eight" % id)
		for line_id: StringName in heard:
			assert_eq(heard.count(line_id), 1, "%s before the list is through" % line_id)
		if id == TANIA:
			_mates()._died(_mates().members[id])
		else:
			_mates()._leave_behind(_mates().members[id])
		var gone := _new_talk(id)
		for i: int in PLAIN_CHATS + 1:
			assert_false(_on_trip(gone.state_lines(NpcTalk.CHAT, key, body)[0]), "%s, no longer with the party" % id)


func _on_trip(id: StringName) -> bool:
	return String(id).contains("_chat_companion_")


func test_yunior_still_speaks_of_his_uncle_on_the_way() -> void:
	var body := _open()
	var key: int = body.get_instance_id()
	_with(YUNIOR)
	var twins := _states(YUNIOR, NpcTalk.CHAT).filter(func(state: DialogueStateData) -> bool:
		return state.lines.any(func(line: DialogueLineData) -> bool: return _on_trip(line.id)))
	assert_eq(twins.size(), 4, "a travelling twin for each of the four")
	for case: Array in [[&"", [&"yunior_chat_3", &"yunior_chat_5"]], [&"yunior_el_telefono_done", [&"yunior_chat_3b", &"yunior_chat_5"]],
			[&"yunior_tio_callado_done", [&"yunior_chat_lied_1"]], [&"yunior_tio_done", [&"yunior_chat_told_1", &"yunior_chat_told_2"]]]:
		if case[0] != &"":
			_flag(case[0])
		var talk := _new_talk(YUNIOR)
		var heard: Array[StringName] = []
		for i: int in 5:
			heard.append(talk.state_lines(NpcTalk.CHAT, key, body)[0])
		for line_id: StringName in case[1]:
			assert_has(heard, line_id, "in the first talks: what he asks for, or what became of it")
