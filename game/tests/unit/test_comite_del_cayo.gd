extends GutTest
## comite-del-cayo: the post's data and handwritten lines, and then exactly 1 player, offline,
## through the shell: by day the keeper talks and trades with the lamp off; from dusk the lamp is
## lit, the post does not trade, and a visible player inside the light is seen by the informer's
## own rules (calls, grace, the patrol brought sooner, signals), while a hidden one or one who
## goes round is not, and one who steps out in time is let go. Dawn puts the lamp out.

const FEFA: StringName = &"fefa"
## las-noventa-millas: island 6 is the final bar, so the last reef (and Fefa's porch) is island 5.
const ISLAND: int = 5
const STEP_S: float = 1.0 / 60.0

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_comite_del_cayo")
	rig.before()


func after_each() -> void:
	rig.after()


func _night(shell: GameShell) -> void:
	var clock: DayClock = NpcKeeper.of(shell.session).comite.sky().clock
	clock.set_time(DayClock.NIGHT_START_S + 10.0, clock.day)


func test_the_post_is_data_with_handwritten_lines() -> void:
	var npc := GameState.content.get_entry(&"npcs", FEFA) as NpcData
	var data := ComiteData.of(FEFA)
	assert_not_null(npc, "resources/npcs/fefa.tres")
	assert_not_null(data, "resources/npc_comite_fefa.tres")
	assert_not_null(TraderData.of(FEFA), "the keeper trades: resources/npc_trader_fefa.tres")
	assert_not_null(NpcLookData.of(FEFA), "and is drawn")
	assert_null(InformerData.of(FEFA), "the informer role leaves the post alone")
	assert_eq(npc.dialogue_mode, NpcData.DialogueMode.HANDWRITTEN)
	assert_gte(npc.spawn_rules[0].min_island, 4, "a later island")
	assert_false(data.lit(DataEnums.DayPhase.DAY), "by day the lamp is off")
	assert_false(data.lit(DataEnums.DayPhase.DAWN))
	assert_true(data.lit(DataEnums.DayPhase.DUSK), "lit from dusk")
	assert_true(data.lit(DataEnums.DayPhase.NIGHT))
	assert_gt(data.watch.grace_s, data.forget_s, "there is time to step out of the light")
	assert_gt(rig.check_dialogue(npc.dialogue_id, FEFA), 15)
	var talk := NpcTalk.create(npc, GameState.content)
	for state: StringName in [NpcTalk.GREET, NpcTalk.CHAT, ComiteKeeper.NIGHT, ComiteKeeper.CALL_NOTICE, ComiteKeeper.CALL_TELL, ComiteKeeper.CALL_INFORM, ComiteKeeper.CALL_FORGET]:
		assert_false(talk.state_lines(state, 0).is_empty(), "lines for %s" % state)
	for state: StringName in TradeRules.ANSWER_STATES.values():
		assert_false(talk.state_lines(state, 0).is_empty(), "a trade answer for %s" % state)
	assert_eq(talk.state_lines(ComiteKeeper.CALL_TELL, 0).size(), data.watch.tell_at.size(), "a warning line for each warning")
	var boat := GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData
	assert_gte(data.watch.signal_noise_tiles, boat.patrol.noise_alert_min_radius_tiles, "loud enough for the patrol's noise rule")
	assert_null(ComiteData.of(&"ramon"), "Ramón keeps no post")


func test_solo_by_day_the_post_talks_and_trades() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, ISLAND)
	var keeper := NpcKeeper.of(shell.session)
	var comite := keeper.comite
	var body := shell.session.body(1)
	var fefa := keeper.body_of(FEFA)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_not_null(fefa, "the keeper stands on the last reef")
	assert_ne(fefa.position, keeper.body_of(&"tito").position, "two people of one island never share a cell")
	var post := fefa.get_node_or_null(NodePath(ComitePost.NODE_NAME)) as ComitePost
	assert_not_null(post, "the post is drawn beside its keeper")
	assert_false(post.is_lit(), "by day the lamp is off")
	assert_false(comite.lit(FEFA))
	assert_false(keeper.trade_closed(FEFA))
	# Standing in front of the post all morning is nothing.
	body.global_position = comite.lamp_at(FEFA)
	comite.step(120.0)
	assert_eq(comite.watch_of(FEFA).state, InformerWatch.State.IDLE)
	assert_false(comite.alarmed(FEFA))
	# The keeper's own talk, then the trade through the trade role.
	assert_eq(PeopleRig.talk(shell, FEFA), [&"fefa_greet_1", &"fefa_greet_2", &"fefa_greet_3"] as Array[StringName])
	assert_eq(PeopleRig.talk(shell, FEFA), [&"fefa_chat_1"] as Array[StringName], "then gossip")
	PeopleRig.hold(body, &"cuc_coin", 1)
	keeper.trade.advance(1.0)
	keeper.trade.send_ask(FEFA, 2, &"cuc_coin")
	assert_eq(keeper.trade.last_answer, TradeRules.Answer.OK, "a glass of lemonade for a chavito")
	assert_eq(body.inventory.count_id(&"cuc_coin"), 0)
	assert_eq(comite.watch_of(FEFA).state, InformerWatch.State.IDLE, "a talk by day is not being seen")


func test_solo_at_night_the_light_sees_and_the_dark_does_not() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, ISLAND)
	var keeper := NpcKeeper.of(shell.session)
	var comite := keeper.comite
	var body := shell.session.body(1)
	var fefa := keeper.body_of(FEFA)
	var data := ComiteData.of(FEFA)
	var watch := comite.watch_of(FEFA)
	var lamp: Vector2 = comite.lamp_at(FEFA)
	var light: float = data.watch.notice_tiles_night * IslandLayout.TILE
	PeopleRig.talk(shell, FEFA)
	_night(shell)
	assert_true(comite.lit(FEFA), "the porch lamp is lit")
	assert_true((fefa.get_node(NodePath(ComitePost.NODE_NAME)) as ComitePost).is_lit())
	# The post does not trade at night: the host refuses the ask and takes nothing.
	assert_true(keeper.trade_closed(FEFA))
	body.global_position = lamp + Vector2(light + 2.0 * IslandLayout.TILE, 0.0)
	PeopleRig.hold(body, &"cuc_coin", 1)
	keeper.trade.advance(1.0)
	keeper.trade.send_ask(FEFA, 2, &"cuc_coin")
	assert_eq(keeper.trade.last_answer, TradeRules.Answer.NOT_NOW)
	assert_eq(body.inventory.count_id(&"cuc_coin"), 1)
	# Round the light: nothing. Inside it but hidden: nothing.
	comite.step(1.0)
	assert_eq(watch.state, InformerWatch.State.IDLE, "skirting the light, nobody is seen")
	body.global_position = lamp + Vector2(light * 0.5, 0.0)
	body.stealth_state = MovementStep.Stealth.HIDDEN
	comite.step(1.0)
	assert_eq(watch.state, InformerWatch.State.IDLE, "hidden, the light shows nobody")
	# Seen: the keeper calls, every peer's light changes.
	body.stealth_state = MovementStep.Stealth.VISIBLE
	watch_signals(shell.session)
	comite.step(STEP_S)
	assert_eq(watch.state, InformerWatch.State.SEEN, "inside the light is being seen, as by the informer")
	assert_signal_emitted(shell.session, "call_shown")
	assert_eq(keeper.last_call, &"fefa_call_notice_1")
	assert_true(comite.alarmed(FEFA))
	# Out of the light in time and staying out: let go.
	body.global_position = lamp + Vector2(light + 3.0 * IslandLayout.TILE, 0.0)
	comite.step(data.forget_s * 0.5)
	assert_eq(watch.state, InformerWatch.State.SEEN)
	comite.step(data.forget_s * 0.6)
	assert_eq(watch.state, InformerWatch.State.IDLE, "out of the light long enough")
	assert_eq(keeper.last_call, &"fefa_call_forget_1")
	assert_false(comite.alarmed(FEFA))
	assert_false(shell.session.run_record.has_flag(ComiteKeeper.INFORMED_FLAG))
	# Lingering in the light: the warnings, then the patrol is told and the signals start.
	body.global_position = lamp
	comite.step(STEP_S)
	comite.step(data.watch.grace_s * 0.45)
	assert_eq(keeper.last_call, &"fefa_call_tell_1", "the first warning anybody hears: outside the light there was nobody to warn")
	comite.step(data.watch.grace_s * 0.3)
	assert_eq(keeper.last_call, &"fefa_call_tell_2", "and the second warning belongs to it")
	var noises: int = shell.session.events.noise_count
	comite.step(data.watch.grace_s * 0.4)
	assert_eq(watch.state, InformerWatch.State.INFORMED)
	assert_eq(keeper.last_call, &"fefa_call_inform_1")
	assert_true(shell.session.run_record.has_flag(ComiteKeeper.INFORMED_FLAG))
	comite.step(STEP_S)
	assert_eq(shell.session.events.noise_count, noises + 1, "the signal is a noise on the world's bus")
	assert_eq(shell.session.events.last_noise.source, ComiteKeeper.NOISE_SOURCE)
	assert_eq(shell.session.events.last_noise.radius_tiles, data.watch.signal_noise_tiles)
	# Dawn: the lamp goes out and the night is over.
	var clock: DayClock = comite.sky().clock
	clock.set_time(0.0, clock.day + 1)
	comite.step(STEP_S)
	assert_eq(watch.state, InformerWatch.State.IDLE)
	assert_false(comite.alarmed(FEFA))
	assert_false(keeper.trade_closed(FEFA), "and the shop is open again")
	noises = shell.session.events.noise_count
	comite.step(data.watch.signal_every_s * 2.0)
	assert_eq(shell.session.events.noise_count, noises)
	assert_false(get_tree().paused)


func test_solo_a_talk_at_night_is_being_seen() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, ISLAND)
	var keeper := NpcKeeper.of(shell.session)
	var comite := keeper.comite
	assert_eq(PeopleRig.talk(shell, FEFA).size(), 3, "met by day")
	_night(shell)
	assert_eq(PeopleRig.talk(shell, FEFA), [&"fefa_night_1"] as Array[StringName], "at night the keeper is the watch")
	assert_eq(comite.watch_of(FEFA).state, InformerWatch.State.SEEN)
	assert_true(comite.alarmed(FEFA))
	assert_eq(PeopleRig.talk(shell, FEFA), [&"fefa_night_2"] as Array[StringName])


func test_solo_the_post_brings_the_patrol_by_the_informers_call() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, ISLAND - 1)
	shell.island.with_creatures = true
	await rig.go_to(shell, ISLAND)
	await wait_physics_frames(3)
	var keeper := NpcKeeper.of(shell.session)
	var comite := keeper.comite
	var body := shell.session.body(1)
	var data := ComiteData.of(FEFA)
	var patrol: PatrolData = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	body.stealth_state = MovementStep.Stealth.HIDDEN
	for boat: Creature in keeper.informers._boats():
		(boat.brain as PatrolRoute).set_clock(patrol.horizon_warning_s + patrol.route_lap_s + 2.0)
	await wait_physics_frames(2)
	_night(shell)
	body.global_position = comite.lamp_at(FEFA)
	body.stealth_state = MovementStep.Stealth.VISIBLE
	comite.step(STEP_S)
	comite.step(data.watch.grace_s + 1.0)
	body.stealth_state = MovementStep.Stealth.HIDDEN
	assert_eq(comite.watch_of(FEFA).state, InformerWatch.State.INFORMED)
	var boats: Array[Creature] = keeper.informers._boats()
	assert_gt(boats.size(), 0, "a patrol boat is on its way, whatever the island rolled")
	assert_eq(comite.hurried, boats.size(), "every boat is called, by the informer role's own call")
	for boat: Creature in boats:
		assert_lt((boat.brain as PatrolRoute).clock_s, 1.0, "its own loop starts over")
