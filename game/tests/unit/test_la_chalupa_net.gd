extends GutTest
## la-chalupa over the network (coop-networking "The guard's dinghy on every peer"; escape-routes "Steal
## the guard's dinghy"): real shells for a host and clients over ENet on localhost (ShellHarness), from the
## sandbar to the coast cay (island 2) at two in the afternoon, the coast cay drawn as its standard look and
## the patrol dinghy's set piece pinned to stand from the crossing on. The island's creatures are held
## still on the host (no frames of their own), its boats away and the weather pinned calm; then one boat
## docks for smoke and beaches its squad by hand, its soldiers held still at the far end of the island, and
## the host's keeper (its own frames) leaves the dinghy alone. Yuni, on land due north or south of the
## dinghy, reads the opposite point; Papo, due east or west of it, reads his, each on their own screen.
## Papo's hold, decided on the host, takes him off in it: he is in the crossing, the run flag reaches him,
## and on both peers the carrier is gone and the boat's dinghy is no longer drawn. Yuni, captured and
## sitting in the dinghy, rides with him and goes free. A soldier walked to 3 tiles of the carrier takes
## its prompt off both screens and the host refuses Papo's start request, until he is more than 4 tiles
## off. Tito and Lili, joining while it waits, have it at the same cell and read no line; Tito takes all
## four away in it. The 1-player cases are in test_la_chalupa.gd and test_la_chalupa_solo.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const COAST: StringName = &"coast_cay"
const PIECE: StringName = &"patrol_dinghy"
const ROUTE: StringName = &"chalupa"
const FLAG: StringName = &"set_piece:patrol_dinghy:robada"
const PAGE: StringName = &"bitacora_guardia"
const TILE: float = 16.0
const STEP_S: float = 0.1
## Two in the afternoon (DayClock: 06:00 at 0 s, 30 s an hour).
const DAY_S: float = 240.0
const NO_CELL: Vector2i = Vector2i(-1, -1)
const NORTH: Vector2i = Vector2i(0, -1)
const SOUTH: Vector2i = Vector2i(0, 1)
const EAST: Vector2i = Vector2i(1, 0)
const WEST: Vector2i = Vector2i(-1, 0)
const LINES: Array[StringName] = [
	Chalupa.ALONE_NORTH, Chalupa.ALONE_SOUTH, Chalupa.ALONE_EAST, Chalupa.ALONE_WEST, Chalupa.BACK_LINE,
]

var shells: ShellHarness
var words: HudText = HudText.load_default()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DAY_S)
	ChainVariants.pin(COAST, &"")
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	SetPieceSites.hold_off()
	ChainVariants.unpin_all()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


static func _keeper(shell: GameShell) -> Chalupa:
	return Chalupa.of(shell.session) if is_instance_valid(shell.session) else null


static func _routes(shell: GameShell) -> IslandRoutes:
	return shell.session.get_node_or_null(^"Routes") as IslandRoutes


# The dinghy's carrier on `shell`'s peer, or null.
static func _sighting(shell: GameShell) -> RouteSighting:
	var routes := _routes(shell)
	return routes.sightings.get(ROUTE) as RouteSighting if routes != null else null


static func _spawner(shell: GameShell) -> CreatureSpawner:
	return shell.session.get_node_or_null(NodePath(String(SandbarIsland.CREATURES_NAME))) as CreatureSpawner


static func _on_the_coast(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_index() == 2 \
		and is_instance_valid(shell.island) and shell.island.layout.chain_family == DataEnums.ChainFamily.COAST


# The copy on `shell`'s peer of the host's node `of` (same path in the session), or null.
static func _copy_on(shell: GameShell, host: GameShell, of: Node) -> Node:
	return shell.session.get_node_or_null(host.session.get_path_to(of))


# Puts `peer`'s player at `at` (session space) on the host and on its own peer.
func _place(host: GameShell, own: GameShell, peer: int, at: Vector2) -> void:
	host.session.body(peer).global_position = host.session.to_global(at)
	if own != host:
		own.session.body(peer).global_position = own.session.to_global(at)


# Yuni hosting and Papo, both on the coast cay at two in the afternoon, the patrol dinghy's keeper on both
# and the island's boats on Papo's screen; every creature of the host's island held still, its boats
# away, the weather calm. [] on a timeout.
func _pair_on_the_coast() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	assert_null(_keeper(host), "nothing on the sandbar: the pin comes with the crossing")
	SetPieceSites.pin(PIECE, true)
	host.island.with_creatures = true
	assert_eq(host.travel.next_id(), COAST)
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool:
		return _on_the_coast(host) and _on_the_coast(papo) and _keeper(host) != null and _keeper(papo) != null \
			and papo.session.body(shells.peer_id(papo)) != null and not LaunchSight.boats_of(papo.session).is_empty()
	assert_true(await shells.wait(landed, LAND_S), "both on the coast cay, the dinghy's keeper on both, its boats on Papo's screen")
	if not landed.call():
		return []
	shells.silence_input()
	# One process holds both peers' sky: the host stops sending it on a change (as test_la_humareda_net.gd),
	# the snapshots in flight land, and the afternoon goes back on the stopped sky.
	if host.session.sky.changed.is_connected(host.session.send_sky):
		host.session.sky.changed.disconnect(host.session.send_sky)
	WeatherManager.stop()
	await wait_seconds(0.5)
	WeatherManager.sky.start_at(DAY_S)
	var spawner := _spawner(host)
	spawner.world.phase = host.session.climate.phase
	spawner.world.weather_override = GameState.content.get_entry(&"weather", &"calm") as WeatherData
	for creature: Creature in spawner.creatures():
		creature.set_physics_process(false)
	for boat: Creature in LaunchSight.boats_of(host.session):
		(boat.brain as PatrolRoute).enter(PatrolRoute.State.AWAY)
	return [host, papo]


# Host: the first boat of the island docks for smoke and rows in (its frames stay off: the test beaches
# it). Its brain, its landing now known.
func _docked(host: GameShell) -> PatrolRoute:
	var boat: Creature = LaunchSight.boats_of(host.session)[0]
	var brain := boat.brain as PatrolRoute
	brain._raise(&"smoke", IslandLayout.cell_center(host.island.built.raft_site), null)
	assert_true(brain.squad_ashore(), "its dinghy rows in")
	return brain


# Host: `brain`'s dinghy beaches and its squad steps ashore, every soldier held still at once and sent to
# the island's land cell farthest from the landing: the keeper's next step finds the dinghy alone.
func _beach_and_walk_off(host: GameShell, brain: PatrolRoute) -> void:
	brain._beach()
	assert_false(brain.soldiers.is_empty(), "its squad ashore")
	var far: Vector2 = _far_land_px(host, brain.landing_cell())
	for soldier: Creature in brain.soldiers:
		soldier.set_physics_process(false)
		soldier.position = far


# The centre of the host island's land cell farthest from `landing`.
func _far_land_px(host: GameShell, landing: Vector2i) -> Vector2:
	var best := NO_CELL
	var best_d: float = -1.0
	var size: Vector2i = host.island.built.size
	for y: int in size.y:
		for x: int in size.x:
			var cell := Vector2i(x, y)
			if not _is_land(host, cell):
				continue
			var d: float = Vector2(cell - landing).length()
			if d > best_d:
				best_d = d
				best = cell
	return IslandLayout.cell_center(best)


static func _is_land(host: GameShell, cell: Vector2i) -> bool:
	var size: Vector2i = host.island.built.size
	if cell.x < 0 or cell.y < 0 or cell.x >= size.x or cell.y >= size.y:
		return false
	return not TerrainQuery.is_water(host.session.terrain.terrain_at(cell))


# The land cell of the host's island nearest `landing`, 2 to 12 tiles off, that lies mostly along `dir`
# from it (farther along `dir` than across it), or NO_CELL.
static func _land_toward(host: GameShell, landing: Vector2i, dir: Vector2i) -> Vector2i:
	var best := NO_CELL
	var best_d: float = INF
	for dy: int in range(-12, 13):
		for dx: int in range(-12, 13):
			var offset := Vector2i(dx, dy)
			var along: int = offset.x * dir.x + offset.y * dir.y
			var across: int = absi(offset.x * dir.y + offset.y * dir.x)
			if along < 2 or along <= across or not _is_land(host, landing + offset):
				continue
			var d: float = Vector2(offset).length()
			if d < best_d:
				best_d = d
				best = landing + offset
	return best


# The host's keeper has left the dinghy alone, and the route's carrier stands on `others`' peers too.
# False on a timeout.
func _left_alone(host: GameShell, others: Array[GameShell]) -> bool:
	var hosts := _keeper(host)
	assert_true(await shells.wait(func() -> bool: return hosts.was_left(), SYNC_S), "left alone on the host")
	for other: GameShell in others:
		var theirs := _keeper(other)
		assert_true(await shells.wait(func() -> bool: return theirs.was_left() and _sighting(other) != null, SYNC_S), "and on every client, its carrier there")
		if not (theirs.was_left() and _sighting(other) != null):
			return false
	return hosts.was_left() and _sighting(host) != null


# Yuni and Papo on the coast cay with the dinghy left alone and nobody at it: Yuni out of its boarding
# reach, every soldier at the island's far end. [host, papo, brain], or [] on a timeout.
func _alone_on_the_coast() -> Array:
	var pair := await _pair_on_the_coast()
	if pair.is_empty():
		return []
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var brain := _docked(host)
	_place(host, host, CoopSession.HOST_ID, IslandLayout.cell_center(host.island.built.raft_site))
	_beach_and_walk_off(host, brain)
	if not await _left_alone(host, [papo] as Array[GameShell]):
		return []
	return [host, papo, brain]


func test_both_read_where_it_lies_and_papo_steals_it() -> void:
	var pair := await _pair_on_the_coast()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var hosts := _keeper(host)
	var papos := _keeper(papo)
	assert_eq(papo.session.get_path_to(papos), host.session.get_path_to(hosts), "at the same path in both sessions")
	var brain := _docked(host)
	var landing: Vector2i = brain.landing_cell()
	# Yuni on land due north (else south) of the landing, Papo due east (else west), on every peer.
	var north: Vector2i = _land_toward(host, landing, NORTH)
	var yunis: Vector2i = north if north != NO_CELL else _land_toward(host, landing, SOUTH)
	var east: Vector2i = _land_toward(host, landing, EAST)
	var papos_cell: Vector2i = east if east != NO_CELL else _land_toward(host, landing, WEST)
	assert_ne(yunis, NO_CELL, "land north or south of the landing")
	assert_ne(papos_cell, NO_CELL, "land east or west of it")
	if yunis == NO_CELL or papos_cell == NO_CELL:
		return
	gut.p("landing %s, Yuni at %s, Papo at %s" % [landing, yunis, papos_cell])
	_place(host, host, CoopSession.HOST_ID, IslandLayout.cell_center(yunis))
	_place(host, papo, papo_peer, IslandLayout.cell_center(papos_cell))
	await wait_physics_frames(3)
	_beach_and_walk_off(host, brain)
	if not await _left_alone(host, [papo] as Array[GameShell]):
		return
	var at: Vector2 = IslandLayout.cell_center(landing)
	assert_eq(hosts.dinghy_px, at, "where the dinghy lies")
	assert_eq(papos.dinghy_px, at, "the same on Papo's peer")
	var yuni_reads: StringName = Chalupa.ALONE_SOUTH if north != NO_CELL else Chalupa.ALONE_NORTH
	var papo_reads: StringName = Chalupa.ALONE_WEST if east != NO_CELL else Chalupa.ALONE_EAST
	assert_eq(hosts.said, [yuni_reads] as Array[StringName], "Yuni reads where it lies from her place")
	assert_eq(host.hud.note_label.shown_text(), words.line(yuni_reads, "es"), "on her screen")
	assert_true(await shells.wait(func() -> bool: return papos.said == ([papo_reads] as Array[StringName]), SYNC_S), "Papo reads it from his")
	assert_eq(papo.hud.note_label.shown_text(), words.line(papo_reads, "es"), "on his screen")
	assert_eq(hosts.sent_count, 1, "one message to Papo")
	var hosts_carrier := _sighting(host)
	var papos_carrier := _sighting(papo)
	assert_eq(papos_carrier.position, hosts_carrier.position, "its carrier at the same cell")
	assert_true(_routes(papo).is_discovered(ROUTE), "already found on Papo's peer")
	# The squad's dinghy drawn on its landing on Papo's screen.
	var boat: Creature = brain._creature
	var papos_boat := _copy_on(papo, host, boat) as Creature
	assert_not_null(papos_boat, "the boat on Papo's peer")
	if papos_boat == null:
		return
	var papos_look := papos_boat.get_node(^"SquadLook") as SquadLook
	assert_true(await shells.wait(func() -> bool:
		papos_look.step(STEP_S)
		return papos_look.dinghy_visible, SYNC_S), "the beached dinghy is drawn on Papo's screen")
	# Papo beside the carrier, Yuni far from it: his hold is decided on the host.
	_place(host, host, CoopSession.HOST_ID, IslandLayout.cell_center(host.island.built.raft_site))
	_place(host, papo, papo_peer, hosts_carrier.position)
	await wait_physics_frames(3)
	assert_gt(host.session.body(CoopSession.HOST_ID).global_position.distance_to(hosts_carrier.global_position), 5.0 * TILE, "Yuni out of its reach")
	var started: Array = []
	_routes(host).route_started.connect(func(id: StringName, peers: Array[int]) -> void: started.append([id, peers]))
	hosts_carrier.use(host.session.body(papo_peer))  # the first press only warns who stays (uno-se-apura)
	hosts_carrier.use(host.session.body(papo_peer))
	assert_eq(started.size(), 1, "the host starts it")
	if started.size() != 1:
		return
	assert_eq(started[0][0], ROUTE)
	assert_eq(started[0][1], [papo_peer] as Array[int], "for Papo alone")
	assert_true(host.session.run_record.has_flag(FLAG), "the run flag on the host")
	assert_eq(host.session.body(papo_peer).inventory.count_id(PAGE), 1, "the logbook page is Papo's")
	assert_true(hosts.stolen)
	assert_true(boat.dinghy_stolen, "the boat is told")
	assert_true(hosts_carrier.gone, "its carrier gone on the host")
	assert_true(await shells.wait(func() -> bool: return papos_carrier.gone, SYNC_S), "and on Papo's peer")
	assert_true(await shells.wait(func() -> bool:
		return papo.crossings.size() == 1 and (papo.crossings[0] as Crossing).route.id == ROUTE, SYNC_S), "Papo is in the crossing")
	assert_true(await shells.wait(func() -> bool: return papo.session.run_record.has_flag(FLAG), SYNC_S), "the flag reaches him")
	assert_eq(host.hud.note_label.shown_text(), words.flag_line(FLAG, "es"), "Yuni, left behind, reads the flag's line")
	assert_true(await shells.wait(func() -> bool: return papos_boat.dinghy_stolen, SYNC_S), "the boat's dinghy is gone on Papo's peer")
	papos_look.step(STEP_S)
	assert_false(papos_look.dinghy_visible, "and no longer drawn there")
	var hosts_look := boat.get_node(^"SquadLook") as SquadLook
	hosts_look.step(STEP_S)
	assert_false(hosts_look.dinghy_visible, "nor on Yuni's screen")


func test_yuni_captured_in_the_dinghy_rides_with_papo_and_goes_free() -> void:
	var setup := await _alone_on_the_coast()
	if setup.is_empty():
		return
	var host: GameShell = setup[0]
	var papo: GameShell = setup[1]
	var brain: PatrolRoute = setup[2]
	var papo_peer: int = shells.peer_id(papo)
	var yuni := host.session.body(CoopSession.HOST_ID)
	# A soldier caught Yuni and seated her in the beached dinghy, then went back to the search.
	brain.capture(yuni, brain.soldiers[0])
	brain.seat(yuni)
	assert_true(yuni.captive, "Yuni is a captive")
	assert_eq(brain.seated, [yuni] as Array[PlayerBody], "sitting in the dinghy")
	var carrier := _sighting(host)
	assert_lte(yuni.global_position.distance_to(carrier.global_position), 5.0 * TILE, "within its boarding reach")
	assert_true(await shells.wait(func() -> bool:
		var her := papo.session.body(CoopSession.HOST_ID)
		return her != null and her.captive, SYNC_S), "a captive on Papo's screen too")
	_place(host, papo, papo_peer, carrier.position)
	await wait_physics_frames(3)
	var started: Array = []
	_routes(host).route_started.connect(func(id: StringName, peers: Array[int]) -> void: started.append([id, peers]))
	carrier.use(host.session.body(papo_peer))
	assert_eq(started.size(), 1, "Papo's hold starts it")
	if started.size() != 1:
		return
	var riders: Array[int] = []
	riders.assign(started[0][1])
	riders.sort()
	assert_eq(riders, [CoopSession.HOST_ID, papo_peer] as Array[int], "both are riders")
	assert_false(yuni.captive, "Yuni goes free as the dinghy leaves")
	assert_true(host.session.has_left(CoopSession.HOST_ID))
	assert_true(host.session.has_left(papo_peer))
	assert_true(await shells.wait(func() -> bool:
		var her := papo.session.body(CoopSession.HOST_ID)
		return her != null and not her.captive, SYNC_S), "free on Papo's screen too")
	assert_true(await shells.wait(func() -> bool: return host.crossings.size() == 1 and papo.crossings.size() == 1, SYNC_S), "both in the crossing")


func test_a_soldier_by_it_takes_the_prompt_off_both_screens_and_the_host_refuses() -> void:
	var setup := await _alone_on_the_coast()
	if setup.is_empty():
		return
	var host: GameShell = setup[0]
	var papo: GameShell = setup[1]
	var brain: PatrolRoute = setup[2]
	var papo_peer: int = shells.peer_id(papo)
	var hosts_carrier := _sighting(host)
	var papos_carrier := _sighting(papo)
	# Both beside the carrier on every peer, each prompt over their own copy of it.
	_place(host, host, CoopSession.HOST_ID, hosts_carrier.position + Vector2(0.5 * TILE, 0.0))
	_place(host, papo, papo_peer, hosts_carrier.position)
	var offered := func() -> bool:
		host.hud.prompt.tick(STEP_S)
		papo.hud.prompt.tick(STEP_S)
		return host.hud.prompt.target == hosts_carrier and papo.hud.prompt.target == papos_carrier
	assert_true(await shells.wait(offered, SYNC_S), "both offer it")
	assert_true(await shells.wait(func() -> bool: return offered.call() and papo.hud.prompt.lines().size() == 1, SYNC_S), "once Yuni stands beside it on Papo's screen too, nobody stays")
	assert_eq(papo.hud.prompt.lines(), PackedStringArray(["[E] Robar la chalupa de la guardia"]), "on Papo's screen, with no warning that a boat sees the launch")
	# A soldier walks back to 3 tiles of it.
	var soldier: Creature = brain.soldiers[0]
	soldier.position = hosts_carrier.position + Vector2(3.0 * TILE, 0.0)
	var papos_soldier := _copy_on(papo, host, soldier) as Node2D
	assert_not_null(papos_soldier, "the soldier on Papo's peer")
	if papos_soldier == null:
		return
	var guarded := func() -> bool:
		host.hud.prompt.tick(STEP_S)
		papo.hud.prompt.tick(STEP_S)
		return papos_soldier.position.distance_to(papos_carrier.position) <= 4.0 * TILE \
			and host.hud.prompt.target != hosts_carrier and papo.hud.prompt.target != papos_carrier
	assert_true(await shells.wait(guarded, SYNC_S), "neither screen offers it while he stands by")
	assert_true(hosts_carrier.guarded() and papos_carrier.guarded(), "both peers read the guard")
	assert_false(hosts_carrier.enabled)
	assert_false(papos_carrier.enabled)
	assert_false(host.session.start_route_for(papo_peer, ROUTE), "the host's start check refuses it")
	papo.session.start_route(ROUTE)
	await wait_seconds(0.5)
	assert_false(host.session.has_left(papo_peer), "Papo's start request is refused")
	assert_false(host.session.run_record.has_flag(FLAG), "nothing set")
	# He walks on, to 4.5 tiles: both offer it again, and Papo's request takes them both.
	soldier.position = hosts_carrier.position + Vector2(4.5 * TILE, 0.0)
	assert_true(await shells.wait(offered, SYNC_S), "offered again once he is more than 4 tiles off")
	assert_false(papos_carrier.guarded())
	papo.session.start_route(ROUTE)
	assert_true(await shells.wait(func() -> bool: return host.session.has_left(papo_peer), SYNC_S), "now the host starts it")
	assert_true(host.session.has_left(CoopSession.HOST_ID), "Yuni beside it rides too")


func test_joiners_while_it_waits_have_it_and_four_leave_in_it() -> void:
	var setup := await _alone_on_the_coast()
	if setup.is_empty():
		return
	var host: GameShell = setup[0]
	var papo: GameShell = setup[1]
	var hosts := _keeper(host)
	var hosts_carrier := _sighting(host)
	var joiners: Array[GameShell] = []
	for joiner_name: String in ["Tito", "Lili"]:
		var joiner := shells.add_client(joiner_name)
		var joined := func() -> bool:
			var theirs := _keeper(joiner)
			return _on_the_coast(joiner) and joiner.session.body(shells.peer_id(joiner)) != null and theirs != null \
				and theirs.was_left() and _sighting(joiner) != null
		assert_true(await shells.wait(joined, LAND_S), "%s is on the coast cay with the dinghy offered" % joiner_name)
		if not joined.call():
			return
		joiners.append(joiner)
	var tito: GameShell = joiners[0]
	for joiner: GameShell in joiners:
		var theirs := _keeper(joiner)
		assert_eq(joiner.session.get_path_to(theirs), host.session.get_path_to(hosts), "the keeper at the same path")
		assert_eq(theirs.dinghy_px, hosts.dinghy_px, "where the dinghy lies")
		assert_false(theirs.back)
		assert_eq(_sighting(joiner).position, hosts_carrier.position, "its carrier at the same cell")
		assert_true(_routes(joiner).is_discovered(ROUTE), "offered")
	await wait_physics_frames(10)
	for joiner: GameShell in joiners:
		assert_true(_keeper(joiner).said.is_empty(), "no line for a joiner")
		for key: StringName in LINES:
			assert_ne(joiner.hud.note_label.shown_text(), words.line(key, "es"), "not %s" % key)
	# All four within 5 tiles of the carrier; Tito's hold, decided on the host, takes them all.
	var everyone: Array[GameShell] = [host, papo, tito, joiners[1]]
	for i: int in everyone.size():
		var shell: GameShell = everyone[i]
		var peer: int = CoopSession.HOST_ID if shell == host else shells.peer_id(shell)
		_place(host, shell, peer, hosts_carrier.position + Vector2(float(i) * TILE, 0.0))
	await wait_physics_frames(3)
	var started: Array = []
	_routes(host).route_started.connect(func(id: StringName, peers: Array[int]) -> void: started.append([id, peers]))
	var tito_peer: int = shells.peer_id(tito)
	hosts_carrier.use(host.session.body(tito_peer))
	assert_eq(started.size(), 1, "Tito's hold starts it")
	if started.size() != 1:
		return
	assert_eq((started[0][1] as Array).size(), 4, "all four aboard")
	assert_eq(host.session.body(tito_peer).inventory.count_id(PAGE), 1, "the page is the thief's")
	for shell: GameShell in everyone:
		var peer: int = CoopSession.HOST_ID if shell == host else shells.peer_id(shell)
		assert_true(host.session.has_left(peer), "%s left in it" % shell.name)
	for joiner: GameShell in joiners:
		var carrier := _sighting(joiner)
		assert_true(await shells.wait(func() -> bool: return carrier.gone, SYNC_S), "gone on the joiner's peer")
