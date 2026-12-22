extends GutTest
## la-pelota, 1 player, offline: the old baseball hurts what it is thrown at from afar and lies by it
## until fetched, never in water no player can stand in; with nothing in reach it stays in the hand;
## tossed up, it lifts Ánimo once a day.

const BALL: StringName = &"pelota"
const TILE: float = 16.0

var settings_path: String = UserTmp.path("test_la_pelota_settings.cfg")
var reef: FoodReef


# Beach west of x = 3, deep water from there on.
class _Shore:
	extends TerrainQuery

	func terrain_at(cell: Vector2i) -> DataEnums.Terrain:
		return DataEnums.Terrain.BEACH if cell.x < 3 else DataEnums.Terrain.DEEP


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _ball() -> ItemData:
	return GameState.content.get_entry(&"items", BALL) as ItemData


func _crab(tiles: float) -> Creature:
	var data := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	var crab := reef.session.spawn_creature(data, reef.body.position + Vector2(tiles * TILE, 0.0))
	crab.set_physics_process(false)
	return crab


# This reef's empty raft may hold a ball of its own.
func _clear_the_reefs_own() -> void:
	for item: WorldItem in reef.pickups(BALL):
		item.free()


func test_only_the_ball_leaves_the_hand() -> void:
	assert_true(Pelea.is_thrown(_ball()))
	assert_false(Pelea.is_thrown(null), "a bare hand")
	for id: StringName in [&"knife", &"spear", &"flare"] as Array[StringName]:
		assert_false(Pelea.is_thrown(GameState.content.get_entry(&"items", id) as ItemData), "%s" % id)


func test_a_ball_thrown_over_deep_water_lands_on_the_last_ground_before_it() -> void:
	var from := Vector2(8.0, 8.0)
	var on_sand := Vector2(40.0, 8.0)
	assert_eq(Pelea.landing_spot(_Shore.new(), from, on_sand), on_sand, "by what it hit")
	var short: Vector2 = Pelea.landing_spot(_Shore.new(), from, Vector2(100.0, 8.0))
	assert_between(short.x, 32.0, 48.0, "the edge of the sand")
	assert_false(Pelea.landing_spot(_Shore.new(), Vector2(80.0, 8.0), Vector2(120.0, 8.0)).is_finite(), "no ground at all")


func test_solo_the_ball_strikes_from_afar_and_is_fetched() -> void:
	await reef.land(self, settings_path)
	reef.stand_on(reef.built().landing_cells()[0])
	_clear_the_reefs_own()
	reef.in_hand(BALL)
	var crab := _crab(5.0)
	var crab_at: Vector2 = crab.position
	var before: float = crab.health_left
	assert_true(reef.session.attack_for(1) in [Pelea.Outcome.HIT, Pelea.Outcome.KILLED], "five tiles off")
	assert_lt(crab.health_left, before)
	assert_eq(reef.body.inventory.count_id(BALL), 0, "it left the hand")
	var lying: Array[WorldItem] = reef.pickups(BALL)
	assert_eq(lying.size(), 1, "one ball on the ground")
	if lying.size() != 1:
		return
	assert_true(IslandLayout.WALKABLE.has(reef.built().terrain.terrain_at(Vector2i((lying[0].position / TILE).floor()))), "where a player can stand")
	assert_lte(lying[0].position.distance_to(crab_at), 5.0 * TILE)
	# Fetched: it is the same ball, to throw again.
	reef.body.position = lying[0].position
	reef.let_go()
	reef.hold(1.0)
	assert_eq(reef.body.inventory.count_id(BALL), 1, "picked up again")


func test_solo_with_nothing_in_reach_the_ball_stays_in_the_hand() -> void:
	await reef.land(self, settings_path)
	reef.stand_on(reef.built().landing_cells()[0])
	_clear_the_reefs_own()
	reef.in_hand(BALL)
	for node: Node in get_tree().get_nodes_in_group(Creature.GROUP):
		node.remove_from_group(Creature.GROUP)
	_crab(9.0)
	assert_eq(reef.session.attack_for(1), Pelea.Outcome.MISSED)
	assert_eq(reef.body.inventory.count_id(BALL), 1)
	assert_eq(reef.pickups(BALL).size(), 0)


func test_solo_tossing_it_up_lifts_animo_once_a_day() -> void:
	await reef.land(self, settings_path)
	reef.stand_on(reef.built().landing_cells()[0])
	var slot: int = reef.in_hand(BALL)
	reef.body.meters.morale = 40.0
	assert_true(reef.session.use_for(1, slot, 0, 0))
	assert_almost_eq(reef.body.meters.morale, 45.0, 0.5)
	assert_eq(reef.session.events.last_noise.source, BALL)
	assert_true(reef.session.use_for(1, slot, 0, 0))
	assert_almost_eq(reef.body.meters.morale, 45.0, 0.5, "once a day")
	assert_eq(reef.body.inventory.count_id(BALL), 1, "caught again")


func test_it_lies_by_the_empty_raft_and_the_blue_one_and_moves_no_other_find() -> void:
	for poi_id: StringName in [&"balsa_vacia", &"balsa_del_hijo"] as Array[StringName]:
		var poi := GameState.content.get_entry(&"pois", poi_id) as PoiData
		var rows: Array = poi.loot.filter(func(row: SpawnEntryData) -> bool: return row.ref_id == BALL)
		assert_eq(rows.size(), 1, "%s" % poi_id)
		if rows.size() == 1:
			assert_true(rows[0].laid_last and rows[0].own_dice)
