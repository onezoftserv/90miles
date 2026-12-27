extends GutTest
## la-mar-llega-primero over the network (art-pass "The sea takes what it reaches", "Lightning on screen"): real shells
## for a host and a client over ENet on localhost (ShellHarness), on the storm key. What lies on a ring that the surge
## takes goes under on each screen as the edge of the sea gets to it there, whichever is first; until then the client
## can still have it, and the host's word takes the rest off both. A lamp goes out and a burnt spot is washed off in the
## same way. With bare sessions (NetHarness): a client knows what the high tide takes back from a pool, and shows again
## what the host has not taken after all. The 1-player cases are in test_la_mar_llega_primero_solo.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const STEP_S: float = 0.1
const STORM := preload("res://tests/unit/test_el_ciclon_solo.gd")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")

var shells: ShellHarness
var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	if shells != null:
		shells.teardown()
	if net != null:
		net.teardown()
	shells = null
	net = null
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


# --- on the storm key -----------------------------------------------------------------------------

func _on_the_key(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and STORM.on_the_key(shell) and HurricaneKeeper.of(shell.session) != null


# Yuni hosting and Papo, both on the storm key with the sky's clock stopped. [] on a timeout.
func _pair_on_the_key() -> Array[GameShell]:
	Journey.use(STORM.storm_journey())
	ChainVariants.pin(&"storm_family", &"")
	shells = ShellHarness.new(self)
	var host := shells.add_host("Yuni", func() -> int: return STORM.RUN_SEED)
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
	# The two shells share one sky and answer each other's news of it for ever: so it is told once a turn, and only then.
	if host.session.sky.changed.is_connected(host.session.send_sky):
		host.session.sky.changed.disconnect(host.session.send_sky)
	host.session._resync_left_s = INF
	await wait_process_frames(20)
	return [host, papo]


# The sky `seconds` on; the host tells it and both islands' tides read it.
func _turn(host: GameShell, papo: GameShell, seconds: float) -> void:
	STORM._turn(host, seconds)
	host.session.send_sky()
	host.session._resync_left_s = INF
	TideKeeper.of(papo.session).step()


static func _view(shell: GameShell) -> TerrainView:
	return shell.island.get_node(^"Terrain") as TerrainView


# `shell`'s drawing a step on, by hand: the ground's, what goes under and the burnt spots.
static func _draw_on(shell: GameShell) -> void:
	_view(shell)._process(STEP_S)
	TideTakes.of(shell.session).step(STEP_S)
	LightningKeeper.of(shell.session).view.step(STEP_S)


# The same pick-up on `shell`'s peer, or null once it is gone there.
static func _same(shell: GameShell, item_name: StringName) -> WorldItem:
	var item := shell.session.pickups.get_node_or_null(NodePath(item_name)) as WorldItem
	return item if item != null and not item.is_queued_for_deletion() else null


# Whether the light of the pick-up `item_name` is drawn on `shell`'s peer.
static func _shines(shell: GameShell, item_name: StringName) -> bool:
	var item: WorldItem = _same(shell, item_name)
	return item != null and LightSpot.all(shell.session).any(func(spot: LightSpot) -> bool: return spot.stands_on == item and spot.shining())


func test_each_screen_sees_it_go_under_with_its_own_edge() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var tide := TideKeeper.of(host.session)
	var dry: Array[Vector2i] = []
	for cell: Vector2i in tide.rings:
		if tide.rings[cell] == 1 and tide.live.terrain_at(cell) == DataEnums.Terrain.BEACH:
			dry.append(cell)
	assert_gt(dry.size(), 20)
	var rope := host.session.spawn_pickup(&"rope", 1, IslandLayout.cell_center(dry[4]))
	var cloth := host.session.spawn_pickup(&"cloth", 1, IslandLayout.cell_center(dry[8]))
	var lamp := host.session.spawn_pickup(&"chismosa", 1, IslandLayout.cell_center(dry[16]))
	var rope_name: StringName = rope.name
	var cloth_name: StringName = cloth.name
	var lamp_name: StringName = lamp.name
	for shell: GameShell in pair:
		LightKeeper.of(shell.session).phase_override = DataEnums.DayPhase.NIGHT
	assert_true(await shells.wait(func() -> bool: return _same(papo, rope_name) != null and _same(papo, cloth_name) != null, SYNC_S), "Papo has both")
	assert_true(await shells.wait(func() -> bool: return pair.all(func(shell: GameShell) -> bool: return _shines(shell, lamp_name)), SYNC_S), "and the lamp burns for both")
	var spot: Vector2 = IslandLayout.cell_center(dry[12])
	for shell: GameShell in pair:
		# Whoever has only just landed is shown the sea where it stands.
		_view(shell)._process(TerrainView.HERE_S)
		_view(shell).set_process(false)
		TideTakes.of(shell.session).set_process(false)
		var bolts: LightningView = LightningKeeper.of(shell.session).view
		bolts.set_process(false)
		bolts.scorches.add(spot, spot, 1)
	_turn(host, papo, STORM.WARNING_S + 40.5)
	assert_eq([tide.surge_level, TideKeeper.of(papo.session).surge_level], [1, 1])
	# Yuni's edge runs over the ring; Papo's machine is still painting.
	assert_true(await shells.wait(func() -> bool:
		_view(host)._process(0.0)
		return _view(host).creep.way == TideCreep.Way.COVER, SYNC_S))
	for tenth: int in 45:
		_draw_on(host)
	assert_false(rope.look.visible, "under on Yuni's screen")
	assert_eq(LightningKeeper.of(host.session).view.scorches.spots.size(), 0)
	assert_false(_shines(host, lamp_name), "and the lamp is out there")
	await wait_process_frames(5)
	var his: WorldItem = _same(papo, rope_name)
	assert_not_null(his, "and still there for Papo, whose sea has not got to it")
	if his == null:
		return
	var body := papo.session.body(shells.peer_id(papo))
	assert_true(his.look.visible and his.look.get(&"sunk") == 0)
	assert_true(his.interactable.usable_by(body), "and his to take")
	assert_eq(LightningKeeper.of(papo.session).view.scorches.spots.size(), 1, "his burnt spot too")
	assert_true(_shines(papo, lamp_name), "and his lamp burns on")
	# He takes the cloth: the host has it as it lies.
	var on_host := host.session.body(shells.peer_id(papo))
	cloth.interactable.interacted.emit(on_host)
	assert_eq(on_host.inventory.count_id(&"cloth"), 1)
	assert_true(await shells.wait(func() -> bool: return _same(papo, cloth_name) == null, SYNC_S))
	# His own edge gets there.
	assert_true(await shells.wait(func() -> bool:
		_view(papo)._process(0.0)
		return _view(papo).creep.way == TideCreep.Way.COVER, SYNC_S))
	var steps: Array[int] = []
	for tenth: int in 45:
		_draw_on(papo)
		if his.look.visible and not steps.has(his.look.get(&"sunk")):
			steps.append(his.look.get(&"sunk"))
	assert_eq(steps, [0, 1, 2, 3], "it goes under on his screen, step by step")
	assert_false(his.look.visible)
	assert_false(his.interactable.usable_by(body))
	assert_eq(LightningKeeper.of(papo.session).view.scorches.spots.size(), 0)
	assert_false(_shines(papo, lamp_name), "the lamp goes out with it")
	assert_not_null(_same(host, rope_name), "the host has not taken it yet")
	_turn(host, papo, 4.0)
	assert_null(_same(host, rope_name))
	assert_true(await shells.wait(func() -> bool: return _same(papo, rope_name) == null, SYNC_S), "the host's word takes it off his")
	assert_eq(on_host.inventory.count_id(&"cloth"), 1, "what he took is his")


# --- bare sessions --------------------------------------------------------------------------------

func _sandbar(session: CoopSession) -> void:
	var built := IslandLayout.build(SANDBAR)
	session.terrain = built.terrain
	session.climate.time_of_day_s = 50.0
	TideTakes.furnish(session, TideKeeper.furnish(session, built, SANDBAR, 0), null).set_process(false)


func _at(sessions: Array[CoopSession], seconds: float) -> void:
	for session: CoopSession in sessions:
		session.climate.time_of_day_s = seconds
		TideKeeper.of(session).step()


static func _crabs(session: CoopSession) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in session.pickups.get_children():
		if (node as WorldItem).item_id == &"crab_raw" and not node.is_queued_for_deletion():
			found.append(node as WorldItem)
	return found


func test_the_guest_sees_the_catch_go_down_and_keeps_what_the_host_does_not_take() -> void:
	net = NetHarness.new(self)
	var host := net.add_host(_sandbar)
	var guest := await net.join(_sandbar)
	assert_not_null(guest)
	if guest == null or not await net.settle():
		return
	net.silence_input()
	var both: Array[CoopSession] = [host, guest]
	var tide := TideKeeper.of(host)
	tide.roll = func() -> float: return 0.0
	_at(both, 50.0)
	_at(both, 100.0)
	# One more that is nobody's catch: a player set it down in a pool.
	host.pickup_spawner.spawn({"name": "Puesto", "item_id": &"crab_raw", "count": 1, "position": IslandLayout.cell_center(tide.pools[0]), "set_down": true})
	var pools: int = tide.pools.size()
	assert_true(await wait_until(func() -> bool: return _crabs(guest).size() == pools + 1, SYNC_S), "the guest sees them all")
	var turn_s: float = tide.tuning.turns_s[1]
	_at(both, turn_s + 0.1)
	var theirs: Array[WorldItem] = _crabs(guest).filter(func(item: WorldItem) -> bool: return not item.set_down)
	assert_eq(theirs.size(), pools, "nothing is gone in one frame")
	TideTakes.of(guest).step(STEP_S)
	assert_true(theirs.all(func(item: WorldItem) -> bool: return item.look.get(&"sunk") == 1), "they go down in their pools")
	var laid := guest.pickups.get_node(^"Puesto") as WorldItem
	assert_eq(laid.look.get(&"sunk"), 0, "the one that was set down does not")
	TideTakes.of(guest).step(TideTakes.STEP_S * 4.0)
	assert_true(theirs.all(func(item: WorldItem) -> bool: return not item.look.visible))
	# The host's word is long in coming: they are seen again, and then it comes.
	for session: CoopSession in both:
		session.climate.time_of_day_s = turn_s + TideKeeper.TAKES_AFTER_S + TideKeeper.WORD_S + 1.0
	TideKeeper.of(guest).step()
	TideTakes.of(guest).step(STEP_S)
	assert_true(theirs.all(func(item: WorldItem) -> bool: return item.look.visible and item.look.get(&"sunk") == 0))
	tide.step()
	assert_eq(tide.pool_taken_back_count, pools)
	assert_true(await wait_until(func() -> bool: return _crabs(guest).size() == 1, SYNC_S), "the host has the last word")
	assert_true(laid.look.visible)
