extends GutTest
## que-se-vea-el-pescao for a host and clients over ENet on localhost (NetHarness): a guest who cooks where they stand
## has the fish before them on every screen, the flight to the sticks and the one off them too; what a guest sets down as
## they walk goes on with their hand on every screen, as far as that screen has them, and lies where the host put it; and
## the box on the raft is on its own row for a guest, who sees go in what the host stows.

const RAFT_SCENE: PackedScene = preload("res://scenes/structures/raft.tscn")
const SPAWNS: Array[Vector2] = [Vector2(136.0, 136.0), Vector2(168.0, 136.0), Vector2(200.0, 136.0), Vector2(232.0, 136.0)]
const HOST: int = CoopSession.HOST_ID
const RAFT_CELL: Vector2i = Vector2i(24, 9)
const TIMEOUT_S: float = 6.0
const FISH: StringName = &"fish_raw"
const COCO: StringName = &"coco"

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


func _beach_with_a_raft(session: CoopSession) -> void:
	_beach(session)
	var raft := RAFT_SCENE.instantiate() as Raft
	raft.name = "Raft"
	raft.position = IslandLayout.cell_center(RAFT_CELL)
	session.add_child(raft)
	raft.on_built(GameState.content.get_entry(&"recipes", &"raft") as RecipeData)


func _party(setup: Callable, guests: int) -> Array[CoopSession]:
	var all: Array[CoopSession] = [net.add_host(setup)]
	for i: int in guests:
		var client := await net.join(setup)
		assert_not_null(client)
		if client == null:
			return [] as Array[CoopSession]
		all.append(client)
	assert_true(await net.settle())
	net.silence_input()
	return all


# The host puts `peer`'s body at `at`, and every screen has it there.
func _put(all: Array[CoopSession], peer: int, at: Vector2) -> void:
	all[0].body(peer).position = at
	var there := func() -> bool:
		return all.all(func(session: CoopSession) -> bool: return (session.body(peer).position + session.body(peer).drawn_off).distance_to(at) < 1.5)
	assert_true(await wait_until(there, TIMEOUT_S), "%d stands at %s on every screen" % [peer, at])


func _flight(session: CoopSession, kind: Variant) -> Node2D:
	for child: Node in session.get_children():
		if is_instance_of(child, kind) and not child.is_queued_for_deletion():
			return child as Node2D
	return null


func _named(session: CoopSession) -> String:
	return String(session.get_parent().name)


func test_a_guest_who_cooks_where_they_stand_has_it_before_them_on_every_screen() -> void:
	var all := await _party(_beach, 2)
	if all.is_empty():
		return
	var id: int = net.peer_id(all[1])
	var cook := all[0].body(id)
	var fire := all[0].spawn_structure(GameState.content.get_entry(&"recipes", &"fire") as RecipeData, cook.position + Vector2(0.0, 40.0)) as Fire
	fire.light()
	var path := NodePath(String(fire.name))
	assert_true(await wait_until(func() -> bool: return all.all(func(session: CoopSession) -> bool: return session.entities.has_node(path)), TIMEOUT_S))
	await _put(all, id, fire.position + Vector2(0.0, 4.0))
	cook.inventory.from_net([])
	cook.inventory.add(FISH, 1)
	cook.held_slot = 0
	var flown: Dictionary[String, int] = {}
	var under: Array[String] = []
	var watch := func() -> void:
		for session: CoopSession in all:
			var fly: Node2D = _flight(session, PutFly)
			if fly != null and (fly as PutFly).progress() > 0.0:
				flown[_named(session)] = flown.get(_named(session), 0) + 1
				if fly.z_index <= session.body(id).z_index:
					under.append(_named(session))
	get_tree().process_frame.connect(watch)
	assert_true(fire.roast.put_from(cook))
	for session: CoopSession in all:
		var over := session.entities.get_node(path) as Fire
		var hangs := func() -> bool: return over.roast._seen == 1 and _flight(session, PutFly) == null
		assert_true(await wait_until(hangs, TIMEOUT_S), "%s: it hangs there" % _named(session))
		await wait_process_frames(2)
		for drawn: Node2D in [over.get_node(^"Look"), over.roast, over.pot]:
			assert_true(DrawOrder.drawn_after(drawn, session.body(id)), "%s: they stand on the fire, and its %s is before them" % [_named(session), drawn.name])
	get_tree().process_frame.disconnect(watch)
	assert_eq(flown.size(), 3, "every screen saw it fly")
	assert_eq(under, [] as Array[String], "and before them")
	# Off again: from the bar, on every screen.
	var first: Dictionary[String, Vector2] = {}
	var see := func(node: Node) -> void:
		if node is TakeFly:
			first[_named(node.get_parent() as CoopSession)] = (node as TakeFly).from
	get_tree().node_added.connect(see)
	fire.roast.interactable.use(cook)
	assert_true(await wait_until(func() -> bool: return first.size() == 3, TIMEOUT_S), "every screen sees it come off")
	get_tree().node_added.disconnect(see)
	for session: CoopSession in all:
		var over := session.entities.get_node(path) as Fire
		assert_eq(first.get(_named(session), Vector2.INF), over.global_position + Vector2(0.0, Asador.ART_RISE_PX), "%s: from the bar" % _named(session))
	await wait_seconds(TakeFly.LONG_S)


func test_what_a_guest_sets_down_as_they_walk_goes_with_their_hand_on_every_screen() -> void:
	var all := await _party(_beach, 2)
	if all.is_empty():
		return
	var id: int = net.peer_id(all[1])
	all[0].body(id).inventory.from_net([])
	all[0].body(id).inventory.add(FISH, 1)
	var from: Dictionary[String, float] = {}
	for session: CoopSession in all:
		from[_named(session)] = session.body(id).position.x
	net.own_body(all[1]).intent = MoveIntent.create(Vector2.RIGHT)
	var walks := func() -> bool:
		return all.all(func(session: CoopSession) -> bool: return session.body(id).position.x > from[_named(session)] + 20.0)
	assert_true(await wait_until(walks, TIMEOUT_S), "they walk on every screen")
	# Stepped by hand from here on, however long this machine's frames are (a node starts processing as it is ready).
	var hold := func(node: Node) -> void:
		if node is WorldItem:
			node.ready.connect(node.set_process.bind(false), CONNECT_ONE_SHOT)
	get_tree().node_added.connect(hold)
	var let_go: WorldItem = all[0].set_down_for(id, 0)
	assert_not_null(let_go)
	var rests: Vector2 = let_go.position
	for session: CoopSession in all:
		assert_true(await wait_until(func() -> bool: return session.pickups.get_child_count() == 1, TIMEOUT_S), "%s: it is let go of" % _named(session))
		var laid := session.pickups.get_child(0) as WorldItem
		var walker := session.body(id)
		assert_same(laid.giver, walker, "%s: out of their hand" % _named(session))
		var on := func() -> bool: return PutFly.low_hand_of(walker, laid.giver_way).x > laid._hand_was.x + 6.0
		assert_true(await wait_until(on, TIMEOUT_S), "%s: they walk on" % _named(session))
		laid.step(WorldItem.LAY_S / 4.0)
		var hand: Vector2 = PutFly.low_hand_of(walker, laid.giver_way)
		assert_gt(laid.low_hand.x, laid._hand_was.x + 5.0, "%s: the hand it leaves goes on with them" % _named(session))
		assert_lte(laid.low_hand.distance_to(laid._hand_was), WorldItem.HAND_GOES_PX + 0.01, _named(session))
		assert_almost_eq(laid.low_hand.y, hand.y, 1.0, "%s: as low as it is there" % _named(session))
	get_tree().node_added.disconnect(hold)
	net.own_body(all[1]).intent = MoveIntent.new()
	for session: CoopSession in all:
		var laid := session.pickups.get_child(0) as WorldItem
		for i: int in 4:
			laid.step(0.2)
		assert_null(laid.giver, "%s: it has left them" % _named(session))
		assert_eq(laid.look.position, Vector2.ZERO, "%s: and lies" % _named(session))
		assert_eq(laid.position, rests, "%s: where the host put it" % _named(session))
	# Who joins now finds it lying there: nobody lets go of it.
	var late := await net.join(_beach)
	assert_not_null(late)
	if late != null:
		assert_true(await wait_until(func() -> bool: return late.pickups.get_child_count() == 1, TIMEOUT_S))
		assert_eq((late.pickups.get_child(0) as WorldItem).look.z_index, 0)
		assert_eq((late.pickups.get_child(0) as WorldItem).position, rests)


func test_a_guest_sees_what_the_host_stows_go_over_their_head_into_the_box() -> void:
	var all := await _party(_beach_with_a_raft, 1)
	if all.is_empty():
		return
	(all[0].get_node(^"Raft") as Raft).refit([&"raft_cajon"] as Array[StringName])
	var boxes := func() -> bool: return all.all(func(session: CoopSession) -> bool: return (session.get_node(^"Raft") as Raft).locker != null)
	assert_true(await wait_until(boxes, TIMEOUT_S), "both have the box")
	var box: RaftLocker = (all[0].get_node(^"Raft") as Raft).locker
	await _put(all, HOST, box.global_position + Vector2(0.0, 7.0))
	for session: CoopSession in all:
		assert_true((session.get_node(^"Raft") as Raft).y_sort_enabled, "%s: each part of it is on its own row" % _named(session))
		(session.body(HOST).get_node(^"Look") as PlayerLook).facing.turn(Vector2.UP)
	var giver := all[0].body(HOST)
	giver.inventory.from_net([])
	giver.inventory.add(COCO, 1)
	# Stepped by hand, however long this machine's frames are.
	var hold := func(node: Node) -> void:
		if node is PutFly:
			node.ready.connect(node.set_process.bind(false), CONNECT_ONE_SHOT)
	get_tree().node_added.connect(hold)
	assert_eq(box.put_from(giver, 0), 1)
	for session: CoopSession in all:
		assert_true(await wait_until(func() -> bool: return _flight(session, PutFly) != null, TIMEOUT_S), "%s: it goes in" % _named(session))
		var fly := _flight(session, PutFly) as PutFly
		var top: float = 0.0
		for i: int in 10:
			fly.step(PutFly.LONG_S / 10.0)
			top = minf(top, fly._at.y - session.body(HOST).global_position.y)
		assert_lt(top, -28.0, "%s: over the head of whoever stands before the box" % _named(session))
		assert_eq(fly._at, ((session.get_node(^"Raft") as Raft).locker.global_position + RaftLocker.MOUTH_PX).round(), "%s: and in at its mouth" % _named(session))
	get_tree().node_added.disconnect(hold)
