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


func test_a_window_freed_while_holding_leaves_nothing_held() -> void:
	var shell := rig.shell()
	var body := shell.session.body(1)
	var window := Node.new()
	body.hold_interact(window)
	assert_true(body.hud_holds_interact)
	window.free()
	assert_false(body.hud_holds_interact)
