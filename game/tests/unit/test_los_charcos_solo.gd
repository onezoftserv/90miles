extends GutTest
## los-charcos with exactly 1 player, offline: each low tide may leave a raw crab in each empty tide
## pool (`TideTuning.pool_catch_chance`, its own number); the high tide takes back what nobody
## picked up; a king tide holding the water in leaves nothing.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")

var session: CoopSession
var me: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _keeper(dice: float) -> TideKeeper:
	var built := IslandLayout.build(SANDBAR)
	session.terrain = built.terrain
	me.terrain = built.terrain
	var keeper := TideKeeper.new()
	keeper.name = TideKeeper.NAME
	keeper.roll = func() -> float: return dice
	session.add_child(keeper)
	session.climate.time_of_day_s = 50.0
	keeper.setup(session, built, 7)
	return keeper


func _at(keeper: TideKeeper, seconds: float) -> void:
	session.climate.time_of_day_s = seconds
	keeper.step()


func _catches(keeper: TideKeeper) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item == null or item.is_queued_for_deletion() or item.item_id != keeper.tuning.pool_catch_id:
			continue
		if keeper.pools.has(SitePlacer.cell_at(item.position)):
			found.append(item)
	return found


func test_the_numbers_are_their_own() -> void:
	var tuning := TideTuning.standard()
	assert_eq(tuning.pool_catch_id, &"crab_raw")
	assert_eq(tuning.pool_catch_count, 1)
	assert_almost_eq(tuning.pool_catch_chance, 0.2, 0.0001)
	assert_eq(tuning.problems(), PackedStringArray())
	assert_not_null(GameState.content.get_entry(&"items", &"crab_raw"))


func test_solo_a_low_tide_leaves_a_crab_in_each_pool_and_the_high_tide_takes_them_back() -> void:
	var keeper := _keeper(0.0)
	assert_false(keeper.low, "high at the start")
	assert_false(keeper.pools.is_empty(), "the sandbar has tide pools")
	assert_eq(_catches(keeper).size(), 0, "nothing at high tide")
	_at(keeper, 100.0)
	assert_true(keeper.low)
	assert_eq(_catches(keeper).size(), keeper.pools.size(), "one in each pool")
	assert_eq(keeper.pool_laid_count, keeper.pools.size())
	var taken: WorldItem = _catches(keeper)[0]
	taken.free()
	_at(keeper, 280.0)
	assert_false(keeper.low)
	await wait_process_frames(1)
	assert_eq(_catches(keeper).size(), 0, "the sea took the rest back")
	assert_eq(keeper.pool_taken_back_count, keeper.pools.size() - 1, "all but the one picked up")


func test_solo_a_pool_still_holding_its_crab_gets_no_second() -> void:
	var keeper := _keeper(0.0)
	_at(keeper, 100.0)
	var laid: int = keeper.pool_laid_count
	keeper._turn_pools()
	assert_eq(keeper.pool_laid_count, laid, "each pool holds one at a time")


func test_solo_a_missed_roll_leaves_nothing() -> void:
	var keeper := _keeper(0.9)
	_at(keeper, 100.0)
	assert_true(keeper.low)
	assert_eq(_catches(keeper).size(), 0)


func test_solo_a_king_tide_leaves_nothing() -> void:
	session.run_record.set_flag(MareaViva.FLAG)
	var keeper := _keeper(0.0)
	_at(keeper, 260.0)
	_at(keeper, 280.0)
	assert_true(keeper.king)
	_at(keeper, 460.0)
	assert_true(keeper.low, "the clock's low tide")
	assert_eq(_catches(keeper).size(), 0, "the king tide holds the water over the pools")
