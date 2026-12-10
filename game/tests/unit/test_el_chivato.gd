extends GutTest
## el-chivato: the informer's day as pure state, his data and handwritten lines, and then exactly
## 1 player, offline, through the shell: unseen he owes nothing (hidden, or out of his reach),
## seen the grace runs with rising warnings, unpaid he informs (the patrol boat that was away
## comes to its horizon at once and his signal is a noise the patrol's own rule hears), and a
## tribute of value paid with the hold silences him until the next day.

const EUSEBIO: StringName = &"eusebio"
const ISLAND: int = 5
const STEP_S: float = 1.0 / 60.0

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_el_chivato")
	rig.before()


func after_each() -> void:
	rig.after()


func _data() -> InformerData:
	var data := InformerData.new()
	data.grace_s = 30.0
	data.tell_at = PackedFloat32Array([0.66, 0.33])
	data.signal_every_s = 5.0
	return data


func test_his_day_as_pure_state() -> void:
	var data := _data()
	var watch := InformerWatch.new()
	assert_eq(watch.step(1.0, 1, false, data), [] as Array[StringName], "nobody seen, nothing owed")
	assert_eq(watch.state, InformerWatch.State.IDLE)
	assert_eq(watch.step(1.0, 1, true, data), [InformerWatch.EVENT_NOTICED] as Array[StringName])
	assert_eq(watch.state, InformerWatch.State.SEEN)
	assert_true(watch.owes())
	# The warnings come as the grace runs out, each once, and walking away does not stop it.
	var events: Array[StringName] = []
	for second: int in 29:
		events.append_array(watch.step(1.0, 1, false, data))
	assert_eq(events, [InformerWatch.EVENT_TELL, InformerWatch.EVENT_TELL] as Array[StringName], "two rising warnings")
	assert_eq(watch.state, InformerWatch.State.SEEN)
	events = watch.step(1.5, 1, false, data)
	assert_eq(events, [InformerWatch.EVENT_INFORMED] as Array[StringName])
	assert_eq(watch.state, InformerWatch.State.INFORMED)
	# Informed and unpaid: he keeps signalling.
	var signals: int = 0
	for second: int in 11:
		signals += watch.step(1.0, 1, false, data).count(InformerWatch.EVENT_SIGNAL)
	assert_eq(signals, 3, "at once, then every five seconds")
	# Paid, even late: silence until the next day.
	assert_true(watch.pay())
	assert_false(watch.pay(), "paid once a day")
	for second: int in 20:
		assert_eq(watch.step(1.0, 1, true, data), [] as Array[StringName])
	# A new day, a new tribute.
	assert_eq(watch.step(1.0, 2, false, data), [InformerWatch.EVENT_NEW_DAY] as Array[StringName])
	assert_eq(watch.state, InformerWatch.State.IDLE)
	assert_true(watch.owes())
	# Paying before he ever informs: nothing happens that day.
	watch.notice(data)
	watch.pay()
	for second: int in 60:
		assert_eq(watch.step(1.0, 2, true, data), [] as Array[StringName])


func test_he_is_data_with_handwritten_lines() -> void:
	var npc := GameState.content.get_entry(&"npcs", EUSEBIO) as NpcData
	var data := InformerData.of(EUSEBIO)
	assert_not_null(npc, "resources/npcs/eusebio.tres")
	assert_not_null(data, "resources/npc_informer_eusebio.tres")
	assert_eq(npc.dialogue_mode, NpcData.DialogueMode.HANDWRITTEN)
	assert_eq(npc.spawn_rules[0].min_island, ISLAND)
	assert_gt(data.tribute_value, 0)
	assert_gt(data.notice_tiles_day, data.notice_tiles_night, "he sees less far in the dark")
	assert_gt(data.grace_s, 30.0, "time to pay, hide or leave")
	assert_gt(rig.check_dialogue(npc.dialogue_id, EUSEBIO), 12)
	var talk := NpcTalk.create(npc, GameState.content)
	for state: StringName in [InformerKeeper.GREET, InformerKeeper.DEMAND, InformerKeeper.PAID, InformerKeeper.CHAT_PAID, InformerKeeper.AFTER_INFORM, InformerKeeper.CALL_NOTICE, InformerKeeper.CALL_TELL, InformerKeeper.CALL_INFORM]:
		assert_false(talk.state_lines(state, 0).is_empty(), "he has lines for %s" % state)
	assert_eq(talk.form_text(InformerKeeper.TRIBUTE_PROMPT, "es"), "Darle algo a Eusebio")
	assert_eq(talk.form_text(InformerKeeper.TRIBUTE_PROMPT, "en"), "Give Eusebio something")
	assert_eq(talk.state_lines(InformerKeeper.CALL_TELL, 0).size(), data.tell_at.size(), "a warning line for each warning")
	# His signal is a noise the shipped patrol hears by its own rule.
	var boat := GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData
	assert_gte(data.signal_noise_tiles, boat.patrol.noise_alert_min_radius_tiles, "loud enough for the patrol's noise rule")
	assert_null(InformerData.of(&"ramon"), "Ramón informs on nobody")


func test_solo_unseen_he_owes_nothing_and_seen_the_grace_runs() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, ISLAND)
	var keeper := NpcKeeper.of(shell.session)
	var informers := keeper.informers
	var body := shell.session.body(1)
	var eusebio := keeper.body_of(EUSEBIO)
	var data := InformerData.of(EUSEBIO)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_not_null(eusebio, "he stands on the third reef")
	assert_ne(eusebio.position, keeper.body_of(&"yoyo").position, "two people of one island never share a cell")
	var watch := informers.watch_of(EUSEBIO)
	# Out of his reach: nothing.
	body.global_position = eusebio.global_position + Vector2((data.notice_tiles_day + 2.0) * IslandLayout.TILE, 0.0)
	informers.step(1.0)
	assert_eq(watch.state, InformerWatch.State.IDLE, "out of reach he sees nobody")
	# Close but hidden: the third way.
	body.global_position = eusebio.global_position + Vector2(2.0 * IslandLayout.TILE, 0.0)
	body.stealth_state = MovementStep.Stealth.HIDDEN
	informers.step(1.0)
	assert_eq(watch.state, InformerWatch.State.IDLE, "hidden, she passes him unseen")
	assert_eq(informers.state_of(EUSEBIO), InformerWatch.State.IDLE)
	# Seen: he calls, and the grace runs.
	body.stealth_state = MovementStep.Stealth.VISIBLE
	watch_signals(shell.session)
	informers.step(STEP_S)
	assert_eq(watch.state, InformerWatch.State.SEEN)
	assert_eq(informers.state_of(EUSEBIO), InformerWatch.State.SEEN, "every peer is told")
	assert_signal_emitted(shell.session, "call_shown")
	assert_eq(keeper.last_call, &"eusebio_call_notice_1")
	body.global_position = eusebio.global_position + Vector2(40.0 * IslandLayout.TILE, 0.0)
	informers.step(data.grace_s * 0.4)
	assert_eq(keeper.last_call, &"eusebio_call_tell_1", "the first warning")
	informers.step(data.grace_s * 0.3)
	assert_eq(keeper.last_call, &"eusebio_call_tell_2", "the second, more pressing")
	assert_false(shell.session.run_record.has_flag(InformerKeeper.INFORMED_FLAG))
	var noises: int = shell.session.events.noise_count
	informers.step(data.grace_s * 0.4)
	assert_eq(watch.state, InformerWatch.State.INFORMED, "unpaid, he informs")
	assert_eq(keeper.last_call, &"eusebio_call_inform_1")
	assert_true(shell.session.run_record.has_flag(InformerKeeper.INFORMED_FLAG))
	informers.step(STEP_S)
	assert_eq(shell.session.events.noise_count, noises + 1, "his signal is a noise on the world's bus")
	assert_eq(shell.session.events.last_noise.source, InformerKeeper.NOISE_SOURCE)
	assert_eq(shell.session.events.last_noise.position, eusebio.global_position, "at his feet")
	assert_eq(shell.session.events.last_noise.radius_tiles, data.signal_noise_tiles)
	informers.step(data.signal_every_s + 0.1)
	assert_eq(shell.session.events.noise_count, noises + 2, "and he keeps at it")
	assert_false(get_tree().paused)


func test_solo_the_tribute_is_paid_with_the_hold_and_lasts_the_day() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, ISLAND)
	var keeper := NpcKeeper.of(shell.session)
	var informers := keeper.informers
	var body := shell.session.body(1)
	var eusebio := keeper.body_of(EUSEBIO)
	var data := InformerData.of(EUSEBIO)
	var watch := informers.watch_of(EUSEBIO)
	# The first talk is his demand, and talking to him is being seen.
	var heard: Array[StringName] = PeopleRig.talk(shell, EUSEBIO)
	assert_eq(heard, [&"eusebio_greet_1", &"eusebio_greet_2", &"eusebio_greet_3"] as Array[StringName])
	assert_eq(watch.state, InformerWatch.State.SEEN)
	assert_eq(keeper.prompt_for(EUSEBIO, body, "es"), "Hablar con Eusebio", "empty hands: only talk")
	assert_eq(PeopleRig.talk(shell, EUSEBIO), [&"eusebio_demand_1"] as Array[StringName])
	# One nail is worth too little: the tribute is units that cover its value.
	PeopleRig.hold(body, &"nails", 1)
	assert_false(informers.can_pay(EUSEBIO, body))
	assert_eq(PeopleRig.talk(shell, EUSEBIO), [&"eusebio_demand_2"] as Array[StringName])
	assert_eq(body.inventory.count_id(&"nails"), 1, "nothing is taken on a refusal")
	body.inventory.add(&"nails", 5)
	assert_eq(informers.tribute_units(EUSEBIO, body.inventory.item_for(&"nails")), data.tribute_value)
	assert_eq(keeper.prompt_for(EUSEBIO, body, "es"), "Darle algo a Eusebio")
	shell.hud.prompt.tick(STEP_S)
	assert_eq(shell.hud.prompt.lines(), PackedStringArray(["[E] Darle algo a Eusebio"]))
	assert_eq(PeopleRig.talk(shell, EUSEBIO), [&"eusebio_paid_1", &"eusebio_paid_2"] as Array[StringName])
	assert_eq(body.inventory.count_id(&"nails"), 6 - data.tribute_value, "the host took the tribute")
	assert_eq(watch.state, InformerWatch.State.PAID)
	assert_eq(informers.state_of(EUSEBIO), InformerWatch.State.PAID)
	assert_eq(keeper.prompt_for(EUSEBIO, body, "es"), "Hablar con Eusebio", "paid: nothing more to give today")
	# Paid, he informs on nobody, however long she stands in front of him.
	var noises: int = shell.session.events.noise_count
	informers.step(data.grace_s * 2.0)
	informers.step(data.signal_every_s * 2.0)
	assert_eq(watch.state, InformerWatch.State.PAID)
	assert_eq(shell.session.events.noise_count, noises)
	assert_false(shell.session.run_record.has_flag(InformerKeeper.INFORMED_FLAG))
	assert_eq(PeopleRig.talk(shell, EUSEBIO), [&"eusebio_chat_paid_1"] as Array[StringName])
	assert_eq(body.inventory.count_id(&"nails"), 6 - data.tribute_value, "and takes nothing twice")
	# The next day he wants it again.
	WeatherManager.sky.clock.set_time(WeatherManager.sky.clock.time_of_day_s, WeatherManager.sky.clock.day + 1)
	body.global_position = eusebio.global_position + Vector2(40.0 * IslandLayout.TILE, 0.0)
	informers.step(STEP_S)
	assert_eq(watch.state, InformerWatch.State.IDLE, "a new day, a new tribute")
	assert_eq(informers.state_of(EUSEBIO), InformerWatch.State.IDLE)


func test_solo_a_late_tribute_stops_the_signal() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, ISLAND)
	var keeper := NpcKeeper.of(shell.session)
	var informers := keeper.informers
	var body := shell.session.body(1)
	var data := InformerData.of(EUSEBIO)
	PeopleRig.talk(shell, EUSEBIO)
	informers.step(data.grace_s + 1.0)
	assert_eq(informers.watch_of(EUSEBIO).state, InformerWatch.State.INFORMED)
	assert_eq(PeopleRig.talk(shell, EUSEBIO), [&"eusebio_informed_1"] as Array[StringName], "he says what he did")
	PeopleRig.hold(body, &"cuc_coin", 1)
	assert_eq(PeopleRig.talk(shell, EUSEBIO), [&"eusebio_paid_1", &"eusebio_paid_2"] as Array[StringName])
	var noises: int = shell.session.events.noise_count
	informers.step(data.signal_every_s * 3.0)
	assert_eq(shell.session.events.noise_count, noises, "paid late, he lowers his hand")


func test_solo_informing_brings_the_patrol_boat_sooner() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, ISLAND - 1)
	shell.island.with_creatures = true
	await rig.go_to(shell, ISLAND)
	await wait_physics_frames(3)
	var keeper := NpcKeeper.of(shell.session)
	var informers := keeper.informers
	var body := shell.session.body(1)
	var eusebio := keeper.body_of(EUSEBIO)
	var data := InformerData.of(EUSEBIO)
	var patrol: PatrolData = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	# Whatever this run rolled for the island, any boat it has is away, a long wait from its pass.
	body.stealth_state = MovementStep.Stealth.HIDDEN
	body.global_position = eusebio.global_position + Vector2(2.0 * IslandLayout.TILE, 0.0)
	for boat: Creature in informers._boats():
		(boat.brain as PatrolRoute).set_clock(patrol.horizon_warning_s + patrol.route_lap_s + 2.0)
	await wait_physics_frames(2)
	for boat: Creature in informers._boats():
		assert_eq((boat.brain as PatrolRoute).state, PatrolRoute.State.AWAY)
	# He sees her and is not paid.
	body.stealth_state = MovementStep.Stealth.VISIBLE
	informers.step(STEP_S)
	body.stealth_state = MovementStep.Stealth.HIDDEN
	informers.step(data.grace_s + 1.0)
	assert_eq(informers.watch_of(EUSEBIO).state, InformerWatch.State.INFORMED)
	var boats: Array[Creature] = informers._boats()
	assert_gt(boats.size(), 0, "a patrol boat is on its way, whatever the island rolled")
	assert_eq(informers.hurried, boats.size(), "every boat is called")
	for boat: Creature in boats:
		assert_lt((boat.brain as PatrolRoute).clock_s, 1.0, "its own loop starts over: its horizon, then its lap")
	await wait_physics_frames(2)
	for boat: Creature in boats:
		assert_eq((boat.brain as PatrolRoute).state, PatrolRoute.State.HORIZON, "on the horizon now, not a minute from now")
	assert_eq(informers.hurry_patrol(), 0, "a boat already coming is not called twice")
	# In its lap, within the signal's reach, the boat hears him by the patrol's own noise rule.
	var triggers := PatrolTriggers.new()
	triggers.use_numbers_of(patrol)
	var at: Vector2 = eusebio.global_position / PatrolTriggers.TILE
	assert_true(triggers.noise_heard(at + Vector2(data.signal_noise_tiles - 1.0, 0.0), at, data.signal_noise_tiles, true))
	assert_false(triggers.noise_heard(at + Vector2(data.signal_noise_tiles - 1.0, 0.0), at, data.signal_noise_tiles, false), "a boat out of sight hears nothing")
