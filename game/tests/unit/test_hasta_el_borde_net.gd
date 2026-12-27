extends GutTest
## hasta-el-borde for whoever is not alone.
## - art-pass "The wind is not a walk": a friend whom the hurricane carries is drawn over the network by the time that
##   really passed, and a frame says eight steps of it at most: however long this machine stopped, nobody takes a step.
##   Driven by hand, no network (as test_camina_parejo.gd).
## - weather-daynight "What the storm leaves is uncovered": whoever is dead lifts nothing that the sea covers, as a crab or
##   with a nudge, whose turn the host has (by hand too).
## - art-pass "The sea takes what it reaches": whoever comes in as the surge's last ring rises sees what the host takes go
##   under, and not what lies in the shallows of an earlier one. A host and a guest over ENet on localhost (NetHarness).

const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const HURRICANE: WeatherData = preload("res://resources/weather/huracan.tres")
const SYNC_S: float = 6.0
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const DT: float = 1.0 / 60.0
const TILE: float = 16.0
const Role := PlayerNet.Role
const FRIEND: int = 7
## What a frame after a stop says at most: Godot runs eight steps of the world in it.
const MOST_STEPS: int = 8
## How the friend is drawn: the host's player on a guest's screen, another guest on it, and a guest on the host's.
const SCREENS: Array[Array] = [[Role.REMOTE, PlayerNet.HOST_PEER], [Role.REMOTE, FRIEND], [Role.HOST, FRIEND]]

var now_s: float = 0.0
var net: NetHarness = null


func before_each() -> void:
	now_s = 0.0
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	if net != null:
		net.teardown()
	net = null
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()


# --- the wind ---------------------------------------------------------------------------------------

func _friend(role: PlayerNet.Role, owner_peer: int) -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	var net := body.get_node(^"PlayerNet") as PlayerNet
	net.attach(owner_peer, role, func(_intents: Array[PendingIntent]) -> void: pass)
	net.clock = func() -> float: return now_s
	add_child_autofree(body)
	body.player_input.enabled = false
	net.set_physics_process(false)
	net.set_process(false)
	(body.get_node(^"Look") as PlayerLook).set_process(false)
	body.climate = ClimateState.new()
	body.climate.wind_push = Vector2(-1.0, 0.0)
	return body


# `steps` of the friend's (standing, or walking `own` tiles a second) come to this peer, which then takes `ticks` of the
# world and draws once.
func _frame(body: PlayerBody, steps: int, ticks: int, own: Vector2 = Vector2.ZERO) -> void:
	var net: PlayerNet = body.net
	now_s += steps * DT
	for i: int in steps:
		if net.role == Role.HOST:
			net.enqueue(net.last_queued_seq() + 1, MoveIntent.create(own.normalized()), DT)
			continue
		net.net_step += 1
		net.net_ack_seq += 1
		net.net_position += (own + body.climate.wind_push) * TILE * DT
		if net.net_step % 3 == 0:
			net.apply_host_state()
	for i: int in ticks:
		if net.role == Role.HOST:
			net._physics_process(DT)
	net._process(ticks * DT)
	(body.get_node(^"Look") as PlayerLook).step(ticks * DT)


# What is wrong with a friend who stands in the wind facing us not, in the second after this machine stopped for `stop_s`.
func _wrong_after(role: PlayerNet.Role, owner_peer: int, stop_s: float) -> Array[String]:
	var body := _friend(role, owner_peer)
	var look := body.get_node(^"Look") as PlayerLook
	for frame: int in 90:
		_frame(body, 1, 1)
	look.facing.turn(Vector2.UP)
	var from: float = body.position.x + body.drawn_off.x
	var wrong: Array[String] = []
	for frame: int in 60:
		var steps: int = roundi(stop_s / DT) if frame == 0 else 1
		_frame(body, steps, mini(steps, MOST_STEPS))
		if look.pose != PlayerPose.Pose.STANDING or look.facing.dir != Facing.Dir.UP:
			wrong.append("frame %d: %s %s, %.2f tiles/s" % [frame, PlayerPose.Pose.keys()[look.pose], Facing.Dir.keys()[look.facing.dir], look.facing.speed()])
	assert_almost_eq(from - body.position.x - body.drawn_off.x, (stop_s + 59.0 * DT) * TILE, 4.0, "the wind took them all that way")
	return wrong


func test_the_wind_walks_nobody_however_long_a_machine_stops() -> void:
	for screen: Array in SCREENS:
		for stop_s: float in [0.2, 0.4, 0.5, 0.6, 0.8, 1.0, 1.2, 1.5, 2.0]:
			var wrong: Array[String] = _wrong_after(screen[0], screen[1], stop_s)
			assert_eq(wrong, [] as Array[String], "%s of %d, stopped for %s s" % [Role.keys()[screen[0]], screen[1], stop_s])


## Nobody told a guest that another presses a way: one who does walk with the wind is seen to walk all the same, after a
## stop too.
func test_a_friend_who_walks_with_the_wind_is_seen_to_after_a_stop() -> void:
	for stop_s: float in [0.2, 0.3, 0.6, 1.0, 2.0]:
		var body := _friend(Role.REMOTE, FRIEND)
		var look := body.get_node(^"Look") as PlayerLook
		for frame: int in 60:
			_frame(body, 1, 1, Vector2(-1.5, 0.0))
		assert_eq([look.pose, look.facing.dir], [PlayerPose.Pose.WALK, Facing.Dir.LEFT])
		_frame(body, roundi(stop_s / DT), MOST_STEPS, Vector2(-1.5, 0.0))
		var stood: int = 0
		for frame: int in 60:
			_frame(body, 1, 1, Vector2(-1.5, 0.0))
			stood += int(look.pose != PlayerPose.Pose.WALK)
		# Farther than two tiles in one frame is a jump, which Facing looks at for as long as its window is.
		var jumps: bool = (1.5 + body.climate.wind_push.length()) * stop_s > Facing.TELEPORT_TILES
		assert_lte(stood, ceili(Facing.WINDOW_S / DT) if jumps else 0, "stopped for %s s: their legs go on" % stop_s)


# --- nobody lifts what the sea covers ---------------------------------------------------------------

func test_the_dead_lift_nothing_that_the_sea_covers() -> void:
	var session := CrossingRig.make_session(self, 2)
	session.clock = func() -> float: return now_s
	now_s = 100.0
	var ground := GridTerrain.new()
	ground.fill_rect(Rect2i(0, 0, 60, 60), DataEnums.Terrain.BEACH)
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		body.set_physics_process(false)
		body.player_input.enabled = false
		body.terrain = ground
		body.position = Vector2(200.0, 200.0)
	session.body(2).meters._die(DeathCause.OTHER)
	var crabs := Cangrejos.of(session)
	crabs.set_physics_process(false)
	assert_true(crabs.answer(2, Cangrejos.Ask.COME, CoopSession.HOST_ID))
	var at: Vector2 = crabs._crabs[2].at + Vector2(8.0, 8.0)
	var rope: WorldItem = session.spawn_pickup(&"rope", 3, at)
	rope.under_sea = true
	assert_false(crabs.answer(2, Cangrejos.Ask.CARRY), "no rope comes out of plain water on a crab's back")
	assert_true(session.anima.answer(session, 2, Anima.Act.NUDGE, at, now_s).is_empty(), "nor is it pushed to where it shows")
	assert_false(rope.is_queued_for_deletion())
	rope.under_sea = false
	assert_true(crabs.answer(2, Cangrejos.Ask.CARRY), "once the sea has run off it the crab has it")
	assert_true(rope.is_queued_for_deletion())


# --- who comes in as the sea rises --------------------------------------------------------------------

# The island's tide in `session`, with the hurricane that this process's one sky has.
func _tide(session: CoopSession, built: IslandLayout) -> TideKeeper:
	session.terrain = built.terrain
	session.climate.time_of_day_s = WeatherManager.time_of_day_s()
	var tide := TideKeeper.furnish(session, built, SANDBAR, 0)
	TideTakes.furnish(session, tide, null).set_process(false)
	var storm := HurricaneKeeper.new()
	storm.weather = HURRICANE
	storm.tuning = HurricaneTuning.standard()
	storm._sky = WeatherManager.sky
	session.add_child(storm)
	tide.set_surge(storm)
	return tide


# The first cells of `ring` that are beach on this island.
static func _of_ring(tide: TideKeeper, ring: int) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	for cell: Vector2i in tide.rings:
		if tide.rings[cell] == ring and tide._built.terrain.terrain_at(cell) == DataEnums.Terrain.BEACH:
			found.append(cell)
	return found


func test_who_comes_in_as_a_ring_rises_sees_only_what_it_takes_go_under() -> void:
	var sky: WorldSky = WeatherManager.sky
	sky.weather.start_weather(HURRICANE.id)
	var tuning := HurricaneTuning.standard()
	sky.advance(tuning.rises_at_s(HURRICANE, 1) + 1.0)
	net = NetHarness.new(self)
	var host := net.add_host()
	var tide := _tide(host, IslandLayout.build(SANDBAR))
	tide.step()
	assert_eq(tide.surge_level, 1)
	# Yuni sets a rope down in the shallows of the first ring once the sea has taken what lay there; another lies on dry sand.
	sky.advance(TideKeeper.TAKES_AFTER_S + 1.0)
	tide.step()
	var in_the_shallows := host.spawn_pickup(&"rope", 1, IslandLayout.cell_center(_of_ring(tide, 1)[0]))
	var on_the_sand := host.spawn_pickup(&"rope", 1, IslandLayout.cell_center(_of_ring(tide, 2)[0]))
	var names: Array[StringName] = [in_the_shallows.name, on_the_sand.name]
	sky.advance(tuning.rises_at_s(HURRICANE, 2) + 2.0 - tide.surge.elapsed_s())
	tide.step()
	assert_eq(tide.surge_level, 2)
	assert_eq([tide.is_taking(in_the_shallows), tide.is_taking(on_the_sand)], [false, true], "the host takes what lay on the sand")
	# Papo comes in now: he has the ropes before his island is up.
	var papo := await net.join()
	assert_not_null(papo)
	if papo == null:
		return
	var his := func(nth: int) -> WorldItem: return papo.pickups.get_node_or_null(NodePath(names[nth])) as WorldItem
	assert_true(await wait_until(func() -> bool: return his.call(0) != null and his.call(1) != null, SYNC_S))
	var own := _tide(papo, IslandLayout.build(SANDBAR))
	own.step()
	assert_eq(own.surge_level, 2, "every ring that has risen is under for him at once")
	assert_eq([own.is_taking(his.call(0)), own.is_taking(his.call(1))], [false, true], "and he takes from him what the host does")
	assert_eq(own.live.terrain_at(_of_ring(own, 1)[0]), DataEnums.Terrain.SHALLOWS)
