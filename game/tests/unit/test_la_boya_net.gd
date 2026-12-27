extends GutTest
## la-boya over the network (island-generation "The buoy"; weather-daynight "The last tide on a
## variant"): real shells for a host and a client over ENet on localhost (ShellHarness), on a journey
## whose second and last stop is the final bar, on a run seed that draws the buoy there (nothing
## pinned). Both peers build the same buoy (variant, text hash, deck and mast); the client's deck
## floods with the host's steps and the client says them in the buoy's words; at the last step the
## raft leaves with both. The 1-player cases are in test_la_boya_solo.gd.

const T := DataEnums.Terrain
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const CHAIN: StringName = &"final_sandbar"
const BUOY: StringName = &"boya"
const SOLO := preload("res://tests/unit/test_la_boya_solo.gd")

var shells: ShellHarness
var buoy: ChainVariantData
## The first run seed whose final bar (island 2 of the test's line) draws the buoy.
var run_seed: int = -1


func before_all() -> void:
	var chain := GameState.content.get_entry(&"chains", CHAIN) as ChainData
	buoy = chain.variant(BUOY)
	for seed_value: int in range(1, 200):
		var drawn: ChainVariantData = ChainVariants.pick(chain, 2, seed_value)
		if drawn != null and drawn.id == BUOY:
			run_seed = seed_value
			break


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(SOLO.final_journey())
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_the_buoy(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and SOLO.on_the_buoy(shell) and TideKeeper.of(shell.session) != null


# Yuni hosting and Papo, both on the buoy. [] on a timeout.
func _pair_on_the_buoy() -> Array[GameShell]:
	assert_gt(run_seed, 0, "a run seed draws the buoy")
	var host := shells.add_host("Yuni", func() -> int: return run_seed)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on_the_buoy(host) and _on_the_buoy(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the buoy")
	if not landed.call():
		return []
	shells.silence_input()
	return [host, papo]


func test_both_peers_build_the_same_buoy() -> void:
	var pair := await _pair_on_the_buoy()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	assert_eq(ChainVariants.variant_id(host.island.layout), BUOY, "the run seed drew the buoy")
	assert_eq(ChainVariants.variant_id(papo.island.layout), BUOY, "and Papo's island is the buoy")
	assert_eq(IslandSource.hash_of(papo.island.layout), IslandSource.hash_of(host.island.layout), "the same island on both")
	var built: IslandLayout = host.island.built
	var differ: int = 0
	var deck: int = 0
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			if papo.session.terrain.terrain_at(cell) != host.session.terrain.terrain_at(cell):
				differ += 1
			if papo.session.terrain.terrain_at(cell) == T.STEEL_DECK:
				deck += 1
	assert_eq(differ, 0, "the same deck and swell on every cell")
	assert_true([29, 37, 45].has(deck), "Papo's deck (%d cells)" % deck)
	assert_eq(papo.island.built.signs.size(), 1, "the mast")
	if papo.island.built.signs.size() == 1 and built.signs.size() == 1:
		assert_eq(papo.island.built.signs[0]["cell"], built.signs[0]["cell"], "where the host has it")
	assert_eq(TideKeeper.of(papo.session).rings, TideKeeper.of(host.session).rings, "the same rings for the tide")
	var papo_body := papo.session.body(shells.peer_id(papo))
	assert_eq(papo.session.terrain.terrain_at(CreatureNav.cell_of(papo_body.global_position)), T.STEEL_DECK, "Papo aboard the deck")


func test_the_clients_deck_floods_with_the_hosts_steps_in_the_buoys_words() -> void:
	var pair := await _pair_on_the_buoy()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var tide := TideKeeper.of(host.session)
	var own := TideKeeper.of(papo.session)
	assert_same(own.variant, buoy, "Papo's keeper knows the buoy")
	var edge: Vector2i = SOLO.ring_cell(tide, 1)
	var middle: Vector2i = SOLO.ring_cell(tide, tide.deepest_ring)
	assert_eq(papo.session.terrain.terrain_at(edge), T.STEEL_DECK)
	tide.advance_bar(180.0 - tide.bar_clock_s)
	assert_true(await shells.wait(func() -> bool: return own.bar_step == 1, SYNC_S), "Papo hears the first step")
	assert_eq(papo.session.terrain.terrain_at(edge), T.SHALLOWS, "the swell over Papo's rim too")
	assert_eq(papo.session.terrain.terrain_at(middle), T.STEEL_DECK, "and the mast's ground dry")
	papo.hud.flood_watch.step()
	papo.hud.refresh()
	assert_eq(papo.hud.flood_watch.last_line, buoy.flood_lines_es[0], "Papo says the buoy's first step")
	assert_string_contains(papo.hud.flood_watch.hint("es"), "Marejada en la orilla ", "with the time left on Papo's own clock")
	assert_string_contains(papo.hud.weather_label.text, "Marea ", "lo-que-no-cupo: and beside the friends' window, only the tide and its time")
	assert_almost_eq(own.bar_left_s(), 180.0, 5.0, "which is the host's")
	tide.advance_bar(360.0 - tide.bar_clock_s)
	assert_true(await shells.wait(func() -> bool: return own.bar_step == 3, SYNC_S), "Papo hears the last step")
	assert_eq(papo.session.terrain.terrain_at(middle), T.SHALLOWS, "the buoy is under on Papo's screen")


func test_at_the_last_step_the_raft_leaves_with_both() -> void:
	var pair := await _pair_on_the_buoy()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	host.island.beach_raft(60.0)
	papo.island.beach_raft(60.0)
	var papo_peer: int = shells.peer_id(papo)
	var routes := host.session.get_node_or_null(^"Routes") as IslandRoutes
	var own_routes := papo.session.get_node_or_null(^"Routes") as IslandRoutes
	var tide := TideKeeper.of(host.session)
	tide.advance_bar(360.0 - tide.bar_clock_s)
	assert_true(routes.has_left(1), "Yuni leaves with the sea")
	assert_true(routes.has_left(papo_peer), "and Papo, wherever he stood")
	assert_true(await shells.wait(func() -> bool: return own_routes.has_left(papo_peer) and own_routes.has_left(1), SYNC_S), "Papo's screen sees both go")
	assert_true(await shells.wait(func() -> bool: return Crossing.ridden_by(papo.session, papo_peer) != null, SYNC_S), "Papo rides the last crossing")
