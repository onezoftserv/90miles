extends GutTest
## cada-cual-en-su-fila for a host and clients over ENet on localhost (NetHarness): with two at one fire, whoever stands
## on it has the flame, the fish and the pot before them and whoever stands in front of it has them behind, on every
## screen; and what a guest takes again while it still flies to the sticks turns round in the air on every screen, one
## fish at every moment, whichever comes first, the flight or the state.

const SPAWNS: Array[Vector2] = [Vector2(136.0, 136.0), Vector2(168.0, 136.0), Vector2(200.0, 136.0), Vector2(232.0, 136.0)]
const HOST: int = CoopSession.HOST_ID
const TIMEOUT_S: float = 6.0
const FISH: StringName = &"fish_raw"

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()
	WeatherManager.stop()


# The same beach on every peer; as the shell opens a run, what a client hears as it joins is never empty.
func _beach(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	var terrain := GridTerrain.new()
	terrain.default_terrain = DataEnums.Terrain.BEACH
	session.terrain = terrain
	session.world_state = {"run_seed": 7}


func _party(guests: int) -> Array[CoopSession]:
	var all: Array[CoopSession] = [net.add_host(_beach)]
	for i: int in guests:
		var client := await net.join(_beach)
		assert_not_null(client)
		if client == null:
			return [] as Array[CoopSession]
		all.append(client)
	assert_true(await net.settle())
	net.silence_input()
	return all


# A lit fire at `at` that every screen has; its name.
func _fire(all: Array[CoopSession], at: Vector2) -> NodePath:
	var fire := all[0].spawn_structure(GameState.content.get_entry(&"recipes", &"fire") as RecipeData, at) as Fire
	fire.light()
	var path := NodePath(String(fire.name))
	assert_true(await wait_until(func() -> bool: return all.all(func(session: CoopSession) -> bool: return session.entities.has_node(path)), TIMEOUT_S))
	return path


# The host puts `peer`'s body at `at`, and every screen has it there.
func _put(all: Array[CoopSession], peer: int, at: Vector2) -> void:
	all[0].body(peer).position = at
	var there := func() -> bool:
		return all.all(func(session: CoopSession) -> bool: return session.body(peer).position.distance_to(at) < 0.5)
	assert_true(await wait_until(there, TIMEOUT_S), "%d stands at %s on every screen" % [peer, at])


func _named(session: CoopSession) -> String:
	return String(session.get_parent().name)


# Whether each thing `fire` draws is before `body` (1), or behind them (-1), all alike; 0 when they are not.
func _side(fire: Fire, body: PlayerBody) -> int:
	var before: int = 0
	var drawn: Array[Node2D] = [fire.get_node(^"Look") as Node2D, fire.roast, fire.pot]
	for part: Node2D in drawn:
		before += 1 if DrawOrder.drawn_after(part, body) else -1
	return signi(before) if absi(before) == drawn.size() else 0


func test_with_more_than_one_at_a_fire_each_is_on_their_own_side_of_it_on_every_screen() -> void:
	var all := await _party(2)
	if all.is_empty():
		return
	var cook: int = net.peer_id(all[1])
	var friend: int = net.peer_id(all[2])
	var at := Vector2(180.0, 200.0)
	var path: NodePath = await _fire(all, at)
	await _put(all, cook, at + Vector2(0.0, 4.0))
	# In front of them both, on it too, and behind it; and the host by its side, on their own row.
	for friend_at: Array in [[Vector2(1.0, 12.0), -1], [Vector2(1.0, 14.0), -1], [Vector2(-2.0, 18.0), -1], [Vector2(3.0, 8.0), 1], [Vector2(0.0, -10.0), 1]]:
		await _put(all, friend, at + (friend_at[0] as Vector2))
		for side: Array in [[Vector2(14.0, 11.0), -1], [Vector2(-14.0, -6.0), 1]]:
			await _put(all, HOST, at + (side[0] as Vector2))
			for session: CoopSession in all:
				var fire := session.entities.get_node(path) as Fire
				var told: String = "%s, the friend at %s, the host at %s" % [_named(session), friend_at[0], side[0]]
				var settled := func() -> bool:
					return [_side(fire, session.body(cook)), _side(fire, session.body(friend)), _side(fire, session.body(HOST))] == [1, friend_at[1], side[1]]
				assert_true(await wait_until(settled, TIMEOUT_S), told)
	# Whoever stood on it goes: the friend in front of it is where they were.
	await _put(all, friend, at + Vector2(1.0, 12.0))
	await _put(all, cook, at + Vector2(40.0, 4.0))
	for session: CoopSession in all:
		var fire := session.entities.get_node(path) as Fire
		assert_true(await wait_until(func() -> bool: return (fire.get_node(^"Look") as StructureLook).row() == fire.global_position.y, TIMEOUT_S), "%s: it is on its own row" % _named(session))
		assert_eq(_side(fire, session.body(friend)), -1, _named(session))


# The fish that is seen in `session`: on its way there, on its way back, and on the sticks.
func _fishes(session: CoopSession, sticks: Asador) -> int:
	var seen: int = sticks._seen
	for child: Node in session.get_children():
		if not child.is_queued_for_deletion() and (child is TakeFly or (child is PutFly and (child as PutFly).visible)):
			seen += 1
	return seen


func _flight(session: CoopSession, kind: Variant) -> Node2D:
	for child: Node in session.get_children():
		if is_instance_of(child, kind) and not child.is_queued_for_deletion():
			return child as Node2D
	return null


func test_what_a_guest_takes_again_in_the_air_turns_round_on_every_screen() -> void:
	var all := await _party(2)
	if all.is_empty():
		return
	var id: int = net.peer_id(all[1])
	var at := Vector2(180.0, 200.0)
	var path: NodePath = await _fire(all, at)
	await _put(all, id, at + Vector2(-14.0, 0.0))
	var cook := all[0].body(id)
	var sticks: Array[Asador] = []
	for session: CoopSession in all:
		sticks.append((session.entities.get_node(path) as Fire).roast)
	cook.inventory.from_net([])
	cook.inventory.add(FISH, 1)
	cook.held_slot = 0
	# Stepped by hand, however long this machine's frames are (a node starts processing as it is ready).
	var hold := func(node: Node) -> void:
		if node is PutFly or node is TakeFly:
			node.ready.connect(node.set_process.bind(false), CONNECT_ONE_SHOT)
	get_tree().node_added.connect(hold)
	var twice: Array[String] = []
	var watch := func() -> void:
		for index: int in all.size():
			if _fishes(all[index], sticks[index]) > 1:
				twice.append(_named(all[index]))
	get_tree().process_frame.connect(watch)
	assert_true(sticks[0].put_from(cook))
	var was: Array[Vector2] = []
	for index: int in all.size():
		var session: CoopSession = all[index]
		# The state is there, and the fish on its way.
		assert_true(await wait_until(func() -> bool: return _flight(session, PutFly) != null and sticks[index].count == 1, TIMEOUT_S), "%s: it flies" % _named(session))
		var fly := _flight(session, PutFly) as PutFly
		fly.step(PutFly.LIFE_S * 0.3 * (index + 1))
		assert_true(fly.progress() < 1.0 and fly.visible)
		was.append(fly._at)
	sticks[0].interactable.use(cook)
	assert_eq(cook.inventory.count_id(FISH), 1)
	for index: int in all.size():
		var session: CoopSession = all[index]
		assert_true(await wait_until(func() -> bool: return _flight(session, TakeFly) != null, TIMEOUT_S), "%s: it comes back" % _named(session))
		assert_eq((_flight(session, TakeFly) as TakeFly).from, was[index], "%s: from where it was in the air" % _named(session))
		assert_eq(_fishes(session, sticks[index]), 1, _named(session))
	assert_true(await wait_until(func() -> bool: return sticks.all(func(one: Asador) -> bool: return one.count == 0), TIMEOUT_S))
	for index: int in all.size():
		var session: CoopSession = all[index]
		(_flight(session, PutFly) as PutFly).step(PutFly.LONG_S)
		assert_eq(_fishes(session, sticks[index]), 1, "%s: nothing went on to the sticks" % _named(session))
		(_flight(session, TakeFly) as TakeFly).step(TakeFly.LONG_S)
	await wait_physics_frames(3)
	for index: int in all.size():
		assert_eq(_fishes(all[index], sticks[index]), 0, "%s: it is in the bag" % _named(all[index]))
	get_tree().process_frame.disconnect(watch)
	get_tree().node_added.disconnect(hold)
	assert_eq(twice, [] as Array[String], "one fish at every moment")
