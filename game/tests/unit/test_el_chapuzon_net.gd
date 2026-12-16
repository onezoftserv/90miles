extends GutTest
## el-chapuzon over the network (coop-networking "The patrol that stops on every peer"; island-generation
## "Robbing the anchored boat", "The anchor ends at dusk"; guardacostas-stealth "The crew in the water
## sees"): real shells for a host and clients over ENet on localhost (ShellHarness), from the sandbar to the
## coast cay (island 2), drawn as its standard look, the piece pinned to stand from the crossing on. The run
## crosses in the afternoon, too late in the day to anchor; once both have landed the host's keeper is
## stepped by hand, the stopped sky stands at ten in the morning, the host's creatures are held still, its
## boats away and the weather calm. The host anchors the first boat on its lap: Papo reads the anchor line,
## his keeper finds the boat by name, its synced state reads ANCHORED and he places every swimmer where the
## host does at the same clock second, with nothing more sent. Papo's hold, completed on the host at the
## stern, puts the flare and the life vest in his own bag; only he reads the theft's line, neither peer
## offers the stern again, and at dusk both read that Rodríguez is missing a vest. Papo surfacing beside a
## swimmer brings the shout to both screens and the boat after him. Tito, joining while the robbed boat
## holds its anchor, draws the crew, offers no theft and reads no line. The 1-player cases are in
## test_el_chapuzon.gd and test_el_chapuzon_solo.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const COAST: StringName = &"coast_cay"
const PIECE: StringName = &"patrol_stops"
const ROBBED: StringName = &"set_piece:patrol_stops:robada"
const FLARE: StringName = &"flare"
const VEST: StringName = &"life_vest"
const TILE: float = 16.0
const STEP_S: float = 0.1
const NO_CELL: Vector2i = Vector2i(-1, -1)
## Ten in the morning and three in the afternoon (DayClock: 06:00 at 0 s, 30 s an hour).
const MORNING_S: float = 120.0
const AFTERNOON_S: float = 270.0

var shells: ShellHarness
var words: HudText = HudText.load_default()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(AFTERNOON_S)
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


static func _keeper(shell: GameShell) -> Chapuzon:
	return Chapuzon.of(shell.session) if is_instance_valid(shell.session) else null


static func _spawner(shell: GameShell) -> CreatureSpawner:
	return shell.session.get_node_or_null(NodePath(String(SandbarIsland.CREATURES_NAME))) as CreatureSpawner


static func _on_the_coast(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_index() == 2 \
		and is_instance_valid(shell.island) and shell.island.layout.chain_family == DataEnums.ChainFamily.COAST


# Yuni hosting and Papo, both on the coast cay, the keeper on both and the island's boats on Papo's screen;
# then the host's keeper stepped by hand, the sky standing at ten in the morning, every creature of the
# host's island held still, its boats away and the weather calm. [] on a timeout.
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
	assert_true(await shells.wait(landed, LAND_S), "both on the coast cay, the keeper on both, its boats on Papo's screen")
	if not landed.call():
		return []
	_keeper(host).set_physics_process(false)
	assert_false(_keeper(host).was_anchored(), "nothing anchored in the afternoon")
	shells.silence_input()
	# One process holds both peers' sky: the host stops sending it on a change (as test_la_chalupa_net.gd),
	# the snapshots in flight land, and the morning goes on the stopped sky.
	if host.session.sky.changed.is_connected(host.session.send_sky):
		host.session.sky.changed.disconnect(host.session.send_sky)
	WeatherManager.stop()
	await wait_seconds(0.5)
	WeatherManager.sky.start_at(MORNING_S)
	var spawner := _spawner(host)
	spawner.world.phase = host.session.climate.phase
	spawner.world.weather_override = GameState.content.get_entry(&"weather", &"calm") as WeatherData
	for creature: Creature in spawner.creatures():
		creature.set_physics_process(false)
	for boat: Creature in LaunchSight.boats_of(host.session):
		(boat.brain as PatrolRoute).enter(PatrolRoute.State.AWAY)
	return [host, papo]


# Puts every player at `at` (session space) on the host, and Papo's own copy of himself there too.
func _place_both(host: GameShell, papo: GameShell, at: Vector2) -> void:
	for peer: int in host.session.peer_ids():
		host.session.body(peer).global_position = host.session.to_global(at)
	var own: PlayerBody = papo.session.body(shells.peer_id(papo))
	if own != null:
		own.global_position = papo.session.to_global(at)


# Host: the island's first boat on its lap, both players on the land cell farthest from it, and the
# keeper's step anchoring it. The boat, or null when it did not anchor.
func _anchor(host: GameShell, papo: GameShell) -> Creature:
	var hosts := _keeper(host)
	var boat: Creature = LaunchSight.boats_of(host.session)[0]
	var brain := boat.brain as PatrolRoute
	_place_both(host, papo, _far_land_px(host, host.session.to_local(boat.global_position)))
	brain.set_clock(boat.data.patrol.horizon_warning_s + 10.0)
	boat.advance(0.0)
	assert_eq(boat.state_name(), &"LAP", "on its lap")
	_place_both(host, papo, _far_land_px(host, host.session.to_local(boat.global_position)))
	hosts.step(STEP_S)
	assert_true(hosts.was_anchored(), "a morning lap: the boat anchors")
	assert_true(brain.anchored(), "at anchor")
	return boat if brain.anchored() else null


# The centre of the host island's land cell farthest from `from_px` (session space).
func _far_land_px(host: GameShell, from_px: Vector2) -> Vector2:
	var from: Vector2i = CreatureNav.cell_of(from_px)
	var best := NO_CELL
	var best_d: float = -1.0
	var size: Vector2i = host.island.built.size
	for y: int in size.y:
		for x: int in size.x:
			var cell := Vector2i(x, y)
			if TerrainQuery.is_water(host.session.terrain.terrain_at(cell)):
				continue
			var d: float = Vector2(cell - from).length()
			if d > best_d:
				best_d = d
				best = cell
	return IslandLayout.cell_center(best)


# `body` (the host's copy of a player) at the surface by `keeper`'s stern: placed there, then a few of
# the host's frames to swim.
# Host: `body` held at `at_px` (session space) until the host's simulation has it treading water
# there. A remote player's body steps once per intent that reaches the host, and a loaded machine can
# run several physics frames before the next one arrives, so a fixed count of frames is not enough
# (the full suite in parallel shards showed it). True once it is at the surface, within SYNC_S.
func _tread_water_at(host: GameShell, body: PlayerBody, at_px: Vector2) -> bool:
	var at: Vector2 = host.session.to_global(at_px)
	var surfaced := func() -> bool:
		body.global_position = at
		return body.movement_state == MovementStep.Move.SWIM or body.movement_state == MovementStep.Move.FLOAT
	var ok: bool = await shells.wait(surfaced, SYNC_S)
	body.global_position = at
	return ok


func test_papo_reads_the_anchor_and_places_the_crew_where_the_host_does() -> void:
	var pair := await _pair_on_the_coast()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var hosts := _keeper(host)
	var papos := _keeper(papo)
	assert_eq(papo.session.get_path_to(papos), host.session.get_path_to(hosts), "at the same path in both sessions")
	var boat := _anchor(host, papo)
	if boat == null:
		return
	assert_eq(hosts.said, [Chapuzon.ANCHOR_LINE] as Array[StringName], "Yuni reads the anchor")
	assert_eq(hosts.sent_count, 1, "one message to Papo")
	assert_true(await shells.wait(func() -> bool: return papos.was_anchored(), SYNC_S), "the anchor reaches Papo")
	assert_eq(papos.boat_name, hosts.boat_name, "the same boat, by name")
	assert_eq(papos.anchor_px, hosts.anchor_px, "the same anchor")
	assert_eq(papos.stern_px, hosts.stern_px, "the same stern")
	assert_eq(papos.radii, hosts.radii, "the same circles")
	assert_eq(papos.starts, hosts.starts, "from the same angles")
	assert_eq(papos.turns, hosts.turns, "each its own way")
	assert_eq(papos.started_s, hosts.started_s, "from the same clock second")
	assert_eq(papos.said, [Chapuzon.ANCHOR_LINE] as Array[StringName], "Papo reads the anchor")
	assert_true(await shells.wait(func() -> bool: return papo.hud.note_label.shown_text() == words.line(Chapuzon.ANCHOR_LINE, "es"), SYNC_S), "on his own screen")
	assert_true(await shells.wait(func() -> bool: return papos.crew_in_water(), SYNC_S), "his copy of the boat reads ANCHORED: the crew is in the water")
	var theirs: Creature = papos._boat()
	assert_not_null(theirs, "found by name among his entities")
	if theirs != null:
		assert_ne(theirs, boat, "his own copy")
		assert_eq(theirs.state_id, PatrolRoute.State.ANCHORED)
		assert_true(await shells.wait(func() -> bool: return theirs.position.distance_to(boat.position) <= 1.0, SYNC_S), "where the host has it")
	var now: float = hosts.island_clock_s()
	assert_eq(papos.island_clock_s(), now, "one island clock")
	assert_eq(hosts.radii.size(), 3, "the squad's three in the water")
	for i: int in hosts.radii.size():
		for later: float in [0.0, 7.5, 31.0]:
			assert_eq(papos.swimmer_px(i, now + later), hosts.swimmer_px(i, now + later), "swimmer %d at the same point %.1f s on" % [i, later])
	papos.view._process(0.0)
	assert_true(papos.view.visible, "drawn on his screen")
	assert_true(papos.point.enabled, "the stern offered there")
	await wait_physics_frames(10)
	assert_eq(hosts.sent_count, 1, "nothing more sent while they swim")


func test_papos_theft_is_decided_on_the_host_and_both_read_the_missing_vest_at_dusk() -> void:
	var pair := await _pair_on_the_coast()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var hosts := _keeper(host)
	var papos := _keeper(papo)
	var boat := _anchor(host, papo)
	if boat == null:
		return
	assert_true(await shells.wait(func() -> bool: return papos.crew_in_water() and papos.point.enabled, SYNC_S), "the stern offered on Papo's screen")
	var mine := papo.session.body(papo_peer)
	var papo_on_host := host.session.body(papo_peer)
	# Papo's hold completes at the host's stern, by his body there.
	assert_true(await _tread_water_at(host, papo_on_host, hosts.stern_px), "at the surface")
	assert_true(hosts.can_rob(papo_on_host), "the host lets him take it")
	hosts.point.use(papo_on_host)
	assert_true(hosts.robbed, "taken")
	assert_eq(papo_on_host.inventory.count_id(FLARE), 1, "the flare in Papo's bag on the host")
	assert_eq(papo_on_host.inventory.count_id(VEST), 1, "and the vest")
	assert_true(host.session.run_record.has_flag(ROBBED), "the run flag on the host")
	assert_false(hosts.point.enabled, "the host offers it no more")
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(FLARE) == 1 and mine.inventory.count_id(VEST) == 1, SYNC_S), "both in his own bag")
	assert_true(await shells.wait(func() -> bool: return papos.robbed, SYNC_S), "robbed on his screen")
	assert_false(papos.point.enabled, "nor offered there")
	assert_true(await shells.wait(func() -> bool: return papos.said.has(Chapuzon.TAKEN_LINE), SYNC_S), "Papo reads what he took")
	assert_true(await shells.wait(func() -> bool: return papo.hud.note_label.shown_text() == words.line(Chapuzon.TAKEN_LINE, "es"), SYNC_S), "on his own screen")
	assert_false(hosts.said.has(Chapuzon.TAKEN_LINE), "Yuni reads nothing of it")
	assert_ne(host.hud.note_label.shown_text(), words.line(Chapuzon.TAKEN_LINE, "es"))
	assert_true(await shells.wait(func() -> bool: return papo.session.run_record.has_flag(ROBBED), SYNC_S), "the flag reaches Papo")
	hosts.point.use(host.session.body(CoopSession.HOST_ID))
	assert_eq(host.session.body(CoopSession.HOST_ID).inventory.count_id(FLARE), 0, "nothing more to take")
	assert_false(hosts.over, "unseen: the boat stays at anchor")
	assert_true(papos.crew_in_water(), "the crew still in the water on his screen")
	# Both ashore far off, then dusk.
	_place_both(host, papo, _far_land_px(host, host.session.to_local(boat.global_position)))
	await wait_physics_frames(2)
	hosts.step(STEP_S)
	assert_false(hosts.over, "nobody seen ashore")
	WeatherManager.sky.advance(DayClock.DUSK_START_S - host.session.climate.time_of_day_s)
	hosts.step(STEP_S)
	assert_true(hosts.over, "dusk ends it")
	assert_eq(hosts.ending, Chapuzon.ENDED_DUSK)
	assert_eq(hosts.said.back(), Chapuzon.MISSING_LINE, "Yuni reads Rodríguez counting the vests")
	assert_true(await shells.wait(func() -> bool: return papos.said.back() == Chapuzon.MISSING_LINE, SYNC_S), "so does Papo")
	assert_true(await shells.wait(func() -> bool: return papo.hud.note_label.shown_text() == words.line(Chapuzon.MISSING_LINE, "es"), SYNC_S), "on his own screen")
	assert_true(papos.over)
	assert_eq(papos.ending, Chapuzon.ENDED_DUSK)
	assert_false((boat.brain as PatrolRoute).anchored(), "the anchor up")
	assert_true(await shells.wait(func() -> bool: return not papos.crew_in_water(), SYNC_S), "nobody left in the water on his screen")


func test_the_crew_sees_papo_at_the_surface_and_both_hear_the_shout() -> void:
	var pair := await _pair_on_the_coast()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var hosts := _keeper(host)
	var papos := _keeper(papo)
	var boat := _anchor(host, papo)
	if boat == null:
		return
	assert_true(await shells.wait(func() -> bool: return papos.crew_in_water(), SYNC_S), "the crew in the water on Papo's screen")
	var papo_on_host := host.session.body(papo_peer)
	var swimmer: Vector2 = hosts.swimmer_px(0, hosts.island_clock_s())
	var beside: Vector2 = swimmer + (swimmer - hosts.anchor_px).normalized() * TILE
	assert_true(await _tread_water_at(host, papo_on_host, beside), "at the surface")
	assert_eq(papo_on_host.stealth_state, MovementStep.Stealth.VISIBLE, "in plain sight")
	hosts.step(STEP_S)
	assert_true(hosts.over, "seen")
	assert_eq(hosts.ending, Chapuzon.ENDED_CREW)
	var brain := boat.brain as PatrolRoute
	assert_false(brain.anchored(), "the boat weighs anchor")
	assert_true(brain.alerting(), "and comes for him")
	assert_true(brain.chased == papo_on_host or brain.locked == papo_on_host, "after Papo")
	assert_eq(hosts.said.back(), Chapuzon.SEEN_LINE, "Yuni hears the shout")
	assert_true(await shells.wait(func() -> bool: return papos.said.has(Chapuzon.SEEN_LINE), SYNC_S), "so does Papo")
	assert_true(await shells.wait(func() -> bool: return papo.hud.note_label.shown_text() == words.line(Chapuzon.SEEN_LINE, "es"), SYNC_S), "on his own screen")
	assert_true(papos.over, "over on his screen")
	assert_false(papos.point.enabled, "nothing left to rob there")
	var alerting_there := func() -> bool:
		var theirs: Creature = papos._boat()
		return theirs != null and PatrolRoute.is_alert_state(theirs.state_id)
	assert_true(await shells.wait(alerting_there, SYNC_S), "his copy of the boat alerting")
	assert_false(papos.crew_in_water(), "nobody drawn in the water")


func test_tito_joining_while_the_robbed_boat_holds_draws_the_crew_and_reads_no_line() -> void:
	var pair := await _pair_on_the_coast()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var hosts := _keeper(host)
	var boat := _anchor(host, papo)
	if boat == null:
		return
	var yuni := host.session.body(CoopSession.HOST_ID)
	assert_true(await _tread_water_at(host, yuni, hosts.stern_px), "Yuni treads water at the stern")
	assert_true(hosts.can_rob(yuni), "Yuni at the stern")
	hosts.point.use(yuni)
	assert_true(hosts.robbed, "Yuni robbed it")
	assert_eq(yuni.inventory.count_id(FLARE), 1, "the flare in her bag")
	assert_true(host.session.run_record.has_flag(ROBBED))
	_place_both(host, papo, _far_land_px(host, host.session.to_local(boat.global_position)))
	var sent: int = hosts.sent_count
	var tito := shells.add_client("Tito")
	var joined := func() -> bool:
		var titos := _keeper(tito)
		return _on_the_coast(tito) and tito.session.body(shells.peer_id(tito)) != null and titos != null and titos.was_anchored()
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the coast cay and has the anchor")
	if not joined.call():
		return
	WeatherManager.stop()
	var titos := _keeper(tito)
	assert_eq(tito.session.get_path_to(titos), host.session.get_path_to(hosts), "his keeper at the same path")
	assert_eq(hosts.sent_count, sent + 1, "the host sent him the anchor once")
	assert_eq(titos.boat_name, hosts.boat_name)
	assert_eq(titos.anchor_px, hosts.anchor_px, "the anchor")
	assert_eq(titos.started_s, hosts.started_s, "the swim's start")
	assert_true(titos.robbed, "and the theft")
	assert_false(titos.point.enabled, "no theft offered")
	assert_true(await shells.wait(func() -> bool: return titos.crew_in_water(), SYNC_S), "the crew in the water on his screen")
	var now: float = hosts.island_clock_s()
	for i: int in hosts.radii.size():
		assert_eq(titos.swimmer_px(i, now), hosts.swimmer_px(i, now), "swimmer %d where the host has it" % i)
	await wait_physics_frames(10)
	assert_true(titos.said.is_empty(), "he reads no line for it")
	for key: StringName in [Chapuzon.ANCHOR_LINE, Chapuzon.TAKEN_LINE]:
		assert_ne(tito.hud.note_label.shown_text(), words.line(key, "es"), "not %s" % key)
