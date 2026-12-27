extends GutTest
## la-misma-noche over ENet on localhost (NetHarness), a host and one client at night by the client's small fire:
## a friend is offered the energy that the wood left can pay, as the host is, and not what a fire that never dies
## would.

const SPAWNS: Array[Vector2] = [Vector2(40.0, 56.0), Vector2(56.0, 56.0), Vector2(200.0, 56.0), Vector2(280.0, 56.0)]
const TIMEOUT_S: float = 5.0

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	RestKeeper._set_engine_rate(1.0)
	net.teardown()


func _setup(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	session.climate.phase = DataEnums.DayPhase.NIGHT
	session.climate.time_of_day_s = DayClock.NIGHT_START_S
	var keeper := RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(_rate: float) -> void: pass
	keeper.threat_source = func() -> bool: return false
	session.add_child(keeper)
	keeper.setup(session)


func _keeper(session: CoopSession) -> RestKeeper:
	return session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper


func _copy(session: CoopSession) -> Fire:
	for node: Node in session.entities.get_children():
		if node is Fire:
			return node as Fire
	return null


# The hint of `session`'s own player by `fire`. Both sessions share this test's tree, and its lit fires with it, so
# the other's copy of the fire is out of them meanwhile.
func _offer(session: CoopSession, fire: Fire, other: Fire) -> String:
	other.remove_from_group(PlayerBody.FIRE_GROUP)
	assert_true(fire.is_in_group(PlayerBody.FIRE_GROUP))
	var line: String = _keeper(session).hint_text()
	other.add_to_group(PlayerBody.FIRE_GROUP)
	return line


func test_a_friend_is_offered_what_the_wood_can_pay() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var maker := host.body(net.peer_id(client))
	maker.inventory.add(&"driftwood", 2)
	maker.inventory.add(&"dry_grass", 1)
	var fire := maker.crafter.make_on_ground(maker.position) as Fire
	assert_not_null(fire)
	if fire == null:
		return
	assert_true(await wait_until(func() -> bool: return _copy(client) != null and _copy(client).tens_left > 0, TIMEOUT_S), "the friend's screen knows how long it burns")
	fire.set_physics_process(false)
	fire.burn_left_s = 70.0
	fire._physics_process(0.0)
	assert_false(fire.low, "not yet what a client was told before")
	assert_true(await wait_until(func() -> bool: return _copy(client).tens_left == 7, TIMEOUT_S))
	var own := net.own_body(client)
	for body: PlayerBody in [host.body(1), maker, own]:
		body.meters.energy = 0.0
	assert_eq(_offer(host, fire, _copy(client)), "[R] Acostarte a dormir (Energía +49)")
	assert_eq(_offer(client, _copy(client), fire), "[R] Acostarte a dormir (Energía +49)", "the same number on both screens")
	# al-despertar: a stomach that may empty in the ten seconds a client does not know is counted as empty there.
	fire.burn_left_s = 79.0
	fire._physics_process(0.0)
	for body: PlayerBody in [host.body(1), maker, own]:
		body.meters.energy = 10.0
		body.meters.hunger = 74.0 * body.meters.tuning.hunger_per_s
	assert_eq(_offer(host, fire, _copy(client)), "[R] Acostarte a dormir (Energía +40, Salud -1 de hambre)")
	assert_eq(_offer(client, _copy(client), fire), "[R] Acostarte a dormir (Energía +40, Salud -2 de hambre)", "never better than the host's")
	for body: PlayerBody in [host.body(1), maker, own]:
		body.meters.hunger = 100.0
	# In its last seconds the friend is promised nothing, where one more minute used to be.
	fire.burn_left_s = 8.0
	fire._physics_process(0.0)
	assert_true(await wait_until(func() -> bool: return _copy(client).tens_left == 0, TIMEOUT_S))
	own.meters.energy = 0.0
	assert_eq(_offer(client, _copy(client), fire), "[R] Acostarte a dormir")
