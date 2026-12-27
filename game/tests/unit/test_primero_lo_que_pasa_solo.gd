extends GutTest
## primero-lo-que-pasa with exactly 1 player, offline: the press that gets a sleeper up does nothing else, whatever its
## button does; the prompt walks through nobody; no bubble is drawn under the picture of who sleeps; what changed is not
## written on the mark over a head; and what the hurricane takes is seen, with its order said at once after it.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const FADE_SCENE: PackedScene = preload("res://scenes/shell/screen_fade.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PALM_SCENE: PackedScene = preload("res://scenes/levels/palm.tscn")
const CARD_SCENE: PackedScene = preload("res://scenes/ui/libreta_card.tscn")
const BENCH_SCENE: PackedScene = preload("res://scenes/structures/workbench.tscn")
## The storm key's own walk and clock.
const STORM := preload("res://tests/unit/test_el_ciclon_solo.gd")
const FRAME: float = 1.0 / 60.0
const TILE: float = 16.0
const SHADE: Vector2i = Vector2i(20, 11)
const WOOD: StringName = &"driftwood"
const FOOD: StringName = &"fish_cooked"
const LINE: String = "El caldero vacío en la candela no llena a nadie."
const ORDER: String = "¡Que viene el mar!"
const THOUGHT: String = "Va a llover, y yo sin sombrilla."
const WOUND: String = "Me 'toy desangrando."
const ROPE: StringName = &"rope_twist"
const LAND_S: float = 20.0
## The keys and the trigger the project's map has.
const HANDS: Array[Key] = [KEY_E, KEY_F, KEY_G, KEY_SPACE, KEY_3]

var settings_path: String = UserTmp.path("test_primero_lo_que_pasa_solo.cfg")
var session: CoopSession
var hud: RunHud
var me: PlayerBody
var keeper: RestKeeper


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	for key: Key in HANDS:
		_key(key, false)
	_pull(0.0)
	for action: StringName in PlayerInput.WAKING_ACTIONS:
		PlayerInput.held(action)
	if is_instance_valid(hud) and hud.owner == null and not hud.is_queued_for_deletion() and hud.get_parent() == self:
		hud.free()
	hud = null
	keeper = null
	Engine.time_scale = 1.0
	get_tree().paused = false
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo run at siesta time with the player in the shade, tired, its HUD, and a fade to close their eyes with, stepped by
# hand as the keeper is (`_blink`).
func _start() -> void:
	var ground := GridTerrain.new()
	ground.set_shaded(Rect2i(SHADE, Vector2i.ONE))
	var holder := Node.new()
	add_child_autofree(holder)
	var fade := FADE_SCENE.instantiate() as ScreenFade
	holder.add_child(fade)
	fade.set_process(false)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.climate = ClimateState.new()
	session.climate.phase = DataEnums.DayPhase.DAY
	session.climate.time_of_day_s = 200.0
	session.climate.midday = true
	session.spawn_points = [IslandLayout.cell_center(SHADE)] as Array[Vector2]
	holder.add_child(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.global_position = session.to_global(IslandLayout.cell_center(SHADE))
	me.meters.energy = 40.0
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	keeper = RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(_rate: float) -> void: pass
	keeper.threat_source = func() -> bool: return false
	session.add_child(keeper)
	keeper.set_process(false)
	keeper.setup(session, [])
	keeper.overlay.set_process(false)


# One frame of `delta`, in the order of the tree.
func _blink(delta: float = FRAME) -> void:
	keeper._fade().advance(delta)
	keeper._process(delta)
	keeper.overlay._process(delta)
	if _bubble() != null:
		_bubble()._process(delta)


func _bubble() -> SpeechBubble:
	return me.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble


# What is said over the player, "" with nothing drawn there.
func _seen() -> String:
	return _bubble().text if _bubble() != null and not _bubble().is_queued_for_deletion() and _bubble().visible else ""


func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	_send(event)


func _pull(value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = JOY_AXIS_TRIGGER_RIGHT
	event.axis_value = value
	_send(event)


func _act(action: StringName, down: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = down
	_send(event)


func _wheel() -> void:
	for down: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_WHEEL_DOWN
		event.pressed = down
		_send(event)


func _send(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _lie_down() -> void:
	assert_eq(keeper.rest_for(CoopSession.HOST_ID), RestKeeper.Note.NONE)
	assert_ne(me.rest_state, 0)


# --- the press that wakes ----------------------------------------------------------------------------

func test_the_press_that_wakes_takes_nothing_and_the_next_one_does() -> void:
	_start()
	session.spawn_pickup(WOOD, 1, me.position + Vector2(0.0, 6.0))
	await wait_physics_frames(3)
	_lie_down()
	await wait_physics_frames(3)
	_key(KEY_E, true)
	assert_eq(me.rest_state, 0, "any key gets them up")
	await wait_physics_frames(20)
	assert_eq(me.inventory.count_id(WOOD), 0, "and that is all it does, for as long as it is held")
	assert_false(me.intent.interact_held)
	_key(KEY_E, false)
	await wait_physics_frames(3)
	assert_eq(me.inventory.count_id(WOOD), 0)
	_key(KEY_E, true)
	await wait_physics_frames(3)
	assert_eq(me.inventory.count_id(WOOD), 1, "the next one takes it")


# The film's own press is an action by its name, and the bench, the raft's list, a locker and a sign open on this screen,
# from the prompt.
func test_the_press_that_wakes_opens_no_bench() -> void:
	_start()
	var bench := BENCH_SCENE.instantiate() as Workbench
	session.add_child(bench)
	bench.position = me.position + Vector2(0.0, 6.0)
	await wait_physics_frames(3)
	assert_eq(hud.prompt.target, bench.interactable)
	watch_signals(hud.prompt)
	for by_name: bool in [true, false] as Array[bool]:
		_lie_down()
		await wait_physics_frames(3)
		if by_name:
			_act(&"interact", true)
			assert_eq(me.rest_state, 0)
		else:
			# One that comes by the intent alone, as it does with nobody to hear the key.
			me.player_input.enabled = false
			me.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
			assert_true(await wait_until(func() -> bool: return me.rest_state == 0, 2.0))
		await wait_physics_frames(6)
		assert_signal_not_emitted(hud.prompt, "bench_pressed")
		_act(&"interact", false)
		me.intent = MoveIntent.new()
		me.player_input.enabled = true
		await wait_physics_frames(3)
	_act(&"interact", true)
	await wait_physics_frames(3)
	assert_signal_emitted(hud.prompt, "bench_pressed", "the next one opens it")
	_act(&"interact", false)


func test_the_press_that_wakes_uses_gives_hits_and_picks_nothing() -> void:
	_start()
	hud.strip.select(0)
	me.inventory.slots[0].item_id = FOOD
	me.inventory.slots[0].count = 2
	me.inventory.slots[2].item_id = FOOD
	me.inventory.slots[2].count = 1
	me.inventory.changed.emit()
	me.meters.hunger = 40.0
	await wait_process_frames(3)
	var strip: InventoryStrip = hud.strip
	for key: Key in [KEY_F, KEY_G, KEY_SPACE, KEY_3] as Array[Key]:
		_lie_down()
		await wait_process_frames(3)
		_key(key, true)
		assert_eq(me.rest_state, 0, "%s gets them up" % OS.get_keycode_string(key))
		for _frame: int in 6:
			await wait_physics_frames(1)
			await wait_process_frames(1)
			assert_eq(strip._use_slot, -1, "nothing is opened")
			assert_eq(strip._give_slot, -1, "nothing is set down")
		assert_eq(strip.selected, 0, "no other slot is in hand")
		assert_eq(_swing_left(), 0.0, "and nobody is hit")
		_key(key, false)
		await wait_process_frames(2)
	# The gamepad's trigger, which is no button to the engine.
	_lie_down()
	await wait_physics_frames(2)
	_pull(1.0)
	assert_eq(me.rest_state, 0, "a trigger is a button too")
	await wait_physics_frames(4)
	assert_eq(_swing_left(), 0.0)
	_pull(0.0)
	await wait_physics_frames(2)
	# The wheel is heard before the island is.
	_lie_down()
	await wait_process_frames(2)
	_wheel()
	assert_eq(me.rest_state, 0)
	assert_eq(strip.selected, 0, "the wheel wakes them and turns nothing")
	# Awake, each does what it always did.
	await wait_process_frames(2)
	_key(KEY_3, true)
	assert_eq(strip.selected, 2)
	_key(KEY_SPACE, true)
	await wait_physics_frames(3)
	assert_gt(_swing_left(), 0.0)
	_key(KEY_F, true)
	await wait_process_frames(3)
	assert_eq(strip._use_slot, 2)


# In the game's own window the island hears a key inside the world's picture, and the bag after it.
func test_in_the_shell_the_key_that_wakes_picks_no_slot() -> void:
	var shell: GameShell = _shell(2)
	await wait_process_frames(2)
	WeatherManager.stop()
	session = shell.session
	me = session.body(1)
	keeper = session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	keeper.rate_sink = func(_rate: float) -> void: pass
	session.climate.phase = DataEnums.DayPhase.NIGHT
	session.climate.time_of_day_s = DayClock.NIGHT_START_S
	me.global_position = session.to_global(IslandLayout.cell_center(shell.island.built.shelter_cells[0]))
	var strip: InventoryStrip = shell.hud.strip
	assert_true(await wait_until(func() -> bool: return strip.visible and strip.accepts_input(), LAND_S))
	strip.select(0)
	_lie_down()
	await wait_process_frames(3)
	_key(KEY_3, true)
	assert_eq(me.rest_state, 0)
	assert_eq(strip.selected, 0)
	_key(KEY_3, false)
	_key(KEY_3, true)
	assert_eq(strip.selected, 2, "the next press does, in that same frame too")


# The bench of the hut's own floor, its list open on a rope with everything for it in the bag, and then the rest button:
# in the shell the list hears a key before the island does.
func test_in_the_shell_a_list_left_open_does_not_keep_the_press_that_wakes() -> void:
	var shell: GameShell = _shell(2)
	await wait_process_frames(2)
	WeatherManager.stop()
	session = shell.session
	me = session.body(1)
	keeper = session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	keeper.rate_sink = func(_rate: float) -> void: pass
	keeper.threat_source = func() -> bool: return false
	session.climate.phase = DataEnums.DayPhase.NIGHT
	session.climate.time_of_day_s = DayClock.NIGHT_START_S
	var hut: Vector2 = session.to_global(IslandLayout.cell_center(shell.island.built.shelter_cells[0]))
	me.global_position = hut
	var bench := BENCH_SCENE.instantiate() as Workbench
	session.add_child(bench)
	bench.global_position = hut + Vector2(0.0, -TILE)
	var list: CraftList = shell.hud.craft_list
	assert_true(await wait_until(func() -> bool: return shell.hud.input_open() and not shell.fade.is_busy(), LAND_S))
	var rope := GameState.content.get_entry(&"recipes", ROPE) as RecipeData
	for id: StringName in rope.inputs:
		me.inventory.add(id, rope.inputs[id])
	for wakes_at_once: bool in [false, true] as Array[bool]:
		list.open(bench)
		list.highlight(list._recipes.find(rope))
		assert_true(list.is_open() and list.row_label(list.highlighted) != null and me.crafter.can_craft(rope), "E would twist it")
		_act(RestKeeper.ACTION, true)
		_act(RestKeeper.ACTION, false)
		assert_ne(me.rest_state, 0, "they lie down with it open")
		if not wakes_at_once:
			await wait_process_frames(3)
			assert_false(list.is_open(), "and it closes")
		_key(KEY_E, true)
		assert_eq(me.rest_state, 0, "E gets them up, also in the very frame they lay down")
		await wait_physics_frames(6)
		assert_false(me.crafter.is_crafting(), "and begins nothing")
		_key(KEY_E, false)
		await wait_process_frames(3)
	list.open(bench)
	list.highlight(list._recipes.find(rope))
	_key(KEY_E, true)
	assert_true(me.crafter.is_crafting(), "awake it is the list's again")


func _shell(run_seed: int) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return run_seed
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.island.with_creatures = false
	shell.session.body(1).player_input.enabled = false
	return shell


# A sign's note, a talk and a window of rows (a locker, a trade, a choice), which are three pieces of code: whoever lies
# down reads none of them, and the press that gets them up is not theirs, whichever hears it first.
func test_no_window_keeps_the_press_that_wakes() -> void:
	_start()
	var board := IslandSign.new()
	board.line_es = "No pasar."
	add_child_autofree(board)
	board.global_position = me.global_position
	var talk := NpcTalkPanel.new()
	var rows := HudHoldPanel.new()
	for window: Control in [talk, rows] as Array[Control]:
		add_child_autofree(window)
		window.call(&"bind", session, hud)
	var line := DialogueLineData.new()
	line.text_es = LINE
	var opens: Dictionary[String, Callable] = {
		"note": func() -> void: hud.sign_note.open(board),
		"talk": func() -> void: talk.play(GameState.content.get_entry(&"npcs", &"ramon") as NpcData, [line] as Array[DialogueLineData]),
		"rows": func() -> void: rows._start(board, 48.0),
	}
	var is_open: Dictionary[String, Callable] = {"note": hud.sign_note.is_open, "talk": talk.is_open, "rows": rows.is_open}
	var windows: Dictionary[String, Control] = {"note": hud.sign_note, "talk": talk, "rows": rows}
	watch_signals(rows)
	for name_of: String in opens:
		opens[name_of].call()
		await wait_seconds(NpcTalkPanel.SKIP_AFTER_S + 0.1)
		assert_true(is_open[name_of].call(), name_of)
		_lie_down()
		var said: int = talk.revealed_chars()
		_key(KEY_E, true)
		assert_eq(me.rest_state, 0, "%s: E in that very frame gets them up" % name_of)
		assert_true(is_open[name_of].call(), "%s: and is no answer to it" % name_of)
		assert_eq(talk.revealed_chars(), said)
		_key(KEY_E, false)
		await wait_process_frames(2)
		_lie_down()
		await wait_process_frames(2)
		assert_false(is_open[name_of].call(), "%s: it closes as they lie down" % name_of)
		assert_eq(_copies_beside(windows[name_of]), 0, "%s: with no copy of it in the picture that darkens" % name_of)
		_key(KEY_E, true)
		assert_eq(me.rest_state, 0)
		_key(KEY_E, false)
		await wait_process_frames(2)
	assert_signal_not_emitted(rows, "chosen")
	assert_signal_not_emitted(rows, "dismissed")


# What goes on by itself needs no hands: the offer to lie down counts it, so it is there when they get up.
func test_a_rope_begun_before_they_lay_down_goes_on_beside_them() -> void:
	_start()
	var bench := BENCH_SCENE.instantiate() as Workbench
	session.add_child(bench)
	bench.position = me.position + Vector2(0.0, 6.0)
	var rope := GameState.content.get_entry(&"recipes", ROPE) as RecipeData
	for id: StringName in rope.inputs:
		me.inventory.add(id, rope.inputs[id])
	assert_true(me.crafter.start(rope, bench))
	_lie_down()
	for _step: int in ceili(me.crafter.bench_time_s() / 0.2) + 1:
		me.crafter.advance(0.2)
	assert_eq(me.inventory.count_id(rope.output_item_id), rope.output_count)
	assert_ne(me.rest_state, 0, "and it wakes nobody")


# The page of the libreta that they had not finished: at the dominoes they see it, and it goes with the next press, not
# with the one that gets them up, whichever hears that one first, the island or the page.
func test_the_press_that_wakes_leaves_the_page_on_show() -> void:
	_start()
	var card: LibretaCard = _page()
	assert_true(card.visible and not hud.press_is_taken(), "a press would put it away")
	for island_first: bool in [true, false] as Array[bool]:
		assert_eq(keeper.sit_at_table([CoopSession.HOST_ID] as Array[int]).size(), 1)
		card._process(FRAME)
		assert_true(card.visible)
		var press := InputEventAction.new()
		press.action = LibretaCard.DISMISS_ACTION
		press.pressed = true
		if island_first:
			keeper._input(press)
			card._input(press)
		else:
			card._input(press)
			keeper._input(press)
		assert_eq(me.rest_state, 0)
		assert_true(card.is_showing(), "it is still there to be read (the island first: %s)" % island_first)
	_act(LibretaCard.DISMISS_ACTION, true)
	assert_false(card.is_showing(), "the next one puts it away")
	_act(LibretaCard.DISMISS_ACTION, false)


# Over closed eyes a page waits as a bubble does, with its time: a night goes by faster than anybody reads.
func test_a_page_is_neither_drawn_nor_read_over_closed_eyes() -> void:
	_start()
	keeper.set_physics_process(false)
	var card: LibretaCard = _page()
	var left_s: float = card.time_left()
	_lie_down()
	_blink()
	card._process(FRAME)
	assert_false(card.visible, "it goes with the prompt")
	assert_false(keeper._fade().is_busy(), "one frame before the dark")
	assert_eq(_copies_beside(card), 0, "and leaves no copy in the picture that darkens")
	for _frame: int in 60:
		_blink(0.2)
		card._process(4.0)
		assert_false(card.visible)
	_act(&"interact", true)
	assert_eq(me.rest_state, 0)
	var frames: int = 0
	while frames < 60 and RestKeeper.eyes_shut(session):
		card._process(FRAME)
		assert_false(card.visible, "not through a sleeper who is still seen")
		_blink()
		frames += 1
	assert_between(frames, 5, 40)
	card._process(0.0)
	assert_true(card.visible, "with the light")
	assert_eq(card.time_left(), left_s, "and all of its time")


# The copies of what has just left the screen (HudGhost) where `window` is.
func _copies_beside(window: Control) -> int:
	return window.get_parent().get_children(true).filter(func(node: Node) -> bool: return node.get_children().any(func(inner: Node) -> bool: return inner is HudGhost)).size()


func _page() -> LibretaCard:
	var card := CARD_SCENE.instantiate() as LibretaCard
	hud.add_child(card)
	card.set_process(false)
	card.show_page("Día 1", "El Malecón de noche.", 60.0)
	card._process(LibretaCard.DISMISS_AFTER_S + 0.1)
	return card


func _swing_left() -> float:
	return session.pelea.wait_left(me, session.clock.call())


# What reaches the host by the line does not go through this screen's keys: the host keeps to it by itself.
func test_the_host_spends_a_press_that_comes_while_they_rest() -> void:
	_start()
	me.player_input.enabled = false
	me.set_physics_process(false)
	me.net.set_physics_process(false)
	keeper.set_physics_process(false)
	session.spawn_pickup(WOOD, 1, me.position + Vector2(0.0, 6.0))
	await wait_physics_frames(2)
	_lie_down()
	me.advance(0.2)
	me.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	me.advance(0.2)
	assert_eq(me.inventory.count_id(WOOD), 0, "nobody takes a thing in their sleep")
	keeper.step(0.2)
	assert_eq(me.rest_state, 0, "the press gets them up")
	for _step: int in 5:
		me.advance(0.2)
	assert_eq(me.inventory.count_id(WOOD), 0, "and is spent until it is let go")
	me.intent = MoveIntent.new()
	me.advance(FRAME)
	me.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	me.advance(FRAME)
	assert_eq(me.inventory.count_id(WOOD), 1)
	assert_eq(session.attack_for(CoopSession.HOST_ID) == Pelea.Outcome.REFUSED, false)
	_lie_down()
	session.clock = func() -> float: return Time.get_ticks_msec() / 1000.0 + 60.0
	assert_eq(session.attack_for(CoopSession.HOST_ID), Pelea.Outcome.REFUSED, "nor hits anybody")


# --- the prompt --------------------------------------------------------------------------------------

func test_the_prompt_is_there_at_once_when_its_way_would_cross_the_player() -> void:
	_start()
	me.player_input.enabled = false
	me.set_physics_process(false)
	me.net.set_physics_process(false)
	hud.prompt.set_physics_process(false)
	hud.prompt.to_hud = func(point: Vector2) -> Vector2: return point
	var palm := PALM_SCENE.instantiate() as Palm
	session.add_child(palm)
	palm.global_position = me.global_position + Vector2(0.0, -10.0)
	await wait_process_frames(2)
	for _frame: int in 10:
		hud.prompt._physics_process(FRAME)
		await wait_process_frames(1)
	assert_true(hud.prompt.visible and hud.prompt.target == palm.interactable, "the climb is offered")
	var figure: Rect2 = hud.prompt.body_rect(me)
	var from: Rect2 = hud.prompt.prompt_rect()
	assert_lte(from.end.y, figure.position.y, "over their head")
	for held: bool in [true, false]:
		me.intent = MoveIntent.create(Vector2.ZERO, false, false, held)
		var crossed: int = 0
		for _frame: int in 20:
			hud.prompt._physics_process(FRAME)
			var drawn := Rect2(hud.prompt.prompt_rect().position + HudPop.offset_of(hud.prompt), hud.prompt.prompt_rect().size)
			crossed += int(drawn.intersects(figure))
			await wait_process_frames(1)
		assert_eq(crossed, 0, "held %s: not over their face for a single frame" % held)
		if held:
			assert_gte(hud.prompt.prompt_rect().position.y, figure.end.y, "it went under their feet")
	assert_lte(hud.prompt.prompt_rect().end.y, figure.position.y, "and back")


func test_a_prompt_still_walks_where_nobody_is_in_its_way() -> void:
	var prompt := Control.new()
	prompt.position = Vector2(100.0, 100.0)
	prompt.size = Vector2(60.0, 10.0)
	add_child_autofree(prompt)
	var palm := Node2D.new()
	add_child_autofree(palm)
	var motion := PromptMotion.new()
	var beside := func(rect: Rect2) -> bool: return rect.intersects(Rect2(200.0, 110.0, 8.0, 28.0))
	var between := func(rect: Rect2) -> bool: return rect.intersects(Rect2(120.0, 115.0, 8.0, 5.0))
	motion.follow(prompt, palm, Vector2(130.0, 130.0), beside)
	HudPop.rest(prompt)
	prompt.position += Vector2(0.0, 40.0)
	motion.follow(prompt, palm, Vector2(130.0, 130.0), beside)
	assert_eq(HudPop.offset_of(prompt), Vector2(0.0, -20.0), "halfway there on the first frame")
	HudPop.rest(prompt)
	prompt.position -= Vector2(0.0, 40.0)
	motion.follow(prompt, palm, Vector2(130.0, 130.0), between)
	assert_eq(HudPop.offset_of(prompt), Vector2.ZERO, "somebody small in the middle of its way: at once")


## A fire, like a raft's mend, goes on by itself after a tap: the prompt has nothing to step aside from.
func test_a_job_that_goes_on_by_itself_does_not_move_the_prompt() -> void:
	_start()
	me.player_input.enabled = false
	me.set_physics_process(false)
	me.net.set_physics_process(false)
	hud.prompt.set_physics_process(false)
	var site: BuildSite = me.crafter.place_site(GameState.content.get_entry(&"recipes", &"fire") as RecipeData, me.global_position + Vector2(0.0, -8.0), session)
	me.inventory.add(&"driftwood", 3)
	me.inventory.add(&"dry_grass", 1)
	site.deposit(me)
	assert_true(site.inputs_complete())
	hud.prompt.tick(FRAME)
	assert_true(hud.prompt.visible and hud.prompt.bar_progress() >= 0.0)
	var at: Rect2 = hud.prompt.prompt_rect()
	var said: PackedStringArray = hud.prompt.lines()
	me.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for _frame: int in 6:
		hud.prompt.tick(FRAME)
		assert_eq(hud.prompt.prompt_rect(), at)
	assert_eq(hud.prompt.lines(), said)


# --- closed eyes -------------------------------------------------------------------------------------

func test_no_bubble_is_drawn_while_the_eyes_close_or_open() -> void:
	_start()
	keeper.set_physics_process(false)
	session.show_bubble(me, LINE, null, 8.0)
	for _frame: int in 30:
		_blink()
	assert_eq(_seen(), LINE)
	_lie_down()
	_blink()
	assert_eq(_seen(), "", "it goes with the prompt")
	assert_false(keeper._fade().is_busy(), "one frame before the dark, or the dark would keep its picture")
	for _frame: int in 60:
		_blink()
		assert_eq(_seen(), "")
	assert_true(keeper._fade().is_opaque())
	keeper.ask_wake()
	# What the body says as it wakes.
	session.show_bubble(me, ORDER)
	var frames: int = 0
	while frames < 60 and (keeper._fade().is_busy() or keeper.overlay.is_leaving()):
		assert_eq(_seen(), "", "not under a sleeper who is still seen")
		hud._process(0.0)
		assert_eq(hud.prompt.modulate.a, 0.0, "nor the prompt")
		_blink()
		frames += 1
	assert_between(frames, 5, 40)
	_blink()
	_blink()
	hud._process(0.0)
	assert_eq(hud.prompt.modulate.a, 1.0)
	assert_eq(_seen(), ORDER, "with the light")
	assert_lt(_bubble().up_s(), 0.1, "and whole: its time begins there")


func test_a_line_that_waited_for_the_light_comes_up_clear_of_the_prompt() -> void:
	_start()
	var bench := BENCH_SCENE.instantiate() as Workbench
	session.add_child(bench)
	bench.position = me.position + Vector2(0.0, 6.0)
	await wait_physics_frames(3)
	keeper.set_physics_process(false)
	_lie_down()
	hud.prompt.tick(FRAME)
	assert_false(hud.prompt.visible)
	for _frame: int in 60:
		_blink()
	session.show_bubble(me, ORDER)
	keeper.ask_wake()
	for _frame: int in 60:
		hud.prompt.tick(FRAME)
		_blink()
		if _seen() == ORDER:
			break
	assert_eq(_seen(), ORDER)
	assert_true(hud.prompt.visible)
	assert_false(_bubble()._hud_rect(hud.prompt).intersects(hud.prompt.prompt_rect()), "over it from its first frame")


func test_a_warning_cut_by_a_nap_is_said_again_and_an_idle_line_is_not() -> void:
	_start()
	keeper.set_physics_process(false)
	for warns: bool in [false, true]:
		session.say_in_turn(me, LINE, 3.0, warns)
		for _frame: int in 10:
			_blink()
		_lie_down()
		for _frame: int in 8:
			_blink(0.2)
		keeper.ask_wake()
		for _frame: int in 8:
			_blink(0.2)
		assert_eq(_seen(), LINE if warns else "", "warns: %s" % warns)
		if _bubble() != null:
			_bubble().free()
	# A whole night later it is old news.
	session.say_in_turn(me, LINE, 3.0, true)
	_blink()
	_lie_down()
	for _frame: int in roundi((SpeechBubble.WAIT_MAX_S + 1.0) / 0.2):
		_blink(0.2)
	keeper.ask_wake()
	for _frame: int in 8:
		_blink(0.2)
	assert_eq(_seen(), "")


# --- what changed and the mark -----------------------------------------------------------------------

func test_what_changed_is_not_written_on_the_eye_over_the_head() -> void:
	_start()
	me.player_input.enabled = false
	me.set_physics_process(false)
	hud.floats.set_process(false)
	hud.marks.set_process(false)
	hud.prompt.set_physics_process(false)
	hud.floats.to_hud = func(point: Vector2) -> Vector2: return point
	hud.marks.to_hud = hud.floats.to_hud
	me.spot_shown = 0.5
	hud.marks.tick()
	assert_true(hud.marks.has_open_eye(me), "a guard is seeing them")
	hud.floats.float_over(me, "Sin veneno", Color.WHITE)
	var seen: int = 0
	for _frame: int in 90:
		hud.floats.step(FRAME)
		var at: Rect2 = hud.floats.rect_of(me, "Sin veneno")
		if at.has_area():
			seen += 1
			assert_false(at.intersects(hud.marks.eye_rect(me)), "%s on %s" % [at, hud.marks.eye_rect(me)])
	assert_gt(seen, 30, "it was written")
	# The eye that opens under one that is there already: it goes, or is written again over it.
	me.spot_shown = 0.0
	hud.marks.tick()
	hud.floats.float_over(me, "+5 Sed", Color.WHITE)
	for _frame: int in 3:
		hud.floats.step(FRAME)
	me.spot_shown = 0.5
	hud.marks.tick()
	for _frame: int in 12:
		hud.floats.step(FRAME)
	var after: Rect2 = hud.floats.rect_of(me, "+5 Sed")
	assert_true(after.has_area(), "nobody could have read it yet")
	assert_false(after.intersects(hud.marks.eye_rect(me)))


# --- the storm ---------------------------------------------------------------------------------------

# The storm key's keeper and the watch that tells of it, the storm not in yet.
func _storm() -> HurricaneWatch:
	hud.hurricane_watch.set_process(false)
	hud.hurricane_watch.session = null
	var storm := HurricaneKeeper.new()
	storm.name = HurricaneKeeper.NAME
	session.add_child(storm)
	var watch := HurricaneWatch.new()
	add_child_autofree(watch)
	watch.set_process(false)
	watch.bind(session, CoopSession.HOST_ID, null)
	storm.setup(session, GameState.content.get_entry(&"weather", &"huracan") as WeatherData, WeatherManager.sky)
	watch.step()
	if _bubble() != null:
		_bubble().free()
	return watch


func test_the_storm_ends_a_line_that_does_not_warn_and_is_told_at_once() -> void:
	_start()
	var watch: HurricaneWatch = _storm()
	session.show_bubble(me, LINE, null, 8.0)
	session.say_in_turn(me, "Va a llover.")
	HurricaneKeeper.of(session).came = true
	assert_true(HurricaneWatch.owes(session))
	assert_true(OwnVoice.must_wait(session, CoopSession.HOST_ID), "whoever has other news keeps it")
	watch.step()
	assert_eq(watch.told.back(), HurricaneWatch.STARTED)
	assert_eq(_bubble().text, watch.last_line, "not after the joke")
	assert_eq(HeldThoughts.of(me).lines.size(), 1, "what waited behind it still waits")
	HeldThoughts.of(me).step(FRAME)
	assert_eq(_bubble().after.size(), 1, "and comes after the order")


func test_the_storm_does_not_cut_a_line_that_warns() -> void:
	_start()
	var watch: HurricaneWatch = _storm()
	session.say_in_turn(me, ORDER, 3.0, true)
	HurricaneKeeper.of(session).came = true
	watch.step()
	assert_eq(_bubble().text, ORDER)
	assert_eq(_bubble().after.size(), 1, "the order comes after it, as any warning does")
	_bubble().free()
	# A wound that has just been told is one too.
	me.meters.set_status(DataEnums.Status.BLEEDING, true)
	hud.meter_voices.tick(FRAME)
	assert_true(_bubble() != null and _bubble().warns)


# A wound cuts a thought short, so the thought waits behind it as the storm comes in: with nothing to be seen going, and
# with the raft going as the wound's line ends.
func test_a_thought_behind_a_warning_comes_after_the_storms_line() -> void:
	_start()
	var watch: HurricaneWatch = _storm()
	for sees_it_go: bool in [false, true] as Array[bool]:
		CoopSession.fall_silent(me)
		watch._moment = HurricaneWatch.WARNED
		HurricaneKeeper.of(session).came = false
		session.say_in_turn(me, THOUGHT)
		session.show_bubble(me, ORDER, null, 3.0).warns = true
		session.say_in_turn(me, WOUND, 3.0, true)
		assert_eq(_bubble().after.map(func(line: SpeechBubble.Waiting) -> String: return line.text), [THOUGHT, WOUND])
		HurricaneKeeper.of(session).came = true
		var wreck: StormTaken = null
		if sees_it_go:
			wreck = StormTaken.new()
			wreck.over = Rect2(me.position - Vector2(TILE, TILE), Vector2(TILE, TILE) * 2.0)
			session.add_child(wreck)
			wreck.set_process(false)
			assert_true(StormTaken.covered(me, me.get_viewport_rect()))
		var said: Array[String] = []
		var over_the_wreck: Array[String] = []
		for frame: int in 300:
			watch.step()
			if HeldThoughts.of(me) != null:
				HeldThoughts.of(me).step(0.1)
			if _bubble() != null:
				_bubble()._process(0.1)
			if not _seen().is_empty() and (said.is_empty() or said.back() != _seen()):
				said.append(_seen())
			if wreck != null and frame < 90:
				over_the_wreck.assign(said)
			elif wreck != null:
				wreck.free()
				wreck = null
		assert_eq(said, [ORDER, WOUND, watch.last_line, THOUGHT] as Array[String], "what warns, the storm, and then the thought")
		if sees_it_go:
			assert_eq(over_the_wreck, [ORDER, WOUND] as Array[String], "no thought opens over the raft that goes")


# solo-3: thirst goes under 25 as the storm comes in, the player three tiles south of the raft it takes.
func test_nothing_lies_over_the_raft_that_the_storm_takes_and_the_order_comes_after_it() -> void:
	Journey.use(STORM.storm_journey())
	ChainVariants.pin(&"storm_family", &"")
	var shell: GameShell = _shell(STORM.RUN_SEED)
	shell.travel.travel(shell.travel.next_id())
	assert_true(await wait_until(func() -> bool: return STORM.on_the_key(shell), LAND_S))
	WeatherManager.stop()
	session = shell.session
	me = session.body(1)
	me.player_input.enabled = false
	me.auto_advance = false
	var raft: Raft = STORM._build_raft(shell)
	assert_not_null(raft)
	if raft == null:
		return
	me.global_position = raft.global_position + Vector2(0.0, 3.0 * TILE)
	me.camera.reset_smoothing()
	await wait_process_frames(2)
	assert_true(await wait_until(func() -> bool: return not shell.fade.is_busy(), LAND_S))
	var watch: HurricaneWatch = shell.hud.hurricane_watch
	var voices: MeterVoices = shell.hud.meter_voices
	watch.step()
	for own: Node in [watch, voices]:
		own.set_process(false)
	me.meters.thirst = 26.0
	# They have been here for a while: what they had to say of anything else is said.
	for _step: int in 3:
		voices.tick(60.0)
		if _bubble() != null:
			_bubble().free()
	session.show_bubble(me, "Este sol raja las piedras.", null, 6.0)
	STORM._turn(shell, STORM.WARNING_S + 0.5)
	var wrecks: Array[Node] = get_tree().get_nodes_in_group(StormTaken.GROUP)
	assert_eq(wrecks.size(), 1, "it takes the raft")
	if wrecks.is_empty():
		return
	var wreck := wrecks[0] as StormTaken
	wreck.set_process(false)
	me.meters.thirst = 24.0
	var frames: int = 0
	while frames < 200 and wreck.is_in_group(StormTaken.GROUP):
		watch.step()
		voices.tick(FRAME)
		if _bubble() != null:
			_bubble()._process(FRAME)
		wreck.step(FRAME)
		frames += 1
		if frames > 16:
			assert_eq(_seen(), "", "frame %d: only the raft" % frames)
	assert_gt(frames, 60)
	voices.tick(FRAME)
	assert_eq(_seen(), "", "nor does the thirst come before the order")
	watch.step()
	assert_eq(watch.told.back(), HurricaneWatch.STARTED)
	assert_eq(_seen(), watch.last_line, "with no joke to wait for")
	_bubble().free()
	voices.tick(FRAME)
	assert_ne(_seen(), "", "and the thirst is told after it")
