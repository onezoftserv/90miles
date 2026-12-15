extends GutTest
## la-candela-del-farallon over the network (escape-routes "The cliff fire calls the fishing boat";
## guardacostas-stealth "The guard sees the cliff fire"): real shells for a host and a client over ENet
## on localhost (ShellHarness), on a line of the sandbar, the rocky key and a reef whose rocky key rolls
## the fishing boat on this seed, the island's creatures off. The host builds the cliff fire (a synced
## lit fire on a cliff-top cell); the sky's clock and the host's keeper are stepped by hand (the keeper's
## own ticks off, the sky stopped) and the boat's hourly answer is forced to a refusal on the host. Papo
## sees the beacon where the host has it, hails the boat by it with no fire beside him and both cross;
## burned into the night it is seen on the host, and Papo holds the flag and reads its line once. The
## 1-player cases are in test_la_candela_del_farallon_solo.gd.

const PIEDRA_SOLO: GDScript = preload("res://tests/unit/test_la_piedra_solo.gd")
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 2
const CHAIN: StringName = &"rock_colony"
const BOAT: StringName = &"fishing_boat"
const FLAG: StringName = &"candela_farallon_vista"
const STEP_S: float = 0.1
const TILE: float = 16.0
## Seconds since dawn: 19:50, 20:15 and 20:40.
const LIT_AT_S: float = 415.0
const HAIL_AT_S: float = 427.5
const SEEN_AT_S: float = 440.0

var shells: ShellHarness


func before_all() -> void:
	ChainVariants.pin(CHAIN, &"")


func after_all() -> void:
	ChainVariants.unpin_all()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(PIEDRA_SOLO._piedra_journey())
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


static func _on_the_rock(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == CHAIN \
		and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN)


static func _routes(shell: GameShell) -> IslandRoutes:
	return shell.session.get_node_or_null("Routes") as IslandRoutes


static func _line() -> String:
	return HudText.load_default().flag_line(FLAG, "es")


# Yuni hosting and Papo, both on the rocky key at 19:50 with the cliff fire built on the host, the sky
# stopped and the host's keeper stepped by hand from here, the boat's every answer a refusal. [] on a
# timeout.
func _pair_with_a_beacon() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool:
		return _on_the_rock(host) and _on_the_rock(papo) and papo.session.body(shells.peer_id(papo)) != null \
			and CandelaKeeper.of(host.session) != null and CandelaKeeper.of(papo.session) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the rocky key, the cliff fire's keeper on both")
	if not landed.call():
		return []
	assert_true(host.island.layout.route_ids.has(BOAT), "this seed's rocky key rolls the boat")
	if _routes(host) == null or not _routes(host).sightings.has(BOAT):
		return []
	shells.silence_input()
	# One process holds both peers' sky: the host stops sending it on a change (as in
	# test_la_lancha_de_las_seis_net.gd), the snapshots in flight land, and the test sets the clock.
	if host.session.sky.changed.is_connected(host.session.send_sky):
		host.session.sky.changed.disconnect(host.session.send_sky)
	WeatherManager.stop()
	await wait_seconds(0.5)
	WeatherManager.sky.start_at(LIT_AT_S)
	CandelaKeeper.of(host.session).set_physics_process(false)
	var routes := _routes(host)
	for i: int in routes.offered.size():
		if routes.offered[i].id == BOAT:
			var copy := routes.offered[i].duplicate() as RouteData
			copy.success_chance = 0.0
			routes.offered[i] = copy
	var cell := _cliff_cell(host)
	assert_true(cell.x >= 0, "a cliff top away from the boat")
	if cell.x < 0:
		return []
	var fire := host.session.spawn_structure(GameState.content.get_entry(&"recipes", &"fire") as RecipeData, IslandLayout.cell_center(cell))
	assert_not_null(fire, "the cliff fire built on the host")
	if fire == null:
		return []
	fire.set_physics_process(false)
	return [host, papo]


# The first cliff-top cell in reading order at least 6 tiles from the boat, or (-1, -1).
static func _cliff_cell(host: GameShell) -> Vector2i:
	var built: IslandLayout = host.island.built
	var boat: Vector2 = (_routes(host).sightings[BOAT] as Node2D).global_position
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			if host.island.terrain.terrain_at(cell) == DataEnums.Terrain.CLIFF and IslandLayout.cell_center(cell).distance_to(boat) >= 6.0 * TILE:
				return cell
	return Vector2i(-1, -1)


# The sky's clock and the host's keeper stepped together until the clock reads `at_s`.
static func _step_to(host: GameShell, at_s: float) -> void:
	var keeper := CandelaKeeper.of(host.session)
	while WeatherManager.sky.clock.time_of_day_s < at_s - 0.0001:
		var step: float = minf(STEP_S, at_s - WeatherManager.sky.clock.time_of_day_s)
		WeatherManager.sky.advance(step)
		keeper.advance(step)


func test_papo_hails_the_boat_by_the_hosts_beacon_and_both_cross() -> void:
	var pair := await _pair_with_a_beacon()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	assert_true(CandelaKeeper.lit_on(host.session), "a beacon on the host")
	assert_true(await shells.wait(func() -> bool: return CandelaKeeper.lit_on(papo.session), SYNC_S), "and Papo sees it burning")
	_step_to(host, HAIL_AT_S)
	var boat := _routes(host).sightings[BOAT] as RouteSighting
	for peer: int in host.session.peer_ids():
		host.session.body(peer).global_position = boat.global_position + Vector2(TILE * 0.4 * float(peer % 2), 0.0)
	boat._process(0.0)
	_routes(host).discover_check()
	assert_true(_routes(host).is_discovered(BOAT), "the boat seen at 20:15")
	var refused: Array = []
	_routes(host).start_refused.connect(func(id: StringName, peer: int, key: StringName) -> void: refused.append([id, peer, key]))
	papo.session.start_route(BOAT)
	assert_true(await shells.wait(func() -> bool: return Crossing.ridden_by(host.session, 1) != null, SYNC_S), "Yuni rides the boat")
	assert_true(await shells.wait(func() -> bool: return Crossing.ridden_by(papo.session, papo_peer) != null, SYNC_S), "and so does Papo, who hailed it")
	assert_eq(refused, [], "no fire beside Papo, an hour that refuses: the beacon called it")
	var mine := Crossing.ridden_by(host.session, 1)
	if mine != null:
		assert_eq(mine.route.id, BOAT)
		assert_null(CutterPass.beat_of(mine.plan), "unseen at 20:15: no cutter")
	assert_false(host.session.run_record.has_flag(FLAG))


func test_papo_holds_the_cliff_fires_flag_and_reads_its_line_once() -> void:
	var pair := await _pair_with_a_beacon()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var heard: Array[StringName] = []
	papo.session.run_flag_set_live.connect(func(id: StringName) -> void:
		if id == FLAG:
			heard.append(id))
	_step_to(host, SEEN_AT_S - 0.5)
	assert_false(host.session.run_record.has_flag(FLAG), "not yet")
	assert_almost_eq(CandelaKeeper.of(papo.session).counted_s, 0.0, 0.001, "a client counts nothing")
	_step_to(host, SEEN_AT_S)
	assert_true(host.session.run_record.has_flag(FLAG), "seen on the host at 20:40")
	assert_true(await shells.wait(func() -> bool: return papo.session.run_record.has_flag(FLAG), SYNC_S), "Papo holds the flag")
	assert_true(await shells.wait(func() -> bool: return papo.hud.note_label.shown_text() == _line(), SYNC_S), "and reads its line")
	assert_eq(host.hud.note_label.shown_text(), _line(), "so does Yuni")
	_step_to(host, SEEN_AT_S + 60.0)
	await wait_physics_frames(10)
	assert_eq(heard.size(), 1, "once")
	assert_false(CandelaKeeper.of(papo.session).seen_this_stay, "the notice is the host's")
