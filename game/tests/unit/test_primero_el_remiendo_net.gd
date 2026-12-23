extends GutTest
## primero-el-remiendo over ENet on localhost (NetHarness), a host and its clients (inventory-hud "What a press put in
## is said"; escape-routes "A choice in the raft's list brings its materials", "Raft work comes before the
## launch"): the host tells the player who pressed, and nobody else, what went in or that nothing did; a client's
## choice in the raft's list brings what that client carries; and the launch gives way to the job on both peers
## alike. A message that is not shaped like the host's is dropped.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const RAFT_SCENE: PackedScene = preload("res://scenes/structures/raft.tscn")
const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const RAFT_NAME: StringName = &"Raft"
const RAFT_CELL: Vector2i = Vector2i(10, 6)
const MEND: StringName = &"raft_mend"
const TIMEOUT_S: float = 5.0

var net: NetHarness
var host: CoopSession
var client: CoopSession
var me: int = 0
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


func _setup(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	var raft := RAFT_SCENE.instantiate() as Raft
	raft.name = RAFT_NAME
	raft.position = IslandLayout.cell_center(RAFT_CELL)
	session.add_child(raft)
	raft.on_built(GameState.content.get_entry(&"recipes", &"raft") as RecipeData)


func _raft(session: CoopSession) -> Raft:
	return session.get_node_or_null(NodePath(RAFT_NAME)) as Raft


func _hud(session: CoopSession) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	huds.append(hud)
	hud.bind(session, net.peer_id(session), false)
	return hud


func _has_job(session: CoopSession) -> bool:
	return _raft(session) != null and _raft(session).job != null


# A host and a client beside a raft at 50 on both.
func _beside_the_raft() -> bool:
	host = net.add_host(_setup)
	_raft(host).integrity = 50.0
	client = await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return false
	me = net.peer_id(client)
	assert_true(await wait_until(func() -> bool: return is_equal_approx(_raft(client).integrity, 50.0), TIMEOUT_S))
	for peer: int in [CoopSession.HOST_ID, me]:
		host.body(peer).global_position = _raft(host).work_point.global_position
	client.body(me).global_position = _raft(client).work_point.global_position
	return true


func test_only_the_player_who_pressed_reads_it() -> void:
	if not await _beside_the_raft():
		return
	var other: CoopSession = await net.join(_setup)
	assert_not_null(other)
	if other == null:
		return
	var others: Array[RunHud] = [_hud(host), _hud(other)]
	var hud := _hud(client)
	assert_true(host.craft_for(CoopSession.HOST_ID, MEND, host.get_path_to(_raft(host))), "the host's player lays the job")
	assert_true(await wait_until(_has_job.bind(client), TIMEOUT_S))
	host.body(me).inventory.add(&"rope", 1)
	client.deposit(client.get_path_to(_raft(client).job))
	assert_true(await wait_until(func() -> bool: return hud.notice.shown_text() == "Pusiste: Soga x1", TIMEOUT_S), "the client reads what it put in: %s" % hud.notice.shown_text())
	client.deposit(client.get_path_to(_raft(client).job))
	assert_true(await wait_until(func() -> bool: return hud.notice.shown_text() == "No traes na' de lo que falta.", TIMEOUT_S))
	await wait_physics_frames(5)
	for theirs: RunHud in others:
		assert_eq(theirs.notice.shown_text(), "", "and the host's player and the other client read nothing")


func test_a_clients_choice_brings_what_it_carries() -> void:
	if not await _beside_the_raft():
		return
	var hud := _hud(client)
	var bag: Inventory = host.body(me).inventory
	bag.add(&"rope", 1)
	bag.add(&"driftwood", 1)
	hud.craft_list.open_raft(_raft(client))
	for index: int in hud.craft_list.recipe_count():
		if hud.craft_list._recipes[index].id == MEND:
			assert_true(hud.craft_list.choose(index))
			break
	assert_true(await wait_until(func() -> bool: return _has_job(host) and _raft(host).job.inputs_complete(), TIMEOUT_S), "it all goes in through the host")
	assert_true(await wait_until(func() -> bool: return _has_job(client) and _raft(client).job.inputs_complete(), TIMEOUT_S), "and the client's copy shows it")
	assert_true(await wait_until(func() -> bool: return hud.notice.shown_text().begins_with("Pusiste: "), TIMEOUT_S))
	assert_eq([bag.count_id(&"rope"), bag.count_id(&"driftwood")], [0, 0])
	# The launch steps aside for both players on both peers.
	for session: CoopSession in [host, client]:
		for peer: int in [CoopSession.HOST_ID, me]:
			assert_false(_raft(session).interactable.usable_by(session.body(peer)))
	assert_eq(_raft(host).job.given().map(func(entry: Dictionary) -> Variant: return entry["body"]), [host.body(me), host.body(me)], "remembered as the client's")


func test_the_launch_waits_only_for_who_can_go_on() -> void:
	if not await _beside_the_raft():
		return
	host.body(me).inventory.add(&"rope", 1)
	assert_true(await wait_until(func() -> bool: return client.body(me).inventory.count_id(&"rope") == 1, TIMEOUT_S))
	assert_true(host.craft_for(CoopSession.HOST_ID, MEND, host.get_path_to(_raft(host))))
	assert_true(await wait_until(_has_job.bind(client), TIMEOUT_S))
	assert_true(_raft(host).interactable.usable_by(host.body(CoopSession.HOST_ID)), "empty hands: the host's player may launch")
	assert_false(_raft(host).interactable.usable_by(host.body(me)), "with the rope: the job first, as the host counts it")
	assert_false(_raft(client).interactable.usable_by(client.body(me)), "and as the client's prompt does")


func test_a_message_of_another_shape_is_dropped() -> void:
	if not await _beside_the_raft():
		return
	var own: PlayerBody = client.body(me)
	watch_signals(own)
	host.receive_fed_site.rpc_id(me, PackedStringArray(["rope", "driftwood"]), PackedInt32Array([1]))
	host.receive_fed_site.rpc_id(me, PackedStringArray(["no_such_thing"]), PackedInt32Array([1]))
	host.receive_fed_site.rpc_id(me, PackedStringArray(["rope"]), PackedInt32Array([-3]))
	host.receive_fed_site.rpc_id(me, PackedStringArray(["rope"]), PackedInt32Array([2]))
	assert_true(await wait_until(func() -> bool: return get_signal_emit_count(own, "fed_site") > 0, TIMEOUT_S))
	assert_signal_emit_count(own, "fed_site", 1, "the good one alone")
	assert_eq(get_signal_parameters(own, "fed_site")[0], {&"rope": 2} as Dictionary[StringName, int])
