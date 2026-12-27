extends GutTest
## el-ciclon over the network (weather-daynight "Hurricane boss", "The surge"; player-movement "The
## hurricane's wind"; survival-meters "The hurricane's harm"; escape-routes "The tie", "What the storm
## breaks", "The sea closed by the hurricane"): real shells for a host and a client over ENet on
## localhost (ShellHarness), on a line of the sandbar, the storm key and the final bar. Both peers build
## the same storm key with the same roofs and both hear the warning; the host's tie and the storm's
## damage reach the client's raft, and an untied raft is smashed on both screens; the storm harms the
## client's player on the host alone and the client's own steps feel the wind as the host's do; the
## client's ground takes the surge and the sea takes what lay there on its screen too; a client's
## launch is refused while the storm is warned and the client hears why; a client back during the storm
## finds it blowing, is not warned again and sees the raft tied. The 1-player cases are in
## test_el_ciclon_solo.gd.

const T := DataEnums.Terrain
const SYNC_S: float = 6.0
## A line that waits its turn on the notice row: 2 s alone, near 8 with the machine full.
const TOLD_S: float = 30.0
const LAND_S: float = 30.0
const FRAME_S: float = 1.0 / 60.0
const SOLO := preload("res://tests/unit/test_el_ciclon_solo.gd")

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(SOLO.storm_journey())
	# el-hotel: the family's storm key, whatever the run seed draws (one in three is the resort).
	ChainVariants.pin(&"storm_family", &"")
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_the_key(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and SOLO.on_the_key(shell) and HurricaneKeeper.of(shell.session) != null


# Yuni hosting and Papo, both on the storm key with the sky's clock stopped. [] on a timeout.
func _pair_on_the_key() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return SOLO.RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on_the_key(host) and _on_the_key(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the storm key")
	if not landed.call():
		return []
	WeatherManager.stop()
	shells.silence_input()
	return [host, papo]


# The sky `seconds` on; the host sends it and both islands' tides read it.
func _turn(host: GameShell, papo: GameShell, seconds: float) -> void:
	SOLO._turn(host, seconds)
	host.session.send_sky()
	var own := TideKeeper.of(papo.session)
	if own != null:
		own.step()


static func _raft_of(shell: GameShell) -> Raft:
	return shell.session.get_node_or_null(NodePath(SandbarIsland.RAFT_NAME)) as Raft


func test_both_peers_build_the_same_storm_key_and_hear_it_warned() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var built: IslandLayout = host.island.built
	assert_eq(papo.island.built.size, built.size)
	var differ: int = 0
	var roofs: int = 0
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			var sheltered: bool = host.session.terrain.is_sheltered(cell)
			if papo.session.terrain.terrain_at(cell) != host.session.terrain.terrain_at(cell) or papo.session.terrain.is_sheltered(cell) != sheltered:
				differ += 1
			if sheltered:
				roofs += 1
	assert_gte(roofs, 8, "the family's roof")
	assert_eq(differ, 0, "the same ground and roofs on every cell, so Papo predicts the wind where the host pushes")
	assert_eq(papo.island.built.poi_cells, built.poi_cells, "the same house where it stands")
	var keeper := HurricaneKeeper.of(host.session)
	var own := HurricaneKeeper.of(papo.session)
	assert_true(keeper.is_warned() and own.is_warned(), "both hear the warning")
	assert_true(await shells.wait(func() -> bool: return papo.session.run_record.has_flag(HurricaneKeeper.WARNED_FLAG), SYNC_S), "the warning's flag reaches Papo")
	assert_eq(TideKeeper.of(papo.session).rings, TideKeeper.of(host.session).rings, "the same rings for the surge to climb")


func test_the_tie_and_the_storm_reach_the_clients_raft() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var raft: Raft = SOLO._build_raft(host)
	assert_not_null(raft, "Yuni builds the raft")
	if raft == null:
		return
	assert_true(await shells.wait(func() -> bool: return _raft_of(papo) != null, SYNC_S), "Papo sees it")
	assert_false(_raft_of(papo).tied)
	assert_true(SOLO._tie(host, raft), "Yuni ties it down")
	assert_true(await shells.wait(func() -> bool: return _raft_of(papo) != null and _raft_of(papo).tied, SYNC_S), "Papo sees it tied")
	var before: float = raft.integrity
	_turn(host, papo, SOLO.WARNING_S + 1.0)
	assert_true(HurricaneKeeper.of(host.session).is_blowing())
	assert_almost_eq(raft.integrity, before - 25.0, 0.01, "the storm takes 25 from the tied raft")
	assert_true(await shells.wait(func() -> bool: return _raft_of(papo) != null and is_equal_approx(_raft_of(papo).integrity, before - 25.0), SYNC_S), "and Papo's raft shows it")
	assert_true(_raft_of(papo).tied, "still tied")
	# lo-que-se-llevo-el-ciclon: and he reads it on his own row.
	var told := func() -> bool: return papo.hud.notice.shown_text().replace("\n", " ").begins_with("El ciclón le quitó 25")
	assert_true(await shells.wait(told, TOLD_S), papo.hud.notice.shown_text())


func test_an_untied_raft_is_smashed_on_both_screens() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	assert_not_null(SOLO._build_raft(host))
	assert_true(await shells.wait(func() -> bool: return _raft_of(papo) != null, SYNC_S), "Papo sees the raft")
	_turn(host, papo, SOLO.WARNING_S + 1.0)
	assert_null(_raft_of(host), "smashed on the host")
	assert_eq(host.island.smashed_count, 1)
	var gone := func() -> bool:
		var left: Raft = _raft_of(papo)
		return (left == null or left.is_queued_for_deletion()) and papo.session.get_node_or_null(NodePath(SandbarIsland.RAFT_SITE_NAME)) != null
	assert_true(await shells.wait(gone, SYNC_S), "and on Papo's screen, a build site where it stood")
	# lo-que-se-llevo-el-ciclon: and he reads it on his own row.
	var told := func() -> bool: return papo.hud.notice.shown_text().replace("\n", " ").begins_with("El ciclón se llevó la balsa")
	assert_true(await shells.wait(told, TOLD_S), papo.hud.notice.shown_text())


func test_the_storm_harms_the_client_on_the_host_and_its_own_steps_feel_the_wind() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	_turn(host, papo, SOLO.WARNING_S + 1.0)
	var papo_peer: int = shells.peer_id(papo)
	var on_host := host.session.body(papo_peer)
	var own := papo.session.body(papo_peer)
	var open: Vector2i = SOLO._open_scrub(host)
	assert_gte(open.x, 0, "open scrub")
	# Papo's own prediction pushes him as the host's step does.
	own.global_position = IslandLayout.cell_center(open)
	on_host.global_position = IslandLayout.cell_center(open)
	var from: Vector2 = own.global_position
	for i: int in 30:
		own.intent = MoveIntent.new()
		own.advance(FRAME_S)
	assert_almost_eq(own.global_position.x - from.x, -PlayerBody.TILE_SIZE / 2.0, 1.0, "half a second standing: half a tile west on Papo's screen")
	var host_from: Vector2 = on_host.global_position
	for i: int in 30:
		on_host.intent = MoveIntent.new()
		on_host.advance(FRAME_S)
	assert_almost_eq(on_host.global_position.x - host_from.x, -PlayerBody.TILE_SIZE / 2.0, 1.0, "and on the host's")
	# The host alone takes the health; Papo's screen shows it.
	var health: float = on_host.meters.health
	for i: int in 20:
		on_host.meters.tick(1.0, on_host._meter_context())
	assert_almost_eq(health - on_host.meters.health, 10.0, 0.5, "twenty seconds out in it: 10 health on the host")
	assert_eq(on_host.meters._last_harm, DeathCause.HURRICANE)
	var shown := func() -> bool: return absf(own.meters.health - on_host.meters.health) < 1.0
	assert_true(await shells.wait(shown, SYNC_S), "Papo's player shows the host's health")


func test_the_clients_ground_takes_the_surge_and_loses_what_lay_there() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var tide := TideKeeper.of(host.session)
	var own := TideKeeper.of(papo.session)
	var one: Vector2i = SOLO._ring_cell(tide, 1)
	assert_gte(one.x, 0)
	# The wreck field has ropes of its own on this shore.
	var drawn: int = SOLO._lying(papo, [&"rope"] as Array[StringName])[&"rope"]
	var rope := host.session.spawn_pickup(&"rope", 1, IslandLayout.cell_center(one))
	assert_not_null(rope)
	var lying := func() -> bool: return SOLO._lying(papo, [&"rope"] as Array[StringName])[&"rope"] > drawn
	assert_true(await shells.wait(lying, SYNC_S), "Papo sees the rope on the shore")
	var ropes: int = SOLO._lying(papo, [&"rope"] as Array[StringName])[&"rope"]
	_turn(host, papo, SOLO.WARNING_S + 45.0)
	assert_eq(tide.surge_level, 1)
	assert_eq(own.surge_level, 1, "Papo's surge reads the same storm")
	assert_eq(papo.session.terrain.terrain_at(one), T.SHALLOWS, "his first ring is under water too")
	var taken := func() -> bool: return SOLO._lying(papo, [&"rope"] as Array[StringName])[&"rope"] < ropes
	assert_true(await shells.wait(taken, SYNC_S), "the sea took the rope on his screen")
	_turn(host, papo, 240.0)
	assert_eq(own.surge_level, 0)
	assert_eq(papo.session.terrain.terrain_at(one), papo.island.built.terrain.terrain_at(one), "his ground is its own again")


func test_a_clients_launch_is_refused_while_it_is_warned_and_he_hears_why() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var raft: Raft = SOLO._build_raft(host)
	assert_not_null(raft)
	if raft == null:
		return
	var papo_peer: int = shells.peer_id(papo)
	host.session.body(papo_peer).global_position = raft.global_position
	var heard: Array[StringName] = []
	papo.session.route_refused.connect(func(_route: StringName, key: StringName, _ref: StringName, _amount: int) -> void: heard.append(key))
	assert_false(host.session.start_route_for(papo_peer, &"raft"), "Papo's launch is refused")
	assert_true(await shells.wait(func() -> bool: return heard.has(RouteRefusal.SEA_CLOSED), SYNC_S), "and he hears the sea is closed")
	assert_eq(host.crossings.size(), 0, "nobody left")


func test_a_client_back_during_the_storm_finds_it_blowing_and_the_raft_tied() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var raft: Raft = SOLO._build_raft(host)
	assert_not_null(raft)
	if raft == null:
		return
	assert_true(SOLO._tie(host, raft))
	_turn(host, papo, SOLO.WARNING_S + 100.0)
	assert_true(HurricaneKeeper.of(host.session).is_blowing())
	var old_id: int = shells.peer_id(papo)
	shells.drop(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(old_id)), "Papo dropped")
	shells.rejoin(papo)
	var back := func() -> bool:
		return shells.peer_id(papo) != old_id and _on_the_key(papo) and _raft_of(papo) != null
	assert_true(await shells.wait(back, LAND_S), "Papo back on the storm key")
	if not back.call():
		return
	WeatherManager.stop()
	var own := HurricaneKeeper.of(papo.session)
	assert_true(own.is_blowing(), "the storm blows on his screen")
	assert_true(own.came)
	assert_true(await shells.wait(func() -> bool: return _raft_of(papo) != null and _raft_of(papo).tied, SYNC_S), "the raft tied")
	# His HUD's watch, bound while the storm blows (the harness keeps the old run's screen).
	var watch := HurricaneWatch.new()
	add_child_autofree(watch)
	watch.bind(papo.session, shells.peer_id(papo), null)
	watch.step()
	assert_false(watch.told.has(HurricaneWatch.WARNED), "nobody warns him of what already came")
