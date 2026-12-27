extends GutTest
## lo-que-el-ciclon-se-lleva over the network (art-pass "The hurricane is seen to take what it takes", "A tied raft
## looks tied"; weather-daynight "What the storm leaves is uncovered"): real shells for a host and a client over ENet
## on localhost (ShellHarness), on the storm key. The client's screen draws the same raft and catcher going, and its
## boat drifting out; it ropes the raft that the host tied to the same pegs; and what the host lays as the sea goes
## back lies on the client under the water first, once, and is seen as the edge passes. A client whose own count is ahead
## of the host's word has neither the bar nor the line up before they know what goes; and one who joins in mid-storm sees
## nothing lying on the sea. The 1-player cases are in test_lo_que_el_ciclon_se_lleva_solo.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const STEP_S: float = 1.0 / 12.0
const BOAT: StringName = &"bote_familia"
const STORM := preload("res://tests/unit/test_el_ciclon_solo.gd")
const SOLO := preload("res://tests/unit/test_lo_que_el_ciclon_se_lleva_solo.gd")

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(STORM.storm_journey())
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
	return shell.flow == GameShell.Flow.RUN and STORM.on_the_key(shell) and HurricaneKeeper.of(shell.session) != null


# Yuni hosting and Papo, both on the storm key with the sky's clock stopped. [] on a timeout.
func _pair_on_the_key() -> Array[GameShell]:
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
	# The two shells share one sky (ShellHarness) and answer each other's news of it for ever: an older state still
	# on its way would end the storm here and begin it again. So it is told once a turn, and only then.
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
	var own := TideKeeper.of(papo.session)
	if own != null:
		own.step()


# Both stand at `at`, and each one's camera is there.
func _stand(pair: Array[GameShell], at: Vector2) -> void:
	for shell: GameShell in pair:
		for peer: int in [CoopSession.HOST_ID, shells.peer_id(pair[1])]:
			var body := shell.session.body(peer)
			if body != null:
				body.auto_advance = false
				body.global_position = at
	await wait_process_frames(3)
	for shell: GameShell in pair:
		var own := shell.session.body(shells.peer_id(shell))
		own.global_position = at
		own.camera.reset_smoothing()
		own.camera.force_update_scroll()


static func _raft_of(shell: GameShell) -> Raft:
	return shell.session.get_node_or_null(NodePath(SandbarIsland.RAFT_NAME)) as Raft


static func _taken(shell: GameShell) -> Array[StormTaken]:
	var found: Array[StormTaken] = []
	for node: Node in shell.session.get_children():
		if node is StormTaken and not node.is_queued_for_deletion():
			found.append(node as StormTaken)
	return found


static func _catchers(shell: GameShell) -> Array[Node2D]:
	var found: Array[Node2D] = []
	for group: StringName in [RainCatcher.GROUP, SolarStill.GROUP]:
		for node: Node in shell.get_tree().get_nodes_in_group(group):
			if node is Node2D and not node.is_queued_for_deletion() and CoopSession.of(node) == shell.session:
				found.append(node as Node2D)
	return found


# A sky of `shell`'s own, as on a machine of its own: only the host's word and its own count move it (the shells of the
# harness share one).
static func _own_sky(shell: GameShell) -> WorldSky:
	var own := WorldSky.from_catalog(GameState.content)
	own.weather.rolls_enabled = false
	own.apply_state(WeatherManager.sky.to_state())
	shell.session.sky = own
	var keeper := HurricaneKeeper.of(shell.session)
	keeper._sky.weather.weather_changed.disconnect(keeper._on_weather_changed)
	keeper._sky.changed.disconnect(keeper._break_if_told)
	keeper._sky = own
	own.weather.weather_changed.connect(keeper._on_weather_changed)
	own.changed.connect(keeper._break_if_told)
	return own


static func _site_look(shell: GameShell) -> CanvasItem:
	return shell.session.get_node_or_null(NodePath("%s/%s" % [SandbarIsland.RAFT_SITE_NAME, StructureLook.NODE_NAME])) as CanvasItem


static func _boat(shell: GameShell) -> RouteSighting:
	return (shell.session.get_node(^"Routes") as IslandRoutes).sightings.get(BOAT) as RouteSighting


# Where a piece stood and when it lets go.
static func _starts(piece: StormTaken.Piece) -> Array:
	return [piece.from, piece.starts, piece.steps]


## duo4-11: a client saw the raft and the boat blink out as the host did. And on theirs, whose count is mostly ahead of the
## host's word, the bar came before anything was seen going, went and came again, and the line lay over the raft.
func test_the_client_sees_the_raft_and_the_boat_go() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var raft: Raft = STORM._build_raft(host)
	assert_not_null(raft)
	if raft == null:
		return
	assert_true(await shells.wait(func() -> bool: return _raft_of(papo) != null, SYNC_S), "Papo sees the raft")
	var catcher: Node2D = SOLO.by_the_raft(host, &"rain_catcher")
	var still: Node2D = SOLO.by_the_raft(host, &"destilador")
	assert_not_null(catcher)
	assert_not_null(still)
	assert_true(await shells.wait(func() -> bool: return _catchers(papo).size() == 2, SYNC_S), "and what catches water")
	if catcher == null or still == null or _catchers(papo).size() != 2:
		return
	# The raft under the bar's place on both screens.
	await _stand(pair, raft.global_position + Vector2(0.0, 56.0))
	var boat: RouteSighting = _boat(papo)
	assert_not_null(boat)
	if boat == null:
		return
	var look := boat.get_node(NodePath(RouteSightingLook.NODE_NAME)) as RouteSightingLook
	look.set_process(false)
	look.step(RouteSightingLook.SEEN_AFTER_S + 0.1)
	assert_true(look.visible, "the boat is moored on Papo's screen")
	var moored: Vector2 = look.position
	# His catchers as his island has just heard that the storm is in: the host's word that they are gone comes later.
	var whole: Array[int] = []
	HurricaneKeeper.of(papo.session).came_in.connect(func() -> void: whole.append(_catchers(papo).filter(func(one: Node2D) -> bool: return one.visible).size()))
	# A second before it comes his own count takes over, and it gets there half a second before her word.
	STORM._turn(host, STORM.WARNING_S - 1.0)
	var own: WorldSky = _own_sky(papo)
	host.session._resync_left_s = INF
	own.advance(1.0)
	assert_true(HurricaneKeeper.of(papo.session).is_blowing(), "it blows on his screen")
	var bar: StormBar = papo.hud.storm_bar
	var watch: HurricaneWatch = papo.hud.hurricane_watch
	await wait_process_frames(10)
	own.advance(0.5)
	await wait_process_frames(10)
	assert_eq(_taken(papo).size(), 0, "with nobody's word yet of what goes")
	assert_false(bar.is_visible_in_tree() and bar.plate.cue.is_drawn(), "his bar has not begun")
	assert_false(watch.told.has(HurricaneWatch.STARTED), "nor has his line")
	_turn(host, papo, 1.5)
	assert_eq(_taken(host).size(), 3, "Yuni sees the catcher, the still and the raft go")
	assert_true(await shells.wait(func() -> bool: return _taken(papo).size() == 3, SYNC_S), "and so does Papo")
	assert_eq(whole, [0] as Array[int], "with no whole catcher left standing under it")
	if _taken(host).size() != 3 or _taken(papo).size() != 3:
		return
	var hers: Array[StormTaken.Piece] = _taken(host)[2].pieces
	var his: Array[StormTaken.Piece] = _taken(papo)[2].pieces
	assert_gt(his.size(), 10)
	assert_eq(his.map(_starts), hers.map(_starts), "the same wreck")
	# The day's tide may be read a moment apart: the water a piece goes into is a tile nearer on one.
	for index: int in mini(his.size(), hers.size()):
		assert_lt(his[index].to.distance_to(hers[index].to), 2.0 * PlayerBody.TILE_SIZE, "that goes the same way")
	var swapped := func() -> bool: return _site_look(papo) != null
	assert_true(await shells.wait(swapped, SYNC_S), "with its site")
	var early: Array[int] = [0, 0]
	var gone := func() -> bool:
		if _taken(papo).any(func(one: StormTaken) -> bool: return one.is_in_group(StormTaken.GROUP)):
			early[0] += int(bar.shown)
			early[1] += int(watch.told.has(HurricaneWatch.STARTED))
			return false
		return true
	assert_true(await shells.wait(gone, SYNC_S))
	assert_eq(early, [0, 0] as Array[int], "neither the bar nor the line is over what goes on his screen, in any frame")
	assert_true(await shells.wait(func() -> bool: return bar.shown and watch.told.has(HurricaneWatch.STARTED), SYNC_S), "and both come after it")
	assert_eq(watch.told.count(HurricaneWatch.STARTED), 1)
	var shown := func() -> bool: return _taken(papo).is_empty() and _site_look(papo) != null and _site_look(papo).visible
	assert_true(await shells.wait(shown, SYNC_S), "that is drawn once the raft has gone")
	assert_true(_site_look(host).visible)
	assert_true(await shells.wait(func() -> bool: return _catchers(papo).is_empty(), SYNC_S), "the host's word takes his catcher")
	assert_true(await shells.wait(func() -> bool: return boat.stage() == RouteSighting.Stage.GONE, SYNC_S), "the boat is gone on Papo's peer")
	look.step(STEP_S)
	assert_true(look.visible, "but his screen does not drop it")
	var seconds: float = 0.0
	var far: float = 0.0
	while look.visible and seconds < 5.0:
		far = maxf(far, look.position.distance_to(moored))
		look.step(STEP_S)
		seconds += STEP_S
	assert_between(seconds, 1.0, 2.0, "it drifts out in a second and a half")
	assert_gt(far, 48.0)


## solo4-4: the host's tie ropes the client's raft, to the same pegs.
func test_the_clients_raft_is_roped_as_the_hosts() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var raft: Raft = STORM._build_raft(host)
	assert_not_null(raft)
	if raft == null:
		return
	assert_true(await shells.wait(func() -> bool: return _raft_of(papo) != null, SYNC_S), "Papo sees the raft")
	var look := _raft_of(papo).get_node(NodePath(StructureLook.NODE_NAME)) as StructureLook
	look.step()
	assert_null(look.moorings, "loose")
	assert_true(STORM._tie(host, raft))
	assert_true(await shells.wait(func() -> bool: return _raft_of(papo).tied, SYNC_S), "tied on Papo's peer")
	var own := raft.get_node(NodePath(StructureLook.NODE_NAME)) as StructureLook
	look.step()
	own.step()
	assert_not_null(look.moorings)
	assert_not_null(own.moorings)
	if look.moorings == null or own.moorings == null:
		return
	assert_gt(look.moorings.ropes.size(), 1, "roped")
	assert_eq(look.moorings.ropes, own.moorings.ropes, "to the same pegs")


## solo4-8: what the host lays as the sea leaves a ring lies on the client under the water drawn there, once.
func test_the_client_sees_the_finds_uncovered_once() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var tide := TideKeeper.of(host.session)
	for entry: Dictionary in host.island._placed:
		if [DataEnums.RespawnTrigger.SQUALL, DataEnums.RespawnTrigger.HURRICANE].has(entry["spec"]["respawn"]) and is_instance_valid(entry["node"]):
			(entry["node"] as Node).queue_free()
	_turn(host, papo, STORM.WARNING_S + 175.0)
	assert_eq(tide.surge_level, 3)
	assert_eq(TideKeeper.of(papo.session).surge_level, 3)
	await wait_process_frames(10)
	var finds := papo.session.get_node_or_null(NodePath(StormFinds.NAME)) as StormFinds
	assert_not_null(finds, "Papo's peer keeps the storm's finds too")
	if finds == null:
		return
	var view := papo.island.get_node(^"Terrain") as TerrainView
	# His ground is painted as it is flooded, then stands still for the look below.
	await shells.wait(func() -> bool: return not view.is_working(), SYNC_S)
	view.set_process(false)
	finds.set_process(false)
	var laid: Array[WorldItem] = []
	papo.session.pickups.child_entered_tree.connect(func(node: Node) -> void:
		var item := node as WorldItem
		if item != null and tide.rings.get(StormFinds._cell_of(item), 0) == 3:
			laid.append(item))
	_turn(host, papo, 10.0)
	assert_eq(tide.surge_level, 2)
	var ring: Array = host.island._placed.filter(func(entry: Dictionary) -> bool: return entry.get(SandbarIsland.BY_STORM, false) and tide.rings.get(entry["spec"]["cell"], 0) == 3)
	assert_gt(ring.size(), 0, "Yuni's sea leaves something on the third ring")
	assert_true(await shells.wait(func() -> bool: return laid.size() >= ring.size(), SYNC_S), "Papo gets each of them")
	await wait_process_frames(3)
	for item: WorldItem in laid:
		assert_true(finds.is_under(StormFinds._cell_of(item)), "the sea is still drawn over it")
		assert_false(item.look.visible, "so he does not see it yet")
		assert_false(item.interactable.usable_by(papo.session.body(shells.peer_id(papo))), "nor is offered it")
		assert_true(item.interactable.usable_by(papo.session.body(CoopSession.HOST_ID)), "though a press of anybody else's is judged as ever")
	view.set_process(true)
	finds.set_process(true)
	var all_seen := func() -> bool: return laid.all(func(item: WorldItem) -> bool: return item.look.visible)
	assert_true(await shells.wait(all_seen, StormFinds.WAIT_MOST_S), "he sees them as the edge has passed")
	_turn(host, papo, 70.0)
	assert_true(HurricaneKeeper.of(host.session).gone)
	await wait_process_frames(20)
	assert_eq(laid.size(), ring.size(), "and the storm's end lays none of them again")


## A friend who joins with the surge up: what the host lays for them on the flooded beach, and what lay there before their
## island was up, is seen on neither screen until the sea leaves it.
func test_who_joins_in_mid_storm_sees_nothing_lying_on_the_sea() -> void:
	var host := shells.add_host("Yuni", func() -> int: return STORM.RUN_SEED)
	assert_true(await shells.begin_run())
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	assert_true(await shells.wait(func() -> bool: return _on_the_key(host), LAND_S), "Yuni on the storm key alone")
	if not _on_the_key(host):
		return
	WeatherManager.stop()
	shells.silence_input()
	STORM._turn(host, STORM.WARNING_S + 130.0)
	var tide := TideKeeper.of(host.session)
	assert_eq(tide.surge_level, 3)
	# The share of a friend who came and went lies there when Papo comes: he has it before his island is up.
	host.island._grow_party(2)
	var papo := shells.add_client("Papo")
	assert_true(await shells.wait(func() -> bool: return _on_the_key(papo) and papo.session.body(shells.peer_id(papo)) != null, LAND_S), "Papo comes in")
	if not _on_the_key(papo):
		return
	WeatherManager.stop()
	shells.silence_input()
	if host.session.sky.changed.is_connected(host.session.send_sky):
		host.session.sky.changed.disconnect(host.session.send_sky)
	host.session._resync_left_s = INF
	var on_the_sea := func(shell: GameShell) -> Array[WorldItem]:
		return SOLO._lying(shell).filter(func(item: WorldItem) -> bool: return tide.is_surged(StormFinds._cell_of(item)))
	var before: int = on_the_sea.call(papo).size()
	assert_gt(before, 0)
	# And his own is laid now.
	host.island._grow_party(3)
	assert_gt(on_the_sea.call(host).size(), before)
	assert_true(await shells.wait(func() -> bool: return on_the_sea.call(papo).size() == on_the_sea.call(host).size(), SYNC_S), "he has all of it")
	await wait_process_frames(3)
	for shell: GameShell in [host, papo]:
		var under: Array[WorldItem] = on_the_sea.call(shell)
		assert_eq(SOLO._unseen(under).size(), under.size(), "%s: nothing is drawn on the sea" % shell.get_parent().name)
		assert_eq(SOLO._unseen(SOLO._lying(shell)).size(), under.size(), "and the rest is")
	# A guest's island may go before the host's word takes what lay on it: nothing it hid stays hidden.
	(papo.session.get_node(NodePath(StormFinds.NAME))).free()
	assert_eq(SOLO._unseen(SOLO._lying(papo)).size(), 0)
