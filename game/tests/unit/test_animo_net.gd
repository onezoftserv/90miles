extends GutTest
## animo-tiers over ENet on localhost (NetHarness), a host and a client in one process: the host
## forces visions on the client's player; the synced `hallucinating` flag reaches the client, whose
## own view shows los aparecidos; the host's view shows none of them, only the mark over that player.

const TIMEOUT_S: float = 5.0
const RUN_SEED: int = 77

var net: NetHarness
var views: Array[Node] = []


func before_each() -> void:
	net = NetHarness.new(self)
	views.clear()


func after_each() -> void:
	for view: Node in views:
		if is_instance_valid(view):
			view.free()
	views.clear()
	net.teardown()


func _view(session: CoopSession) -> AparecidosView:
	var view := AparecidosView.new()
	add_child(view)
	views.append(view)
	view.set_process(false)
	session.world_state["run_seed"] = RUN_SEED
	view.bind(session, net.peer_id(session))
	return view


func test_only_the_affected_player_sees_them_and_the_other_sees_the_mark() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client, "the client joined")
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var client_id: int = net.peer_id(client)
	var host_view := _view(host)
	var client_view := _view(client)
	assert_true(host_view.tells().is_empty())
	host.body(client_id).meters.force_vision()
	assert_true(await wait_until(func() -> bool: return client.body(client_id).meters.hallucinating, TIMEOUT_S), "the flag reaches the client")
	assert_true(client.body(client_id).meters.has_status(DataEnums.Status.HALLUCINATING), "with its status bit")
	assert_true(client_view.seeing(), "the client's own player is seeing things")
	assert_false(host_view.seeing(), "the host's player is not")
	assert_eq(host_view.tells(), [client_id] as Array[int], "the host sees the mark over the client's player")
	assert_true(client_view.tells().is_empty(), "nobody marks themself")
	# A figure due for the client's player: it shows on the client and nowhere else.
	var figure: Aparecidos.Phantom = null
	for slot: int in 400:
		figure = Aparecidos.in_slot(RUN_SEED, client_id, slot, client_view.tuning)
		if figure != null and figure.kind == Aparecidos.Kind.WORLD:
			break
	assert_not_null(figure)
	var at: float = figure.start_s + 0.5
	host_view.clock = func() -> float: return at
	client_view.clock = func() -> float: return at
	var children: int = host.get_child_count()
	host_view.step(0.1)
	client_view.step(0.1)
	assert_not_null(client_view.shown(), "on the client")
	assert_null(host_view.shown(), "never on the host")
	assert_eq(host.get_child_count(), children, "and nothing was added to the run")
	# The host ends the visions: the mark and the figure go.
	host.body(client_id).meters.set_status(DataEnums.Status.HALLUCINATING, false)
	assert_true(await wait_until(func() -> bool: return not client.body(client_id).meters.hallucinating, TIMEOUT_S), "the flag clears on the client")
	assert_true(host_view.tells().is_empty())
	for i: int in 20:
		client_view.step(0.1)
	assert_null(client_view.shown())
