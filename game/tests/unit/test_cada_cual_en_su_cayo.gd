extends GutTest
## cada-cual-en-su-cayo with exactly 1 player, offline (no hosting, no port, no second peer), through
## the real shell (npcs-dialogue "Yusnavy at the bird colony", "Tomás by the hull"): on a run whose
## companion lot leaves him out, the lone player finds Yusnavy on the rocks by the rocky key's bird
## colony (and on the quarry look, which has none) and Tomás beside the freighter's hull, his greeting
## opening with the ship; both join on a talk. One met before stands nowhere again, and neither is
## ever a fourth companion.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const T := DataEnums.Terrain
const ROCKY: StringName = &"rock_colony"
const WRECK: StringName = &"wreck_freighter"
const REEF: StringName = &"reef_traps"
const YUSNAVY: StringName = &"yusnavy"
const TOMAS: StringName = &"tomas"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const NEAR_TILES: int = 6

var settings_path: String = UserTmp.path("test_cada_cual_en_su_cayo_settings.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	ChainVariants.pin(ROCKY, &"")
	ChainVariants.pin(WRECK, &"")


func after_each() -> void:
	shell = null
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The first run seed whose companion lot leaves `id` out, or (with `index`) stands it on that island.
func _seed(id: StringName, index: int = 0) -> int:
	for run_seed: int in range(1, 400):
		if CompanionLot.plan_for(run_seed, GameState.content).get(id, 0) == index:
			return run_seed
	return 0


func _shell(run_seed: int) -> PlayerBody:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.session.world_state["run_seed"] = run_seed
	return body


func _land(chain_id: StringName, index: int) -> void:
	var chain := GameState.content.get_entry(&"chains", chain_id) as ChainData
	var island_hash: String = IslandSource.reef_island(chain, index, shell.travel.run_seed(), GameState.content).island_hash
	shell.session.travel_to(String(chain_id), index, island_hash, {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)


func _npcs() -> NpcKeeper:
	return NpcKeeper.of(shell.session)


# How far `id` stands from the POI `poi_id`, in tiles; 999 when either is missing.
func _tiles_from(id: StringName, chain_id: StringName, index: int, poi_id: StringName) -> int:
	var standing := _npcs().body_of(id)
	var anchor: Vector2i = NpcPlacement.anchor_of(_npcs()._pois(chain_id, index), poi_id)
	if standing == null or anchor == NpcPlacement.NO_CELL:
		return 999
	var offset: Vector2i = CreatureNav.cell_of(standing.global_position) - anchor
	return maxi(absi(offset.x), absi(offset.y))


func _assert_joins(id: StringName, body: PlayerBody) -> void:
	var standing := _npcs().body_of(id)
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	assert_true(PeopleRig.say_yes(body, standing), "%s asks, and the lone player says yes" % id)
	await wait_process_frames(2)
	assert_not_null(CompanionKeeper.of(shell.session).body_of(id), "%s joins on the first talk" % id)


func _ground_under(id: StringName) -> DataEnums.Terrain:
	return shell.island.built.terrain.terrain_at(CreatureNav.cell_of(_npcs().body_of(id).global_position))


func test_solo_finds_yusnavy_by_the_bird_colony() -> void:
	var body := _shell(_seed(YUSNAVY))
	await _land(ROCKY, 4)
	assert_eq(shell.travel.history.current_id(), ROCKY)
	assert_lte(_tiles_from(YUSNAVY, ROCKY, 4, &"colonia_de_aves"), NEAR_TILES, "he stands by the colony")
	if _npcs().body_of(YUSNAVY) == null:
		return
	assert_has([T.ROCK, T.CLIFF], _ground_under(YUSNAVY), "on the rocks")
	await _assert_joins(YUSNAVY, body)


func test_solo_finds_yusnavy_on_the_quarry_too() -> void:
	ChainVariants.pin(ROCKY, &"cantera")
	_shell(_seed(YUSNAVY))
	await _land(ROCKY, 4)
	assert_not_null(_npcs().body_of(YUSNAVY), "no colony there: he stands on the rocks by the landing")
	if _npcs().body_of(YUSNAVY) != null:
		assert_has([T.ROCK, T.CLIFF], _ground_under(YUSNAVY))


func test_solo_finds_tomas_by_the_hull() -> void:
	var body := _shell(_seed(TOMAS))
	await _land(WRECK, 5)
	assert_eq(shell.travel.history.current_id(), WRECK)
	assert_lte(_tiles_from(TOMAS, WRECK, 5, &"casco_carguero"), NEAR_TILES, "he stands by the hull")
	if _npcs().body_of(TOMAS) == null:
		return
	await _assert_joins(TOMAS, body)
	assert_eq(_npcs().last_heard.slice(0, 3), [&"tomas_greet_hull_1", &"tomas_greet_1", &"tomas_greet_2"] as Array[StringName], "his greeting opens with the ship and goes on as ever")


func test_solo_one_met_on_the_reef_stands_nowhere_again() -> void:
	var body := _shell(_seed(YUSNAVY, 4))
	await _land(REEF, 4)
	assert_not_null(_npcs().body_of(YUSNAVY), "the lot still stands him on his reef cay")
	await _land(ROCKY, 5)
	assert_null(_npcs().body_of(YUSNAVY), "once a run")
	assert_not_null(body)


func test_solo_neither_is_a_fourth_companion() -> void:
	_shell(_seed(TOMAS))
	for id: StringName in [&"dayana", &"tania", &"marisol"] as Array[StringName]:
		_npcs()._stood_on[id] = [1]
	await _land(WRECK, 5)
	assert_null(_npcs().body_of(TOMAS), "three have stood already")
