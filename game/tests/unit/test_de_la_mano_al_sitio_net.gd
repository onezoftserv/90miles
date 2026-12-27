extends GutTest
## de-la-mano-al-sitio (art-pass "What is put in goes out of the hands"; crafting-inventory "Setting a stack down",
## "A finished build puffs and lands") for a host and clients over ENet on localhost (NetHarness): what one of them puts
## into a site leaves their hands on every screen, theirs and that of a third who only watches, and is nowhere seen in the
## site before it has come; what they set down goes down from their hand on every screen; a player who joins later finds
## it all lying there, with nobody letting go of anything; and who works on the raft is known by it on every screen, by the
## words beside the meters and by the beat of the knocks.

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


func test_who_works_the_raft_is_known_by_it_on_every_screen() -> void:
	var host := net.add_host(_run)
	var client := await net.join(_beach)
	assert_not_null(client)
	if client == null:
		return
	_place_sites()
	assert_true(await net.settle())
	net.silence_input()
	var id: int = net.peer_id(client)
	var site := _site(host)
	site.put_in(site.recipe.inputs)
	# The client's player at the far side of the raft; the host's idle by the cell it is built from.
	var bed: Rect2 = RaftBed.deck(host.terrain, SitePlacer.cell_at(site.position))
	var far := Vector2(bed.get_center().x, bed.end.y + 8.0)
	for session: CoopSession in net.sessions:
		session.body(id).global_position = far
		session.body(CoopSession.HOST_ID).global_position = site.global_position + Vector2(0.0, -4.0)
	assert_gt(far.distance_to(site.global_position), WorkFx.WORKER_REACH_PX)
	net.own_body(client).intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	assert_true(await wait_until(func() -> bool: return site.progress() > 0.0, TIMEOUT_S), "the client's player works it")
	for session: CoopSession in net.sessions:
		var who: String = String(session.get_parent().name)
		var worker := session.body(id)
		assert_true(await wait_until(func() -> bool: return BodyTask.of(worker) != null, TIMEOUT_S), who)
		var why := MeterWhy.of(worker.meters, worker)
		assert_true(why.job_thirst_per_s > 0.0 and why.tiring_work, "%s: the raft is why their meters fall" % who)
		var fx := WorkFx.new()
		add_child_autofree(fx)
		fx.set_process(false)
		fx.bind(session, net.peer_id(session))
		assert_eq(fx.workers_of(_site(session)), [worker] as Array[PlayerBody], "%s: the knocks are theirs, and not the idle one's" % who)
	# Both at it: both.
	host.body(CoopSession.HOST_ID).intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for session: CoopSession in net.sessions:
		var both := func() -> bool: return BodyTask.of(session.body(id)) != null and BodyTask.of(session.body(CoopSession.HOST_ID)) != null
		assert_true(await wait_until(both, TIMEOUT_S))
		var fx := WorkFx.new()
		add_child_autofree(fx)
		fx.set_process(false)
		fx.bind(session, net.peer_id(session))
		assert_eq(fx.workers_of(_site(session)).size(), 2)


func test_a_stack_set_down_after_work_leaves_the_hand_on_the_side_it_lies_on_on_every_screen() -> void:
	var host := net.add_host(_run)
	var client := await net.join(_beach)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var id: int = net.peer_id(client)
	assert_true(await wait_until(func() -> bool: return not client.world_state.is_empty(), TIMEOUT_S))
	# They walked to the right, and their work has turned them to the left.
	for session: CoopSession in net.sessions:
		_look(session.body(id)).facing.turn(Vector2.LEFT)
	LightKeeper.of(host).set_facing(host.body(id), Vector2.RIGHT)
	host.body(id).inventory.from_net([])
	host.body(id).inventory.add(ROPE, 2)
	assert_not_null(host.set_down_for(id, 0))
	for session: CoopSession in net.sessions:
		var who: String = String(session.get_parent().name)
		assert_true(await wait_until(func() -> bool: return session.pickups.get_child_count() == 1, TIMEOUT_S), who)
		var laid := session.pickups.get_child(0) as WorldItem
		assert_gt(laid.position.x, session.body(id).position.x, "%s: it lies on their right" % who)
		assert_gt(laid.low_hand.x, session.body(id).position.x, "%s: and leaves the right hand" % who)
		assert_eq(_look(session.body(id)).facing_way(), Vector2.RIGHT, "%s: turned to it" % who)


# The state and the flight come as two messages: whichever is first, neither the flame nor the trap knows before the eye.
func test_the_fire_and_the_trap_wait_for_what_is_given_them_on_every_screen() -> void:
	var host := net.add_host(_run)
	var client := await net.join(_beach)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var giver := host.body(CoopSession.HOST_ID)
	var fire := host.spawn_structure(GameState.content.get_entry(&"recipes", &"fire") as RecipeData, giver.position + Vector2(16.0, 0.0)) as Fire
	var trap := host.spawn_structure(GameState.content.get_entry(&"recipes", &"nasa") as RecipeData, giver.position + Vector2(-16.0, 0.0)) as Nasa
	fire.set_physics_process(false)
	fire.lit = true
	fire.low = true
	var fires: Array[Fire] = [fire]
	var traps: Array[Nasa] = [trap]
	assert_true(await wait_until(func() -> bool: return client.entities.has_node(NodePath(fire.name)) and client.entities.has_node(NodePath(trap.name)), TIMEOUT_S))
	fires.append(client.entities.get_node(NodePath(fire.name)) as Fire)
	traps.append(client.entities.get_node(NodePath(trap.name)) as Nasa)
	var stage := func(of_fire: Fire) -> int:
		var flames: FireLook = (of_fire.get_node(^"Look") as StructureLook).flames
		return flames.life.stage if flames != null else -1
	assert_true(await wait_until(func() -> bool: return stage.call(fires[0]) == FireLife.Stage.LOW and stage.call(fires[1]) == FireLife.Stage.LOW, TIMEOUT_S), "both burn low")
	var early: Array[String] = []
	var watch := func() -> void:
		for i: int in 2:
			if not _flies(net.sessions[i]).is_empty() and stage.call(fires[i]) != FireLife.Stage.LOW:
				early.append("%d: the fire leaps" % i)
			for node: Node in net.sessions[i].pickups.get_children():
				if (node as WorldItem).fly_left_s > 0.0 and traps[i].seen() == &"baited":
					early.append("%d: the trap has its bait" % i)
	get_tree().process_frame.connect(watch)
	giver.inventory.from_net([])
	giver.inventory.add(fire.tuning.fire_feed_item_id, 1)
	assert_true(fire.feed(giver))
	giver.inventory.add(&"fish_raw", 1)
	giver.held_slot = 0
	trap.interactable.interacted.emit(giver)
	assert_eq(trap.state, Nasa.State.BAITED)
	for i: int in 2:
		assert_true(await wait_until(func() -> bool: return stage.call(fires[i]) == FireLife.Stage.FED, TIMEOUT_S), "%d: the fire leaps" % i)
		assert_true(await wait_until(func() -> bool: return traps[i].seen() == &"baited", TIMEOUT_S), "%d: the bait is in" % i)
	get_tree().process_frame.disconnect(watch)
	assert_eq(early, [] as Array[String], "and nowhere before it came")
