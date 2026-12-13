extends GutTest
## los-rumbos over the network (journey "The heading at a fork", "The arrow post"): real shells for a
## host and clients over ENet on localhost (ShellHarness), on a fixture journey whose second stop
## offers two fixture cays. Both peers put the post on the same cell with the same heading once the
## client knows the run seed; the client's player turning it is turned by the host and heard by both,
## each naming the client's player; a player who joins hears the heading and whether it holds; the
## world state carries both through the host's checks. The 1-player cases are in
## test_los_rumbos_solo.gd.

const SYNC_S: float = 6.0
const RUN_SEED: int = 7

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	FixtureIslands.put_in()
	Journey.use(ForkJourney.make([&"chain_b", &"chain_c"] as Array[StringName], &"chain_a"))
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Journey.use(null)
	FixtureIslands.take_out()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


# Yuni hosting and Papo, both in the run. [] on a timeout.
func _pair_in_run() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	return [host, papo]


func _post(shell: GameShell) -> RumboPost:
	var keeper := RumboKeeper.of(shell.session)
	return keeper.post() if keeper != null else null


func _heading(shell: GameShell) -> StringName:
	var post := _post(shell)
	return post.heading if post != null else &""


func test_a_client_turns_the_heading_through_the_host() -> void:
	var pair := await _pair_in_run()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var offers: Array[StringName] = Journey.offers(2, RUN_SEED)
	assert_eq(offers.size(), 2)
	var same_post := func() -> bool:
		return _post(papo) != null and _heading(papo) == offers[0] and _post(host) != null and _heading(host) == offers[0]
	assert_true(await shells.wait(same_post, SYNC_S), "both peers show the first offer once the client has the seed")
	assert_eq(_post(papo).position, _post(host).position, "the same cell on both")
	assert_eq(papo.travel.next_offers(), offers)
	# Papo holds interact at the post: the host's post is used by Papo's body there.
	var papo_peer: int = shells.peer_id(papo)
	_post(host).use(host.session.body(papo_peer))
	assert_eq(host.travel.heading_for(2), offers[1], "the host turned it")
	var turned := func() -> bool: return papo.travel.heading_for(2) == offers[1] and _heading(papo) == offers[1]
	assert_true(await shells.wait(turned, SYNC_S), "the client hears the new heading")
	assert_eq(_post(papo).look(), RumboPost.LOOK_RIGHT)
	var name_of: String = Journey.island_name(offers[1])
	assert_eq(host.hud.rumbo_words.last_line, "Papo cambió el rumbo: %s." % name_of, "the host names Papo")
	assert_eq(papo.hud.rumbo_words.last_line, "Rumbo: %s." % name_of, "Papo reads his own turn")
	assert_eq(host.travel.next_id(), offers[1])
	assert_eq(papo.travel.next_id(), offers[1], "both peers lead to the same island")


func test_a_joiner_hears_the_heading_and_its_hold() -> void:
	var pair := await _pair_in_run()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var offers: Array[StringName] = Journey.offers(2, RUN_SEED)
	assert_true(host.travel.turn_heading(1), "the host's player turns it")
	assert_true(await shells.wait(func() -> bool: return papo.travel.heading_for(2) == offers[1], SYNC_S))
	# A crossing leaves: IslandRoutes' route_started reaches every peer's island.
	for shell: GameShell in pair:
		shell.island._on_route_started(&"dolphins", [1] as Array[int])
	assert_true(host.travel.heading_locked() and papo.travel.heading_locked())
	# What the world state carries, through the client's checks.
	var state: Dictionary = CoopSession.checked_world_state(host.session.join_state())
	assert_eq(state.get("headings"), PackedStringArray(["", String(offers[1])]), "one id per stop, stop 1 first")
	assert_eq(state.get("heading_locked"), 1)
	var tito := shells.add_client("Tito")
	var joined := func() -> bool:
		return tito.flow == GameShell.Flow.RUN and tito.travel != null and tito.session.body(shells.peer_id(tito)) != null
	assert_true(await shells.wait(joined, SYNC_S), "Tito is in the run")
	var heard := func() -> bool: return tito.travel.heading_for(2) == offers[1] and tito.travel.heading_locked()
	assert_true(await shells.wait(heard, SYNC_S), "Tito hears the heading and its hold")
	assert_true(await shells.wait(func() -> bool: return _post(tito) != null and _heading(tito) == offers[1], SYNC_S), "and his post shows it")
	assert_false(_post(tito).enabled, "held: it cannot be turned")
	assert_eq(tito.hud.rumbo_words.last_line, "", "a joiner hearing the host's headings is told nothing")


func test_the_world_state_bounds_the_headings() -> void:
	var odd := PackedStringArray()
	for k: int in CoopSession.MAX_ISLAND_INDEX + 1:
		odd.append("chain_b")
	assert_false(CoopSession.checked_world_state({"headings": odd}).has("headings"), "longer than a journey can be")
	assert_false(CoopSession.checked_world_state({"headings": ["chain_b"]}).has("headings"), "not a PackedStringArray")
	var shell_state: Dictionary = CoopSession.checked_world_state({"headings": PackedStringArray(["", "coast_cay"]), "heading_locked": 0})
	assert_eq(shell_state.get("headings"), PackedStringArray(["", "coast_cay"]))
	assert_eq(shell_state.get("heading_locked"), 0)
