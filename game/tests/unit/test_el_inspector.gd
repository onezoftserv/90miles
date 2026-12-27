extends GutTest
## el-inspector: his data, handwritten lines and pure sums, and then exactly 1 player, offline,
## through the shell: he turns up on some runs by the seed; while he stands on Ramón's reef a
## visible player carrying lobster in his sight is stopped, inspected (the lobster taken, a fine
## with it) or, running, brings the patrol; hidden, out of sight or not carrying it nothing
## happens; a bribe buys the day; and Ramón says his watched lines while he is watched.

const GARRIDO: StringName = &"garrido"
const RAMON: StringName = &"ramon"
const LOBSTER: StringName = &"lobster"
const ISLAND: int = 3
const STEP_S: float = 1.0 / 60.0

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_el_inspector")
	rig.before()


func after_each() -> void:
	rig.after()


# The first run seed from 1 on which he turns up (or does not).
func _seed(there: bool) -> int:
	var data := InspectorData.of(GARRIDO)
	for run_seed: int in range(1, 200):
		if data.turns_up(run_seed, GARRIDO) == there:
			return run_seed
	return -1


func _on_his_reef(there: bool = true) -> GameShell:
	var shell := rig.shell(_seed(there))
	await rig.go_to(shell, ISLAND)
	return shell


func test_he_is_data_with_handwritten_lines() -> void:
	var npc := GameState.content.get_entry(&"npcs", GARRIDO) as NpcData
	var ramon := GameState.content.get_entry(&"npcs", RAMON) as NpcData
	var data := InspectorData.of(GARRIDO)
	assert_not_null(npc, "resources/npcs/garrido.tres")
	assert_not_null(data, "resources/npc_inspector_garrido.tres")
	assert_not_null(NpcLookData.of(GARRIDO), "he is drawn")
	assert_eq(npc.dialogue_mode, NpcData.DialogueMode.HANDWRITTEN)
	assert_eq(npc.spawn_rules[0].min_island, ramon.spawn_rules[0].min_island, "Ramón's island")
	assert_eq(npc.spawn_rules[0].poi_id, ramon.spawn_rules[0].poi_id)
	assert_true(data.contraband_ids.has(LOBSTER))
	assert_eq(data.watched_npc_id, RAMON)
	assert_gt(data.run_tiles, data.sight_tiles_day, "running is leaving his sight, not a step back")
	assert_gt(data.bribe_value, data.fine_value, "the bribe costs more than one fine, and saves the lobster")
	assert_gt(rig.check_dialogue(npc.dialogue_id, GARRIDO), 15)
	var talk := NpcTalk.create(npc, GameState.content)
	for state: StringName in [InspectorKeeper.GREET, InspectorKeeper.DEMAND, InspectorKeeper.BRIBED, InspectorKeeper.CHAT_BRIBED, InspectorKeeper.CALL_HALT, InspectorKeeper.CALL_SEIZE, InspectorKeeper.CALL_NO_FINE, InspectorKeeper.CALL_CLEAN, InspectorKeeper.CALL_RAN]:
		assert_false(talk.state_lines(state, 0).is_empty(), "he has lines for %s" % state)
	assert_eq(talk.form_text(InspectorKeeper.BRIBE_PROMPT, "es"), "Arreglarse con Garrido")
	assert_eq(talk.form_text(InspectorKeeper.BRIBE_PROMPT, "en"), "Settle up with Garrido")
	# Ramón has a watched line for each of his own states.
	assert_gt(rig.check_dialogue(ramon.dialogue_id, RAMON), 20)
	var ramon_talk := NpcTalk.create(ramon, GameState.content)
	for state: String in ["chat", "ramon_la_nasa_offer", "ramon_la_nasa_active", "ramon_la_nasa_done", "ramon_la_nasa_after"]:
		assert_false(ramon_talk.state_lines(StringName(data.watched_prefix + state), 0).is_empty(), "Ramón's watched %s" % state)
	var boat := GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData
	assert_gte(data.signal_noise_tiles, boat.patrol.noise_alert_min_radius_tiles)
	assert_null(InspectorData.of(RAMON), "Ramón inspects nobody")


func test_he_turns_up_on_some_runs_by_the_seed() -> void:
	var data := InspectorData.of(GARRIDO)
	var there: int = 0
	for run_seed: int in range(1, 201):
		assert_eq(data.turns_up(run_seed, GARRIDO), data.turns_up(run_seed, GARRIDO), "one roll per run")
		there += int(data.turns_up(run_seed, GARRIDO))
	assert_between(there, 60, 140, "about half the runs")


func test_the_fine_is_the_cheapest_way_to_pay() -> void:
	var inventory := Inventory.new()
	for id: StringName in [&"nails", &"cuc_coin", LOBSTER, &"knife"]:
		inventory.register(GameState.content.get_entry(&"items", id) as ItemData)
	var values := TradeValues.standard()
	var contraband: Array[StringName] = [LOBSTER]
	assert_eq(InspectorRules.fine_of(inventory, values, 3, contraband), {}, "empty pockets pay no fine")
	inventory.add(LOBSTER, 2)
	assert_eq(InspectorRules.carried(inventory, contraband), 2)
	assert_eq(InspectorRules.fine_of(inventory, values, 3, contraband), {}, "the contraband is not the fine")
	inventory.add(&"nails", 2)
	assert_eq(InspectorRules.fine_of(inventory, values, 3, contraband), {"id": &"nails", "units": 2}, "all there is, when it does not cover it")
	inventory.add(&"nails", 4)
	assert_eq(InspectorRules.fine_of(inventory, values, 3, contraband), {"id": &"nails", "units": 3})
	inventory.add(&"cuc_coin", 2)
	inventory.add(&"knife", 1)
	var last: Array[ItemData.Category] = InspectorData.of(GARRIDO).fine_last_categories
	assert_true(last.has(ItemData.Category.TOOL), "tools pay last")
	assert_eq(InspectorRules.fine_of(inventory, values, 3, contraband, last), {"id": &"nails", "units": 3}, "the cheapest way to pay: nails before the chavito")
	inventory.remove_id(&"nails", 5)
	assert_eq(InspectorRules.fine_of(inventory, values, 3, contraband, last), {"id": &"cuc_coin", "units": 1}, "one nail does not cover it: the chavito does, and the knife is spared")
	inventory.remove_id(&"cuc_coin", 2)
	assert_eq(InspectorRules.fine_of(inventory, values, 3, contraband, last), {"id": &"nails", "units": 1}, "still not the knife while anything else is worth something")
	inventory.remove_id(&"nails", 1)
	assert_eq(InspectorRules.fine_of(inventory, values, 3, contraband, last), {"id": &"knife", "units": 1}, "with nothing else, the knife")
	inventory.free()


# la-gente-distingue: Ramón asks in other words while he looks on, and the libreta keeps the errand all the same.
func test_solo_what_is_asked_under_his_eye_is_in_the_libreta() -> void:
	var shell: GameShell = await _on_his_reef()
	var keeper := NpcKeeper.of(shell.session)
	assert_true(keeper.inspectors.watching(RAMON))
	assert_true(keeper.errand_lines().is_empty())
	PeopleRig.talk(shell, RAMON)
	assert_true(keeper.last_heard.any(func(line: StringName) -> bool: return String(line).contains("watched_ramon_la_nasa")), "%s" % [keeper.last_heard])
	assert_eq(keeper.errand_lines().size(), 1)


func test_solo_lobster_in_his_sight_is_taken_with_a_fine() -> void:
	var shell: GameShell = await _on_his_reef()
	var keeper := NpcKeeper.of(shell.session)
	var inspectors := keeper.inspectors
	var body := shell.session.body(1)
	var garrido := keeper.body_of(GARRIDO)
	var data := InspectorData.of(GARRIDO)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_not_null(garrido, "this run he turned up on Ramón's reef")
	assert_ne(garrido.position, keeper.body_of(RAMON).position)
	body.inventory.add(LOBSTER, 2)
	body.inventory.add(&"nails", 6)
	# Out of his sight, or hidden in it: carrying it is nothing.
	body.global_position = garrido.global_position + Vector2((data.sight_tiles_day + 2.0) * IslandLayout.TILE, 0.0)
	inspectors.step(1.0)
	assert_false(inspectors.stopped(GARRIDO, 1), "out of sight")
	body.global_position = garrido.global_position + Vector2(2.0 * IslandLayout.TILE, 0.0)
	body.stealth_state = MovementStep.Stealth.HIDDEN
	inspectors.step(1.0)
	assert_false(inspectors.stopped(GARRIDO, 1), "hidden, she carries it past him")
	# In sight: stopped, then inspected.
	body.stealth_state = MovementStep.Stealth.VISIBLE
	watch_signals(shell.session)
	inspectors.step(STEP_S)
	assert_true(inspectors.stopped(GARRIDO, 1))
	assert_signal_emitted(shell.session, "call_shown")
	assert_eq(keeper.last_call, &"garrido_call_halt_1")
	inspectors.step(data.halt_s * 0.5)
	assert_eq(body.inventory.count_id(LOBSTER), 2, "nothing is taken before the inspection")
	inspectors.step(data.halt_s * 0.6)
	assert_false(inspectors.stopped(GARRIDO, 1))
	assert_eq(body.inventory.count_id(LOBSTER), 0, "the lobster is confiscated")
	assert_eq(body.inventory.count_id(&"nails"), 6 - data.fine_value, "and the fine with it")
	assert_eq(inspectors.seized_units, 2)
	assert_eq(keeper.last_call, &"garrido_call_seize_1")
	assert_true(shell.session.run_record.has_flag(InspectorKeeper.FINED_FLAG))
	assert_false(shell.session.run_record.has_flag(InspectorKeeper.CALLED_FLAG))
	assert_false(inspectors.called(GARRIDO))
	# With no lobster he has no business with her.
	inspectors.step(data.calm_s + 1.0)
	inspectors.step(1.0)
	assert_false(inspectors.stopped(GARRIDO, 1))
	assert_eq(body.inventory.count_id(&"nails"), 6 - data.fine_value)
	assert_false(get_tree().paused)


func test_solo_running_brings_the_patrol_and_he_keeps_signalling() -> void:
	var shell: GameShell = await _on_his_reef()
	var keeper := NpcKeeper.of(shell.session)
	var inspectors := keeper.inspectors
	var body := shell.session.body(1)
	var garrido := keeper.body_of(GARRIDO)
	var data := InspectorData.of(GARRIDO)
	body.inventory.add(LOBSTER, 1)
	body.global_position = garrido.global_position + Vector2(2.0 * IslandLayout.TILE, 0.0)
	inspectors.step(STEP_S)
	assert_true(inspectors.stopped(GARRIDO, 1))
	var noises: int = shell.session.events.noise_count
	body.global_position = garrido.global_position + Vector2((data.run_tiles + 1.0) * IslandLayout.TILE, 0.0)
	inspectors.step(STEP_S)
	assert_false(inspectors.stopped(GARRIDO, 1))
	assert_eq(keeper.last_call, &"garrido_call_ran_1")
	assert_true(inspectors.called(GARRIDO), "every peer is told")
	assert_true(shell.session.run_record.has_flag(InspectorKeeper.CALLED_FLAG))
	assert_eq(body.inventory.count_id(LOBSTER), 1, "she kept the lobster")
	inspectors.step(STEP_S)
	assert_eq(shell.session.events.noise_count, noises + 1, "his signal is a noise on the world's bus")
	assert_eq(shell.session.events.last_noise.source, InspectorKeeper.NOISE_SOURCE)
	assert_eq(shell.session.events.last_noise.position, garrido.global_position)
	inspectors.step(data.signal_every_s + 0.1)
	assert_eq(shell.session.events.noise_count, noises + 2)
	# A new day: he puts his hand down.
	var clock: DayClock = inspectors.sky().clock
	clock.set_time(clock.time_of_day_s, clock.day + 1)
	inspectors.step(STEP_S)
	assert_false(inspectors.called(GARRIDO))
	noises = shell.session.events.noise_count
	inspectors.step(data.signal_every_s * 2.0)
	assert_eq(shell.session.events.noise_count, noises)


func test_solo_a_bribe_buys_the_day() -> void:
	var shell: GameShell = await _on_his_reef()
	var keeper := NpcKeeper.of(shell.session)
	var inspectors := keeper.inspectors
	var body := shell.session.body(1)
	var garrido := keeper.body_of(GARRIDO)
	var data := InspectorData.of(GARRIDO)
	assert_eq(PeopleRig.talk(shell, GARRIDO), [&"garrido_greet_1", &"garrido_greet_2", &"garrido_greet_3", &"garrido_greet_4"] as Array[StringName])
	assert_eq(keeper.prompt_for(GARRIDO, body, "es"), "Hablar con Garrido", "empty hands: only talk")
	assert_eq(PeopleRig.talk(shell, GARRIDO), [&"garrido_demand_1"] as Array[StringName])
	# Lobster does not bribe him, and too little is refused with nothing taken.
	PeopleRig.hold(body, &"nails", 2)
	assert_false(inspectors.can_bribe(GARRIDO, body))
	assert_eq(PeopleRig.talk(shell, GARRIDO), [&"garrido_demand_2"] as Array[StringName])
	assert_eq(body.inventory.count_id(&"nails"), 2)
	assert_eq(inspectors.bribe_units(GARRIDO, GameState.content.get_entry(&"items", LOBSTER) as ItemData), 0)
	PeopleRig.hold(body, &"cuc_coin", 1)
	assert_true(inspectors.can_bribe(GARRIDO, body))
	assert_eq(keeper.prompt_for(GARRIDO, body, "es"), "Arreglarse con Garrido")
	assert_eq(keeper.prompt_for(GARRIDO, body, "en"), "Settle up with Garrido")
	assert_eq(PeopleRig.talk(shell, GARRIDO), [&"garrido_bribed_1", &"garrido_bribed_2"] as Array[StringName])
	assert_eq(body.inventory.count_id(&"cuc_coin"), 0, "the host took the bribe")
	assert_true(inspectors.bribed(GARRIDO))
	assert_true(shell.session.run_record.has_flag(InspectorKeeper.BRIBED_FLAG))
	assert_eq(keeper.prompt_for(GARRIDO, body, "es"), "Hablar con Garrido")
	# Bribed, lobster under his nose is nothing, all day.
	body.inventory.add(LOBSTER, 2)
	body.global_position = garrido.global_position + Vector2(IslandLayout.TILE, 0.0)
	inspectors.step(STEP_S)
	inspectors.step(data.halt_s * 3.0)
	assert_false(inspectors.stopped(GARRIDO, 1))
	assert_eq(body.inventory.count_id(LOBSTER), 2)
	assert_eq(PeopleRig.talk(shell, GARRIDO), [&"garrido_chat_bribed_1"] as Array[StringName])
	# The next day the regulation is back.
	var clock: DayClock = inspectors.sky().clock
	clock.set_time(clock.time_of_day_s, clock.day + 1)
	body.global_position = garrido.global_position + Vector2(IslandLayout.TILE, 0.0)
	inspectors.step(STEP_S)
	assert_false(inspectors.bribed(GARRIDO))
	inspectors.step(STEP_S)
	assert_true(inspectors.stopped(GARRIDO, 1))


func test_solo_dropped_in_front_of_him_is_taken_and_left_far_off_is_hidden() -> void:
	var shell: GameShell = await _on_his_reef()
	var keeper := NpcKeeper.of(shell.session)
	var inspectors := keeper.inspectors
	var body := shell.session.body(1)
	var garrido := keeper.body_of(GARRIDO)
	var data := InspectorData.of(GARRIDO)
	var near: Vector2 = garrido.global_position + Vector2(2.0 * IslandLayout.TILE, 0.0)
	# Stopped, she drops it at her feet: he takes it off the ground. A lobster still in its trap
	# (a harvest hold) and one left far off are not his.
	body.inventory.add(LOBSTER, 1)
	body.global_position = near
	inspectors.step(STEP_S)
	assert_true(inspectors.stopped(GARRIDO, 1))
	body.inventory.remove_id(LOBSTER, 1)
	var dropped := shell.session.spawn_pickup(LOBSTER, 1, near)
	var in_trap := shell.session.spawn_pickup(LOBSTER, 1, near + Vector2(8.0, 8.0), 2.0)
	var far_off := shell.session.spawn_pickup(LOBSTER, 1, garrido.global_position + Vector2((data.seize_tiles + data.run_tiles) * IslandLayout.TILE, 0.0))
	inspectors.step(data.halt_s + 0.1)
	assert_true(dropped.is_queued_for_deletion(), "dropped in front of him: confiscated")
	assert_false(in_trap.is_queued_for_deletion(), "Ramón's traps are not inspected")
	assert_false(far_off.is_queued_for_deletion(), "left far off, it is hidden")
	assert_eq(inspectors.seized_units, 1)
	assert_eq(keeper.last_call, &"garrido_call_no_fine_1", "nothing of value on her: no fine to take")
	# Stopped and found clean (she ate it): nothing owed.
	inspectors.step(data.calm_s + 1.0)
	await wait_physics_frames(2)
	body.inventory.add(LOBSTER, 1)
	body.inventory.add(&"nails", 3)
	inspectors.step(STEP_S)
	assert_true(inspectors.stopped(GARRIDO, 1))
	body.inventory.remove_id(LOBSTER, 1)
	inspectors.step(data.halt_s + 0.1)
	assert_eq(keeper.last_call, &"garrido_call_clean_1")
	assert_eq(body.inventory.count_id(&"nails"), 3, "found clean, no fine")


func test_solo_ramon_says_his_watched_lines_while_he_is_watched() -> void:
	var shell: GameShell = await _on_his_reef()
	var keeper := NpcKeeper.of(shell.session)
	var inspectors := keeper.inspectors
	var body := shell.session.body(1)
	assert_true(inspectors.watching(RAMON))
	var heard: Array[StringName] = PeopleRig.talk(shell, RAMON)
	assert_eq(heard.slice(0, 2), [&"ramon_greet_1", &"ramon_greet_2"] as Array[StringName], "his greeting is his own")
	assert_eq(heard.slice(heard.size() - 2), [&"ramon_watched_ramon_la_nasa_offer_1", &"ramon_watched_ramon_la_nasa_offer_2"] as Array[StringName], "the favour is asked quietly")
	assert_eq(PeopleRig.talk(shell, RAMON), [&"ramon_watched_chat_1", &"ramon_watched_ramon_la_nasa_active_1"] as Array[StringName])
	# The favour is the same favour: the wood is taken and the reward paid, lobster included.
	body.inventory.add(&"driftwood", 2)
	# las-nasas (2026-12-13): his traps are asked in turn right after, quietly too.
	assert_eq(PeopleRig.talk(shell, RAMON), [&"ramon_watched_ramon_la_nasa_done_1", &"ramon_watched_ramon_la_nasa_done_2", &"ramon_watched_ramon_la_nasa_done_3", &"ramon_watched_ramon_las_nasas_offer_1", &"ramon_watched_ramon_las_nasas_offer_2"] as Array[StringName])
	assert_eq(body.inventory.count_id(&"driftwood"), 0)
	assert_eq(body.inventory.count_id(LOBSTER), 1, "paid in lobster, under the inspector's nose")
	assert_true(keeper.talk_of(RAMON).quest_done)
	# las-nasas (2026-12-13): the talk closes on the traps he asked for, not on the mended trap.
	assert_eq(PeopleRig.talk(shell, RAMON), [&"ramon_watched_chat_2", &"ramon_watched_ramon_las_nasas_active_1"] as Array[StringName])
	# Bribed, the inspector is not watching and Ramón talks as himself.
	body.inventory.remove_id(LOBSTER, 1)
	PeopleRig.talk(shell, GARRIDO)
	PeopleRig.hold(body, &"cuc_coin", 1)
	PeopleRig.talk(shell, GARRIDO)
	assert_false(inspectors.watching(RAMON))
	var own: Array[StringName] = PeopleRig.talk(shell, RAMON)
	assert_eq(own.size(), 2)
	assert_true(String(own[0]).begins_with("ramon_chat_"), "his own chat: %s" % own[0])
	# las-nasas (2026-12-13): his own word about the traps still out.
	assert_true(String(own[1]).begins_with("ramon_las_nasas_active_"), "his own word on the traps: %s" % own[1])


func test_solo_on_a_run_without_him_lobster_is_just_lobster() -> void:
	var shell: GameShell = await _on_his_reef(false)
	var keeper := NpcKeeper.of(shell.session)
	var body := shell.session.body(1)
	assert_null(keeper.body_of(GARRIDO), "this run he did not turn up")
	assert_not_null(keeper.body_of(RAMON))
	assert_false(keeper.inspectors.watching(RAMON))
	body.inventory.add(LOBSTER, 2)
	body.global_position = keeper.body_of(RAMON).global_position + Vector2(IslandLayout.TILE, 0.0)
	keeper.inspectors.step(30.0)
	assert_eq(body.inventory.count_id(LOBSTER), 2)
	var heard: Array[StringName] = PeopleRig.talk(shell, RAMON)
	assert_eq(heard[heard.size() - 1], &"ramon_la_nasa_offer_2", "Ramón's own lines")
