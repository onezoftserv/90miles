extends GutTest
## la-marea-viva with exactly 1 player, offline: one run in four has a king tide on the sandbar;
## there, from midday to dusk, the whole cay floods but for the ground by the palms, the hut, the
## bench and the raft's site; what lies on the flooded sand (pick-ups, a pit's stash) washes away;
## the player says it is coming; any other island and any other run stay as they are.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const COAST: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")

var session: CoopSession
var me: PlayerBody
var viva: MareaViva


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	viva = MareaViva.standard()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


## The first run seed from 1 on that the king tide strikes (or spares, with `strikes` false).
func _seed(strikes: bool) -> int:
	for run_seed: int in range(1, 500):
		if viva.strikes(run_seed) == strikes:
			return run_seed
	return 0


func _keeper(built: IslandLayout) -> TideKeeper:
	session.terrain = built.terrain
	me.terrain = built.terrain
	var keeper := TideKeeper.new()
	keeper.name = TideKeeper.NAME
	session.add_child(keeper)
	keeper.setup(session, built, 7)
	return keeper


func _at(keeper: TideKeeper, seconds: float) -> void:
	session.climate.time_of_day_s = seconds
	keeper.step()


func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


func test_the_numbers_load_clean() -> void:
	assert_eq(viva.problems(), PackedStringArray())


func test_about_one_run_in_four_and_never_seed_zero() -> void:
	assert_false(viva.strikes(0), "an island as drawn has no king tide")
	var hit: int = 0
	for run_seed: int in range(1, 1001):
		if viva.strikes(run_seed):
			hit += 1
	assert_between(hit, 190, 310, "about a quarter of runs")


func test_only_the_sandbar_floods() -> void:
	var full: int = _seed(true)
	assert_true(viva.covers(SANDBAR, full), "the sandbar on a king-tide run")
	assert_false(viva.covers(COAST, full), "not the coast cay")
	assert_false(viva.covers(SANDBAR, _seed(false)), "not on another run")


func test_the_ground_by_what_stands_stays_dry() -> void:
	var built := IslandLayout.build(SANDBAR)
	var flood: Array[Vector2i] = viva.flood_cells(built)
	assert_gt(flood.size(), 20, "most of the cay floods")
	var standing: Array[Vector2i] = [built.workbench, built.raft_site]
	standing.append_array(built.palms)
	standing.append_array(built.shelter_cells)
	for cell: Vector2i in flood:
		for other: Vector2i in standing:
			if other.x >= 0:
				assert_gt(_chebyshev(cell, other), viva.keep_tiles, "%s floods beside %s" % [cell, other])
	var dry: int = 0
	for cell: Vector2i in built.terrain.cells:
		if MareaViva.FLOODS.has(built.terrain.cells[cell]) and not flood.has(cell):
			dry += 1
	assert_gt(dry, 0, "somewhere to stand stays dry")


func test_solo_the_flood_comes_in_at_midday_and_goes_at_dusk() -> void:
	session.run_record.set_flag(MareaViva.FLAG)
	var built := IslandLayout.build(SANDBAR)
	var keeper := _keeper(built)
	var cell: Vector2i = keeper.flood[0]
	var shore: Vector2i = keeper.band[0]
	_at(keeper, 260.0)
	assert_false(keeper.king)
	assert_eq(keeper.live.cells[cell], built.terrain.cells[cell], "dry before it comes")
	assert_eq(keeper.live.cells[shore], DataEnums.Terrain.BEACH, "a plain low tide")
	watch_signals(keeper)
	_at(keeper, 280.0)
	assert_true(keeper.king)
	assert_true(keeper.is_flooded(cell))
	assert_eq(keeper.live.cells[cell], DataEnums.Terrain.SHALLOWS, "the cay is water")
	assert_signal_emitted_with_parameters(keeper, "flooded", [true])
	_at(keeper, 460.0)
	assert_true(keeper.king, "still in through the afternoon")
	assert_eq(keeper.live.cells[shore], DataEnums.Terrain.SHALLOWS, "the low tide never uncovers the band")
	_at(keeper, 640.0)
	assert_false(keeper.king)
	assert_eq(keeper.live.cells[cell], built.terrain.cells[cell], "the sand is back at dusk")
	assert_signal_emitted_with_parameters(keeper, "flooded", [false])


func test_solo_another_run_never_floods() -> void:
	var built := IslandLayout.build(SANDBAR)
	var keeper := _keeper(built)
	_at(keeper, 300.0)
	assert_false(keeper.king)
	assert_eq(keeper.live.cells[keeper.flood[0]], built.terrain.cells[keeper.flood[0]])


func test_solo_what_lies_on_the_sand_washes_away_but_not_by_the_palms() -> void:
	session.run_record.set_flag(MareaViva.FLAG)
	var built := IslandLayout.build(SANDBAR)
	var keeper := _keeper(built)
	_at(keeper, 200.0)
	var lost := session.spawn_pickup(&"rope", 2, IslandLayout.cell_center(keeper.flood[0]))
	var kept := session.spawn_pickup(&"rope", 3, IslandLayout.cell_center(built.palms[0]))
	_at(keeper, 280.0)
	assert_true(lost.is_queued_for_deletion(), "the water takes what lies on the flooded sand")
	assert_false(kept.is_queued_for_deletion(), "what was hung by the palm stays")
	assert_eq(keeper.washed_count, 1)


func test_a_flooded_pit_loses_its_stash() -> void:
	var pit := (load("res://scenes/structures/hueco.tscn") as PackedScene).instantiate() as Hueco
	add_child_autofree(pit)
	pit.contents.add(&"canned_food", 2)
	pit.contents.add(&"rope", 1)
	assert_eq(pit.wash_away(), 2, "both stacks")
	assert_eq(pit.buried_ids(), [] as Array[StringName], "nothing left buried")
	assert_eq(pit.wash_away(), 0)


func test_the_host_marks_the_run_on_the_sandbar_only() -> void:
	session.world_state["run_seed"] = _seed(true)
	MareaViva.mark(session, SANDBAR)
	assert_true(session.run_record.has_flag(MareaViva.FLAG))
	MareaViva.mark(session, COAST)
	assert_false(session.run_record.has_flag(MareaViva.FLAG), "the next island clears it")
	session.world_state["run_seed"] = _seed(false)
	MareaViva.mark(session, SANDBAR)
	assert_false(session.run_record.has_flag(MareaViva.FLAG))


# la-tropa-entera: whoever died looks at a friend at sea and back at the same tide, and has nothing to carry.
func test_the_dead_read_of_one_tide_once_and_carry_nothing() -> void:
	session.run_record.set_flag(MareaViva.FLAG)
	var keeper := _keeper(IslandLayout.build(SANDBAR))
	for peer: int in [7, 9]:
		session._add_player(peer)
		session.body(peer).player_input.enabled = false
	session.body(9).left_island = true
	me.meters.set_block_signals(true)
	me.meters.dead = true
	me.meters.set_block_signals(false)
	session.watched = session.body(7)
	var watch := MareaWatch.new()
	add_child_autofree(watch)
	watch.set_process(false)
	watch.bind(session, CoopSession.HOST_ID, null)
	_at(keeper, viva.from_s - viva.warn_s + 1.0)
	watch.step()
	assert_eq(watch.last_line, HudText.load_default().line(MareaWatch.VIVA_WATCHED_KEY, "es"))
	assert_false(watch.last_line.contains("matas"), "no errand")
	watch.last_line = ""
	session.watched = session.body(9)
	watch.step()
	session.watched = session.body(7)
	watch.step()
	assert_eq(watch.last_line, "", "the same tide")


func test_solo_the_player_says_it_is_coming_once() -> void:
	session.run_record.set_flag(MareaViva.FLAG)
	var keeper := _keeper(IslandLayout.build(SANDBAR))
	var watch := MareaWatch.new()
	add_child_autofree(watch)
	watch.set_process(false)
	watch.bind(session, CoopSession.HOST_ID, null)
	_at(keeper, 200.0)
	watch.step()
	assert_eq(watch.last_line, "", "not yet")
	_at(keeper, viva.from_s - viva.warn_s + 1.0)
	watch.step()
	assert_string_contains(watch.last_line, "marea viva")
	watch.last_line = ""
	_at(keeper, viva.from_s - 5.0)
	watch.step()
	assert_eq(watch.last_line, "", "said once")
