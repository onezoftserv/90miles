extends GutTest
## lo-que-falta-por-decir with exactly 1 player, offline: from the first launch to the summary, whatever a
## press or the sea does to the player is said. One test for each fault found by playing it by hand.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const STEP_S: float = 0.05

var text: HudText = HudText.load_default()
var crossing: Crossing
var session: CoopSession
var body: PlayerBody
var hud: RunHud


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	PlayerInput.one_press = false


func _sail() -> void:
	crossing = CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	session = CoopSession.of(crossing)
	body = session.body(CoopSession.HOST_ID)
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	CrossingRig.run(crossing, 0.2)


func _paddle(side: int) -> RescuePoint:
	for paddle: RescuePoint in crossing._paddles:
		if paddle.side == side:
			return paddle
	return null


func _press(seconds: float) -> void:
	for held: bool in [true, false]:
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, held)
		for i: int in maxi(roundi(seconds / STEP_S), 1) if held else 1:
			hud.prompt.tick(STEP_S)


# --- at sea ---

func test_solo_a_tap_on_the_paddle_is_told_to_hold() -> void:
	_sail()
	body.global_position = _paddle(CrossingSteer.EAST).global_position
	hud.prompt.tick(STEP_S)
	assert_eq(hud.prompt.target, _paddle(CrossingSteer.EAST))
	# They have filled a ring before: a paddle has none to show.
	hud.prompt._knows_hold = true
	_press(0.1)
	assert_eq(hud.notice.shown_text(), "Mantén [E] apretá.")
	hud.notice.clear()
	_press(1.0)
	assert_eq(hud.notice.shown_text(), "", "held: nothing to teach")
	_press(0.1)
	assert_eq(hud.notice.shown_text(), "", "and now they know")


func test_solo_with_one_press_on_the_paddle_teaches_nothing() -> void:
	_sail()
	body.global_position = _paddle(CrossingSteer.EAST).global_position
	hud.prompt.tick(STEP_S)
	PlayerInput.one_press = true
	_press(0.1)
	assert_eq(hud.notice.shown_text(), "")


func test_the_paddle_and_the_call_name_the_same_side() -> void:
	_sail()
	var said: CrossingText = CrossingText.standard()
	for side: int in [CrossingSteer.EAST, CrossingSteer.WEST]:
		var row: String = InteractPrompt.head_text(_paddle(side), body, "E", hud.prompt.text, "es")
		var call: String = said.rock_go_east[0] if side == CrossingSteer.EAST else said.rock_go_west[0]
		var word: String = "derecha" if side == CrossingSteer.EAST else "izquierda"
		assert_string_contains(row, word)
		assert_string_contains(call, word)


func test_solo_sleep_at_sea_is_refused_for_the_sea() -> void:
	_sail()
	var rest := RestKeeper.new()
	session.add_child(rest)
	rest.setup(session)
	var routes := IslandRoutes.new()
	routes.name = &"Routes"
	routes.departed[CoopSession.HOST_ID] = &"raft"
	session.add_child(routes)
	assert_eq(rest.rest_for(CoopSession.HOST_ID), RestKeeper.Note.AT_SEA)
	assert_eq(rest.note_text(RestKeeper.Note.AT_SEA), "En el mar no se duerme: aguanta hasta tierra.")


func test_solo_what_the_sea_took_is_named() -> void:
	_sail()
	body.inventory.add(&"pliers", 1)
	body.held_slot = 0
	var floats: Dictionary = crossing.overboard.fell_in(crossing, CoopSession.HOST_ID)
	assert_false(floats.is_empty())
	assert_eq(crossing.overboard.line_for(crossing, CoopSession.HOST_ID, "es"), "¡Al agua! Súbete. Lo tuyo flota (Alicate).")
	crossing.elapsed_s += STEP_S
	crossing.overboard._sink(crossing, floats)
	assert_eq(crossing.overboard.line_for(crossing, CoopSession.HOST_ID, "es"), "Lo que se cayó ya es del mar (Alicate).")
	assert_eq(crossing.overboard.line_for(crossing, CoopSession.HOST_ID, "en"), "What fell in belongs to the sea now (Pliers).")


func test_solo_two_things_lost_together_each_sink_under_their_own_name() -> void:
	_sail()
	var overboard: CrossingOverboard = crossing.overboard
	for id: StringName in [&"pliers", &"rope"]:
		body.inventory.add(id, 1)
		body.held_slot = 0
		assert_false(overboard.fell_in(crossing, CoopSession.HOST_ID).is_empty())
		assert_string_contains(overboard.line_for(crossing, CoopSession.HOST_ID, "en"), "(%s)" % PlantLooks.name_of(id, crossing, "en"))
		crossing.elapsed_s += 1.0
	var client := CrossingOverboard.new()
	for name: String in ["Pliers", "Rope"]:
		# Nobody reads a line in between: a danger's may have the row.
		overboard._sink(crossing, overboard.adrift[0])
		client.read(overboard.to_array(), crossing)
		for side: CrossingOverboard in [overboard, client]:
			assert_eq(side.line_for(crossing, CoopSession.HOST_ID, "en"), "What fell in belongs to the sea now (%s)." % name)
		crossing.elapsed_s += 1.0


func test_solo_a_fruit_nobody_knows_goes_in_under_its_looks_name() -> void:
	_sail()
	var id: StringName = &""
	for item: ItemData in PlantLooks.plants():
		if PlantLooks.hides(item, crossing) and CrossingOverboard.drops(item):
			id = item.id
			break
	assert_ne(id, &"", "an unknown one to throw")
	var real: String = (GameState.content.get_entry(&"items", id) as ItemData).get_display_name("es")
	body.inventory.add(id, 1)
	body.held_slot = 0
	crossing.overboard.fell_in(crossing, CoopSession.HOST_ID)
	var line: String = crossing.overboard.line_for(crossing, CoopSession.HOST_ID, "es")
	assert_string_contains(line, "(%s)" % PlantLooks.name_of(id, crossing, "es"))
	assert_false(line.contains(real), "the sea does not tell which it was")


func test_solo_a_swimmer_never_goes_under_the_hud() -> void:
	_sail()
	assert_false(hud.viewer_in_trouble(), "aboard a page may show")
	crossing.throw_in(CoopSession.HOST_ID)
	assert_true(hud.viewer_in_trouble(), "a swimmer has no eyes for one")
	# The sea is drawn about the middle of the view.
	var top: float = crossing.sea_rect().get_center().y - 180.0
	for way: Vector2 in [Vector2.UP, Vector2.DOWN]:
		for i: int in 240:
			body.intent = MoveIntent.create(way, false, false, false)
			body.advance(STEP_S)
			CrossingRig.run(crossing, STEP_S)
		var at: float = body.global_position.y - top
		assert_between(at, 111.0, 307.0, "seen between the notice and the bag, going %s" % way)


# --- landing ---

func _readout(value: float, raft: bool = true) -> RaftReadout:
	return RaftReadout.of_vessel("", value, 100.0, [] as Array[StringName], raft)


func test_solo_what_the_landing_took_is_said_once() -> void:
	_sail()
	var notice: HudNotice = hud.notice
	var wear := LandingWear.new()
	wear.step(0.1, _readout(52.0), true)
	wear.step(0.1, null, false)
	wear.step(0.5, _readout(22.0), false)
	assert_eq(wear.lost, 0, "a client may not have heard the number yet")
	wear.step(0.6, _readout(22.0), false)
	notice.show_line("otra cosa")
	assert_false(wear.say(notice, text, "es"), "the row is taken: it waits")
	notice.clear()
	assert_true(wear.say(notice, text, "es"))
	assert_eq(notice.shown_text(), "Con el arribo se aflojaron las amarras: 30 menos a la balsa. Se remienda con soga y un palo.")
	notice.clear()
	wear.step(5.0, _readout(10.0), false)
	assert_false(wear.say(notice, text, "es"), "what the raft loses ashore is another matter")


func test_solo_a_raft_built_after_a_lost_one_was_loosened_by_no_landing() -> void:
	var wear := LandingWear.new()
	wear.step(0.1, _readout(118.0), true)
	for i: int in 20:
		wear.step(0.1, null, false, true)
	wear.step(2.0, _readout(100.0), false)
	assert_eq(wear.lost, 0, "the one that sailed is gone: this one is new")
	wear.step(0.1, _readout(118.0), true)
	for i: int in 20:
		wear.step(0.1, null, false, false)
	wear.step(2.0, _readout(100.0), false)
	assert_eq(wear.lost, 18, "a landing shown under a page is still a landing")


func test_a_landing_that_cost_nothing_or_a_board_says_nothing() -> void:
	var wear := LandingWear.new()
	wear.step(0.1, _readout(52.0), true)
	wear.step(2.0, _readout(52.0), false)
	assert_eq(wear.lost, 0)
	wear.step(0.1, _readout(40.0, false), true)
	wear.step(2.0, _readout(12.0), false)
	assert_eq(wear.lost, 0, "a board is not the raft on the beach")


# --- the bag ---

func test_solo_a_long_use_says_its_seconds() -> void:
	_sail()
	body.meters.thirst = 40.0
	body.inventory.from_net([])
	body.inventory.add(&"coco", 1)
	body.inventory.add(&"rain_cup", 1)
	hud.strip._process(STEP_S)
	assert_string_contains(hud.strip.item_line.text, "Beber (6 s)")
	hud.strip.select(1)
	hud.strip._process(STEP_S)
	assert_false(hud.strip.item_line.text.contains(" s)"), "a short one says nothing of it")
