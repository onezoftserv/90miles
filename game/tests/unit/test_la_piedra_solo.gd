extends GutTest
## la-piedra with exactly 1 player, offline, through the game shell (island-generation "Rocky key
## contents", "The rain pools"; player-movement "Falling off a cliff"; art-pass "The stony beach";
## journey "The island 4 fork"): on a journey whose second stop is the rocky key, the lone player
## lands on the stony beach (sand underfoot, stones as drawn); walks the cliff tops unharmed and steps
## off them into deep water for 10 health, with one line on the notice row; takes the binoculars by
## the cairn and climbs it to see the next cay; drinks the pools' rain and sees a squall fill them
## again (a pool taken in part too); keeps out of the sun and the rain in the cave; and hears El Loco's
## news by his cave. On the shipped journey the post on island 3 turns to the rocky key and lands the
## lone player on island 4.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const T := DataEnums.Terrain
const CHAIN: StringName = &"rock_colony"
## Island 4 of the shipped journey deals the reef and the rocky key on this seed.
const RUN_SEED: int = 1
const LAND_S: float = 20.0
const FRAME_S: float = 1.0 / 60.0
var settings_path: String = UserTmp.path("test_la_piedra_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(_piedra_journey())
	# la-cantera: the standard rocky key (its bird colony), whatever variant the run seed draws.
	ChainVariants.pin(CHAIN, &"")


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The sandbar, the rocky key, then a reef: a line, so one crossing reaches the rock.
static func _piedra_journey() -> JourneyData:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN, &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 35, 50])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	return journey


# A solo shell on the rocky key, creatures off. Null when the travel did not land there.
func _on_the_rock() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	if shell.travel.history.current_id() != CHAIN:
		return null
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	return shell


# A cliff top with deep water east of it and cliff tops north and south of it; (-1, -1) if none.
static func _cliff_edge(built: IslandLayout) -> Vector2i:
	for y: int in range(2, built.size.y - 2):
		for x: int in range(1, built.size.x - 2):
			var cell := Vector2i(x, y)
			if built.terrain.terrain_at(cell) != T.CLIFF or built.terrain.terrain_at(cell + Vector2i(1, 0)) != T.DEEP or built.terrain.terrain_at(cell + Vector2i(2, 0)) != T.DEEP:
				continue
			if built.terrain.terrain_at(cell + Vector2i(0, -1)) == T.CLIFF and built.terrain.terrain_at(cell + Vector2i(0, 1)) == T.CLIFF:
				return cell
	return Vector2i(-1, -1)


func _walk(body: PlayerBody, direction: Vector2, seconds: float) -> void:
	for i: int in roundi(seconds / FRAME_S):
		body.intent = MoveIntent.create(direction, false, false, false)
		body.advance(FRAME_S)
	body.intent = MoveIntent.new()


# The pick-ups of `id` lying on the island now.
static func _lying(shell: GameShell, id: StringName) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == id and not item.is_queued_for_deletion():
			found.append(item)
	return found


func test_a_lone_player_lands_on_the_stony_beach() -> void:
	var shell: GameShell = await _on_the_rock()
	assert_not_null(shell, "the lone player lands on the rocky key")
	if shell == null:
		return
	var built: IslandLayout = shell.island.built
	var body := shell.session.body(1)
	var landing: Vector2i = CreatureNav.cell_of(body.global_position)
	assert_eq(built.terrain.terrain_at(landing), T.BEACH, "ashore on the beach, as on any island")
	var view := shell.island.get_node_or_null(^"Terrain") as TerrainView
	assert_not_null(view, "the island is drawn")
	if view != null:
		var plain := view.get_node(^"Plain") as TileMapLayer
		assert_ne(plain.get_cell_source_id(landing), -1, "the beach is drawn as stones (a plain terrain)")
	for id: StringName in [&"colonia_de_aves", &"cueva_de_la_radio", &"mojon", &"pocetas"]:
		assert_true(built.poi_cells.has(id), "%s stands" % id)
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_a_lone_player_walks_the_cliff_tops_and_falls_off_them() -> void:
	var shell: GameShell = await _on_the_rock()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var edge: Vector2i = _cliff_edge(shell.island.built)
	assert_ne(edge, Vector2i(-1, -1), "a cliff edge over deep water")
	if edge.x < 0:
		return
	body.global_position = IslandLayout.cell_center(edge)
	body.meters.energy = 100.0
	_walk(body, Vector2.UP, 0.2)
	_walk(body, Vector2.DOWN, 0.2)
	assert_eq(body.falls, 0, "along the cliff tops, no harm")
	assert_eq(body.meters.health, 100.0)
	var words := HudText.load_default()
	shell.hud.refresh()
	assert_ne(shell.hud.notice.shown_text(), words.line(&"cliff_fall", "es"))
	body.global_position = IslandLayout.cell_center(edge)
	_walk(body, Vector2.RIGHT, 0.5)
	assert_eq(body.falls, 1, "a step off the edge is a fall")
	assert_almost_eq(body.meters.health, 90.0, 0.001, "for 10 health")
	assert_eq(body.movement_state, MovementStep.Move.SWIM, "into the sea, swimming")
	assert_false(body.meters.dead, "a lone player lives through one")
	shell.hud.refresh()
	assert_eq(shell.hud.notice.shown_text(), words.line(&"cliff_fall", "es"), "one line on the notice row")
	_walk(body, Vector2.RIGHT, 0.5)
	shell.hud.refresh()
	assert_eq(body.falls, 1, "swimming on is no second fall")


func test_a_lone_player_takes_the_binoculars_and_climbs_the_cairn() -> void:
	var shell: GameShell = await _on_the_rock()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var cairn: Vector2i = shell.island.built.poi_cells[&"mojon"]
	var glasses: Array[WorldItem] = _lying(shell, &"binoculars")
	assert_eq(glasses.size(), 1, "one pair of binoculars on the key, the cairn's: the swim lays none of its own")
	if glasses.is_empty():
		return
	var at: Vector2i = CreatureNav.cell_of(glasses[0].global_position)
	assert_lte(maxi(absi(at.x - cairn.x), absi(at.y - cairn.y)), 1, "beside the cairn")
	body.global_position = glasses[0].global_position
	glasses[0].interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(&"binoculars"), 1, "taken alone")
	var lookout := shell.session.get_node_or_null("Lookout_mojon") as Lookout
	assert_not_null(lookout, "the cairn is climbable")
	if lookout == null:
		return
	assert_eq(lookout.position, IslandLayout.cell_center(cairn), "at the cairn's foot")
	body.global_position = lookout.global_position
	assert_eq(InteractPrompt.head_text(lookout, body, "E", HudText.load_default(), "es"), "[E] Subir a mirar")
	body.meters.energy = 50.0
	lookout.use(body)
	assert_almost_eq(body.meters.energy, 45.0, 0.01, "the climb costs 5 energy")
	var routes := shell.session.get_node("Routes") as IslandRoutes
	for route: RouteData in routes.offered:
		assert_true(routes.is_discovered(route.id), "%s is seen from the top" % route.id)
	assert_eq(shell.hud.rumbo_words.last_line, "Desde arriba se ve el próximo cayo: El cayo del arrecife.", "only the next cay from the cairn")


func test_a_lone_player_drinks_the_pools_and_a_squall_fills_them_again() -> void:
	var shell: GameShell = await _on_the_rock()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var pools: Array[WorldItem] = _lying(shell, &"rain_cup")
	assert_eq(pools.size(), 3, "three pools of rain")
	if pools.size() != 3:
		return
	for pool: WorldItem in pools:
		assert_eq(pool.count, 3, "three cups in each")
	body.global_position = pools[0].global_position
	pools[0].interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(&"rain_cup"), 3, "a whole pool taken")
	pools[1].count = 1
	await wait_process_frames(1)
	var slot: int = -1
	for k: int in body.inventory.slots.size():
		if body.inventory.slots[k].item_id == &"rain_cup":
			slot = k
	body.meters.thirst = 40.0
	assert_true(shell.session.use_for(1, slot, 0, 0), "the lone player drinks a cup")
	assert_almost_eq(body.meters.thirst, 65.0, 0.01, "25 thirst a cup")
	# Dawn is no rain: the pools wait for a squall.
	WeatherManager.phase_changed.emit(DataEnums.DayPhase.DAWN)
	await wait_process_frames(1)
	assert_eq(_lying(shell, &"rain_cup").size(), 2, "nothing comes back at dawn")
	WeatherManager.sky.weather.start_weather(&"squall")
	WeatherManager.sky.weather.start_weather(&"calm")
	await wait_process_frames(1)
	var after: Array[WorldItem] = _lying(shell, &"rain_cup")
	assert_eq(after.size(), 3, "after the squall the taken pool is full again")
	var cups: int = 0
	for pool: WorldItem in after:
		cups += pool.count
		assert_eq(pool.count, 3, "and the one taken in part is topped up")
	assert_eq(cups, 9)


func test_the_cave_keeps_off_the_sun_and_the_rain() -> void:
	var shell: GameShell = await _on_the_rock()
	assert_not_null(shell)
	if shell == null:
		return
	var cave: Vector2i = shell.island.built.poi_cells[&"cueva_de_la_radio"]
	var terrain: TerrainQuery = shell.session.terrain
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			var cell: Vector2i = cave + Vector2i(dx, dy)
			assert_true(terrain.is_shaded(cell), "the cave's shade at %s" % cell)
			assert_true(terrain.is_roofed(cell), "and its roof")
	var body := shell.session.body(1)
	body.global_position = IslandLayout.cell_center(cave + Vector2i(0, 1))
	var inside: MeterContext = body._meter_context()
	assert_true(inside.shaded, "the lone player rests in the shade")
	assert_false(inside.open_to_rain, "out of the rain")
	var rock := Vector2i(-1, -1)
	var built: IslandLayout = shell.island.built
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			if rock.x < 0 and built.terrain.terrain_at(cell) == T.ROCK and not terrain.is_shaded(cell):
				rock = cell
	body.global_position = IslandLayout.cell_center(rock)
	assert_false(body._meter_context().shaded, "the bare rock gives no shade")


func test_el_loco_tells_the_news_by_his_cave() -> void:
	var shell: GameShell = await _on_the_rock()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := NpcKeeper.of(shell.session)
	var loco := keeper.body_of(&"el_loco")
	assert_not_null(loco, "El Loco stands on the rocky key")
	if loco == null:
		return
	var cave: Vector2i = shell.island.built.poi_cells[&"cueva_de_la_radio"]
	var at: Vector2i = CreatureNav.cell_of(loco.global_position)
	assert_lte(maxi(absi(at.x - cave.x), absi(at.y - cave.y)), 3, "by his cave")
	assert_true(NpcPlacement.DRY.has(shell.island.built.terrain.terrain_at(at)), "on dry ground")
	var lone := shell.session.body(1)
	lone.global_position = loco.global_position + Vector2(8.0, 0.0)
	loco.interactable.use(lone)
	var heard: Array[StringName] = keeper.last_heard.duplicate()
	assert_eq(heard.slice(0, 3), [&"el_loco_greet_1", &"el_loco_greet_2", &"el_loco_greet_3"] as Array[StringName], "his greeting first")
	keeper.panel.close()
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


# The shipped journey: the post on island 3 turned to the rocky key lands a lone player on island 4.
func test_a_lone_player_turns_island_threes_post_to_the_rocky_key() -> void:
	Journey.use(null)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_index() == 2 and is_instance_valid(shell.island) and shell.island.layout.id == &"coast_cay_2", LAND_S)
	var third: StringName = shell.travel.next_id()
	shell.travel.travel(third)
	await wait_until(func() -> bool: return shell.travel.history.current_index() == 3 and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_3" % third), LAND_S)
	assert_eq(shell.travel.history.current_index(), 3, "on island 3")
	var offers: Array[StringName] = shell.travel.next_offers()
	assert_eq(offers, Journey.offers(4, RUN_SEED), "dealt from the run seed")
	assert_true(offers.has(CHAIN), "island 4 offers the rocky key on this seed")
	var post: RumboPost = RumboKeeper.of(shell.session).post()
	assert_not_null(post, "island 3's post stands")
	if post == null:
		return
	if shell.travel.heading_for(4) != CHAIN:
		post.use(shell.session.body(1))
	assert_eq(shell.travel.heading_for(4), CHAIN, "one turn of the post heads for the rock")
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_4" % CHAIN), LAND_S)
	assert_eq(shell.travel.history.current_id(), CHAIN, "the lone player lands on the rocky key")
	assert_eq(shell.travel.history.current_index(), 4)
	assert_eq(shell.island.layout.id, StringName("%s_4" % CHAIN))
	assert_eq(shell.travel.islands_reached, 4, "island 4 reached")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
