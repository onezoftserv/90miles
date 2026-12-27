extends GutTest
## el-lanchero: the boatman's favour as pure state, the tow as a pure change to a crossing plan,
## his data and handwritten lines, and then exactly 1 player, offline, through the shell: his
## parts lie scattered on his island, the hold hands them over, three fix the motor and set the
## tow, he hurries the party and leaves at dusk, and the next crossing's plan is cut once.

const YOYO: StringName = &"yoyo"
const ISLAND: int = 4
const STEP_S: float = 1.0 / 60.0

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_el_lanchero")
	rig.before()


func after_each() -> void:
	rig.after()


func _data() -> BoatmanData:
	var data := BoatmanData.new()
	data.parts_needed = 3
	data.min_stay_s = 100.0
	data.hurry_s = 30.0
	return data


func _plan() -> CrossingPlan:
	var beats: Array[RefCounted] = [
		CrossingBeat.create(10.0, CrossingBeat.Kind.DEBRIS, 1),
		CrossingBeat.create(30.0, CrossingBeat.Kind.SHARK_PASS, 0, 1),
		CrossingBeat.create(50.0, CrossingBeat.Kind.FLOTSAM, -2, 0),
		CrossingBeat.create(70.0, CrossingBeat.Kind.ROCK, 2),
		CrossingBeat.create(90.0, CrossingBeat.Kind.ROCK, -3),
		CrossingBeat.create(90.0, CrossingBeat.Kind.ROCK, 3),
	]
	return CrossingPlan.create(100.0, beats)


func _kinds(plan: CrossingPlan) -> Array[int]:
	var kinds: Array[int] = []
	for item: RefCounted in plan.events:
		kinds.append((item as CrossingBeat).kind)
	return kinds


func test_his_favour_as_pure_state() -> void:
	var data := _data()
	var job := BoatmanJob.new()
	assert_eq(job.take(2, data), 2)
	assert_false(job.fixed)
	assert_eq(job.take(5, data), 1, "he takes no more than the motor needs")
	assert_true(job.fixed)
	assert_eq(job.take(1, data), 0, "a running motor needs nothing")
	# He leaves at dusk, never sooner than his minimum stay.
	assert_eq(BoatmanJob.until_dusk_s(DayClock.DUSK_START_S - 40.0), 40.0)
	assert_eq(BoatmanJob.until_dusk_s(DayClock.DUSK_START_S + 5.0), 0.0, "dusk is on")
	assert_eq(BoatmanJob.until_dusk_s(DayClock.NIGHT_START_S + 50.0), 0.0, "and so is the night")
	var waiting := BoatmanJob.new()
	var noon: float = DayClock.DUSK_START_S - 200.0
	assert_eq(waiting.step(80.0, noon, data), [] as Array[StringName])
	assert_eq(waiting.left_s(noon, data), 200.0, "by day: until dusk")
	assert_eq(waiting.step(1.0, DayClock.DUSK_START_S - 20.0, data), [BoatmanJob.EVENT_HURRY] as Array[StringName], "little time left: he hurries the party, once")
	assert_eq(waiting.step(1.0, DayClock.DUSK_START_S - 19.0, data), [] as Array[StringName])
	var late := BoatmanJob.new()
	assert_eq(late.left_s(DayClock.NIGHT_START_S, data), data.min_stay_s, "landing at night: his minimum stay")
	late.step(data.min_stay_s - 1.0, DayClock.NIGHT_START_S, data)
	assert_false(late.gone)
	assert_eq(late.step(2.0, DayClock.NIGHT_START_S, data), [BoatmanJob.EVENT_LEFT] as Array[StringName])
	assert_true(late.gone)
	assert_eq(late.step(5.0, DayClock.NIGHT_START_S, data), [] as Array[StringName], "he leaves once")
	assert_eq(late.take(3, data), 0, "and takes nothing once gone")


func test_the_tow_cuts_the_start_of_a_plan() -> void:
	var towed := LancheroTow.towed(_plan(), 0.35, 20.0, 8.0, 15.0)
	assert_eq(towed.length_s, 65.0, "the towed share is gone from its length")
	var times: Array[float] = []
	for item: RefCounted in towed.events:
		times.append((item as CrossingBeat).time_s)
	assert_eq(times, [15.0, 35.0, 55.0, 55.0] as Array[float], "the beats of the towed stretch never come; the rest come sooner")
	assert_eq(_kinds(towed), [CrossingBeat.Kind.FLOTSAM, CrossingBeat.Kind.ROCK, CrossingBeat.Kind.ROCK, CrossingBeat.Kind.ROCK] as Array[int], "the shark of the first stretch is skipped")
	assert_eq((towed.events[0] as CrossingBeat).lane, -2, "a beat keeps its lane")
	assert_eq(_plan().events.size(), 6, "the plan it came from is not changed")
	# A squall keeps its own time, and nothing lands inside its blow.
	var stormy := _plan()
	stormy.events.append(CrossingBeat.create(20.0, CrossingBeat.Kind.SQUALL_WARN))
	stormy.events.append(CrossingBeat.create(40.0, CrossingBeat.Kind.SQUALL))
	var towed_storm := LancheroTow.towed(stormy, 0.35, 20.0, 8.0, 15.0)
	assert_eq(towed_storm.squall_hit_s(), 40.0, "the sky's squall hits when the sky says")
	for item: RefCounted in towed_storm.events:
		var beat := item as CrossingBeat
		if beat.kind != CrossingBeat.Kind.SQUALL and beat.kind != CrossingBeat.Kind.SQUALL_WARN:
			assert_false(beat.time_s > 32.0 and beat.time_s < 55.0, "no beat is moved into the blow (%s)" % beat.time_s)
	assert_not_null(CrossingPlan.from_array(towed_storm.to_array(), 8), "a towed plan still crosses the wire")
	# lo-que-dice-la-mar: a share that would leave less than the floor is cut down to the floor.
	var floored := LancheroTow.towed(_plan(), 0.35, 80.0, 8.0, 15.0)
	assert_eq(floored.length_s, 80.0, "it tows what the floor allows")
	assert_eq(_kinds(floored), [CrossingBeat.Kind.SHARK_PASS, CrossingBeat.Kind.FLOTSAM, CrossingBeat.Kind.ROCK, CrossingBeat.Kind.ROCK, CrossingBeat.Kind.ROCK] as Array[int], "only the beats of the towed stretch are gone")
	# A crossing already at the floor loses its worst beat instead.
	var short := LancheroTow.towed(_plan(), 0.35, 100.0, 8.0, 15.0)
	assert_eq(short.length_s, 100.0)
	assert_eq(short.events.size(), 5)
	assert_false(_kinds(short).has(CrossingBeat.Kind.SHARK_PASS), "the shark pass is the worst beat")
	var no_shark := LancheroTow.without_worst(short)
	assert_false(_kinds(no_shark).has(CrossingBeat.Kind.DEBRIS), "then the debris")
	var only_rocks := LancheroTow.without_worst(no_shark)
	assert_eq(_kinds(only_rocks).count(CrossingBeat.Kind.ROCK), 2, "then a rock, never the reef line")
	assert_eq((only_rocks.events[-1] as CrossingBeat).time_s, 90.0)


func test_he_is_data_with_handwritten_lines() -> void:
	var npc := GameState.content.get_entry(&"npcs", YOYO) as NpcData
	var data := BoatmanData.of(YOYO)
	assert_not_null(npc, "resources/npcs/yoyo.tres")
	assert_not_null(data, "resources/npc_boatman_yoyo.tres")
	assert_eq(npc.dialogue_mode, NpcData.DialogueMode.HANDWRITTEN)
	assert_eq(npc.spawn_rules[0].min_island, ISLAND)
	assert_lt(ISLAND, Journey.island_count(), "a crossing follows his island")
	var light: int = 0
	for part: StringName in data.scatter_parts:
		var item := GameState.content.get_entry(&"items", part) as ItemData
		assert_not_null(item, "%s is a real item" % part)
		assert_true(data.accepts(part), "he takes what lies scattered")
		if item != null and item.can_pick_up:
			light += 1
	assert_gte(light, data.parts_needed, "the scattered light parts alone fix the motor: solo needs no heavy find")
	assert_true(data.accepts(&"spark_plug") and data.accepts(&"fuel_hose"))
	assert_gt(data.tow_cut, 0.0)
	assert_gt(rig.check_dialogue(npc.dialogue_id, YOYO), 12)
	var talk := NpcTalk.create(npc, GameState.content)
	for state: StringName in [BoatmanKeeper.GREET, BoatmanKeeper.WAITING, BoatmanKeeper.PART, BoatmanKeeper.FIXED, BoatmanKeeper.AFTER, BoatmanKeeper.CALL_HURRY]:
		assert_false(talk.state_lines(state, 0).is_empty(), "he has lines for %s" % state)
	assert_eq(talk.form_text(BoatmanKeeper.PARTS_PROMPT, "es"), "Darle las piezas a Yoyo")
	assert_false(talk.form_text(BoatmanKeeper.LEFT_NOTICE, "en").is_empty())
	assert_false(talk.form_text(BoatmanKeeper.LEFT_FIXED_NOTICE, "es").is_empty())
	for id: StringName in [&"spark_plug", &"fuel_hose"]:
		var part := GameState.content.get_entry(&"items", id) as ItemData
		assert_true(part.can_pick_up, "%s is light: it goes in an inventory" % id)
		assert_lte(part.count_name("es").length(), ItemData.SHORT_NAME_MAX)


func _parts_lying(shell: GameShell) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and BoatmanData.of(YOYO).accepts(item.item_id):
			found.append(item)
	return found


func test_solo_parts_fix_the_motor_and_set_the_tow() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, ISLAND)
	var keeper := NpcKeeper.of(shell.session)
	var boatmen := keeper.boatmen
	var body := shell.session.body(1)
	var yoyo := keeper.body_of(YOYO)
	var data := BoatmanData.of(YOYO)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_not_null(yoyo, "he waits on the second reef")
	# His parts lie scattered, away from him, where one player can walk.
	var lying: Array[WorldItem] = _parts_lying(shell)
	assert_eq(lying.size(), data.scatter_parts.size(), "one pick-up a part")
	var reachable: Dictionary[Vector2i, bool] = shell.island.built.reachable_from(shell.island.built.landing_cells()[0])
	var cells: Dictionary[Vector2i, bool] = {}
	for part: WorldItem in lying:
		var cell := Vector2i((part.position / float(IslandLayout.TILE)).floor())
		assert_true(reachable.has(cell), "a part lies where a player can walk")
		assert_gte(part.position.distance_to(yoyo.position), (data.scatter_min_tiles - 1.0) * IslandLayout.TILE, "away from him")
		cells[cell] = true
	assert_eq(cells.size(), lying.size(), "each on its own cell")
	# The first talk is his ask; with no parts he waits.
	var heard: Array[StringName] = PeopleRig.talk(shell, YOYO)
	assert_eq(heard.size(), 4)
	assert_eq(heard[0], &"yoyo_greet_1")
	assert_eq(keeper.prompt_for(YOYO, body, "es"), "Hablar con Yoyo")
	assert_eq(PeopleRig.talk(shell, YOYO), [&"yoyo_waiting_1"] as Array[StringName])
	# Two parts: he takes them and the motor coughs.
	body.inventory.add(&"spark_plug", 1)
	body.inventory.add(&"fuel_hose", 1)
	assert_eq(boatmen.parts_carried(YOYO, body), 2)
	assert_eq(keeper.prompt_for(YOYO, body, "es"), "Darle las piezas a Yoyo")
	shell.hud.prompt.tick(STEP_S)
	body.global_position = yoyo.global_position + Vector2(8.0, 0.0)
	shell.hud.prompt.tick(STEP_S)
	assert_eq(shell.hud.prompt.lines(), PackedStringArray(["[E] Darle las piezas a Yoyo"]))
	assert_eq(PeopleRig.talk(shell, YOYO), [&"yoyo_part_1"] as Array[StringName])
	assert_eq(boatmen.parts_carried(YOYO, body), 0, "the host took them")
	assert_eq(boatmen.given_of(YOYO), 2)
	assert_false(boatmen.fixed_of(YOYO))
	assert_false(shell.session.run_record.has_flag(data.tow_flag))
	# The third fixes it; a fourth stays in the pack.
	body.inventory.add(&"spark_plug", 2)
	assert_eq(PeopleRig.talk(shell, YOYO), [&"yoyo_fixed_1", &"yoyo_fixed_2"] as Array[StringName])
	assert_eq(body.inventory.count_id(&"spark_plug"), 1, "he takes no more than the motor needs")
	assert_true(boatmen.fixed_of(YOYO))
	assert_true(shell.session.run_record.has_flag(data.tow_flag), "the tow is the party's")
	assert_eq(keeper.prompt_for(YOYO, body, "es"), "Hablar con Yoyo")
	assert_eq(PeopleRig.talk(shell, YOYO), [&"yoyo_after_1"] as Array[StringName])
	assert_eq(body.inventory.count_id(&"spark_plug"), 1)
	# The next crossing's plan is cut, once: a crossing the host really rolls off his island, on every
	# route (lo-que-dice-la-mar).
	var tuning := CrossingTuning.standard()
	for id: StringName in GameState.content.list_ids(&"routes"):
		shell.session.run_record.set_flag(data.tow_flag)
		var plan := CrossingRig.rolled(id, ISLAND, 7)
		var towed := LancheroTow.applied(plan, shell.session, tuning)
		assert_almost_eq(towed.length_s, maxf(plan.length_s * (1.0 - data.tow_cut), data.tow_min_left_s), 0.001, "%s: a good stretch less" % id)
		assert_lt(towed.length_s, plan.length_s - 5.0, "%s: and the player can tell" % id)
		assert_false(shell.session.run_record.has_flag(data.tow_flag), "the tow is spent")
		assert_same(LancheroTow.applied(plan, shell.session, tuning), plan, "one tow, one crossing")


func test_solo_he_hurries_and_leaves_at_dusk() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, ISLAND)
	var keeper := NpcKeeper.of(shell.session)
	var boatmen := keeper.boatmen
	var body := shell.session.body(1)
	var data := BoatmanData.of(YOYO)
	var clock: DayClock = WeatherManager.sky.clock
	var at: Vector2 = keeper.body_of(YOYO).position
	PeopleRig.talk(shell, YOYO)
	body.inventory.add(&"fuel_hose", 1)
	PeopleRig.talk(shell, YOYO)
	assert_eq(boatmen.given_of(YOYO), 1)
	# By day he waits; near dusk he calls; at dusk, past his minimum stay, he goes.
	clock.set_time(DayClock.DUSK_START_S - data.hurry_s - 30.0, clock.day)
	boatmen.step(data.min_stay_s)
	assert_not_null(keeper.body_of(YOYO), "by day he waits")
	clock.set_time(DayClock.DUSK_START_S - data.hurry_s + 5.0, clock.day)
	boatmen.step(1.0)
	assert_eq(keeper.last_call, &"yoyo_call_hurry_1", "he hurries the party")
	watch_signals(boatmen)
	clock.set_time(DayClock.DUSK_START_S + 1.0, clock.day)
	var ropes_before: int = 0
	for node: Node in shell.session.pickups.get_children():
		ropes_before += 1 if (node as WorldItem).item_id == data.consolation_item else 0
	boatmen.step(1.0)
	assert_signal_emitted_with_parameters(boatmen, "left", [YOYO, false])
	await wait_process_frames(2)
	assert_null(keeper.body_of(YOYO), "he is gone")
	assert_eq(boatmen.last_notice, "Yoyo se fue a remo. El motor va con él, de pasajero.")
	assert_eq(shell.hud.notice.shown_text(), boatmen.last_notice, "the notice row says so")
	assert_false(shell.session.run_record.has_flag(data.tow_flag), "no tow for a motor that never ran")
	# Some parts but not enough: he leaves something for the trouble.
	var left_behind: int = 0
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item.item_id == data.consolation_item and item.position == at:
			left_behind += 1
	assert_eq(left_behind, 1, "something lies where he stood")
	# A restart of his island does not bring him back.
	clock.set_time(DayClock.DAY_START_S + 10.0, clock.day + 1)
	await rig.go_to(shell, ISLAND + 1)
	shell.travel.restart()
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_index(), ISLAND)
	assert_null(keeper.body_of(YOYO), "he left this island for good")
	assert_not_null(keeper.body_of(&"mirta"), "the others still stand")


func test_solo_a_heavy_find_dragged_beside_him_counts_for_two() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, ISLAND)
	var keeper := NpcKeeper.of(shell.session)
	var boatmen := keeper.boatmen
	var body := shell.session.body(1)
	var yoyo := keeper.body_of(YOYO)
	var data := BoatmanData.of(YOYO)
	var heavy: Node = shell.session.get_node_or_null(^"HeavyLoads")
	if heavy == null or not heavy.has_method(&"lay"):
		pending("no heavy finds in this build: the light parts alone fix the motor")
		return
	PeopleRig.talk(shell, YOYO)
	assert_true(boatmen.heavy_near(YOYO).is_empty())
	var find: Variant = heavy.call(&"lay", &"wreck_battery", yoyo.position + Vector2(IslandLayout.TILE, 0.0))
	if find == null:
		pending("the truck battery is not a heavy find in this build")
		return
	assert_eq(boatmen.heavy_near(YOYO).size(), 1)
	assert_eq(keeper.prompt_for(YOYO, body, "es"), "Darle las piezas a Yoyo", "a battery beside him can be handed over")
	body.inventory.add(&"spark_plug", 1)
	assert_eq(PeopleRig.talk(shell, YOYO), [&"yoyo_fixed_1", &"yoyo_fixed_2"] as Array[StringName], "two for the battery and one in hand")
	assert_true(boatmen.heavy_near(YOYO).is_empty(), "the battery is his now")
	assert_eq(boatmen.given_of(YOYO), data.parts_needed)
	assert_eq(body.inventory.count_id(&"spark_plug"), 0)
