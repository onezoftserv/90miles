extends GutTest
## botella-al-mar (island-generation "The bottle's wreck") over ENet on localhost (NetHarness): the
## wreck the host lays on the island after a found bottle reaches the client through
## `receive_wreck`, on the host's cell, with the pole drawn there; a player who joins after the
## wreck was laid is told of it once their island has loaded; a wreck not shaped like one is dropped
## by the client; and a client's own `receive_wreck` sent to the host is refused. Each branch builds
## the island, the IslandTravel and the bottle keeper the way the shell does.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 6.0
const REEF: StringName = &"reef_traps"

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.with_creatures = false
	session.get_parent().add_child(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.furnish(session)
	var travel := IslandTravel.new()
	travel.name = "Travel"
	session.add_child(travel)
	travel.setup(session, island)
	BotellaKeeper.attach(travel)


func _travel(session: CoopSession) -> IslandTravel:
	return session.get_node("Travel") as IslandTravel


func _keeper(session: CoopSession) -> BotellaKeeper:
	return BotellaKeeper.of(session)


func _on_reef(session: CoopSession) -> bool:
	return _travel(session).history.current_id() == REEF and _travel(session).history.current_index() == 2


# Whether `session`'s keeper holds the host's wreck, on the island this peer stands on, with its pole.
func _holds_wreck(session: CoopSession, host: CoopSession) -> bool:
	var theirs := _keeper(session)
	var mine := _keeper(host)
	return _on_reef(session) and theirs.wreck_index == mine.wreck_index \
			and theirs.wreck_cell == mine.wreck_cell and theirs.marker() != null


func test_the_hosts_wreck_reaches_the_client_on_the_same_cell() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var mine := _keeper(host)
	var theirs := _keeper(client)
	assert_not_null(theirs, "the client's run has its bottle keeper at the host's path")
	mine.found(net.peer_id(client))
	theirs.found(1)
	assert_true(mine.owed, "the host owes the party a wreck")
	assert_false(theirs.owed, "a client keeps no debt of its own")
	_travel(host).travel(REEF)
	var laid := func() -> bool: return _on_reef(host) and mine.wreck_cell != BotellaKeeper.NO_CELL
	assert_true(await wait_until(laid, TIMEOUT_S), "the host lays the wreck on the reef")
	assert_eq(mine.wreck_index, _travel(host).history.current_index())
	assert_eq(mine.sent_count, 1, "one message, to the client")
	assert_true(await wait_until(func() -> bool: return _holds_wreck(client, host), TIMEOUT_S), "the client has the host's wreck")
	assert_eq(theirs.wreck_index, _travel(client).history.current_index(), "on the island it stands on")
	assert_eq(theirs.marker().position, mine.marker().position, "its pole where the host's stands")
	assert_eq(theirs.marker().position, IslandLayout.cell_center(mine.wreck_cell))
	await wait_physics_frames(5)
	assert_eq(theirs.sent_count, 0, "a client sends nothing")
	assert_eq(mine.sent_count, 1, "and the host told it once")


func test_a_player_who_joins_after_the_wreck_is_told_of_it() -> void:
	var host := net.add_host(_setup)
	var mine := _keeper(host)
	mine.found(1)
	_travel(host).travel(REEF)
	var laid := func() -> bool: return _on_reef(host) and mine.wreck_cell != BotellaKeeper.NO_CELL
	assert_true(await wait_until(laid, TIMEOUT_S), "the host lays the wreck alone")
	assert_eq(mine.sent_count, 0, "with nobody to tell")
	var joiner := await net.join(_setup)
	assert_not_null(joiner)
	if joiner == null:
		return
	assert_true(await wait_until(func() -> bool: return _holds_wreck(joiner, host), TIMEOUT_S), "the joiner has the host's wreck")
	assert_eq(mine.sent_count, 1, "told once it joined")
	assert_eq(_keeper(joiner).marker().position, mine.marker().position, "its pole where the host's stands")


func test_a_client_drops_a_wreck_not_shaped_like_one() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var client_id: int = net.peer_id(client)
	var mine := _keeper(host)
	var theirs := _keeper(client)
	mine.receive_wreck.rpc_id(client_id, 0, Vector2i(3, 3))
	mine.receive_wreck.rpc_id(client_id, 2, Vector2i(-1, 3))
	mine.receive_wreck.rpc_id(client_id, 2, Vector2i(3, 5000))
	# Reliable messages arrive in order: once this one is in, the three before it were read.
	mine.receive_wreck.rpc_id(client_id, 5, Vector2i(3, 3))
	assert_true(await wait_until(func() -> bool: return theirs.wreck_index == 5, TIMEOUT_S), "the well-shaped wreck arrives")
	assert_eq(theirs.wreck_cell, Vector2i(3, 3), "and only it was taken")
	assert_null(theirs.marker(), "no pole: the wreck lies on another island")


func test_a_client_cannot_tell_the_host_of_a_wreck() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var mine := _keeper(host)
	var theirs := _keeper(client)
	theirs.receive_wreck.rpc_id(1, 5, Vector2i(3, 3))
	await wait_seconds(0.3)
	assert_eq(mine.wreck_index, -1, "the host keeps no wreck")
	assert_eq(mine.wreck_cell, BotellaKeeper.NO_CELL)
	assert_null(mine.marker())
	assert_engine_error("not allowed", "the host's engine refuses a non-authority call")
