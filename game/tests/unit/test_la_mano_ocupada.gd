extends GutTest
## la-mano-ocupada: one window opening as another closes, or two open at once, leave the interact
## press and the HUD's input held until the last one lets go. One player, offline.

const RAMON: StringName = &"ramon"
const ALFREDO: StringName = &"alfredo"
const CARIDAD: StringName = &"caridad"
const CHAIN: StringName = &"lighthouse_caridad"
const DRUM: StringName = &"bidon"
const WOOD: StringName = &"driftwood"

var rig: PeopleRig = PeopleRig.new(self, "test_la_mano_ocupada")


func before_each() -> void:
	ChainVariants.pin(CHAIN, &"")
	rig.before()


func after_each() -> void:
	Input.action_release(&"interact")
	Journey.use(null)
	ChainVariants.unpin(CHAIN)
	rig.after()


func test_the_trade_panel_a_talk_opens_keeps_the_interact_press() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var keeper := NpcKeeper.of(shell.session)
	var body := shell.session.body(1)
	PeopleRig.hold(body, &"coco", 6)
	PeopleRig.talk(shell, RAMON)
	keeper.body_of(RAMON).interactable.use(body)
	for press: int in 24:
		keeper.panel.press()
	assert_true(keeper.trade.panel.is_open(), "trade open")
	await wait_process_frames(3)
	assert_true(body.hud_holds_interact, "still held while the trade panel is open")

	shell.session.spawn_pickup(WOOD, 1, body.position)
	body.player_input.enabled = true
	await wait_physics_frames(5)
	Input.action_press(&"interact")
	await wait_physics_frames(6)
	Input.action_release(&"interact")
	await wait_physics_frames(3)
	assert_true(keeper.trade.panel.is_open(), "trade open at the tap")
	assert_eq(body.inventory.count_id(WOOD), 0, "the tap took nothing from the ground")

	keeper.trade.panel.close()
	await wait_process_frames(2)
	assert_false(body.hud_holds_interact, "closed and released, the press is the player's again")
	assert_false(shell.hud.list_open)
	Input.action_press(&"interact")
	await wait_physics_frames(6)
	Input.action_release(&"interact")
	await wait_physics_frames(3)
	assert_eq(body.inventory.count_id(WOOD), 1, "and it works on the world")


func test_the_answer_to_a_choice_holds_the_press_and_the_hud() -> void:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN, &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 35, 50])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	Journey.use(journey)
	var shell := rig.shell(3)
	shell.travel.travel(CHAIN)
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), 20.0)
	await wait_process_frames(2)
	var body := shell.session.body(1)
	body.player_input.enabled = false
	LibretaKeeper.of(shell.session).card.clear()
	var keeper := NpcKeeper.of(shell.session)
	PeopleRig.talk(shell, ALFREDO)
	assert_true(PeopleRig.say_yes(body, keeper.body_of(ALFREDO)), "he comes")
	await wait_process_frames(3)
	PeopleRig.talk(shell, CARIDAD)
	body.inventory.add(DRUM, 2)
	PeopleRig.talk(shell, CARIDAD)
	var npc := keeper.body_of(CARIDAD)
	body.global_position = npc.global_position + Vector2(8.0, 0.0)
	npc.interactable.use(body)
	for press: int in 40:
		if not keeper.panel.is_open():
			break
		keeper.panel.press()
		await wait_process_frames(1)
	assert_true(keeper.choices.panel.is_open(), "the question")
	assert_true(keeper.choices.panel.choose(0))
	assert_true(keeper.panel.is_open(), "the answer talk is up")
	assert_true(shell.hud.list_open, "the HUD knows the answer is up")
	await wait_process_frames(3)
	assert_true(keeper.panel.is_open(), "still up")
	assert_true(body.hud_holds_interact, "interact held during the answer")
	assert_false(shell.hud.strip.accepts_use(), "no use button under the answer")

	keeper.panel.close()
	await wait_process_frames(2)
	assert_false(body.hud_holds_interact, "released after the answer")
	assert_false(shell.hud.list_open)
	assert_true(shell.hud.strip.accepts_use(), "the use button is back")


func test_of_two_windows_open_at_once_the_first_to_close_frees_nothing() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var keeper := NpcKeeper.of(shell.session)
	var body := shell.session.body(1)
	var lines: Array[DialogueLineData] = [DialogueLineData.new()]
	lines[0].text_es = "Oye."
	var npc := GameState.content.get_entry(&"npcs", RAMON) as NpcData
	var other: ChoicePanel = keeper.choices.panel

	# A talk the host sends late (an answer to a client) lands over a window already up.
	var picks: Array[ChoiceData] = [ChoiceData.new()]
	assert_true(other.show_for(npc, &"a_line", picks, body))
	keeper.panel.play(npc, lines)
	assert_true(other.is_open() and keeper.panel.is_open(), "both up")
	keeper.panel.close()
	await wait_process_frames(2)
	assert_true(body.hud_holds_interact, "the other window still holds the press")
	assert_true(shell.hud.list_open, "and the HUD's input")
	other.close()
	await wait_process_frames(2)
	assert_false(body.hud_holds_interact, "the last one gone, the press is free")
	assert_false(shell.hud.list_open)


func test_a_window_freed_while_holding_leaves_nothing_held() -> void:
	var shell := rig.shell()
	var body := shell.session.body(1)
	var window := Node.new()
	body.hold_interact(window)
	assert_true(body.hud_holds_interact)
	window.free()
	assert_false(body.hud_holds_interact)
