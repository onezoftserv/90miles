extends GutTest
## los-rayos over the network (weather-daynight "Lightning on every peer", "A strike seeks the tallest
## point near a player out in the storm", "Stay low", "A strike that falls close is said once";
## survival-meters "The lightning's harm"): real shells for a host and a client over ENet on localhost
## (ShellHarness), on a line of the sandbar, the storm key and the final bar. The host's strike is marked
## and falls on the client's screen at the same spot with the same serial (so the same jags); the
## client's player standing in the open is struck on the host and his screen shows the health, and he
## alone says the line; a client crouched on his own screen is spared, the host reading his intent; a
## client back during the storm sees nothing old and the next strike. The 1-player cases are in
## test_los_rayos_solo.gd.

const SOLO := preload("res://tests/unit/test_el_ciclon_solo.gd")
const LIGHTNING_SOLO := preload("res://tests/unit/test_los_rayos_solo.gd")
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const STEP_S: float = 0.1
const TILE: float = 16.0
## The lightning's lead (lightning_tuning.tres), its mark (weather/rayos.tres) and the longest gap
## between strikes (12 s and a quarter).
const LEAD_S: float = 30.0
const TELL_S: float = 1.5
const GAP_MAX_S: float = 15.0
const HARM: float = 20.0
## A fed player mends a little while the two machines talk, more of it on a loaded one.
const MEND: float = 0.2

var shells: ShellHarness
## What each side heard: {point, strike}.
var host_marks: Array[Dictionary] = []
var papo_marks: Array[Dictionary] = []
var papo_falls: Array[Dictionary] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(SOLO.storm_journey())
	# el-hotel: the family's storm key, whatever the run seed draws (one in three is the resort).
	ChainVariants.pin(&"storm_family", &"")
	LightningKeeper.enabled = true
	shells = ShellHarness.new(self)
	host_marks.clear()
	papo_marks.clear()
	papo_falls.clear()


func after_each() -> void:
	shells.teardown()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()
	LightningKeeper.enabled = true


func _on_the_key(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and SOLO.on_the_key(shell) and LightningKeeper.of(shell.session) != null


# Yuni hosting and Papo, both on the storm key with the sky's clock stopped, the host's lightning
# stepped by the test and Papo's drawing held. [] on a timeout.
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
	var keeper := LightningKeeper.of(host.session)
	keeper.set_process(false)
	keeper.view.set_process(false)
	keeper.marked.connect(func(point: Vector2, strike: int) -> void: host_marks.append({"point": point, "strike": strike}))
	_listen(LightningKeeper.of(papo.session))
	return [host, papo]


# Holds Papo's drawing (the test reads it) and hears his keeper's marks and falls.
func _listen(own: LightningKeeper) -> void:
	own.view.set_process(false)
	own.marked.connect(func(point: Vector2, strike: int) -> void: papo_marks.append({"point": point, "strike": strike}))
	own.fell.connect(func(point: Vector2, strike: int) -> void: papo_falls.append({"point": point, "strike": strike}))


# `seconds` of the host's sky and lightning, a tenth at a time; then the host sends the sky.
func _storm(host: GameShell, seconds: float) -> void:
	var sky: WorldSky = SOLO.sky_of(host)
	var keeper := LightningKeeper.of(host.session)
	for i: int in roundi(seconds / STEP_S):
		sky.advance(STEP_S)
		keeper.step(STEP_S)
	host.session.send_sky()


# The host's storm on to one more mark (at most the longest gap and a bit).
func _until_marked(host: GameShell) -> void:
	var before: int = host_marks.size()
	var waited: float = 0.0
	while host_marks.size() == before and waited < GAP_MAX_S + 1.0:
		_storm(host, STEP_S)
		waited += STEP_S


# The host's storm on to the start of the lightning's lead.
func _to_the_lead(host: GameShell) -> void:
	var cycle: WeatherCycle = SOLO.sky_of(host).weather
	_storm(host, maxf(cycle.pending_in_s - LEAD_S, 0.0))


# Puts player `peer` on `cell` on the host and on every screen.
func _put(shell_list: Array[GameShell], peer: int, cell: Vector2i) -> void:
	for shell: GameShell in shell_list:
		var body := shell.session.body(peer)
		if body != null:
			body.position = IslandLayout.cell_center(cell)


# An open cell 8 tiles or more from the grove and from `away`, and a roofed cell by the family's house.
func _places(host: GameShell, away: Vector2i = Vector2i(-100, -100)) -> Dictionary:
	var grove: Vector2 = LightningKeeper.of(host.session).rods[0]
	var terrain: TerrainQuery = host.session.terrain
	var far: Vector2 = IslandLayout.cell_center(away)
	var open: Vector2i = SOLO._find(host, func(cell: Vector2i) -> bool:
		var at: Vector2 = IslandLayout.cell_center(cell)
		return LIGHTNING_SOLO._is_open_land(terrain, cell) and at.distance_to(grove) >= 8.0 * TILE and at.distance_to(far) >= 8.0 * TILE)
	return {"grove": grove, "open": open}


func test_the_hosts_strike_is_marked_and_falls_on_the_clients_screen_at_the_same_spot() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var keeper := LightningKeeper.of(host.session)
	var own := LightningKeeper.of(papo.session)
	assert_true(keeper.is_host(), "the host strikes")
	assert_false(own.is_host(), "Papo's island only listens")
	assert_eq(own.journey_index, keeper.journey_index, "the same island")
	assert_eq(own.rods, keeper.rods, "the same grove")
	var papo_peer: int = shells.peer_id(papo)
	var roof: Vector2i = SOLO._roofed_cell(host)
	var places: Dictionary = _places(host, roof)
	var open: Vector2i = places["open"]
	assert_gte(roof.x, 0, "a roofed cell")
	assert_gte(open.x, 0, "open ground far from the grove and the house")
	_put(pair, CoopSession.HOST_ID, open)
	_put(pair, papo_peer, roof)
	var yuni := host.session.body(CoopSession.HOST_ID)
	var health: float = yuni.meters.health
	_to_the_lead(host)
	assert_eq(host_marks.size(), 0)
	_until_marked(host)
	assert_eq(host_marks.size(), 1, "the host marks a strike")
	if host_marks.is_empty():
		return
	var strike: int = int(host_marks[0]["strike"])
	assert_eq(host_marks[0]["point"], yuni.position, "at Yuni standing in the open")
	assert_true(await shells.wait(func() -> bool: return papo_marks.size() == 1, SYNC_S), "Papo's screen marks it")
	if papo_marks.is_empty():
		return
	assert_eq(papo_marks[0], host_marks[0], "at the same spot, the same strike")
	assert_true(own.view.marks.has(strike), "and crackles there")
	_storm(host, TELL_S)
	# Read as it falls: while Papo's screen is waited for, Yuni already heals.
	assert_almost_eq(yuni.meters.health, health - HARM, 0.01, "Yuni struck on the host")
	assert_true(await shells.wait(func() -> bool: return papo_falls.size() == 1, SYNC_S), "the bolt falls on Papo's screen")
	if papo_falls.is_empty():
		return
	assert_eq(papo_falls[0], host_marks[0], "where it was marked")
	assert_false(own.view.marks.has(strike), "the crackle gives way")
	assert_true(own.view.bolts.has(strike), "to the bolt")
	if own.view.bolts.has(strike):
		assert_eq(own.view.bolts[strike]["point"], host_marks[0]["point"])
	# el-tiempo-se-ve-venir: and burns the same spot of ground on both screens, with nothing sent for it.
	assert_eq(own.view.scorches.spots.size(), 1, "the ground is burnt on Papo's screen")
	assert_eq(keeper.view.scorches.spots.size(), 1, "and on the host's")
	if own.view.scorches.spots.size() == 1 and keeper.view.scorches.spots.size() == 1:
		assert_eq(own.view.scorches.spots[0]["point"], keeper.view.scorches.spots[0]["point"], "in the same place")
		assert_eq(own.view.scorches.spots[0]["strike"], keeper.view.scorches.spots[0]["strike"], "with the same look")
	assert_eq(LightningView.bolt_seed(own.journey_index, strike), LightningView.bolt_seed(keeper.journey_index, strike), "the same jags on both screens")
	assert_eq(own.strikes, keeper.strikes)
	var shown := func() -> bool: return absf(papo.session.body(CoopSession.HOST_ID).meters.health - yuni.meters.health) < 0.5
	assert_true(await shells.wait(shown, SYNC_S), "and Papo's screen shows Yuni's health")


func test_the_clients_player_is_struck_on_the_host_and_he_alone_says_it() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var roof: Vector2i = SOLO._roofed_cell(host)
	var open: Vector2i = _places(host, roof)["open"]
	assert_gte(open.x, 0)
	_put(pair, papo_peer, open)
	_put(pair, CoopSession.HOST_ID, roof)
	var on_host := host.session.body(papo_peer)
	var health: float = on_host.meters.health
	_to_the_lead(host)
	_until_marked(host)
	assert_eq(host_marks.size(), 1)
	if host_marks.is_empty():
		return
	assert_eq(host_marks[0]["point"], on_host.position, "at Papo, as the host has him")
	_storm(host, TELL_S)
	assert_almost_eq(on_host.meters.health, health - HARM, MEND, "the host takes 20 from Papo")
	assert_eq(on_host.meters._last_harm, DeathCause.LIGHTNING)
	var own := papo.session.body(papo_peer)
	assert_true(await shells.wait(func() -> bool: return absf(own.meters.health - on_host.meters.health) < 0.5, SYNC_S), "his screen shows it")
	assert_true(await shells.wait(func() -> bool: return papo.hud.lightning_watch.said == 1, SYNC_S), "Papo says the line on his screen")
	var bubble := own.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble, "over his head")
	if bubble != null:
		assert_eq(bubble.text, papo.hud.lightning_watch.last_line)
	assert_eq(host.hud.lightning_watch.said, 0, "Yuni, far off under the roof, says nothing")


func test_a_client_crouched_on_his_own_screen_is_spared() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var roof: Vector2i = SOLO._roofed_cell(host)
	var places: Dictionary = _places(host, roof)
	var open: Vector2i = places["open"]
	assert_gte(open.x, 0)
	_put(pair, papo_peer, open)
	_put(pair, CoopSession.HOST_ID, roof)
	# Papo crouches on his screen; his intent carries it to the host.
	var own := papo.session.body(papo_peer)
	own.intent = MoveIntent.create(Vector2.ZERO, false, true, false)
	var on_host := host.session.body(papo_peer)
	var crouched := func() -> bool: return on_host.intent != null and on_host.intent.crouch
	assert_true(await shells.wait(crouched, SYNC_S), "the host has him crouched")
	_put(pair, papo_peer, open)
	var health: float = on_host.meters.health
	_to_the_lead(host)
	_until_marked(host)
	_storm(host, TELL_S)
	assert_eq(host_marks.size(), 1, "it strikes all the same")
	if host_marks.is_empty():
		return
	assert_eq(host_marks[0]["point"], places["grove"], "with nobody standing in the open, on the grove")
	assert_eq(on_host.meters.health, health, "crouched, spared")
	assert_eq(LightningKeeper.of(host.session).hits, 0)


func test_a_client_back_during_the_storm_sees_nothing_old_and_the_next_strike() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var roof: Vector2i = SOLO._roofed_cell(host)
	_put(pair, CoopSession.HOST_ID, roof)
	_put(pair, shells.peer_id(papo), roof)
	var keeper := LightningKeeper.of(host.session)
	# Through the lead and into the storm, every bolt fallen.
	_to_the_lead(host)
	_storm(host, LEAD_S + 10.0)
	_storm(host, TELL_S)
	assert_true(HurricaneKeeper.of(host.session).is_blowing(), "the hurricane blows")
	assert_gte(keeper.strikes, 2, "it has struck")
	assert_true(keeper.falling.is_empty(), "nothing left to fall")
	var old_id: int = shells.peer_id(papo)
	shells.drop(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(old_id)), "Papo dropped")
	shells.rejoin(papo)
	var back := func() -> bool:
		return shells.peer_id(papo) != old_id and _on_the_key(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(back, LAND_S), "Papo back on the storm key")
	if not back.call():
		return
	WeatherManager.stop()
	var again := LightningKeeper.of(papo.session)
	papo_marks.clear()
	papo_falls.clear()
	_listen(again)
	assert_true(again.view.marks.is_empty() and again.view.bolts.is_empty(), "no old crackle or bolt on his screen")
	assert_eq(again.strikes, 0, "no old strike")
	_put(pair, shells.peer_id(papo), roof)
	var before: int = keeper.strikes
	_until_marked(host)
	assert_eq(keeper.strikes, before + 1, "the host strikes again")
	assert_true(await shells.wait(func() -> bool: return papo_marks.size() == 1, SYNC_S), "and Papo's screen marks the next strike")
	if papo_marks.is_empty():
		return
	assert_eq(papo_marks[0], host_marks[host_marks.size() - 1], "the same spot and serial")
	assert_eq(again.strikes, keeper.strikes)
