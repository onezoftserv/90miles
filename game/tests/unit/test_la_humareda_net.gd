extends GutTest
## la-humareda over the network (coop-networking "Someone else's fire on every peer"; guardacostas-stealth
## "The guard busy at someone else's fire"): real shells for a host and clients over ENet on localhost
## (ShellHarness), from the sandbar to the coast cay (island 2) at two in the afternoon, the coast cay drawn
## as its standard look and the signal fire's set piece pinned to stand from the crossing on. The island's
## creatures are on and held still on the host (no frames of their own), its boats away, the weather
## pinned calm; the host's keeper is lit at once. Papo reads where the smoke rose from his own place and
## has its point. A boat docking for it puts the guard busy on both peers: beside the raft, far from the
## fire, Papo's launch prompt shows no warning and his own launch request starts the raft. Papo's put-out,
## held at the host's fire, puts it out on both peers, and both read that it went out unseen. Tito,
## joining while the squad is out, has the point and the guard busy, his launch rule agrees with the
## host's and he reads no line. The 1-player cases are in test_la_humareda_solo.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const COAST: StringName = &"coast_cay"
const PIECE: StringName = &"others_fire"
const FLAG: StringName = &"set_piece:others_fire:lit"
const TILE: float = 16.0
## Two in the afternoon (DayClock: 06:00 at 0 s, 30 s an hour).
const DAY_S: float = 240.0
const LINES: Array[StringName] = [
	Humareda.LIT_NORTH, Humareda.LIT_SOUTH, Humareda.LIT_EAST, Humareda.LIT_WEST,
	Humareda.BUSY_LINE, Humareda.LIT_BUSY_LINE, Humareda.WATCHING_LINE, Humareda.UNSEEN_LINE,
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


static func _keeper(shell: GameShell) -> Humareda:
	return Humareda.of(shell.session) if is_instance_valid(shell.session) else null


static func _spawner(shell: GameShell) -> CreatureSpawner:
	return shell.session.get_node_or_null(NodePath(String(SandbarIsland.CREATURES_NAME))) as CreatureSpawner


static func _on_the_coast(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_index() == 2 \
		and is_instance_valid(shell.island) and shell.island.layout.chain_family == DataEnums.ChainFamily.COAST


# The copy on `shell`'s peer of the host's fire (same path in the session), or null.
static func _fire_on(shell: GameShell, path: NodePath) -> Fire:
	return shell.session.get_node_or_null(path) as Fire


# Yuni hosting and Papo, both on the coast cay at two in the afternoon, the signal fire's keeper on both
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
	assert_true(await shells.wait(landed, LAND_S), "both on the coast cay, the fire's keeper on both, its boats on Papo's screen")
	if not landed.call():
		return []
	shells.silence_input()
	# One process holds both peers' sky: the host stops sending it on a change (as test_la_lancha_de_las_
	# seis_net.gd), the snapshots in flight land, and the afternoon goes back on the stopped sky.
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


# The host's keeper lit at once (its frames on), and its point and line on Papo's peer. False on a
# timeout.
func _lit(host: GameShell, papo: GameShell) -> bool:
	var hosts := _keeper(host)
	var papos := _keeper(papo)
	hosts.light_in_s = 0.0
	assert_true(await shells.wait(func() -> bool: return hosts.was_lit(), SYNC_S), "lit on the host at its moment")
	assert_true(await shells.wait(func() -> bool: return papos.was_lit(), SYNC_S), "its point reaches Papo")
	return hosts.was_lit() and papos.was_lit() and hosts.fire != null


# A boat of the host's island docks for the fire's smoke; true once the guard is busy on both peers.
func _a_boat_docks_for_it(host: GameShell, papo: GameShell) -> bool:
	var hosts := _keeper(host)
	var boat: Creature = LaunchSight.boats_of(host.session)[0]
	var brain := boat.brain as PatrolRoute
	brain._raise(&"smoke", hosts.fire.global_position, null)
	assert_true(brain.squad_ashore(), "its squad rows in for the fire")
	assert_eq(brain.dock_cause(), &"smoke")
	return await shells.wait(func() -> bool: return hosts.busy and _keeper(papo).busy, SYNC_S)


func test_papo_reads_the_smoke_and_launches_while_the_squad_searches_the_point() -> void:
	var pair := await _pair_on_the_coast()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var hosts := _keeper(host)
	var papos := _keeper(papo)
	assert_eq(papo.session.get_path_to(papos), host.session.get_path_to(hosts), "at the same path in both sessions")
	if not await _lit(host, papo):
		return
	assert_true(host.session.run_record.has_flag(FLAG), "the run flag on the host")
	assert_true(await shells.wait(func() -> bool: return papo.session.run_record.has_flag(FLAG), SYNC_S), "and on Papo's")
	assert_eq(papos.fire_px, hosts.fire_px, "Papo has the fire's point")
	var mine := papo.session.body(papo_peer)
	var line: StringName = Humareda.lit_line(papos.fire_px - mine.position)
	assert_eq(papos.said, [line] as Array[StringName], "Papo reads where the smoke rose, from his own place")
	assert_eq(papo.hud.note_label.shown_text(), words.line(line, "es"), "on his own screen")
	var fire_path: NodePath = host.session.get_path_to(hosts.fire)
	assert_true(await shells.wait(func() -> bool:
		var copy := _fire_on(papo, fire_path)
		return copy != null and copy.lit, SYNC_S), "the fire burns on Papo's peer")
	# The raft built on its site, Papo beside it on both peers, far from the fire.
	var site := host.session.get_node("RaftSite") as BuildSite
	for id: StringName in site.recipe.inputs:
		site.deposited[id] = site.recipe.inputs[id]
	site.work(1.0)
	assert_true(await shells.wait(func() -> bool: return papo.session.get_node_or_null("Raft") is Raft, SYNC_S), "the raft built on both peers")
	var raft := host.session.get_node_or_null("Raft") as Raft
	var papos_raft := papo.session.get_node_or_null("Raft") as Raft
	if raft == null or papos_raft == null:
		return
	var papo_on_host := host.session.body(papo_peer)
	papo_on_host.global_position = raft.global_position
	mine.global_position = papos_raft.global_position
	await wait_physics_frames(3)
	var from_fire: float = raft.global_position.distance_to(hosts.fire.global_position)
	assert_gt(from_fire, 12.0 * TILE, "the raft %.1f tiles from the fire" % (from_fire / TILE))
	assert_false(InteractPrompt.launch_lines(papos_raft, mine, papo.session, words, "es").is_empty(), "by day Papo's prompt warns the guard sees the launch")
	assert_not_null(LaunchSight.seen_in(host.session, papo_on_host.global_position), "and so does the host's check")
	# A boat docks for the fire's smoke and lands its squad.
	assert_true(await _a_boat_docks_for_it(host, papo), "the guard is busy on both peers")
	assert_true(await shells.wait(func() -> bool: return papos.said.has(Humareda.BUSY_LINE), SYNC_S), "Papo reads it")
	assert_string_ends_with(papo.hud.note_label.shown_text(), words.line(Humareda.LIT_BUSY_LINE, "es").trim_prefix("%s"), "on from the line of where it rose")
	assert_eq(InteractPrompt.launch_lines(papos_raft, mine, papo.session, words, "es"), PackedStringArray(), "no warning on Papo's prompt")
	assert_null(LaunchSight.seen_in(host.session, papo_on_host.global_position), "nobody watches the sea on the host either")
	var near: Vector2 = hosts.fire_px + Vector2(5.0 * TILE, 0.0)
	assert_not_null(LaunchSight.seen_in(papo.session, papo.session.to_global(near)), "a launch near the fire is still seen on Papo's peer")
	assert_not_null(LaunchSight.seen_in(host.session, host.session.to_global(near)), "and on the host's")
	papo.session.start_route(&"raft")  # the first press only warns who stays (uno-se-apura)
	papo.session.start_route(&"raft")
	assert_true(await shells.wait(func() -> bool: return host.session.has_left(papo_peer), SYNC_S), "the host starts Papo's launch by day")


func test_papos_put_out_is_decided_on_the_host_and_both_read_it_went_unseen() -> void:
	var pair := await _pair_on_the_coast()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var hosts := _keeper(host)
	var papos := _keeper(papo)
	if not await _lit(host, papo):
		return
	var fire: Fire = hosts.fire
	var fire_path: NodePath = host.session.get_path_to(fire)
	assert_true(await shells.wait(func() -> bool:
		var copy := _fire_on(papo, fire_path)
		return copy != null and copy.lit, SYNC_S), "the fire burns on Papo's peer")
	# Papo's hold completes at the host's fire, by his body there, before any boat docked for it.
	var papo_on_host := host.session.body(papo_peer)
	papo_on_host.global_position = fire.global_position + Vector2(TILE, 0.0)
	fire.interactable.use(papo_on_host)
	assert_false(fire.lit, "out on the host")
	assert_true(await shells.wait(func() -> bool: return hosts.went_unseen, SYNC_S), "before any boat docked for it")
	assert_true(await shells.wait(func() -> bool:
		var copy := _fire_on(papo, fire_path)
		return copy == null or not copy.lit, SYNC_S), "out on Papo's peer")
	assert_true(await shells.wait(func() -> bool: return papos.went_unseen and papos.said.has(Humareda.UNSEEN_LINE), SYNC_S), "Papo reads that it went out unseen")
	assert_eq(papo.hud.note_label.shown_text(), words.line(Humareda.UNSEEN_LINE, "es"), "on his own screen")
	assert_true(hosts.said.has(Humareda.UNSEEN_LINE), "and so does Yuni")
	assert_eq(host.hud.note_label.shown_text(), words.line(Humareda.UNSEEN_LINE, "es"), "on hers")
	hosts.step(HumaredaTuning.standard().draw_after_s)
	assert_eq(hosts.hurried, 0, "no boat brought sooner")
	assert_false(hosts.busy)
	assert_false(papos.busy)
	assert_eq(papos.said.count(Humareda.UNSEEN_LINE), 1, "read once")


func test_tito_joins_while_the_squad_searches_and_reads_no_line() -> void:
	var pair := await _pair_on_the_coast()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var hosts := _keeper(host)
	if not await _lit(host, papo):
		return
	assert_true(await _a_boat_docks_for_it(host, papo), "the guard is busy on both peers")
	var tito := shells.add_client("Tito")
	var joined := func() -> bool:
		var titos := _keeper(tito)
		return _on_the_coast(tito) and tito.session.body(shells.peer_id(tito)) != null and titos != null and titos.was_lit() \
			and not LaunchSight.boats_of(tito.session).is_empty()
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the coast cay with the fire's point and its boats")
	if not joined.call():
		return
	var titos := _keeper(tito)
	assert_eq(tito.session.get_path_to(titos), host.session.get_path_to(hosts), "his keeper at the same path")
	assert_eq(titos.fire_px, hosts.fire_px, "the fire's point")
	assert_true(titos.busy, "the guard busy with it")
	assert_false(titos.went_unseen)
	await wait_physics_frames(10)
	assert_true(titos.said.is_empty(), "he reads no line for it")
	for key: StringName in LINES:
		assert_ne(tito.hud.note_label.shown_text(), words.line(key, "es"), "not %s" % key)
	# His launch rule agrees with the host's: far from the fire unseen, near it seen.
	var far: Vector2 = IslandLayout.cell_center(host.island.built.raft_site)
	var near: Vector2 = hosts.fire_px + Vector2(5.0 * TILE, 0.0)
	assert_gt(far.distance_to(hosts.fire_px), 12.0 * TILE, "the raft site far from the fire")
	assert_null(LaunchSight.seen_in(host.session, host.session.to_global(far)), "the host sees no launch at the raft site")
	assert_null(LaunchSight.seen_in(tito.session, tito.session.to_global(far)), "nor does Tito's peer")
	assert_not_null(LaunchSight.seen_in(host.session, host.session.to_global(near)), "the host sees one near the fire")
	assert_not_null(LaunchSight.seen_in(tito.session, tito.session.to_global(near)), "and so does Tito's peer")
	var tito_peer: int = shells.peer_id(tito)
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	assert_eq(InteractPrompt.route_launch_lines(route, tito.session.body(tito_peer), tito.session, words, "es"),
		InteractPrompt.route_launch_lines(route, host.session.body(tito_peer), host.session, words, "es"), "his prompt shows what the host would")


# candela-lejos (guardacostas-stealth "The guard drawn by your own fire"): the players' own fire does the
# same, from the boat's synced state alone.
func test_papo_reads_and_uses_a_fire_of_their_own() -> void:
	var pair := await _pair_on_the_coast()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var from: Vector2 = Objective.launch_point(papo.session)
	assert_ne(from, Vector2.ZERO, "a raft site")
	assert_true(LaunchSight.waits_for_dark(papo.session, from), "by day the guard sees every launch")
	var boat: Creature = LaunchSight.boats_of(host.session)[0]
	var brain := boat.brain as PatrolRoute
	var far: Vector2i = CreatureNav.cell_of(from) + Vector2i(13, 0)
	brain._raise(&"smoke", IslandLayout.cell_center(far), null)
	assert_true(brain.squad_ashore())
	assert_true(await shells.wait(func() -> bool: return LaunchSight.lure_far_from(papo.session, from) != null, SYNC_S), "Papo's peer knows what they came for")
	assert_eq(LaunchSight.lured_boat(papo.session).called_to, far)
	assert_false(LaunchSight.waits_for_dark(papo.session, from), "nobody watches the raft on Papo's peer")
	assert_null(LaunchSight.seen_in(host.session, from), "nor on the host")
	assert_true(await shells.wait(func() -> bool: return papo.hud.lure_watch.said.has(LureWatch.SMOKE_LINE), SYNC_S), "Papo reads it")
	brain.sighted(from)
	assert_true(await shells.wait(func() -> bool: return LaunchSight.waits_for_dark(papo.session, from), SYNC_S), "somebody spotted: they look again")
	assert_eq(papo.hud.lure_watch.said.back(), LureWatch.SPOTTED_LINE)
