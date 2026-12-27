extends GutTest
## la-balsa-del-motor (set piece 2, "The other raft") with exactly 1 player, offline (no hosting, no
## port, no second peer), through the shell, plus the data: three balseros argue beside their broken
## raft; they do not trade; four nails or a Mecánico start the motor for their two tubes and 10 Ánimo;
## or their tubes are robbed; and their lines are in the credits. The group keeper is stepped by hand.

const GROUP: StringName = &"los_del_motor"
const PIECE: StringName = &"other_raft"
const CAMP: StringName = &"balseros_camp"
const FIXED: StringName = &"otra_balsa_arreglada"
const ROBBED: StringName = &"otra_balsa_robada"
const TUBE: StringName = &"inner_tube"
const NAILS: StringName = &"nails"
const TILE: float = 16.0

var rig: PeopleRig
var shell: GameShell
var keeper: NpcKeeper
var group: BalserosKeeper
var data: BalserosData = BalserosData.of(GROUP)
var body: PlayerBody


func before_each() -> void:
	rig = PeopleRig.new(self, "test_la_balsa_del_motor")
	rig.before()


func after_each() -> void:
	SetPieceSites.hold_off()
	rig.after()


func _land(index: int = 2) -> void:
	SetPieceSites.pin(PIECE, true)
	shell = rig.shell()
	body = shell.session.body(1)
	keeper = NpcKeeper.of(shell.session)
	group = keeper.balseros
	group.set_physics_process(false)
	await rig.go_to(shell, index)
	body.set_physics_process(false)
	WeatherManager.sky.start_at(120.0)
	WeatherManager.stop()
	body.global_position = Vector2(-4000.0, -4000.0)
	PeopleRig.empty_hands(body)


func test_the_data_and_the_words() -> void:
	assert_not_null(data)
	assert_eq(data.mates(5, GROUP).size(), 2, "three of them, always")
	assert_gt(rig.check_dialogue(&"los_del_motor_talk", GROUP), 20)
	assert_gt(rig.check_dialogue(&"los_del_motor_libreta", GROUP), 0)
	var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", GROUP) as NpcData, GameState.content)
	for id: StringName in talk.state_lines(data.argue_state, 0):
		assert_lte(CallWindows.rows(talk.line(id).text_es).size(), CallWindows.MAX_ROWS)
		assert_lte(CallWindows.rows(talk.line(id).text_en).size(), CallWindows.MAX_ROWS)
	SetPieceSites.unpin_all()
	var stood: int = 0
	for run_seed: int in range(1, 1001):
		assert_false(BalserosKeeper.camps(data, run_seed, 1, &""))
		stood += 1 if BalserosKeeper.camps(data, run_seed, 3, &"caserio") else 0
	assert_between(stood, 150, 250, "one island in five, the village included")


func test_solo_three_people_a_broken_raft_and_two_tubes() -> void:
	await _land()
	assert_not_null(keeper.body_of(GROUP))
	assert_not_null(group.mate_of(GROUP, 1), "two mates")
	assert_eq(group.pile_of(GROUP).goods, {TUBE: 2} as Dictionary[StringName, int])
	var raft := group.raft_of(GROUP)
	assert_not_null(raft)
	assert_false(raft.fixed)
	for at: int in 2:
		assert_gte(group.mate_of(GROUP, at).position.distance_to(raft.position), 2.0 * TILE, "nobody stands on it")
	assert_true(keeper.trade_closed(GROUP), "they are not selling")


func test_solo_they_argue_in_turns_while_you_are_near() -> void:
	await _land()
	var heard: Array[Array] = []
	shell.session.call_shown.connect(func(who: Node2D, text: String) -> void: heard.append([who, text]))
	group.step(0.1)
	assert_true(heard.is_empty(), "nobody near, nothing heard")
	body.global_position = keeper.body_of(GROUP).global_position + Vector2(TILE, 0.0)
	group.step(0.1)
	heard.clear()
	for turn: int in 3:
		group.step(data.argue_every_s)
	assert_eq(heard.size(), 3)
	# gente-con-memoria: the first of them, who hailed, waits for the hail to be read before the argument begins.
	assert_eq([heard[0][0], heard[1][0], heard[2][0]], [keeper.body_of(GROUP), group.mate_of(GROUP, 0), group.mate_of(GROUP, 1)], "each in turn")
	assert_ne(heard[0][1], heard[1][1])


func test_solo_four_nails_start_the_motor() -> void:
	await _land()
	var heard := PeopleRig.talk(shell, GROUP)
	assert_true(heard.has(&"los_del_motor_motor_de_la_discordia_offer_1"), "%s" % [heard])
	PeopleRig.talk(shell, GROUP)
	assert_false(shell.session.run_record.has_flag(FIXED), "empty hands fix nothing")
	body.inventory.add(NAILS, 5)
	body.meters.add(DataEnums.Meter.MORALE, -40.0)
	var before: float = body.meters.value(DataEnums.Meter.MORALE)
	assert_eq(keeper.prompt_for(GROUP, body, "es"), "Arreglarles el motor")
	PeopleRig.talk(shell, GROUP)
	assert_eq(body.inventory.count_id(NAILS), 1)
	assert_eq(body.inventory.count_id(TUBE), 2)
	assert_almost_eq(body.meters.value(DataEnums.Meter.MORALE), before + 10.0, 0.01)
	assert_true(shell.session.run_record.has_flag(FIXED))
	assert_true(group.raft_of(GROUP).fixed, "their raft floats again")
	assert_false(group.pile_of(GROUP).enabled, "the tubes were the ones they gave")
	group.last_argued = &""
	body.global_position = keeper.body_of(GROUP).global_position + Vector2(TILE, 0.0)
	group.step(data.argue_every_s + 1.0)
	assert_eq(group.last_argued, &"", "and they stop arguing")


func test_solo_a_mecanico_needs_no_nails() -> void:
	await _land()
	PeopleRig.talk(shell, GROUP)
	body.background_id = &"mecanico"
	body.inventory.add(NAILS, 4)
	PeopleRig.talk(shell, GROUP)
	assert_true(shell.session.run_record.has_flag(FIXED))
	assert_eq(body.inventory.count_id(NAILS), 4, "the nails stay in the bag")
	assert_eq(body.inventory.count_id(TUBE), 2)


func test_solo_the_tubes_can_be_robbed() -> void:
	await _land()
	var before: float = body.meters.value(DataEnums.Meter.MORALE)
	assert_true(group.rob(GROUP, body))
	assert_eq(body.inventory.count_id(TUBE), 2)
	assert_almost_eq(body.meters.value(DataEnums.Meter.MORALE), before - 20.0, 0.01)
	assert_true(shell.session.run_record.has_flag(ROBBED))
	assert_false(shell.session.run_record.has_flag(&"balseros_robados"), "the other camp has nothing against you")
	body.inventory.add(NAILS, 4)
	PeopleRig.talk(shell, GROUP)
	assert_eq(body.inventory.count_id(NAILS), 4, "and there is nothing left to fix")
	assert_false(group.raft_of(GROUP).fixed)


func test_solo_both_groups_on_one_island_keep_apart() -> void:
	SetPieceSites.pin(CAMP, true)
	await _land()
	var spots: Array[Vector2] = []
	for id: StringName in [GROUP, &"otros_balseros"]:
		assert_not_null(keeper.body_of(id), String(id))
		var camp := group.camp_of(id)
		spots.append(camp.pile)
		spots.append_array(Array(camp.spots))
	for a: int in spots.size():
		for b: int in a:
			assert_gte(spots[a].distance_to(spots[b]), BalserosKeeper.APART_TILES * TILE)


func test_their_lines_in_the_credits() -> void:
	var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", GROUP) as NpcData, GameState.content)
	var lines: Dictionary[StringName, String] = {FIXED: talk.line(&"los_del_motor_ending_fixed_1").text_es, ROBBED: talk.line(&"los_del_motor_ending_robbed_1").text_es}
	for flag: StringName in lines:
		var raised: Dictionary[StringName, bool] = {flag: true}
		var fates: Dictionary[StringName, int] = {}
		for ending: int in [DataEnums.Ending.SOLO, DataEnums.Ending.SE_QUEDARON]:
			var texts: Array[String] = []
			for page: Dictionary in EndingScene.pages(ending, GameState.content, "es", fates, DataEnums.Vessel.RAFT, 0, raised):
				texts.append(String(page["text"]))
			for other: StringName in lines:
				assert_eq(texts.has(lines[other]), other == flag, "%s with %s (%d)" % [other, flag, ending])
