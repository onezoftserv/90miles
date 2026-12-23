extends GutTest
## dicho-a-tiempo with exactly 1 player, offline, on the sandbar: a tap on work that is held says to
## hold it, and a press that did its work, or was held a good while, says nothing; what is killing the
## player is named when it starts and in place of the health lines; the crafting list names its keys;
## the loudhailer's window and the libreta's card keep clear of what the player is saying.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const STEP_S: float = 0.1

var island: SandbarIsland
var session: CoopSession
var hud: RunHud
var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _run() -> void:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	island.place_pickups(session)
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	hud.prompt.set_physics_process(false)


func _press(steps: int) -> void:
	for step: int in steps + 1:
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, step < steps)
		body.advance(STEP_S)
		hud.prompt.tick(STEP_S)


func _palm() -> Palm:
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var palm := node.get_parent() as Palm
		if palm != null and palm.coconuts > 0:
			return palm
	return null


func test_solo_a_tap_on_a_palm_says_to_hold() -> void:
	_run()
	body.global_position = _palm().global_position + Vector2(0.0, 6.0)
	hud.prompt.tick(STEP_S)
	watch_signals(hud.prompt)
	_press(2)
	assert_signal_emit_count(hud.prompt, "tapped_a_hold", 1)
	assert_eq(hud.notice.shown_text(), "Mantén [E] apretá.")
	_press(10)
	assert_signal_emit_count(hud.prompt, "tapped_a_hold", 1, "let go after a second: they know")
	_press(25)
	assert_signal_emit_count(hud.prompt, "tapped_a_hold", 1, "nor a hold that finished")
	assert_eq(body.inventory.count_id(&"coco"), 1)


func test_solo_a_tap_on_the_raft_says_to_hold_once_it_has_what_it_needs() -> void:
	_run()
	var site := session.get_node(Objective.RAFT_SITE_NAME) as BuildSite
	body.global_position = site.global_position + Vector2(0.0, 6.0)
	hud.prompt.tick(STEP_S)
	watch_signals(hud.prompt)
	_press(2)
	assert_signal_not_emitted(hud.prompt, "tapped_a_hold", "with nothing to give, what is missing is the news")
	body.inventory.add(&"inner_tube", 2)
	body.inventory.add(&"rope", 1)
	_press(2)
	assert_signal_emit_count(hud.prompt, "tapped_a_hold", 1, "laid down: now it is work")


func test_solo_a_tap_on_a_fire_says_nothing_and_the_work_goes_on() -> void:
	_run()
	var recipe := GameState.content.get_entry(&"recipes", &"fire") as RecipeData
	var spot: Vector2 = body.global_position
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		(node as Interactable).enabled = false
	var site := body.crafter.place_site(recipe, session.to_local(spot), session)
	for id: StringName in recipe.inputs:
		body.inventory.add(id, recipe.inputs[id])
	body.inventory.add(&"dry_grass", 1)
	hud.prompt.tick(STEP_S)
	watch_signals(hud.prompt)
	_press(2)
	assert_true(site.inputs_complete(), "the wood is in: %s" % [site.stage_missing_items()])
	_press(2)
	var before: float = site.progress()
	body.crafter.advance(STEP_S)
	assert_gt(site.progress(), before, "it is built with the button up")
	assert_signal_not_emitted(hud.prompt, "tapped_a_hold", "suelta-al-caer: nothing to hold")


func test_solo_a_tap_after_a_hold_is_no_question() -> void:
	_run()
	body.global_position = _palm().global_position + Vector2(0.0, 6.0)
	hud.prompt.tick(STEP_S)
	watch_signals(hud.prompt)
	_press(10)
	_press(2)
	assert_signal_not_emitted(hud.prompt, "tapped_a_hold", "they have held one before")
	# aguanta-abajo: the same tapped twice running asks why nothing happens.
	_press(2)
	assert_signal_emit_count(hud.prompt, "tapped_a_hold", 1, "tapped again: they do not see it is a hold")
	hud.prompt._tapped_ago_s = InteractPrompt.AGAIN_S + STEP_S
	_press(2)
	assert_signal_emit_count(hud.prompt, "tapped_a_hold", 1, "a tap a while later is no question")


func test_solo_with_one_press_on_nobody_is_told_to_hold() -> void:
	_run()
	body.global_position = _palm().global_position + Vector2(0.0, 6.0)
	hud.prompt.tick(STEP_S)
	watch_signals(hud.prompt)
	PlayerInput.one_press = true
	_press(2)
	PlayerInput.one_press = false
	assert_signal_not_emitted(hud.prompt, "tapped_a_hold", "sin-apretar: one press is all they need")


func test_solo_a_tap_on_what_somebody_else_took_is_no_error() -> void:
	_run()
	var palm := _palm()
	body.global_position = palm.global_position + Vector2(0.0, 6.0)
	hud.prompt.tick(STEP_S)
	watch_signals(hud.prompt)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	hud.prompt.tick(STEP_S)
	assert_not_null(hud.prompt.target)
	palm.free()
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	hud.prompt.tick(STEP_S)
	assert_signal_not_emitted(hud.prompt, "tapped_a_hold", "it is gone: nothing to hold")


func test_solo_a_thief_is_named() -> void:
	_run()
	body.inventory.add(&"coco", 1)
	var world := CreatureWorld.new()
	assert_eq(world.take_held(body, &"seagull"), &"coco")
	assert_eq(hud.notice.shown_text(), "Gaviota te llevó: Coco. Espántala primero, o lleva la comida en una jaba amarrá.", "la-gaviota-de-verdad: the first time, how to keep the next")
	assert_lte(Letra.wrap(hud.notice.shown_text(), HudNotice.TEXT_PX).size(), HudNotice.ROWS_MAX, "in the row's two lines")
	hud.notice.clear()
	body.inventory.add(&"coco", 1)
	world.take_held(body, &"seagull")
	assert_eq(hud.notice.shown_text(), "Gaviota te llevó: Coco.", "after that, only the news")
	hud.notice.clear()
	assert_eq(world.take_held(body, &"seagull"), &"", "nothing left to take")
	assert_eq(hud.notice.shown_text(), "", "nothing said")


func test_solo_what_is_killing_you_is_named() -> void:
	_run()
	var voices := hud.meter_voices
	voices.set_process(false)
	var said: Array[StringName] = []
	voices.line_spoken.connect(func(_peer: int, key: StringName, _line: StringName) -> void: said.append(key))
	voices.tick(2.0)
	body.meters.thirst = 0.0
	voices.tick(0.1)
	assert_eq(said, [MeterVoices.DRY_KEY] as Array[StringName], "said at once")
	assert_not_null(body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)))
	for key: StringName in [MeterVoices.DRY_KEY, MeterVoices.STARVED_KEY]:
		assert_gte(voices.lines.count(key), 2, "%s has its lines" % key)
	assert_eq(MeterVoices.draining_of(body.meters), MeterVoices.DRY_KEY)
	body.meters.thirst = 10.0
	body.meters.hunger = 0.0
	assert_eq(MeterVoices.draining_of(body.meters), MeterVoices.STARVED_KEY)
	body.meters.hunger = 10.0
	assert_eq(MeterVoices.draining_of(body.meters), &"")


func test_solo_health_lost_to_thirst_speaks_of_thirst() -> void:
	_run()
	var voices := hud.meter_voices
	voices.set_process(false)
	var said: Array[StringName] = []
	voices.line_spoken.connect(func(_peer: int, key: StringName, _line: StringName) -> void:
		said.append(key)
		body.get_node(NodePath(CoopSession.BUBBLE_NAME)).free())
	voices.tick(2.0)
	body.meters.thirst = 0.0
	for _step: int in 60:
		voices.tick(1.0)
		body.meters.health = maxf(body.meters.health - 1.5, 5.0)
	assert_gt(said.size(), 2, "it goes on saying so")
	assert_false(said.any(func(key: StringName) -> bool: return key.begins_with(MeterVoices.HEALTH_KEYS)), "never 'patch yourself up': %s" % [said])


func test_solo_the_crafting_list_names_its_keys() -> void:
	_run()
	var bench := session.get_node("HutWorkbench") as Workbench
	body.global_position = bench.global_position + Vector2(0.0, 10.0)
	hud.craft_list.open(bench)
	assert_eq(hud.craft_list.foot_text(), "[↑/↓] Mover  [E] Hacer")
	hud.craft_list.device = InputLabels.Device.GAMEPAD
	assert_eq(hud.craft_list.foot_text(), "[↑/↓] Mover  [A] Hacer")


func test_solo_the_loudhailer_and_the_card_keep_clear_of_what_you_say() -> void:
	_run()
	session.show_bubble(body, "La lancha. De día vigila el agua: ni nadar ni hacer humo.", null, 9.0)
	await wait_process_frames(2)
	var bubble: Rect2 = hud.local_bubble_rect()
	assert_true(bubble.has_area())
	var avoid: Array[Rect2] = hud.call_avoid_rects()
	assert_true(avoid.any(func(rect: Rect2) -> bool: return rect.encloses(bubble)), "kept clear of")
	var size := Vector2(240.0, 32.0)
	var window: Rect2 = CallWindows.place(bubble.get_center(), size, avoid, [] as Array[Rect2])
	assert_false(window.intersects(bubble), "%s off %s" % [window, bubble])
	var card := (load("res://scenes/ui/libreta_card.tscn") as PackedScene).instantiate() as LibretaCard
	hud.add_child(card)
	card.show_page("Día 1", "A la gaviota le da igual que la mires: se lleva la primera comida suelta y vuelve. Igualita que el bodeguero con la pesa.")
	await wait_process_frames(2)
	assert_false(card.card_rect().intersects(hud.local_bubble_rect()), "the card goes to the foot")
