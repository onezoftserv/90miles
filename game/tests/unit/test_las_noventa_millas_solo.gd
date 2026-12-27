extends GutTest
## las-noventa-millas with exactly 1 player, offline, through the game shell (island-generation "Final
## bar contents", "A POI's sign", "A landing with no raft"; weather-daynight "The last tide";
## escape-routes "The tide takes the bar"; ui-shell "Telling the last tide"; art-pass "The glow"): on a
## journey whose second and last stop is the final bar, the lone player lands on its sand with no raft
## and finds someone else's raft on the site; the tide's steps take the rings at their times and a
## paused tree holds it; a fire on the edge goes out; the player says each step, the weather window and
## the tide mark show it; the piling's board reads the notice; at the last step a loose raft leaves
## with the player wherever they stand, and with no raft nobody leaves; Key West glows on the north
## edge at night.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const T := DataEnums.Terrain
const CHAIN: StringName = &"final_sandbar"
## The bar (island 2 of the test's line) has the piling on this seed, and not on the other.
const RUN_SEED: int = 3
const BARE_SEED: int = 1
const LAND_S: float = 20.0
const FRAME_S: float = 1.0 / 60.0
var settings_path: String = UserTmp.path("test_las_noventa_millas_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(final_journey())


func after_each() -> void:
	get_tree().paused = false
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


## Whether `shell` stands on the final bar.
static func on_the_bar(shell: GameShell) -> bool:
	return shell.travel != null and shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN)


# A solo shell on the final bar, creatures off. Null when the travel did not land there.
func _on_the_bar(run_seed: int = RUN_SEED, crossed: Array[CrossingResult] = []) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return run_seed
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel._results = crossed
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return on_the_bar(shell), LAND_S)
	if not on_the_bar(shell):
		return null
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	return shell


static func tide_of(shell: GameShell) -> TideKeeper:
	return TideKeeper.of(shell.session)


static func routes_of(shell: GameShell) -> IslandRoutes:
	return shell.session.get_node_or_null(^"Routes") as IslandRoutes


# A sand cell of ring `ring` on the bar.
static func ring_cell(keeper: TideKeeper, ring: int) -> Vector2i:
	for cell: Vector2i in keeper.rings:
		if keeper.rings[cell] == ring:
			return cell
	return Vector2i(-1, -1)


# The deepest sand: a cell of the bar's last ring.
static func middle_of(keeper: TideKeeper) -> Vector2i:
	return ring_cell(keeper, keeper.deepest_ring)


func test_a_lone_player_lands_on_the_sand_and_finds_someone_elses_raft() -> void:
	var shell: GameShell = await _on_the_bar()
	assert_not_null(shell, "the lone player lands on the final bar")
	if shell == null:
		return
	var built: IslandLayout = shell.island.built
	var body := shell.session.body(1)
	assert_eq(built.terrain.terrain_at(CreatureNav.cell_of(body.global_position)), T.BEACH, "ashore on the sand")
	var sticks: int = 0
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == &"driftwood":
			sticks += item.count
	assert_eq(sticks, 6, "the wrack line's six sticks")
	var keeper := tide_of(shell)
	assert_not_null(keeper)
	if keeper == null:
		return
	assert_true(keeper.bar_floods, "the bar's tide is the last tide")
	assert_eq(keeper.bar_step, 0, "and it has not risen yet")
	assert_true(keeper.band.is_empty() and keeper.chamber.is_empty(), "no day tide, no chamber")
	# The landing came with no raft: the site holds the bar's kit, all a lone player's raft needs.
	var site := shell.session.get_node_or_null(NodePath(SandbarIsland.RAFT_SITE_NAME)) as BuildSite
	assert_not_null(site, "the raft's site")
	if site != null:
		assert_eq(site.deposited, site.recipe.inputs, "someone else's raft: only the work is left")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


# la-soga-del-banco: the bar has no rope, so the salvage alone could never be finished.
func test_a_raft_the_landing_takes_apart_can_still_be_built_again() -> void:
	var worn := CrossingResult.new()
	worn.route_id = &"raft"
	worn.integrity = 20.0
	worn.launched = 50.0
	worn.maximum = 100.0
	worn.riders[1] = {"health": 90.0, "energy": 60.0, "aboard": true, "dead": false}
	var shell := await _on_the_bar(RUN_SEED, [worn] as Array[CrossingResult])
	assert_not_null(shell)
	if shell == null:
		return
	assert_null(shell.session.get_node_or_null(^"Raft"), "worn through: no raft is beached")
	var site := shell.session.get_node_or_null(^"RaftSite") as BuildSite
	assert_not_null(site)
	if site == null:
		return
	assert_true(site.missing_items().is_empty(), "nothing is missing: only the work is left")
	assert_eq(site.deposited, site.recipe.inputs, "and nothing past what the raft asks")
	assert_eq(site.progress(), 0.0)


# la-soga-que-quedaba: a raft under the refusal line can only be mended with a rope, and the bar has none.
func test_a_raft_that_lands_too_loose_to_launch_can_be_mended_on_the_bar() -> void:
	var worn := CrossingResult.new()
	worn.route_id = &"raft"
	worn.integrity = 30.0
	worn.launched = 100.0
	worn.maximum = 100.0
	worn.riders[1] = {"health": 90.0, "energy": 60.0, "aboard": true, "dead": false}
	var shell := await _on_the_bar(RUN_SEED, [worn] as Array[CrossingResult])
	assert_not_null(shell)
	if shell == null:
		return
	var raft := shell.session.get_node_or_null(^"Raft") as Raft
	assert_not_null(raft, "it came ashore standing")
	if raft == null:
		return
	assert_true(IslandRoutes.too_loose(raft.integrity), "and a launch would refuse it, at %f" % raft.integrity)
	var mend := GameState.content.get_entry(&"recipes", &"raft_mend") as RecipeData
	var lying: Dictionary[StringName, int] = _lying(shell)
	for id: StringName in mend.inputs:
		assert_gte(lying.get(id, 0), mend.inputs[id], "the bar holds the mend's %s" % id)
	assert_eq(lying.get(&"rope", 0), 1, "one rope and no more")
	assert_false(IslandRoutes.too_loose(raft.integrity + mend.integrity_delta), "one mend is enough to set out")


func test_a_raft_that_can_launch_finds_no_rope_on_the_bar() -> void:
	var sound := CrossingResult.new()
	sound.route_id = &"raft"
	sound.integrity = 90.0
	sound.launched = 100.0
	sound.maximum = 100.0
	sound.riders[1] = {"health": 90.0, "energy": 60.0, "aboard": true, "dead": false}
	var shell := await _on_the_bar(RUN_SEED, [sound] as Array[CrossingResult])
	assert_not_null(shell)
	if shell == null:
		return
	var raft := shell.session.get_node_or_null(^"Raft") as Raft
	assert_not_null(raft)
	if raft != null:
		assert_false(IslandRoutes.too_loose(raft.integrity))
	assert_eq(_lying(shell).get(&"rope", 0), 0, "whatever you didn't bring, you won't find here")


static func _lying(shell: GameShell) -> Dictionary[StringName, int]:
	var found: Dictionary[StringName, int] = {}
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion():
			found[item.item_id] = found.get(item.item_id, 0) + item.count
	return found


func test_the_steps_take_the_rings_at_their_times() -> void:
	var shell: GameShell = await _on_the_bar()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := tide_of(shell)
	var edge: Vector2i = ring_cell(keeper, 1)
	var middle: Vector2i = middle_of(keeper)
	assert_gte(keeper.deepest_ring, 2, "a ridge to keep")
	assert_eq(shell.session.terrain.terrain_at(edge), T.BEACH)
	var revision: int = keeper.live.revision
	keeper.advance_bar(179.0 - keeper.bar_clock_s)
	assert_eq(keeper.bar_step, 0, "nothing before three minutes")
	keeper.advance_bar(1.5)
	assert_eq(keeper.bar_step, 1, "the first step at three minutes")
	assert_eq(shell.session.terrain.terrain_at(edge), T.SHALLOWS, "the edge is under water: the ground the player reads")
	assert_eq(shell.island.built.terrain.terrain_at(edge), T.BEACH, "the built layout is never changed")
	assert_eq(shell.session.terrain.terrain_at(middle), T.BEACH, "the middle stays dry")
	assert_gt(keeper.live.revision, revision, "the ground's art draws again")
	keeper.advance_bar(270.0 - keeper.bar_clock_s)
	assert_eq(keeper.bar_step, 2)
	assert_eq(shell.session.terrain.terrain_at(middle), T.BEACH, "the middle stays dry until the last step")
	var routes := routes_of(shell)
	keeper.advance_bar(360.0 - keeper.bar_clock_s)
	assert_eq(keeper.bar_step, 3, "the last step at six minutes")
	for cell: Vector2i in keeper.rings:
		if shell.session.terrain.terrain_at(cell) != T.SHALLOWS:
			fail_test("%s is still sand after the last step" % cell)
			break
	assert_false(routes.has_left(1), "with no raft standing nobody leaves")
	var body := shell.session.body(1)
	body.global_position = IslandLayout.cell_center(middle)
	for i: int in 3:
		body.intent = MoveIntent.new()
		body.advance(FRAME_S)
	assert_eq(body.movement_state, MovementStep.Move.SWIM, "the lone player swims where the bar was")


func test_the_tide_runs_on_the_physics_clock_and_a_paused_tree_holds_it() -> void:
	var shell: GameShell = await _on_the_bar()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := tide_of(shell)
	var before: float = keeper.bar_clock_s
	await wait_physics_frames(10)
	assert_gt(keeper.bar_clock_s, before, "the clock runs in the physics step")
	# (Nothing is awaited while paused: the test's own timers would stop too.)
	get_tree().paused = true
	assert_false(keeper.can_process(), "the solo pause stops the tide's physics step, so it holds the tide")
	get_tree().paused = false
	assert_true(keeper.can_process(), "and it runs again once the pause ends")


func test_a_fire_on_the_edge_goes_out_with_the_first_step() -> void:
	var shell: GameShell = await _on_the_bar()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := tide_of(shell)
	var recipe := GameState.content.get_entry(&"recipes", &"small_fire") as RecipeData
	var edge_fire := shell.session.spawn_structure(recipe, IslandLayout.cell_center(ring_cell(keeper, 1))) as Fire
	var dry_fire := shell.session.spawn_structure(recipe, IslandLayout.cell_center(middle_of(keeper))) as Fire
	assert_not_null(edge_fire)
	assert_not_null(dry_fire)
	if edge_fire == null or dry_fire == null:
		return
	assert_true(edge_fire.lit and dry_fire.lit, "both burn")
	keeper.advance_bar(180.0 - keeper.bar_clock_s)
	assert_eq(keeper.bar_doused_count, 1, "the flood puts one fire out")
	assert_true(not is_instance_valid(edge_fire) or edge_fire.is_queued_for_deletion() or not edge_fire.lit, "the one on the edge")
	assert_true(dry_fire.lit, "the one on the ridge burns on")


func test_the_player_says_each_step_and_the_hud_shows_it() -> void:
	var shell: GameShell = await _on_the_bar()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := tide_of(shell)
	var hud := shell.hud
	hud.refresh()
	var mark := hud.get_node_or_null(NodePath(TideMark.NAME)) as TideMark
	assert_not_null(mark, "the tide mark")
	if mark == null:
		return
	assert_true(mark.flooding, "it shows the last tide")
	assert_eq(mark.pips_lit, 3, "three steps to come")
	assert_false(mark.warning)
	keeper.advance_bar(150.0 - keeper.bar_clock_s)
	hud.refresh()
	assert_true(mark.warning, "orange in the warning before a step")
	keeper.advance_bar(180.0 - keeper.bar_clock_s)
	hud.flood_watch.step()
	hud.refresh()
	assert_eq(hud.flood_watch.last_line, "Sube la marea. El banco se 'tá achicando por la orilla.", "the lone player says the first step")
	assert_eq(hud.weather_label.text, "Sube la marea 3:00", "the weather window shows it, and how long the sand has left")
	assert_eq(mark.pips_lit, 2)
	assert_false(mark.warning, "out of the warning once the step came")
	assert_eq(hud.norte_watch.hint(), "", "the norte keeps quiet on the bar")
	keeper.advance_bar(270.0 - keeper.bar_clock_s)
	hud.flood_watch.step()
	hud.refresh()
	assert_eq(hud.weather_label.text, "Queda el lomo 1:30")
	assert_eq(mark.pips_lit, 1)


# por-encima-de-lo-dicho: a raft that left the bar at its first step meets the second one out at sea.
func test_a_step_on_a_bar_already_left_is_no_news() -> void:
	var shell: GameShell = await _on_the_bar()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := tide_of(shell)
	var watch: FloodWatch = shell.hud.flood_watch
	watch.set_process(false)
	keeper.advance_bar(180.0 - keeper.bar_clock_s)
	watch.step()
	var first: String = watch.last_line
	assert_ne(first, "", "the first step is told ashore")
	shell.island.beach_raft(100.0)
	shell.session.body(1).global_position = IslandLayout.cell_center(shell.island.built.raft_site)
	assert_true(shell.session.start_route_for(1, &"raft"), "off by the raft")
	watch.step()
	keeper.advance_bar(270.0 - keeper.bar_clock_s)
	watch.step()
	assert_eq(keeper.bar_step, 2, "the sand goes on shrinking")
	assert_eq(watch.last_line, first, "and nobody at sea talks about it")


func test_the_pilings_board_reads_the_notice() -> void:
	var shell: GameShell = await _on_the_bar()
	assert_not_null(shell)
	if shell == null:
		return
	var built: IslandLayout = shell.island.built
	assert_eq(built.signs.size(), 1, "the piling stands on this seed, with its board")
	if built.signs.size() != 1:
		return
	var board := shell.session.get_node_or_null(NodePath(SandbarIsland.SIGN_NAME % 0)) as IslandSign
	assert_not_null(board, "the board is a sign in the session")
	if board == null:
		return
	var at: Vector2i = CreatureNav.cell_of(board.position)
	assert_eq(at, built.signs[0]["cell"], "on the piling")
	assert_eq(shell.session.terrain.terrain_at(at), T.SHALLOWS, "out in the flats")
	assert_string_starts_with(board.line_es, "AVISO OFICIAL. Oficina de Asuntos de Orilla")
	assert_eq(board.look, &"pilote")


func test_a_bar_without_the_piling_has_no_board() -> void:
	var shell: GameShell = await _on_the_bar(BARE_SEED)
	assert_not_null(shell)
	if shell == null:
		return
	assert_eq(shell.island.built.signs.size(), 0, "no piling on this seed, so no board")


func test_at_the_last_step_a_loose_raft_leaves_with_the_player_wherever_they_are() -> void:
	var shell: GameShell = await _on_the_bar()
	assert_not_null(shell)
	if shell == null:
		return
	shell.island.beach_raft(30.0)
	var keeper := tide_of(shell)
	var routes := routes_of(shell)
	var body := shell.session.body(1)
	# Far from the raft, swimming on the flats past the sand.
	var raft_cell: Vector2i = shell.island.built.raft_site
	var far := Vector2i(-1, -1)
	for cell: Vector2i in keeper.rings:
		if far.x < 0 or maxi(absi(cell.x - raft_cell.x), absi(cell.y - raft_cell.y)) > maxi(absi(far.x - raft_cell.x), absi(far.y - raft_cell.y)):
			far = cell
	body.global_position = IslandLayout.cell_center(far)
	keeper.advance_bar(270.0 - keeper.bar_clock_s)
	assert_false(routes.has_left(1), "nothing leaves before the last step")
	keeper.advance_bar(360.0 - keeper.bar_clock_s)
	assert_true(routes.has_left(1), "the tide takes the bar and the raft leaves with the lone player")
	assert_eq(routes.route_left_by(1), &"raft", "on the raft, the calm day's route")
	shell.hud.flood_watch.step()
	assert_eq(shell.hud.flood_watch.last_line, "El banco cerró. La balsa salió flotando y yo arriba: ¡a remar!", "and they say what carried them off")
	assert_almost_eq(routes.departure_integrity[&"raft"], 30.0, 0.01, "a loose raft that leaves under the tide is a loose raft at sea")
	assert_true(await wait_until(func() -> bool: return Crossing.ridden_by(shell.session, 1) != null, 5.0), "and the last crossing starts")


func test_key_west_glows_on_the_north_edge_at_night() -> void:
	var shell: GameShell = await _on_the_bar()
	assert_not_null(shell)
	if shell == null:
		return
	var glow := shell.tint.get_node_or_null(^"KeyWestGlow") as KeyWestGlow
	assert_not_null(glow, "the glow's layer")
	if glow == null:
		return
	WeatherManager.sky.start_at(DayClock.MIDDAY_START_S)
	assert_eq(glow.target_strength(), 0.0, "none by day")
	WeatherManager.sky.start_at(DayClock.DUSK_START_S + 10.0)
	assert_between(glow.target_strength(), 0.1, 0.4, "faint at dusk")
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 30.0)
	assert_eq(WeatherManager.sky.clock.phase(), DataEnums.DayPhase.NIGHT)
	assert_gt(glow.target_strength(), 0.4, "strong at night on the bar")
	for i: int in 60:
		glow._process(0.1)
	assert_gt(glow.strength, 0.0, "it fades in")
	glow.family_source = func() -> int: return DataEnums.ChainFamily.REEF
	assert_eq(glow.target_strength(), 0.0, "never on another island")
