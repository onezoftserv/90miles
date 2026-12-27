extends GutTest
## los-yates with exactly 1 player, offline, through the game shell (island-generation "The yacht
## graveyard", "Three yachts of six"; creatures-ai "El Tigre circles the yachts"). On a line of the
## sandbar and a shipwreck reef pinned to the yachts: the lone player says the graveyard's line and the
## map names it; walking to the shore off the flat they read how a yacht is opened and what one holds;
## three real dives open three yachts, their goods in hand, and the sand takes the rest; El Tigre swims
## round the yachts and strikes nobody ashore. Nothing needs a teammate.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MAP_PAGE_SCENE: PackedScene = preload("res://scenes/shell/map_page.tscn")
const CHAIN: StringName = &"wreck_freighter"
const YATES: StringName = &"yates"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const STEP_S: float = 0.1
## El Tigre's own rule puts her on island 5 alone.
const TIGER_ISLAND: int = 5

var settings_path: String = UserTmp.path("test_los_yates_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(wreck_journey())
	ChainVariants.pin(CHAIN, YATES)


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


## A journey of the sandbar and the shipwreck reef.
static func wreck_journey() -> JourneyData:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 70])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	return journey


static func among_the_yachts(shell: GameShell) -> bool:
	return shell.travel != null and shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN)


func _among_the_yachts() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return among_the_yachts(shell), LAND_S)
	if not among_the_yachts(shell):
		return null
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	return shell


# The lone player swims at `at` holding crouch (a dive) for `seconds`, stepped with the keeper as the
# host's frames would, then a step back at the surface.
static func dive(body: PlayerBody, keeper: SunkenVaults, at: Vector2, seconds: float) -> void:
	var bodies: Array[PlayerBody] = [body]
	body.global_position = at
	body.velocity = Vector2.ZERO
	body.meters.energy = 100.0
	body.intent = MoveIntent.create(Vector2.ZERO, false, true)
	for i: int in roundi(seconds / STEP_S):
		body.advance(STEP_S)
		keeper.watch(bodies, STEP_S)
	body.intent = MoveIntent.create()
	body.advance(STEP_S)
	keeper.watch(bodies, STEP_S)


# The land cell nearest `to`.
static func _shore_by(built: IslandLayout, to: Vector2i) -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_d: int = 1 << 30
	for cell: Vector2i in built.terrain.cells:
		if TerrainQuery.is_water(built.terrain.cells[cell]):
			continue
		var d: int = (cell - to).length_squared()
		if d < best_d:
			best = cell
			best_d = d
	return best


func test_the_lone_player_hears_of_the_yachts_and_reads_one_from_the_shore() -> void:
	var shell: GameShell = await _among_the_yachts()
	assert_not_null(shell, "the lone player lands among the yachts")
	if shell == null:
		return
	assert_eq(ChainVariants.variant_id(shell.island.layout), YATES)
	var watch: VariantWatch = shell.hud.variant_watch
	watch.step(VariantWatch.DELAY_S + 0.1)
	assert_eq(watch.told, [YATES] as Array[StringName], "told once")
	MapKeeper.of(shell.session).step()
	var page := MAP_PAGE_SCENE.instantiate() as MapPage
	add_child_autofree(page)
	page.bind(shell.session)
	assert_true(page.where_line().begins_with("El cementerio de yates · "), page.where_line())
	var keeper := SunkenVaults.of(shell.session)
	assert_not_null(keeper, "the yachts are kept")
	if keeper == null:
		return
	keeper.set_physics_process(false)
	keeper.step(10.0)
	assert_eq(keeper.told, [] as Array[StringName], "nothing to read at the landing")
	# The yacht nearest the land, from the nearest dry ground.
	var body := shell.session.body(1)
	var nearest: int = 0
	var near_d: float = INF
	for k: int in keeper.ids.size():
		var d: float = keeper.spot(k).distance_to(IslandLayout.cell_center(_shore_by(shell.island.built, keeper.cells[k])))
		if d < near_d:
			near_d = d
			nearest = k
	body.global_position = IslandLayout.cell_center(_shore_by(shell.island.built, keeper.cells[nearest]))
	keeper.step(10.0)
	assert_eq(keeper.told, [SunkenVaults.HOW_LINE] as Array[StringName], "first, how it is done")
	assert_string_contains(keeper.last_line, "zambullirte")
	keeper.step(1.0)
	assert_eq(keeper.told.size(), 1, "one note at a time")
	keeper.step(SunkenVaults.NOTE_GAP_S)
	assert_eq(keeper.told.size(), 1, "and that one has three sentences to read")
	keeper.step(SunkenVaults.HOW_GAP_S)
	assert_eq(keeper.told.size(), 2, "then what the nearest holds, read from the shore")
	assert_eq(keeper.told[1], keeper.ids[nearest])


func test_three_dives_alone_open_three_and_the_sand_takes_the_rest() -> void:
	var shell: GameShell = await _among_the_yachts()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := SunkenVaults.of(shell.session)
	assert_not_null(keeper)
	if keeper == null:
		return
	keeper.set_physics_process(false)
	var body := shell.session.body(1)
	var picks: Array[StringName] = [&"yate_taller", &"yate_cocina", &"yate_tabla"]
	for id: StringName in picks:
		dive(body, keeper, keeper.spot(keeper.ids.find(id)), 3.5)
		assert_eq(keeper.states[keeper.ids.find(id)], SunkenVaults.State.OPENED, "%s opened" % id)
	assert_eq(keeper.left(), 0)
	assert_string_contains(keeper.last_line, "tapó los otros yates")
	assert_eq(keeper.states.count(SunkenVaults.State.BURIED), 3)
	await wait_process_frames(2)
	var got: Dictionary[StringName, int] = {}
	for id: StringName in [&"nails", &"resin", &"pliers", &"canned_food", &"tabla_surf"]:
		got[id] = body.inventory.count_id(id)
		for node: Node in shell.session.pickups.get_children():
			var item := node as WorldItem
			if item != null and item.item_id == id and item.position.distance_to(body.position) < 40.0 * CreatureNav.TILE and TerrainQuery.is_water(shell.session.terrain.terrain_at(CreatureNav.cell_of(item.position))):
				got[id] += item.count
	assert_gte(got[&"nails"], 8)
	assert_gte(got[&"canned_food"], 3)
	assert_eq(got[&"tabla_surf"], 1, "the surfboard, in hand or afloat beside")
	for look: Node in keeper.get_children():
		(look as SunkenVaultLook).refresh()
	assert_eq((keeper.get_node(NodePath(SunkenVaults.LOOK_PREFIX + "yate_velas")) as SunkenVaultLook).frame, 12, "drawn under the sand")


func test_the_lone_player_over_a_shut_hatch_is_told_how_and_when_they_come_up_too_soon() -> void:
	var shell: GameShell = await _among_the_yachts()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := SunkenVaults.of(shell.session)
	keeper.set_physics_process(false)
	var lines: DiveWatch = shell.hud.dive_watch
	lines.set_process(false)
	var body := shell.session.body(1)
	body.global_position = keeper.spot(0)
	body.intent = MoveIntent.create()
	body.advance(STEP_S)
	lines.guide(STEP_S)
	assert_eq(lines.last_line, "Aquí abajo hay algo. Mantén [Ctrl] y aguanta abajo.")
	body.intent = MoveIntent.create(Vector2.ZERO, false, true)
	body.advance(STEP_S)
	lines.guide(STEP_S)
	dive(body, keeper, keeper.spot(0), 0.5)
	lines.guide(STEP_S)
	assert_eq(keeper.opened_count(), 0)
	assert_eq(lines.last_line, "Subiste antes de tiempo. Mantén [Ctrl] hasta que ceda.")
	# The hatch gives: neither line again over the next one, for they know how now.
	dive(body, keeper, keeper.spot(0), 3.5)
	assert_eq(keeper.opened_count(), 1)
	lines.last_line = ""
	body.global_position = keeper.spot(1)
	body.advance(STEP_S)
	lines.guide(DiveWatch.HOW_AGAIN_S + STEP_S)
	assert_eq(lines.last_line, "")


func test_el_tigre_circles_the_yachts() -> void:
	ChainVariants.pin(CHAIN, YATES)
	var chain := GameState.content.get_entry(&"chains", CHAIN) as ChainData
	var island: GeneratedIsland = IslandSource.reef_island(chain, TIGER_ISLAND, RUN_SEED, GameState.content)
	var session := (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var spawner := CreatureSpawner.new()
	session.add_child(spawner)
	spawner.journey_index = TIGER_ISLAND
	spawner.setup(session, island.layout, GameState.content)
	spawner.spawn_permanent()
	var keeper := SunkenVaults.furnish(session, island.built, spawner)
	keeper.set_physics_process(false)
	await wait_process_frames(2)
	assert_not_null(keeper.guard, "El Tigre is on the island and posted")
	if keeper.guard == null:
		return
	var tiger: Creature = keeper.guard
	tiger.set_physics_process(false)
	assert_eq(tiger.data.id, &"el_tigre")
	assert_eq(tiger.beat.size(), 6, "the six yachts are her beat")
	for k: int in keeper.ids.size():
		assert_true(tiger.beat.has(keeper.spot(k)), "%s is on it" % keeper.ids[k])
	# The lone player stands at the landing: nobody swims.
	session.body(1).global_position = IslandLayout.cell_center(island.built.coop_spawns[0])
	session.body(1).set_physics_process(false)
	tiger.position = keeper.spot(0)
	var near: Dictionary[int, bool] = {}
	var farthest: float = 0.0
	for i: int in 1200:
		tiger.advance(STEP_S)
		var nearest: float = INF
		for k: int in keeper.ids.size():
			var d: float = tiger.position.distance_to(keeper.spot(k)) / CreatureNav.TILE
			nearest = minf(nearest, d)
			if d <= 1.5:
				near[k] = true
		farthest = maxf(farthest, nearest)
	assert_eq(near.size(), 6, "in two minutes she has swum over every yacht")
	assert_lte(farthest, 18.0, "and never left them")
