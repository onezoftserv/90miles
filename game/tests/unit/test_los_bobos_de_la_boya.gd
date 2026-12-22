extends GutTest
## los-bobos-de-la-boya (creatures-ai "Boobies on the buoy") with exactly 1 player, offline (no
## hosting, no port, no second peer): the posts row stands two boobies on the buoy's deck by the mast
## and none on the bar, moving no older post; through the real shell, the lone player who lands on the
## buoy gets their Ánimo once that day, however many birds they see, and a squall sends them off.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const LaBoya: GDScript = preload("res://tests/unit/test_la_boya_solo.gd")
const CHAIN: StringName = &"final_sandbar"
const BUOY: StringName = &"boya"
const MAST: StringName = &"mastil_de_la_boya"
const BOOBY: StringName = &"pajaro_bobo"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const STEP_S: float = 0.1

var settings_path: String = UserTmp.path("test_los_bobos_de_la_boya_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The posts of the final island of `run_seed` in its `variant` look: the shipped table's, and those
# of the same table without the boobies' row, which is the last one.
func _posts(run_seed: int, variant: StringName) -> Array[Array]:
	ChainVariants.pin(CHAIN, variant)
	var chain := GameState.content.get_entry(&"chains", CHAIN) as ChainData
	var island: GeneratedIsland = IslandSource.reef_island(chain, 6, run_seed, GameState.content)
	var standard: CreaturePostTable = CreaturePostTable.standard()
	var before := CreaturePostTable.new()
	before.rules = standard.rules.slice(0, standard.rules.size() - 1)
	assert_eq(standard.rules[-1].creature_id, BOOBY, "the last row")
	var pair: Array[Array] = []
	for table: CreaturePostTable in [standard, before] as Array[CreaturePostTable]:
		pair.append(CreaturePosts.pick(island.built, table, 6, CreaturePosts.stream(run_seed, island.layout.id), [], CHAIN))
	pair.append([island.built])
	return pair


func test_two_roost_by_the_mast_and_no_older_post_moves() -> void:
	for run_seed: int in range(1, 21):
		var pair: Array[Array] = _posts(run_seed, BUOY)
		var built: IslandLayout = pair[2][0]
		assert_eq(pair[0].slice(0, pair[1].size()), pair[1], "seed %d" % run_seed)
		var mine: Array = pair[0].slice(pair[1].size())
		assert_eq(mine.size(), 2, "seed %d: two boobies" % run_seed)
		for post: Dictionary in mine:
			var cell: Vector2i = post["cell"]
			var offset: Vector2i = (cell - built.poi_cells[MAST]).abs()
			assert_eq(built.terrain.terrain_at(cell), DataEnums.Terrain.STEEL_DECK)
			assert_lte(maxi(offset.x, offset.y), 3)


func test_the_bar_has_none() -> void:
	for run_seed: int in range(1, 11):
		var pair: Array[Array] = _posts(run_seed, &"")
		assert_eq(pair[0], pair[1], "seed %d" % run_seed)


func test_solo_sees_them_and_a_squall_sends_them_off() -> void:
	Journey.use(LaBoya.final_journey())
	ChainVariants.pin(CHAIN, BUOY)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = true
	shell.session.body(1).meters.morale = 50.0
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return LaBoya.on_the_buoy(shell) and _spawner(shell) != null and _boobies(shell).size() == 2, LAND_S)
	var birds: Array[Creature] = _boobies(shell)
	assert_eq(birds.size(), 2, "two boobies on the buoy")
	if birds.size() != 2:
		return
	for bird: Creature in birds:
		bird.set_physics_process(false)
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	body.global_position = birds[0].global_position + Vector2(16.0, 0.0)
	_step(birds, 2.0)
	assert_almost_eq(body.meters.morale, 55.0, 0.5, "5 Ánimo, once a day, for both birds")
	assert_eq(birds[0].state_name(), &"STAY", "they stay by whoever comes near")
	WeatherManager.sky.weather.apply(&"squall", 100.0, &"", -1.0)
	_step(birds, STEP_S)
	assert_eq(birds[0].state_name(), &"LEAVE")
	_step(birds, 6.0)
	await wait_process_frames(2)
	assert_eq(_boobies(shell).size(), 0, "a squall sends them off")


func _spawner(shell: GameShell) -> CreatureSpawner:
	return shell.session.get_node_or_null(NodePath(String(SandbarIsland.CREATURES_NAME))) as CreatureSpawner


func _step(birds: Array[Creature], seconds: float) -> void:
	for _k: int in roundi(seconds / STEP_S):
		for bird: Creature in birds:
			if is_instance_valid(bird) and not bird.is_queued_for_deletion():
				bird.advance(STEP_S)


func _boobies(shell: GameShell) -> Array[Creature]:
	var spawner := _spawner(shell)
	return spawner.creatures(BOOBY) if spawner != null else ([] as Array[Creature])
