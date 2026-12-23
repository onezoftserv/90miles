extends GutTest
## cada-cual-en-su-isla with exactly 1 player, offline (no hosting, no port, no second peer): the
## secret cay, which keeps the number of the island it was reached from, holds none of that island's
## people, domino box or slogans, and they are back on the island that keeps them; Tito takes no pay
## for a line the player cannot use; and a patrol boat drops its chase of a swimmer another boat
## has hauled aboard. The host-and-client cases are in test_cada_cual_en_su_isla_net.gd.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const CAY: StringName = &"cayo_sin_norte"
const TITO: StringName = &"tito"
const LASHING: StringName = &"raft_amarre"
const STEP_S: float = 0.1
const TILE: float = 16.0

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_cada_cual_en_su_isla")
	rig.before()


func after_each() -> void:
	rig.after()
	RunSave.enabled = false
	RunSave.new(Perfil.path_beside(rig.settings_path)).forget()
	RunSave.enabled = false


# The NPC figures standing in the run that the host did not place on the island it is on.
func _strays(shell: GameShell) -> Array[StringName]:
	var keeper := NpcKeeper.of(shell.session)
	var placed: Array[StringName] = keeper.cells_placed()
	var found: Array[StringName] = []
	for id: StringName in GameState.content.list_ids(&"npcs"):
		if keeper.body_of(id) != null and not placed.has(id):
			found.append(id)
	return found


func _go(shell: GameShell, to_id: StringName) -> void:
	shell.travel.travel(to_id)
	await wait_process_frames(2)


func test_solo_the_cay_holds_nothing_of_island_4_and_island_4_keeps_it() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 4)
	var keeper := NpcKeeper.of(shell.session)
	var people: Array[StringName] = keeper.cells_placed()
	assert_false(people.is_empty(), "island 4 has people")
	assert_not_null(keeper.locks.box(), "and the domino box")
	var box_at: Vector2 = keeper.locks.box().position
	keeper.locks._open_box(false)
	await _go(shell, CAY)
	assert_eq(shell.travel.history.current_index(), 4, "the cay keeps the number")
	assert_eq(_strays(shell), [] as Array[StringName], "nobody of island 4 stands on the cay")
	assert_null(keeper.locks.box(), "no box")
	assert_null(keeper.locks.clue(), "no clue")
	# A restart from the cay, and on to island 4 again.
	shell.travel.restart()
	await wait_process_frames(2)
	assert_eq(_strays(shell), [] as Array[StringName])
	await rig.go_to(shell, 4)
	assert_eq(keeper.cells_placed(), people, "island 4 has its people again")
	for id: StringName in people:
		assert_not_null(keeper.body_of(id), "%s stands" % id)
	assert_not_null(keeper.locks.box(), "and its box")
	if keeper.locks.box() != null:
		assert_eq(keeper.locks.box().position, box_at)
		assert_true(keeper.locks.box().opened, "still open")


func test_solo_the_cay_holds_nothing_of_island_5() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 5)
	var keeper := NpcKeeper.of(shell.session)
	assert_not_null(keeper.consignas.hint(), "island 5 has slogans")
	assert_not_null(keeper.body_of(TITO), "and Tito")
	await _go(shell, CAY)
	assert_eq(_strays(shell), [] as Array[StringName], "nobody of island 5 stands on the cay")
	assert_null(keeper.consignas.hint(), "no note")
	assert_null(keeper.consignas.slogan(0), "no slogan")


func test_solo_a_run_gone_on_with_on_the_cay_holds_nothing_of_island_5() -> void:
	RunSave.enabled = true
	var shell := rig.shell()
	await rig.go_to(shell, 5)
	await _go(shell, CAY)
	shell._leave_for_later()
	assert_true(shell.go_on_solo(), "the run goes on")
	await wait_process_frames(4)
	var keeper := NpcKeeper.of(shell.session)
	assert_eq(shell.travel.history.current_id(), CAY)
	assert_eq(_strays(shell), [] as Array[StringName])
	assert_null(keeper.consignas.slogan(0))
	assert_null(keeper.locks.box())


func _talk_to_tito(shell: GameShell) -> void:
	PeopleRig.talk(shell, TITO)
	var body := shell.session.body(1)
	PeopleRig.hold(body, &"cuc_coin", 12)
	body.global_position = NpcKeeper.of(shell.session).body_of(TITO).global_position + Vector2(8.0, 0.0)


func _line_offer() -> int:
	var offers := TraderData.of(TITO).offers
	for index: int in offers.size():
		if offers[index].id == &"cabo":
			return index
	return -1


# The trade panel's row for "Te tiro un cabo", opened on Tito and refreshed.
func _line_row(trades: TradeKeeper) -> Label:
	trades.talk_finished(TITO)
	trades.panel.step(STEP_S)
	var rows: PackedStringArray = trades.panel.row_texts()
	for index: int in rows.size():
		if rows[index].begins_with("Te tiro un cabo"):
			return trades.panel._rows[index]
	return null


func test_solo_tito_takes_nothing_for_a_line_already_known() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 5)
	var trades := NpcKeeper.of(shell.session).trade
	var body := shell.session.body(1)
	_talk_to_tito(shell)
	var offer: int = _line_offer()
	var row: Label = _line_row(trades)
	assert_not_null(row)
	assert_eq(row.modulate, HudHoldPanel.FULL, "lit while there is something to lend")
	assert_true(Oficio.of(body).learn(LASHING))
	trades.panel.step(STEP_S)
	row = _line_row(trades)
	assert_eq(row.modulate, HudHoldPanel.DIM, "dimmed once it is known")
	trades.advance(1.0)
	trades.send_ask(TITO, offer, &"cuc_coin")
	assert_eq(body.inventory.count_id(&"cuc_coin"), 12, "nothing is taken")
	assert_eq(trades.sold_of(TITO, offer), 0, "the one in stock is not sold")
	assert_eq(Oficio.of(body).uses_left(LASHING), 0)
	assert_eq(trades.last_answer, TradeRules.Answer.get("KNOWN", -99))
	assert_string_contains(trades.panel.answer_text().replace("\n", " "), "ya te lo sabes")


func test_solo_tito_still_lends_the_line_to_who_does_not_know_it() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 5)
	var trades := NpcKeeper.of(shell.session).trade
	_talk_to_tito(shell)
	trades.advance(1.0)
	trades.send_ask(TITO, _line_offer(), &"cuc_coin")
	assert_eq(trades.last_answer, TradeRules.Answer.OK)
	assert_eq(Oficio.of(shell.session.body(1)).uses_left(LASHING), 2)


func test_every_trader_who_teaches_has_the_words_for_it() -> void:
	for id: StringName in GameState.content.list_ids(&"npcs"):
		var trader := TraderData.of(id)
		if trader == null:
			continue
		var teaches: bool = trader.offers.any(func(offer: TradeOfferData) -> bool:
			return offer.effects.any(func(effect: EffectData) -> bool: return effect.kind == EffectData.Kind.TEACH_RECIPE))
		if teaches:
			var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", id) as NpcData, GameState.content)
			assert_false(talk.state_lines(TradeRules.KNOWN_STATE, 0).is_empty(), "%s answers trade_known" % id)


# Two boats lying together over deep water, and one swimmer 5 tiles out that both chase.
func test_solo_a_boat_drops_its_chase_of_a_captive() -> void:
	WeatherManager.stop()
	var island := SmallIsland.make(SmallIsland.PLAIN)
	var world := CreatureWorld.new()
	world.terrain = island.terrain
	world.nav = CreatureNav.build(island.terrain, island.size)
	world.phase = DataEnums.DayPhase.DAY
	world.weather_override = GameState.content.get_entry(&"weather", &"calm") as WeatherData
	var root := Node2D.new()
	add_child_autofree(root)
	var events := WorldEvents.new()
	events.world = world
	root.add_child(events)
	world.events = events
	var boats: Array[Creature] = []
	for at: int in 2:
		var boat := Creature.make(GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData)
		boat.world = world
		root.add_child(boat)
		var brain := boat.brain as PatrolRoute
		brain.set_clock(boat.data.patrol.horizon_warning_s + 5.0)
		boat.advance(0.0)
		boats.append(boat)
	var swimmer := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(swimmer)
	swimmer.player_input.enabled = false
	swimmer.auto_advance = false
	var out: Vector2 = (boats[0].position - Vector2(island.size) * TILE / 2.0).normalized()
	swimmer.global_position = boats[0].position + out * 5.0 * TILE
	swimmer.movement_state = MovementStep.Move.SWIM
	boats[0].advance(STEP_S)
	boats[1].advance(STEP_S)
	assert_eq(boats[0].state_name(), &"CHASE")
	assert_eq(boats[1].state_name(), &"CHASE")
	# The first hauls them aboard before the second gets its turn.
	var second := boats[1].brain as PatrolRoute
	(boats[0].brain as PatrolRoute)._haul(swimmer)
	assert_true(swimmer.captive)
	watch_signals(second)
	for tick: int in 30:
		boats[1].advance(STEP_S)
	assert_ne(boats[1].state_name(), &"CHASE", "the second drops the chase")
	assert_signal_not_emitted(second, "captured")
	assert_false(second.aboard.has(swimmer), "and never holds them")
