extends GutTest
## la-boya with exactly 1 player, offline, through the game shell (island-generation "The buoy", "The
## steel deck", "A landing with no raft"; weather-daynight "The last tide on a variant"; ui-shell
## "Telling the buoy"): on a journey whose second and last stop is the final bar, with the buoy
## pinned, the lone player lands on the deck with no raft and finds the bar's kit on the site, six
## sticks caught on the deck and the mast in its middle; says the buoy's line once and the map page
## names it; reads the mast; walks the deck and lights a fire on it; the last tide takes the deck's
## rim, then all but the mast's ground, then the buoy, each step said in the buoy's own words; and at
## the last step a loose raft leaves with the lone player.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MAP_PAGE_SCENE: PackedScene = preload("res://scenes/shell/map_page.tscn")
const T := DataEnums.Terrain
const CHAIN: StringName = &"final_sandbar"
const BUOY: StringName = &"boya"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const STEP_S: float = 0.1
const FRAME_S: float = 1.0 / 60.0

var settings_path: String = UserTmp.path("test_la_boya_solo_settings.cfg")
var buoy: ChainVariantData


func before_all() -> void:
	var chain := GameState.content.get_entry(&"chains", CHAIN) as ChainData
	buoy = chain.variant(BUOY)


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(final_journey())
	ChainVariants.pin(CHAIN, BUOY)


func after_each() -> void:
	_key(KEY_E, false)
	get_tree().paused = false
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


## The sandbar, then the final bar: a line of two, so one crossing reaches the last island.
static func final_journey() -> JourneyData:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 70])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	return journey


static func on_the_buoy(shell: GameShell) -> bool:
	return shell.travel != null and shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN)


# A solo shell on the buoy, creatures off. Null when the travel did not land there.
func _on_the_buoy() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return on_the_buoy(shell), LAND_S)
	if not on_the_buoy(shell):
		return null
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	return shell


func _key(keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.keycode = keycode
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


# One 0.1 s frame of the lone player's own input, prompt and sign note.
func _frame(shell: GameShell) -> void:
	var body := shell.session.body(1)
	body.intent = body.player_input.build_intent()
	body.advance(STEP_S)
	shell.hud.prompt.tick(STEP_S)
	shell.hud.sign_note._process(STEP_S)


static func _mast_sign(shell: GameShell) -> IslandSign:
	for node: Node in shell.session.get_children():
		var sign_node := node as IslandSign
		if sign_node != null and sign_node.look == &"boya":
			return sign_node
	return null


static func ring_cell(keeper: TideKeeper, ring: int) -> Vector2i:
	for cell: Vector2i in keeper.rings:
		if keeper.rings[cell] == ring:
			return cell
	return Vector2i(-1, -1)


func test_a_lone_player_lands_on_the_deck_with_the_kit_the_wrack_and_the_mast() -> void:
	var shell: GameShell = await _on_the_buoy()
	assert_not_null(shell, "the lone player lands on the buoy")
	if shell == null:
		return
	var built: IslandLayout = shell.island.built
	var body := shell.session.body(1)
	assert_eq(ChainVariants.variant_id(shell.island.layout), BUOY, "the buoy")
	assert_eq(built.terrain.terrain_at(CreatureNav.cell_of(body.global_position)), T.STEEL_DECK, "aboard the deck")
	var sticks: int = 0
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == &"driftwood":
			sticks += item.count
			assert_eq(built.terrain.terrain_at(CreatureNav.cell_of(item.global_position)), T.STEEL_DECK, "caught on the deck")
	assert_eq(sticks, 6, "the wrack's six sticks")
	var mast := _mast_sign(shell)
	assert_not_null(mast, "the mast stands")
	if mast != null:
		var keeper := TideKeeper.of(shell.session)
		assert_eq(keeper.rings.get(CreatureNav.cell_of(mast.position), 0), keeper.deepest_ring, "in the middle of the deck")
	var site := shell.session.get_node_or_null(NodePath(SandbarIsland.RAFT_SITE_NAME)) as BuildSite
	assert_not_null(site, "the raft's site")
	if site != null:
		assert_eq(built.terrain.terrain_at(CreatureNav.cell_of(site.global_position)), T.STEEL_DECK, "on the deck")
		assert_eq(site.deposited, site.recipe.inputs, "the bar's kit: only the work is left")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_the_lone_player_says_the_buoys_line_once_and_the_map_names_it() -> void:
	var shell: GameShell = await _on_the_buoy()
	assert_not_null(shell)
	if shell == null:
		return
	var watch: VariantWatch = shell.hud.variant_watch
	assert_not_null(watch, "the run HUD watches the island's variant")
	if watch == null:
		return
	watch.step(VariantWatch.DELAY_S + 0.1)
	assert_eq(watch.told, [BUOY] as Array[StringName], "told once")
	assert_eq(watch.last_line, buoy.landing_line_es)
	var bubble := shell.session.body(1).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble, "the lone player says it")
	if bubble != null:
		assert_eq(bubble.text, buoy.landing_line_es)
	watch.step(60.0)
	assert_eq(watch.told.size(), 1, "once only")
	var page := MAP_PAGE_SCENE.instantiate() as MapPage
	add_child_autofree(page)
	page.bind(shell.session)
	assert_true(page.where_line().begins_with("La boya · "), "the map page names it: %s" % page.where_line())


func test_a_lone_player_reads_the_mast() -> void:
	var shell: GameShell = await _on_the_buoy()
	assert_not_null(shell)
	if shell == null:
		return
	var mast := _mast_sign(shell)
	assert_not_null(mast, "the mast is a sign")
	if mast == null:
		return
	assert_string_contains(mast.line_es, "CANAL 68")
	assert_string_contains(mast.line_en, "CHANNEL 68")
	var body := shell.session.body(1)
	body.global_position = mast.global_position
	_frame(shell)
	assert_same(shell.hud.prompt.target, mast, "the mast is the candidate")
	_key(KEY_E, true)
	_frame(shell)
	_key(KEY_E, false)
	_frame(shell)
	var note := shell.hud.sign_note
	assert_true(note.is_open(), "E opens the note")
	assert_eq(note.text_shown(), mast.line_es, "the whole of it, in Spanish")


func test_the_lone_player_walks_the_deck_and_lights_a_fire_on_it() -> void:
	var shell: GameShell = await _on_the_buoy()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := TideKeeper.of(shell.session)
	var body := shell.session.body(1)
	var edge: Vector2i = ring_cell(keeper, 1)
	var middle: Vector2i = ring_cell(keeper, keeper.deepest_ring)
	body.global_position = IslandLayout.cell_center(edge)
	var states: Array[MovementStep.Move] = []
	for i: int in 30:
		var intent := MoveIntent.new()
		intent.direction = Vector2(middle - edge).normalized()
		body.intent = intent
		body.advance(FRAME_S)
		states.append(body.movement_state)
	assert_false(states.has(MovementStep.Move.SWIM), "walked, never swum: %s" % [states])
	assert_eq(shell.session.terrain.terrain_at(CreatureNav.cell_of(body.global_position)), T.STEEL_DECK, "still on the deck")
	var recipe := GameState.content.get_entry(&"recipes", &"small_fire") as RecipeData
	var edge_fire := shell.session.spawn_structure(recipe, IslandLayout.cell_center(edge)) as Fire
	var dry_fire := shell.session.spawn_structure(recipe, IslandLayout.cell_center(ring_cell(keeper, 2))) as Fire
	assert_not_null(edge_fire, "a fire on the deck's rim")
	assert_not_null(dry_fire, "and one in its middle")
	if edge_fire == null or dry_fire == null:
		return
	assert_true(edge_fire.lit and dry_fire.lit, "both burn on the steel")
	keeper.advance_bar(180.0 - keeper.bar_clock_s)
	assert_eq(keeper.bar_doused_count, 1, "the swell puts the rim's out")
	assert_true(dry_fire.lit, "the middle's burns on")


# la-boya "The steel deck": a fire may be lit on it, by the player's own hands (la-otra-mitad).
func test_solo_lights_a_fogatica_on_the_deck() -> void:
	var shell: GameShell = await _on_the_buoy()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(&"driftwood", 2)
	body.inventory.add(&"dry_grass", 1)
	var recipe := GameState.content.get_entry(&"recipes", &"small_fire") as RecipeData
	var keeper := TideKeeper.of(shell.session)
	var offered: bool = false
	for cell: Vector2i in keeper.rings:
		body.global_position = IslandLayout.cell_center(cell)
		if body.crafter.ground_recipe(body.position) == recipe:
			offered = true
			break
	assert_true(offered, "the hold is offered on the steel")
	var before: int = shell.session.get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP).size()
	assert_not_null(body.crafter.make_on_ground(body.position))
	assert_eq(shell.session.get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP).size(), before + 1)
	assert_eq(body.inventory.count_id(&"driftwood"), 0)


func test_the_deck_floods_in_three_steps_said_in_the_buoys_words() -> void:
	var shell: GameShell = await _on_the_buoy()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := TideKeeper.of(shell.session)
	assert_true(keeper.bar_floods, "the bar's last tide")
	assert_eq(keeper.deepest_ring, 3, "three rings")
	assert_same(keeper.variant, buoy, "the keeper knows the buoy")
	var edge: Vector2i = ring_cell(keeper, 1)
	var mast := _mast_sign(shell)
	var middle: Vector2i = CreatureNav.cell_of(mast.position) if mast != null else ring_cell(keeper, 3)
	var hud := shell.hud
	keeper.advance_bar(180.0 - keeper.bar_clock_s)
	assert_eq(keeper.bar_step, 1, "the first step at three minutes")
	assert_eq(shell.session.terrain.terrain_at(edge), T.SHALLOWS, "the swell over the rim")
	assert_eq(shell.session.terrain.terrain_at(middle), T.STEEL_DECK, "the mast's ground dry")
	assert_eq(shell.island.built.terrain.terrain_at(edge), T.STEEL_DECK, "the built layout is never changed")
	hud.flood_watch.step()
	hud.refresh()
	assert_eq(hud.flood_watch.last_line, buoy.flood_lines_es[0], "the lone player says the buoy's first step")
	assert_eq(hud.weather_label.text, "Marejada en la orilla 3:00", "the weather window shows it, and how long the deck has left")
	keeper.advance_bar(270.0 - keeper.bar_clock_s)
	assert_eq(keeper.bar_step, 2)
	assert_eq(shell.session.terrain.terrain_at(middle), T.STEEL_DECK, "the mast's ground until the last step")
	hud.flood_watch.step()
	hud.refresh()
	assert_eq(hud.flood_watch.last_line, buoy.flood_lines_es[1])
	assert_eq(hud.weather_label.text, "Queda el mástil 1:30")
	keeper.advance_bar(360.0 - keeper.bar_clock_s)
	assert_eq(keeper.bar_step, 3, "the last step at six minutes")
	for cell: Vector2i in keeper.rings:
		if shell.session.terrain.terrain_at(cell) != T.SHALLOWS:
			fail_test("%s is still deck after the last step" % cell)
			break
	hud.flood_watch.step()
	hud.refresh()
	assert_eq(hud.flood_watch.last_line, buoy.flood_lines_es[2])
	assert_eq(hud.weather_label.text, "Boya tapada")


func test_at_the_last_step_a_loose_raft_leaves_with_the_lone_player() -> void:
	var shell: GameShell = await _on_the_buoy()
	assert_not_null(shell)
	if shell == null:
		return
	shell.island.beach_raft(30.0)
	var keeper := TideKeeper.of(shell.session)
	var raft := shell.session.get_node_or_null(NodePath(SandbarIsland.RAFT_NAME)) as Raft
	var mast := _mast_sign(shell)
	assert_not_null(raft, "the raft tied alongside")
	if raft != null and mast != null:
		assert_ne(CreatureNav.cell_of(raft.work_point.global_position), CreatureNav.cell_of(mast.position), "its work point clear of the mast, so E works the raft")
	var routes := shell.session.get_node_or_null(^"Routes") as IslandRoutes
	var body := shell.session.body(1)
	body.global_position = IslandLayout.cell_center(ring_cell(keeper, 1))
	keeper.advance_bar(270.0 - keeper.bar_clock_s)
	assert_false(routes.has_left(1), "nothing leaves before the last step")
	keeper.advance_bar(360.0 - keeper.bar_clock_s)
	assert_true(routes.has_left(1), "the sea takes the buoy and the raft leaves with the lone player")
	assert_eq(routes.route_left_by(1), &"raft")
	shell.hud.flood_watch.step()
	assert_eq(shell.hud.flood_watch.last_line, buoy.flood_off_es, "aboard, there is nothing left to choose")
	assert_true(await wait_until(func() -> bool: return Crossing.ridden_by(shell.session, 1) != null, 5.0), "and the last crossing starts")
