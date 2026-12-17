extends GutTest
## la-trocha-y-el-alicate over the network (coop-networking "The trail on every peer", "The freighter's
## nails on every peer"): real shells for a host and clients over ENet on localhost (ShellHarness). On
## the mangrove key, Yuni hosting cuts a trail with the machete in hand; Papo's copy hears the cut cells
## and predicts his own walk on them at the trail's share; Tito, joining after, finds the whole trail.
## On the shipwreck reef, Papo's hold with pliers in hand reaches the host, which gives his player two
## nails and keeps six in the plates; Papo's copy hears six left and his bag has the nails; Tito, joining
## after, finds six. The 1-player cases are in test_la_trocha_y_el_alicate_solo.gd.

const MANGLAR_SOLO: GDScript = preload("res://tests/unit/test_el_manglar_solo.gd")
const CARGUERO_SOLO: GDScript = preload("res://tests/unit/test_el_carguero_solo.gd")
const T := DataEnums.Terrain
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const MANGROVE_CHAIN: StringName = &"mangrove_maze"
const WRECK_CHAIN: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


static func _on(shell: GameShell, chain: StringName) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == chain \
		and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % chain)


static func _pry(shell: GameShell) -> PrySpot:
	return shell.session.get_node_or_null(NodePath(PrySpot.NAME_PREFIX + String(HULL))) as PrySpot if is_instance_valid(shell.session) else null


static func _trail(shell: GameShell) -> TrochaKeeper:
	return TrochaKeeper.of(shell.session) if is_instance_valid(shell.session) else null


# Yuni hosting and Papo, both landed on the second stop `chain` of `journey`, creatures off. [] on a
# timeout.
func _pair_on(journey: JourneyData, chain: StringName) -> Array[GameShell]:
	Journey.use(journey)
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on(host, chain) and _on(papo, chain) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on %s" % chain)
	if not landed.call():
		return []
	shells.silence_input()
	return [host, papo]


func _take_in_hand(body: PlayerBody, item_id: StringName) -> void:
	body.inventory.add(item_id, 1)
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == item_id:
			body.held_slot = i
			return


# A mangrove cell with `run` more to its east and mangrove on the rows above and below.
static func _roots(built: IslandLayout, run: int) -> Vector2i:
	for y: int in range(1, built.size.y - 1):
		for x: int in range(0, built.size.x - run):
			var fits: bool = true
			for k: int in run + 1:
				for dy: int in [-1, 0, 1]:
					if built.terrain.terrain_at(Vector2i(x + k, y + dy)) != T.MANGROVE:
						fits = false
			if fits:
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func test_the_host_cuts_a_trail_every_peer_wades_it_and_a_joiner_finds_it() -> void:
	var pair := await _pair_on(MANGLAR_SOLO._manglar_journey(), MANGROVE_CHAIN)
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	for shell: GameShell in pair:
		assert_not_null(_trail(shell), "the trail's keeper on every peer")
	if _trail(host) == null or _trail(papo) == null:
		return
	var start: Vector2i = _roots(host.island.built, 3)
	assert_ne(start, Vector2i(-1, -1), "room in the roots")
	if start.x < 0:
		return
	var yuni := host.session.body(CoopSession.HOST_ID)
	_take_in_hand(yuni, &"machete")
	for k: int in 3:
		yuni.global_position = IslandLayout.cell_center(start + Vector2i(k, 0))
		_trail(host).advance()
	for k: int in 3:
		assert_true(_trail(host).is_cut(start + Vector2i(k, 0)), "cut on the host")
	var heard := func() -> bool: return _trail(papo).is_cut(start) and _trail(papo).is_cut(start + Vector2i(2, 0))
	assert_true(await shells.wait(heard, SYNC_S), "Papo's copy hears the trail")
	var mine := papo.session.body(shells.peer_id(papo))
	assert_almost_eq(TrochaKeeper.speed_factor(mine, start, T.MANGROVE), 1.6, 0.0001, "and predicts his walk on it")
	assert_almost_eq(TrochaKeeper.speed_factor(mine, start + Vector2i(0, 1), T.MANGROVE), 1.0, 0.0001, "the roots beside stay slow for him")
	var tito := shells.add_client("Tito")
	var joined := func() -> bool: return _on(tito, MANGROVE_CHAIN) and tito.session.body(shells.peer_id(tito)) != null and _trail(tito) != null
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the key")
	if not joined.call():
		return
	var found := func() -> bool: return _trail(tito).cut_cells.size() == _trail(host).cut_cells.size()
	assert_true(await shells.wait(found, SYNC_S), "Tito finds the whole trail")
	assert_true(_trail(tito).is_cut(start + Vector2i(1, 0)))


func test_a_clients_pull_reaches_the_host_and_a_joiner_finds_whats_left() -> void:
	var pair := await _pair_on(CARGUERO_SOLO._carguero_journey(), WRECK_CHAIN)
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	for shell: GameShell in pair:
		assert_not_null(_pry(shell), "the plates stand on every peer")
	if _pry(host) == null or _pry(papo) == null:
		return
	assert_eq(_pry(papo).position, _pry(host).position, "on the same cell")
	var papo_peer: int = shells.peer_id(papo)
	var papo_body := host.session.body(papo_peer)
	var mine := papo.session.body(papo_peer)
	_take_in_hand(papo_body, &"pliers")
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(&"pliers") == 1, SYNC_S), "the pliers in Papo's own bag")
	# Papo's hold completes: the host's plates are used by Papo's body there, pliers in hand.
	_pry(host).use(papo_body)
	assert_eq(papo_body.inventory.count_id(&"nails"), 2, "two nails to Papo on the host")
	assert_eq(_pry(host).left, 6)
	assert_true(await shells.wait(func() -> bool: return _pry(papo).left == 6, SYNC_S), "Papo's copy hears six left")
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(&"nails") == 2, SYNC_S), "and his bag has the nails")
	var tito := shells.add_client("Tito")
	var joined := func() -> bool: return _on(tito, WRECK_CHAIN) and tito.session.body(shells.peer_id(tito)) != null and _pry(tito) != null
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the reef")
	if not joined.call():
		return
	assert_true(await shells.wait(func() -> bool: return _pry(tito).left == 6, SYNC_S), "Tito finds six left")
