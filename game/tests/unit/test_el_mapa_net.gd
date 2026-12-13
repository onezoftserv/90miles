extends GutTest
## el-mapa over ENet on localhost (NetHarness, ui-shell "What the map remembers", "The charts chart
## the island"): a host and a client on the same island, standing far apart, each keep their own
## player's map: the cells round their own player, and the charts only for the one who carries them.
## The map sends nothing (no RPC) and changes nothing of the run.

const TIMEOUT_S: float = 6.0
const ISLAND_PATH: String = "res://resources/islands/sandbar.tres"
const CHARTS: StringName = &"charts"
const K := MapKeeper.Known

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func test_a_host_and_a_client_each_keep_their_own_players_map() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var id: int = net.peer_id(client)
	var data := load(ISLAND_PATH) as IslandLayoutData
	var built := IslandLayout.build(data)
	var host_map := MapKeeper.of(host)
	var client_map := MapKeeper.of(client)
	assert_ne(host_map, client_map, "a map on each peer")
	for keeper: MapKeeper in [host_map, client_map]:
		keeper.set_process(false)
		keeper.use(built, data)
	var here := Vector2i(12, built.size.y / 2)
	var there := Vector2i(built.size.x - 13, built.size.y / 2)
	assert_gt(there.x - here.x, 20, "far apart: %s and %s" % [here, there])
	# Each player stands where it stands on both peers.
	for session: CoopSession in [host, client]:
		session.body(1).position = IslandLayout.cell_center(here)
		session.body(id).position = IslandLayout.cell_center(there)
	var host_state: Dictionary = host.world_state.duplicate(true)
	var client_state: Dictionary = client.world_state.duplicate(true)
	host_map.step()
	client_map.step()
	assert_eq(host_map.viewer(), host.body(1), "the host's map follows the host's player")
	assert_eq(client_map.viewer(), client.body(id), "the client's map follows the client's player")
	assert_eq(host_map.known_at(here), K.SEEN, "the host's map has the cells round the host")
	assert_eq(host_map.known_at(there), K.UNSEEN, "and not those round the client")
	assert_eq(client_map.known_at(there), K.SEEN, "the client's map has the cells round the client")
	assert_eq(client_map.known_at(here), K.UNSEEN, "and not those round the host")
	# The client carries the charts: only the client's map is charted.
	host.body(id).inventory.add(CHARTS, 1)
	assert_true(await wait_until(func() -> bool: return client.body(id).inventory.count_id(CHARTS) == 1, TIMEOUT_S), "the charts reach the client's bag")
	host_map.step()
	client_map.step()
	assert_true(client_map.charted, "the client's map is charted")
	assert_eq(client_map.count_known(K.CHARTED), built.size.x * built.size.y)
	assert_false(host_map.charted, "the host's is not: the host carries no charts")
	assert_eq(host_map.known_at(there), K.UNSEEN)
	assert_eq(host.world_state, host_state, "nothing of the run changes on the host")
	assert_eq(client.world_state, client_state, "nor on the client")
	assert_eq(((host_map.get_script() as Script).get_rpc_config() as Dictionary).size(), 0, "the map has no message to send")
