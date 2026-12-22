extends GutTest
## equipment over ENet on localhost (NetHarness): a client puts its fins on through the host's use
## path; the worn flag reaches the client with the inventory, its strip marks them, and its own
## prediction slows the walk as the host's simulation does. A squall on the host's sky takes the
## client's worn hat, the client's inventory loses it, and the client's own watch says so.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const TIMEOUT_S: float = 5.0
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const FINS: StringName = &"fins"
const HAT: StringName = &"straw_hat"
const SQUALL: StringName = &"squall"

var net: NetHarness
var host_sky: WorldSky
# Freed before the sessions they read.
var huds: Array[Node] = []


func before_each() -> void:
	net = NetHarness.new(self)
	host_sky = WorldSky.from_catalog(GameState.content)
	host_sky.start_at(0.0, 31)
	huds.clear()


func after_each() -> void:
	for hud: Node in huds:
		if is_instance_valid(hud):
			hud.free()
	huds.clear()
	net.teardown()


# The host's players read the host's sky, as the level wires them in the game.
func _host(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	session.sky = host_sky
	session.climate = host_sky.climate


func _client(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	var sky := WorldSky.from_catalog(GameState.content)
	sky.weather.rolls_enabled = false
	session.sky = sky


func _hud(session: CoopSession) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	huds.append(hud)
	hud.bind(session, net.peer_id(session), false)
	return hud


func _slot_of(inventory: Inventory, id: StringName) -> int:
	for i: int in inventory.slots.size():
		if inventory.slots[i].item_id == id:
			return i
	return -1


# The client's body holds `id` once the host's state has said so; its slot, or -1.
func _given(host: CoopSession, client: CoopSession, id: StringName) -> int:
	host.body(net.peer_id(client)).inventory.add(id, 1)
	var mine := net.own_body(client)
	var arrived := func() -> bool: return mine.inventory.count_id(id) == 1
	assert_true(await wait_until(arrived, TIMEOUT_S), "the client learns it holds %s" % id)
	return _slot_of(mine.inventory, id)


func test_a_client_puts_its_fins_on_through_the_host() -> void:
	var host := net.add_host(_host)
	var client := await net.join(_client)
	if client == null:
		fail_test("join failed")
		return
	var on_host := host.body(net.peer_id(client))
	var mine := net.own_body(client)
	var hud := _hud(client)
	var slot: int = await _given(host, client, FINS)
	assert_gt(slot, -1)
	if slot < 0:
		return
	assert_almost_eq(mine._worn_speed_factor(mine.cell()), 1.0, 0.0001, "in the bag they do nothing")
	client.use_item(slot, 0)
	var on_there := func() -> bool: return on_host.inventory.slots[slot].worn
	assert_true(await wait_until(on_there, TIMEOUT_S), "the host puts them on")
	var on_here := func() -> bool: return mine.inventory.slots[slot].worn
	assert_true(await wait_until(on_here, TIMEOUT_S), "the client learns they are on")
	await wait_process_frames(2)
	assert_true(hud.strip.slot_view(slot).worn, "the client's strip marks them")
	assert_almost_eq(mine._worn_speed_factor(mine.cell()), 0.7, 0.0001, "the client's prediction walks slower")
	assert_almost_eq(on_host._worn_speed_factor(on_host.cell()), 0.7, 0.0001, "as the host's simulation does")


func test_a_squall_on_the_host_takes_a_clients_worn_hat_and_the_client_says_so() -> void:
	var host := net.add_host(_host)
	var client := await net.join(_client)
	if client == null:
		fail_test("join failed")
		return
	var mine := net.own_body(client)
	var hud := _hud(client)
	var slot: int = await _given(host, client, HAT)
	assert_gt(slot, -1)
	if slot < 0:
		return
	client.use_item(slot, 0)
	var on_here := func() -> bool: return mine.inventory.slots[slot].worn
	assert_true(await wait_until(on_here, TIMEOUT_S), "the hat is on")
	host_sky.weather.warn_weather(SQUALL)
	var warned := func() -> bool: return hud.worn_watch.last_line.contains("Viene la turbonada")
	assert_true(await wait_until(warned, TIMEOUT_S), "the client hears the warning from its own player")
	host_sky.weather.start_weather(SQUALL)
	var gone := func() -> bool: return mine.inventory.count_id(HAT) == 0
	assert_true(await wait_until(gone, TIMEOUT_S), "the host's squall took it")
	var said := func() -> bool: return hud.worn_watch.last_line.contains("Se lo llevó la turbonada")
	assert_true(await wait_until(said, TIMEOUT_S), "and the client's player says so")
