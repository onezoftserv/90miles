extends GutTest
## el-entierro over ENet on localhost (NetHarness): a host and one client on the coast cay as drawn
## (coop-networking "The funeral on every peer"). Marisol's grave is an entity the host spawns: the
## client has it at the same path. The client's hold completes at the host's grave, by the client's
## body there: the spadeful and the energy are the host's, and both reach the client. The last spadeful
## closes it on both peers, with the luto's cross on both and the burial read on both. A joiner finds an
## open grave with the work dug and the gulls over it. The keepers are stepped by their own physics; the
## graves are placed by hand on the host (the deaths that place them are test_el_entierro_solo's).

const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const TIMEOUT_S: float = 5.0
const L := Entierro.Line
const MARISOL: StringName = &"marisol"
const INDEX: int = 2
const RUN_SEED: int = 7
## 10:00 on the one clock.
const TEN_AM_S: float = 120.0

var tuning: EntierroTuning = EntierroTuning.standard()
var words: HudText = HudText.load_default()
var net: NetHarness
var built: IslandLayout
var shore: Vector2i


func before_each() -> void:
	SetPieceSites.hold_off()
	WeatherManager.stop()
	built = IslandLayout.build(COAST_CAY)
	shore = Entierro.shore_cell(built, RUN_SEED, INDEX, MARISOL)
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	SetPieceSites.hold_off()
	WeatherManager.stop()


func _setup(session: CoopSession) -> void:
	var spot: Vector2 = IslandLayout.cell_center(shore)
	session.spawn_points = [spot, spot + Vector2(16.0, 0.0), spot + Vector2(0.0, 16.0)] as Array[Vector2]
	session.terrain = built.terrain
	session.climate.phase = DataEnums.DayPhase.DAY
	session.climate.time_of_day_s = TEN_AM_S
	session.world_state["run_seed"] = RUN_SEED
	AnimoPlaces.furnish(session, built, COAST_CAY, INDEX)
	Entierro.furnish(session, built, INDEX)


static func _bury(session: CoopSession) -> Entierro:
	return Entierro.of(session)


# The host's grave of Marisol, washed up on the shore cell, and the client's copy of it. [] on a timeout.
func _graves(host: CoopSession, client: CoopSession) -> Array[Sepultura]:
	var hosts := _bury(host).place(MARISOL, IslandLayout.cell_center(shore), true)
	assert_not_null(hosts, "the host spawns it")
	if hosts == null:
		return []
	var arrived := func() -> bool: return _bury(client).grave_of(MARISOL) != null
	assert_true(await wait_until(arrived, TIMEOUT_S), "the client has it")
	if not arrived.call():
		return []
	return [hosts, _bury(client).grave_of(MARISOL)]


# `body` on the host, standing on the grave's cell, rested and on its terrain.
func _on_the_grave(session: CoopSession, body: PlayerBody, grave: Sepultura) -> void:
	body.terrain = session.terrain
	body.global_position = grave.global_position
	body.meters.set_value(DataEnums.Meter.ENERGY, 80.0)


func test_a_client_digs_and_both_peers_see_the_spadeful() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client, "the client joined")
	if client == null:
		return
	var pair := await _graves(host, client)
	if pair.is_empty():
		return
	var hosts: Sepultura = pair[0]
	var clients: Sepultura = pair[1]
	assert_eq(client.get_path_to(clients), host.get_path_to(hosts), "at the same path in both sessions")
	assert_true(clients.figure, "her body on the client's sand too")
	var peer: int = net.peer_id(client)
	var theirs := host.body(peer)
	_on_the_grave(host, theirs, hosts)
	assert_true(_bury(host).can_dig(theirs), "the host lets the client dig")
	# The client's hold completes at the host's grave, by the client's body there.
	hosts.use(theirs)
	assert_eq(hosts.depth, 1, "one spadeful on the host")
	assert_almost_eq(theirs.meters.energy, 80.0 - tuning.dig_energy, 0.05, "the host takes the client's energy")
	assert_true(await wait_until(func() -> bool: return clients.depth == 1, TIMEOUT_S), "the spadeful reaches the client")
	var own := net.own_body(client)
	assert_true(await wait_until(func() -> bool: return own.meters.energy <= 80.0 - tuning.dig_energy + 0.05, TIMEOUT_S), "and so does the energy")
	assert_false(clients.closed)


func test_both_peers_read_the_burial_and_have_the_cross() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client, "the client joined")
	if client == null:
		return
	var pair := await _graves(host, client)
	if pair.is_empty():
		return
	var hosts: Sepultura = pair[0]
	var clients: Sepultura = pair[1]
	hosts.depth = tuning.depth - tuning.hand_depth
	var mine := host.body(CoopSession.HOST_ID)
	_on_the_grave(host, mine, hosts)
	hosts.use(mine)
	assert_true(hosts.closed, "the host's last spadeful closes it")
	assert_true(await wait_until(func() -> bool: return clients.closed, TIMEOUT_S), "closed on the client")
	assert_eq(AnimoPlaces.of(host).crosses.size(), 1, "a cross on the host")
	assert_true(await wait_until(func() -> bool: return AnimoPlaces.of(client).crosses.size() == 1, TIMEOUT_S), "and on the client")
	assert_true(_bury(host).said.has([L.BURIED, MARISOL]), "the host reads it")
	assert_true(await wait_until(func() -> bool: return _bury(client).said.has([L.BURIED, MARISOL]), TIMEOUT_S), "the client reads it")
	assert_eq(words.line(&"entierro_buried", "es") % Entierro.name_of(MARISOL, "es"), "Marisol ya descansa bajo la arena.")
	assert_eq(_bury(client).said.count([L.BURIED, MARISOL]), 1, "once")


func test_a_joiner_finds_the_work_and_the_gulls() -> void:
	var host := net.add_host(_setup)
	var hosts := _bury(host).place(MARISOL, IslandLayout.cell_center(shore), true)
	assert_not_null(hosts)
	if hosts == null:
		return
	hosts.depth = 4
	hosts.gulls = true
	var client := await net.join(_setup)
	assert_not_null(client, "the client joined")
	if client == null:
		return
	var found := func() -> bool:
		var grave := _bury(client).grave_of(MARISOL)
		return grave != null and grave.depth == 4 and grave.gulls
	assert_true(await wait_until(found, TIMEOUT_S), "the joiner has her grave, the work dug and the gulls")
	var theirs := _bury(client).grave_of(MARISOL)
	if theirs == null:
		return
	assert_true(theirs.figure, "her body on the sand")
	assert_false(theirs.closed)
	assert_true(theirs.gulls_drawn(), "the gulls circle on the joiner's screen")
	assert_eq(_bury(client).sent_count, 0, "a client sends nothing")
