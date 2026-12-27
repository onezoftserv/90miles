extends GutTest
## de-la-mano-al-sitio (art-pass "What is put in goes out of the hands"; crafting-inventory "Setting a stack down",
## "A finished build puffs and lands") for a host and clients over ENet on localhost (NetHarness): what one of them puts
## into a site leaves their hands on every screen, theirs and that of a third who only watches, and is nowhere seen in the
## site before it has come; what they set down goes down from their hand on every screen; and a player who joins later finds
## it all lying there, with nobody letting go of anything.

const SPAWNS: Array[Vector2] = [Vector2(136.0, 136.0), Vector2(168.0, 136.0), Vector2(200.0, 136.0), Vector2(232.0, 136.0)]
const T := DataEnums.Terrain
const TIMEOUT_S: float = 6.0
const BOARD: StringName = &"driftwood"
const ROPE: StringName = &"rope"

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()
	WeatherManager.stop()


# The same beach on every peer, with a raft's site on it, as the islands place one.
func _beach(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	var terrain := GridTerrain.new()
	terrain.default_terrain = T.BEACH
	session.terrain = terrain


# As the shell opens a run: what a client hears as it joins is never empty.
func _run(session: CoopSession) -> void:
	_beach(session)
	session.world_state = {"run_seed": 7}


func _place_sites() -> void:
	for session: CoopSession in net.sessions:
		_place_site(session)


func _place_site(session: CoopSession) -> BuildSite:
	var site := (load("res://scenes/structures/build_site.tscn") as PackedScene).instantiate() as BuildSite
	site.name = "RaftSite"
	site.recipe = GameState.content.get_entry(&"recipes", &"raft") as RecipeData
	site.synced = true
	site.position = Vector2(168.0, 120.0)
	session.add_child(site)
	return site


func _site(session: CoopSession) -> BuildSite:
	return session.get_node(^"RaftSite") as BuildSite


func _pieces(session: CoopSession) -> Dictionary[StringName, int]:
	var look := _site(session).get_node(NodePath(String(StructureLook.NODE_NAME))) as StructureLook
	return look.pieces.lying if look.pieces != null else {} as Dictionary[StringName, int]


func _flies(session: CoopSession) -> Array[PutFly]:
	var found: Array[PutFly] = []
	for child: Node in session.get_children():
		if child is PutFly and not child.is_queued_for_deletion():
			found.append(child as PutFly)
	return found


func _look(body: PlayerBody) -> PlayerLook:
	return body.get_node(^"Look") as PlayerLook


func test_what_a_client_puts_in_leaves_its_hands_on_every_screen() -> void:
	var host := net.add_host(_run)
	var client := await net.join(_beach)
	var third := await net.join(_beach)
	assert_not_null(client)
	assert_not_null(third)
	if client == null or third == null:
		return
	_place_sites()
	assert_true(await net.settle())
	net.silence_input()
	var id: int = net.peer_id(client)
	var builder := host.body(id)
	builder.inventory.from_net([])
	builder.inventory.add(BOARD, 2)
	builder.inventory.add(ROPE, 1)
	var early: Array[String] = []
	var most: Dictionary[String, int] = {}
	var bent: Dictionary[String, bool] = {}
	# Every frame from here on, on every screen: what is on its way is not seen in the site.
	var watch := func() -> void:
		for session: CoopSession in net.sessions:
			var key: String = String(session.get_parent().name)
			var flying: Array[PutFly] = _flies(session)
			most[key] = maxi(most.get(key, 0), flying.size())
			bent[key] = bent.get(key, false) or _look(session.body(id)).gesture.now == BodyGesture.TAKE
			for fly: PutFly in flying:
				if _pieces(session).get(fly.item_id, 0) > fly.had:
					early.append("%s: %s" % [key, fly.item_id])
	get_tree().process_frame.connect(watch)
	assert_eq(_site(host).deposit(builder), 3, "the host takes it")
	for session: CoopSession in net.sessions:
		var all_in := func() -> bool:
			return _flies(session).is_empty() and _pieces(session).get(BOARD, 0) == 2 and _pieces(session).get(ROPE, 0) == 1
		assert_true(await wait_until(all_in, TIMEOUT_S), "%s sees it all in the site" % session.get_parent().name)
	get_tree().process_frame.disconnect(watch)
	assert_eq(early, [] as Array[String], "never before it came")
	assert_eq(most.size(), 3)
	for key: String in most:
		assert_eq(most[key], 2, "%s: one picture a kind" % key)
		assert_true(bent[key], "%s sees them bend to it" % key)


func test_who_joins_later_finds_it_in_the_site_and_no_picture_of_it() -> void:
	var host := net.add_host(_run)
	var late := net.add_silent_client(_beach)
	_place_sites()
	assert_true(await net.wait_connected(late))
	host.body(CoopSession.HOST_ID).player_input.enabled = false
	host.body(CoopSession.HOST_ID).inventory.from_net([])
	host.body(CoopSession.HOST_ID).inventory.add(BOARD, 3)
	_site(host).deposit(host.body(CoopSession.HOST_ID))
	host.body(CoopSession.HOST_ID).inventory.add(ROPE, 2)
	assert_not_null(host.set_down_for(CoopSession.HOST_ID, 0))
	late.start()
	var there := func() -> bool:
		return late.body(CoopSession.HOST_ID) != null and _pieces(late).get(BOARD, 0) == 3 and late.pickups.get_child_count() == 1
	assert_true(await wait_until(there, TIMEOUT_S), "it lies there for them too")
	assert_eq(_flies(late).size(), 0)
	assert_false((late.pickups.get_child(0) as WorldItem).low_hand.is_finite(), "nobody lets go of what lay there")


func test_a_stack_set_down_leaves_the_hand_on_every_screen() -> void:
	var host := net.add_host(_run)
	var client := await net.join(_beach)
	var third := await net.join(_beach)
	assert_not_null(client)
	assert_not_null(third)
	if client == null or third == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var id: int = net.peer_id(client)
	for session: CoopSession in net.sessions:
		var known := func() -> bool: return not session.world_state.is_empty() or session == host
		assert_true(await wait_until(known, TIMEOUT_S))
		_look(session.body(id)).facing.turn(Vector2.RIGHT)
	LightKeeper.of(host).set_facing(host.body(id), Vector2.RIGHT)
	host.body(id).inventory.from_net([])
	host.body(id).inventory.add(ROPE, 2)
	assert_not_null(host.set_down_for(id, 0))
	for session: CoopSession in net.sessions:
		var who: String = String(session.get_parent().name)
		assert_true(await wait_until(func() -> bool: return session.pickups.get_child_count() == 1, TIMEOUT_S), who)
		var laid := session.pickups.get_child(0) as WorldItem
		assert_true(laid.low_hand.is_finite(), "%s sees it leave a hand" % who)
		assert_gt(laid.low_hand.x, session.body(id).position.x, "%s: on the side they face there" % who)
		assert_gt(laid.position.x, session.body(id).position.x, "%s: and go down on that side" % who)


func test_a_client_sees_the_heap_become_half_a_raft_with_its_puff_and_one_who_joins_then_does_not() -> void:
	var host := net.add_host(_run)
	var client := await net.join(_beach)
	assert_not_null(client)
	if client == null:
		return
	_place_sites()
	assert_true(await net.settle())
	var puffs: Dictionary[String, int] = {}
	var count := func(node: Node) -> void:
		if node is BuildPuff:
			var key: String = String(node.get_parent().get_parent().name)
			puffs[key] = puffs.get(key, 0) + 1
	get_tree().node_added.connect(count)
	var site := _site(host)
	site.put_in({&"inner_tube": 9, BOARD: 99, ROPE: 99})
	assert_true(await wait_until(func() -> bool: return _site(client).inputs_complete(), TIMEOUT_S))
	await wait_process_frames(2)
	site.work(0.6)
	var half := func() -> bool: return _site(client).progress() > 0.5
	assert_true(await wait_until(half, TIMEOUT_S))
	await wait_process_frames(2)
	var late := await net.join(func(session: CoopSession) -> void:
		_beach(session)
		_place_site.call_deferred(session))
	assert_not_null(late)
	if late != null:
		assert_true(await wait_until(func() -> bool: return _site(late).progress() > 0.5, TIMEOUT_S))
		await wait_process_frames(3)
	get_tree().node_added.disconnect(count)
	assert_eq(puffs, {"Host": 1, "Client1": 1} as Dictionary[String, int])
