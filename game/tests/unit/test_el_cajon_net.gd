extends GutTest
## el-cajon over ENet on localhost (NetHarness), a host and a client: escape-routes "El cajón"
## (A client stows and takes through the host; Every peer sees the locker) and "El fogón de lata"
## (Every peer sees the stove lit). Every peer has a beached raft at the same path on a featureless
## beach; the host fits it, and the client learns the fittings, the locker and its stacks as it
## joins. A request the host would refuse changes nothing.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const RAFT_SCENE: PackedScene = preload("res://scenes/structures/raft.tscn")
const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const RAFT_NAME: StringName = &"Raft"
const RAFT_CELL: Vector2i = Vector2i(10, 6)
const CAJON: StringName = &"raft_cajon"
const FOGON: StringName = &"raft_fogon"
const COCO: StringName = &"coco"
const TIMEOUT_S: float = 5.0

var net: NetHarness
# Freed before the sessions they read.
var huds: Array[Node] = []


func before_each() -> void:
	net = NetHarness.new(self)
	huds.clear()


func after_each() -> void:
	for hud: Node in huds:
		if is_instance_valid(hud):
			hud.free()
	huds.clear()
	net.teardown()


# Every peer: the spawn points and a raft lying at the same path, as an island beaches one.
func _setup(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	var raft := RAFT_SCENE.instantiate() as Raft
	raft.name = RAFT_NAME
	raft.position = IslandLayout.cell_center(RAFT_CELL)
	session.add_child(raft)
	raft.on_built(GameState.content.get_entry(&"recipes", &"raft") as RecipeData)


func _raft(session: CoopSession) -> Raft:
	return session.get_node_or_null(NodePath(RAFT_NAME)) as Raft


func _fit(ids: Array) -> Array[StringName]:
	var fitted: Array[StringName] = []
	fitted.assign(ids)
	return fitted


func _place(host: CoopSession, session: CoopSession, peer: int, at: Vector2) -> void:
	host.body(peer).global_position = at
	if session != host:
		session.body(peer).global_position = at


func _cocos_in(session: CoopSession) -> int:
	var raft := _raft(session)
	if raft == null or raft.locker == null:
		return -1
	return raft.locker.contents.count_id(COCO)


# The host's raft fitted with `ids` before the client joins; the client, once it has the locker.
func _join_fitted(ids: Array) -> Array[CoopSession]:
	var host := net.add_host(_setup)
	_raft(host).refit(_fit(ids))
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return [] as Array[CoopSession]
	var fitted := func() -> bool: return _raft(client) != null and _raft(client).fittings == _fit(ids)
	assert_true(await wait_until(fitted, TIMEOUT_S), "the joiner learns the fittings")
	return [host, client] as Array[CoopSession]


func test_every_peer_sees_the_locker() -> void:
	var both := await _join_fitted([CAJON])
	if both.is_empty():
		return
	var host := both[0]
	var client := both[1]
	assert_not_null(_raft(client).locker, "the client's raft has its locker")
	assert_eq(_raft(client).locker.slot_count(), 6)
	var builder := host.body(CoopSession.HOST_ID)
	builder.global_position = _raft(host).locker.global_position
	builder.inventory.add(COCO, 3)
	builder.held_slot = 0
	assert_eq(host.cajon_put_for(CoopSession.HOST_ID, host.get_path_to(_raft(host).locker), 0), 3)
	assert_true(await wait_until(func() -> bool: return _cocos_in(client) == 3, TIMEOUT_S), "the client sees the three cocos in it")


func test_a_client_stows_and_takes_through_the_host() -> void:
	var both := await _join_fitted([CAJON])
	if both.is_empty():
		return
	var host := both[0]
	var client := both[1]
	var me: int = net.peer_id(client)
	_place(host, client, me, _raft(host).locker.global_position)
	host.body(me).inventory.add(COCO, 2)
	var arrived := func() -> bool: return client.body(me).inventory.count_id(COCO) == 2
	assert_true(await wait_until(arrived, TIMEOUT_S), "the client's copy carries the cocos")
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	huds.append(hud)
	hud.bind(client, me, false)
	client.body(me).held_slot = 0
	assert_true(hud.cajon_panel.show_for(_raft(client).locker))
	assert_true(hud.cajon_panel.choose(0), "the stow is sent")
	assert_true(await wait_until(func() -> bool: return _cocos_in(host) == 2, TIMEOUT_S), "the host's locker holds them")
	assert_true(await wait_until(func() -> bool: return _cocos_in(client) == 2, TIMEOUT_S), "and the client's copy")
	assert_eq(host.body(me).inventory.count_id(COCO), 0, "out of the client's player's inventory")
	# 2026-12-23, change que-no-canse: a guest knows a row will give something before the host has answered, for its sound.
	assert_true(_raft(client).locker.gives(client.body(me), 0), "it fits in the bag")
	assert_false(_raft(client).locker.gives(client.body(me), 1), "an empty slot")
	assert_true(hud.cajon_panel.choose(1), "the take is sent")
	assert_true(await wait_until(func() -> bool: return host.body(me).inventory.count_id(COCO) == 2, TIMEOUT_S), "back on the client's player")
	assert_true(await wait_until(func() -> bool: return _cocos_in(client) == 0, TIMEOUT_S), "and the locker is empty everywhere")


func test_a_client_out_of_reach_changes_nothing() -> void:
	var both := await _join_fitted([CAJON])
	if both.is_empty():
		return
	var host := both[0]
	var client := both[1]
	var me: int = net.peer_id(client)
	var far: Vector2 = _raft(host).locker.global_position + Vector2(PlayerBody.HOLD_REACH_PX + 16.0, 0.0)
	_place(host, client, me, far)
	host.body(me).inventory.add(COCO, 1)
	assert_true(await wait_until(func() -> bool: return client.body(me).inventory.count_id(COCO) == 1, TIMEOUT_S))
	client.cajon_put(_raft(client).locker, 0)
	await wait_seconds(0.5)
	assert_eq(_cocos_in(host), 0, "the host refuses a stow from afar")
	assert_eq(host.body(me).inventory.count_id(COCO), 1)


func test_every_peer_sees_the_stove_lit() -> void:
	var both := await _join_fitted([CAJON, FOGON])
	if both.is_empty():
		return
	var host := both[0]
	var client := both[1]
	assert_not_null(_raft(client).stove, "the client's raft has its stove")
	if _raft(client).stove == null:
		return
	var cook := host.body(CoopSession.HOST_ID)
	cook.global_position = _raft(host).stove.global_position
	cook.inventory.add(&"driftwood", 1)
	cook.inventory.add(&"dry_grass", 1)
	assert_true(_raft(host).stove.light_by(cook))
	assert_true(await wait_until(func() -> bool: return _raft(client).stove.lit, TIMEOUT_S), "the client sees it lit")
	cook.inventory.add(&"caldero", 1)
	for index: int in cook.inventory.slots.size():
		if cook.inventory.slots[index].item_id == &"caldero":
			cook.held_slot = index
	assert_true(_raft(host).stove.pot.mount(cook))
	assert_true(await wait_until(func() -> bool: return _raft(client).stove.pot.mounted, TIMEOUT_S), "and the pot on it")
	_raft(host).stove.advance(RaftBaseTuning.standard().stove_burn_s)
	assert_true(await wait_until(func() -> bool: return not _raft(client).stove.lit, TIMEOUT_S), "and out when it burns out")


# coop-party-run: a launched raft leaves the tree at once and is freed at the frame's end; a message
# the host sent before it heard of the launch (the locker unloading) still reaches it there, and is
# dropped without an error.
func test_a_message_for_a_launched_raft_is_dropped() -> void:
	var both := await _join_fitted([CAJON, FOGON])
	if both.is_empty():
		return
	var client := both[1]
	var raft := _raft(client)
	var integrity: float = raft.integrity
	client.remove_child(raft)
	raft.receive_locker(6, [])
	raft.receive_stove(true, false, "", false)
	raft.receive_state(1.0, 300.0, [], &"")
	assert_eq(raft.integrity, integrity, "the state is not applied")
	assert_false(raft.stove != null and raft.stove.lit, "nor the stove's")
	raft.free()


# coop-party-run: a player joining mid-run has no raft until it hears the host's island; a locker or
# stove message the host sends to everyone in that window would name a node the joiner lacks (an
# engine error there). Those messages go only to players already in the run.
func test_a_joiner_without_the_raft_yet_gets_no_raft_message() -> void:
	var host := net.add_host(_setup)
	_raft(host).refit(_fit([CAJON, FOGON]))
	var pushed: Array[int] = []
	var push := func(peer: int) -> void:
		pushed.append(peer)
		_raft(host).locker.push_now()
		_raft(host).stove.push_now()
	host.multiplayer.peer_connected.connect(push)
	var bare := func(session: CoopSession) -> void: session.spawn_points = SPAWNS.duplicate()
	var client := await net.join(bare)
	assert_not_null(client)
	assert_eq(pushed.size(), 1, "the host pushed as the joiner connected")
	await wait_frames(10)
	host.multiplayer.peer_connected.disconnect(push)
