extends GutTest
## las-gaviotas with exactly 1 player, offline, through the game shell (creatures-ai "Gulls in the
## lighthouse garden"). On a journey whose second stop is the lighthouse key, the lone player lands
## with the island's creatures on and finds a pair of gulls nesting by the old garden. By day a gull
## takes a mango lying in the garden and is home again 30 s after the theft; at night the fruit lies
## safe; a shoo sends a gull off, and it takes nothing while it is away. The run bot eats out of their
## sight, and on the sandbar it leaves the nest-palm gulls to the palms' own rule.
## The gulls are stepped by hand from landing (their own ticks off), so a minute of theirs takes no
## time and nothing else on the island moves meanwhile.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FARO := preload("res://tests/unit/test_el_faro_solo.gd")
const CHAIN: StringName = &"lighthouse_caridad"
const GARDEN: StringName = &"old_garden"
const GULL: StringName = &"seagull"
const MANGO: StringName = &"mango"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const STEP_S: float = 0.1
const TILE: float = 16.0
const T := DataEnums.Terrain
const PHASE := DataEnums.DayPhase
var settings_path: String = UserTmp.path("test_las_gaviotas_solo_settings.cfg")


func before_all() -> void:
	ChainVariants.pin(CHAIN, &"")


func after_all() -> void:
	ChainVariants.unpin_all()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(FARO._faro_journey())


func after_each() -> void:
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the sandbar, the island's creatures on.
func _solo_shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = true
	return shell


# `shell` crosses to the lighthouse key at night (the gulls land perched); true once it stands there
# with its gulls. From then on the gulls are stepped by hand.
func _cross(shell: GameShell) -> bool:
	assert_eq(shell.travel.next_id(), CHAIN)
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	shell.travel.travel(shell.travel.next_id())
	var landed := func() -> bool:
		return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) \
			and shell.island.layout.id == StringName("%s_2" % CHAIN) and _spawner(shell) != null and _gulls(shell).size() >= 2
	await wait_until(landed, LAND_S)
	if not landed.call():
		return false
	shell.session.body(1).player_input.enabled = false
	var gulls := _gulls(shell)
	_spawner(shell).world.phase = PHASE.NIGHT
	for gull: Creature in gulls:
		gull.set_physics_process(false)
	_step(gulls, 1.0)
	return true


func _on_the_lighthouse() -> GameShell:
	var shell := _solo_shell()
	var crossed: bool = await _cross(shell)
	return shell if crossed else null


func _spawner(shell: GameShell) -> CreatureSpawner:
	return shell.session.get_node_or_null(NodePath(String(SandbarIsland.CREATURES_NAME))) as CreatureSpawner


func _gulls(shell: GameShell) -> Array[Creature]:
	var spawner := _spawner(shell)
	return spawner.creatures(GULL) if spawner != null else ([] as Array[Creature])


func _garden_px(shell: GameShell) -> Vector2:
	return IslandLayout.cell_center(shell.island.built.poi_cells[GARDEN])


# The food lying within `tiles` of `at`.
func _food_near(shell: GameShell, at: Vector2, tiles: float) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for item: WorldItem in _spawner(shell).world.food_pickups():
		if item.global_position.distance_to(at) <= tiles * TILE:
			found.append(item)
	return found


# Leaves one mango of the garden's lying, and nothing else to eat within the gulls' reach; returns it.
func _one_mango(shell: GameShell) -> WorldItem:
	var kept: WorldItem = null
	for item: WorldItem in _food_near(shell, _garden_px(shell), 20.0):
		if kept == null and item.item_id == MANGO and item.global_position.distance_to(_garden_px(shell)) <= 3.0 * TILE:
			kept = item
			continue
		item.queue_free()
	return kept


# Puts the player on the land cell farthest from the garden, out of every gull's sight.
func _far_off(shell: GameShell) -> PlayerBody:
	var body := shell.session.body(1)
	var built: IslandLayout = shell.island.built
	var garden: Vector2i = built.poi_cells[GARDEN]
	var best := Vector2i(-1, -1)
	var best_d: int = -1
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			if not IslandLayout.WALKABLE.has(built.terrain.terrain_at(cell)) or TerrainQuery.is_water(built.terrain.terrain_at(cell)):
				continue
			var d: int = maxi(absi(cell.x - garden.x), absi(cell.y - garden.y))
			if d > best_d:
				best_d = d
				best = cell
	body.global_position = IslandLayout.cell_center(best)
	return body


func _step(gulls: Array[Creature], seconds: float, each: Callable = Callable()) -> void:
	var t: float = 0.0
	while t < seconds - 0.0001:
		for gull: Creature in gulls:
			gull.advance(STEP_S)
		t += STEP_S
		if each.is_valid():
			each.call(t)


func test_the_pair_nests_by_the_garden() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	assert_not_null(shell, "the lone player lands on the lighthouse key with its gulls")
	if shell == null:
		return
	var built: IslandLayout = shell.island.built
	var garden: Vector2i = built.poi_cells[GARDEN]
	var gulls := _gulls(shell)
	assert_eq(gulls.size(), 2, "a pair, and no other gull on the key")
	for gull: Creature in gulls:
		var cell: Vector2i = CreatureNav.cell_of(gull.nest)
		assert_lte(maxi(absi(cell.x - garden.x), absi(cell.y - garden.y)), 3, "nesting within 3 tiles of the garden")
		assert_true([T.SCRUB, T.BEACH, T.DUNE, T.ROCK].has(built.terrain.terrain_at(cell)), "on scrub, beach, dune or rock")
		assert_eq(gull.state_name(), &"PERCH", "perched at night")
		assert_true(gull.brain is SwoopSteal, "the seagull's own ways")
	assert_gt(gulls[0].nest.distance_to(gulls[1].nest), TILE * 1.5, "apart")
	var mangoes: int = 0
	for item: WorldItem in _food_near(shell, _garden_px(shell), 3.0):
		if item.item_id == MANGO:
			mangoes += item.count
	assert_eq(mangoes, 2, "the garden's two mangoes lie there, untouched at night")


func test_by_day_a_gull_takes_a_mango_and_is_home_30_s_after() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	assert_not_null(shell)
	if shell == null:
		return
	var gulls := _gulls(shell)
	var mango := _one_mango(shell)
	assert_not_null(mango, "a mango lies in the garden")
	if mango == null:
		return
	_far_off(shell)
	_spawner(shell).world.phase = PHASE.DAY
	var thief: Array[Creature] = []
	var stolen_at: Array[float] = [-1.0]
	var home_at: Array[float] = [-1.0]
	_step(gulls, 45.0, func(t: float) -> void:
		if thief.is_empty():
			for gull: Creature in gulls:
				if gull.carried.get(MANGO, 0) > 0:
					thief.append(gull)
					stolen_at[0] = t
		elif home_at[0] < 0.0 and thief[0].state_name() == &"PERCH":
			home_at[0] = t)
	assert_eq(thief.size(), 1, "a gull took the mango")
	if thief.is_empty():
		return
	assert_lte(stolen_at[0], 10.0, "within 10 s of the sun coming up on it")
	assert_eq(mango.count, 0, "it is gone from the garden")
	assert_almost_eq(home_at[0] - stolen_at[0], 30.0, 0.5, "and the gull is home again 30 s after the theft")
	assert_eq(thief[0].position, thief[0].nest, "on its nest")
	assert_true(thief[0].carried.is_empty(), "having eaten it")


func test_at_night_the_fruit_lies_safe() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	assert_not_null(shell)
	if shell == null:
		return
	var gulls := _gulls(shell)
	var mango := _one_mango(shell)
	assert_not_null(mango)
	if mango == null:
		return
	_far_off(shell)
	_step(gulls, 30.0)
	assert_eq(mango.count, 1, "the mango still lies there")
	for gull: Creature in gulls:
		assert_eq(gull.state_name(), &"PERCH", "both perched")
		assert_true(gull.carried.is_empty())


func test_a_shoo_sends_a_gull_off_and_it_takes_nothing_while_away() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	assert_not_null(shell)
	if shell == null:
		return
	var gulls := _gulls(shell)
	var mango := _one_mango(shell)
	assert_not_null(mango)
	if mango == null:
		return
	var body := shell.session.body(1)
	var shooed: Creature = gulls[0]
	body.global_position = shooed.position + Vector2(TILE, 0.0)
	# Only the shooed gull is stepped, so the mango waits on it.
	_spawner(shell).world.phase = PHASE.DAY
	assert_true(shooed.shoo(body), "a shoo from a tile away")
	assert_eq(shooed.state_name(), &"FLEE")
	_far_off(shell)
	var took: Array[int] = [0]
	_step([shooed] as Array[Creature], 25.0, func(_t: float) -> void:
		took[0] = maxi(took[0], shooed.carried.size())
		assert_ne(shooed.state_name(), &"SWOOP", "it does not come back for the mango"))
	assert_eq(took[0], 0, "it took nothing while away")
	assert_eq(mango.count, 1, "the mango still lies there")
	_step([shooed] as Array[Creature], 15.0)
	assert_eq(mango.count, 0, "once the 30 s are up it is back for it")


func test_the_run_bot_eats_out_of_the_garden_gulls_sight() -> void:
	var shell := _solo_shell()
	var sandbar_gulls := func() -> bool: return _spawner(shell) != null and not _gulls(shell).is_empty()
	await wait_until(sandbar_gulls, LAND_S)
	assert_true(sandbar_gulls.call(), "the sandbar's gulls are out at its nest palms")
	var bot := RunBot.new()
	bot.shell = shell
	bot.session = shell.session
	bot.policy = RunBot.Policy.ATTENTIVE
	bot._built = shell.island.built
	bot._entered_id = shell.island.get_instance_id()
	assert_eq(bot._posted_gull_nests(), [] as Array[Vector2], "a nest palm's gulls are left to the palm's rule")
	var crossed: bool = await _cross(shell)
	assert_true(crossed, "on to the lighthouse key")
	if not crossed:
		return
	bot._built = shell.island.built
	bot._entered_id = shell.island.get_instance_id()
	var nests: Array[Vector2] = bot._posted_gull_nests()
	assert_eq(nests.size(), 2, "the garden's pair counts")
	for gull: Creature in _gulls(shell):
		assert_true(nests.has(gull.nest))
	assert_false(bot._gull_safe(_garden_px(shell)), "no eating in the garden")
	assert_true(bot._gull_safe(_far_off(shell).global_position), "the far end of the key is safe")
