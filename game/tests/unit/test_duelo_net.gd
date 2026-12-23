extends GutTest
## luto and la-cruz over ENet on localhost (NetHarness): what the host decides reaches every
## client. A death's weight shows on the survivor's own peer, the cross stands on every peer with
## the same epitaph, a rite held on the host is held everywhere and lifts the weight on the
## client's HUD values, a client cannot hold one by saying so, and a player who joins later finds
## the crosses, the rites and the weights as they are.

const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const TIMEOUT_S: float = 6.0
const INDEX: int = 3

var net: NetHarness
var tuning: DueloTuning


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = DueloTuning.standard()


func after_each() -> void:
	net.teardown()


# Every branch furnishes island 3 of the coast cay as the island's furnish does, and stands a
# wreck when the island rolled no memorial, so the last rite point is a memorial's everywhere.
func _setup(session: CoopSession) -> void:
	var keeper := AnimoPlaces.furnish(session, IslandLayout.build(COAST_CAY), COAST_CAY, INDEX)
	if keeper.points[-1].memorial == null:
		var wreck := GameState.content.get_entry(&"set_pieces", &"balsa_rota") as SetPieceData
		keeper.stand(wreck, keeper.points[0].position + Vector2(96.0, 0.0))


func _keeper(session: CoopSession) -> AnimoPlaces:
	return AnimoPlaces.of(session)


func test_a_death_weighs_on_the_survivors_peer_and_its_cross_stands_everywhere() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	assert_eq(_keeper(host).points.size(), _keeper(client).points.size(), "the same places on both")
	assert_eq(_keeper(host).points[0].position, _keeper(client).points[0].position)
	var id: int = net.peer_id(client)
	var fallen := host.body(CoopSession.HOST_ID)
	var cell: Vector2i = _keeper(host)._free_cells(COAST_CAY, 4)[0]
	fallen.terrain = IslandLayout.build(COAST_CAY).terrain
	fallen.global_position = IslandLayout.cell_center(cell)
	fallen.meters._die(DeathCause.THIRST)
	assert_eq(host.body(id).meters.morale_ceiling, 85.0, "the host's copy of the survivor")
	assert_eq(_keeper(host).crosses.size(), 1)
	var mine := net.own_body(client)
	assert_true(await wait_until(func() -> bool: return mine.meters.morale_ceiling == 85.0, TIMEOUT_S), "the survivor's own peer has the ceiling")
	assert_eq(mine.meters.luto_marks, PackedInt32Array([INDEX]))
	assert_true(await wait_until(func() -> bool: return _keeper(client).crosses.size() == 1, TIMEOUT_S), "the cross stands on the client")
	var theirs: AnimoPlace = _keeper(client).crosses[0]
	var ours: AnimoPlace = _keeper(host).crosses[0]
	assert_eq(theirs.position, ours.position)
	assert_eq(theirs.line("es"), ours.line("es"), "the same epitaph")
	assert_false(theirs.line("en").is_empty())
	assert_eq(theirs.visit_pool, AnimoPlaces.CRUZ_VISIT)
	assert_true(await wait_until(func() -> bool: return mine.meters.morale <= 85.0, TIMEOUT_S), "and Ánimo is under it")
	var late := await net.join(_setup)
	assert_not_null(late)
	if late == null:
		return
	assert_true(await wait_until(func() -> bool: return _keeper(late).crosses.size() == 1, TIMEOUT_S), "a joiner finds the cross")
	assert_eq(_keeper(late).crosses[0].line("es"), ours.line("es"))
	assert_true((_keeper(late).crosses[0].get_node(NodePath(StructureLook.NODE_NAME)) as Node2D).visible, "that was planted before they came")
	assert_true(await wait_until(func() -> bool: return late.body(id) != null and late.body(id).meters.morale_ceiling == 85.0, TIMEOUT_S), "and the survivor's weight")


func test_a_rite_held_on_the_host_is_held_everywhere_and_lifts_the_weight() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var id: int = net.peer_id(client)
	var mine := net.own_body(client)
	# The client's player carries a death from the island before.
	Luto.weigh(host.body(id).meters, INDEX - 1, tuning)
	_keeper(host)._tell_luto(id)
	assert_true(await wait_until(func() -> bool: return Luto.carries(mine.meters), TIMEOUT_S))
	var shore_there: RitePoint = _keeper(client).points[0]
	assert_true(shore_there.usable_by(mine), "the client's prompt offers the rite")
	assert_eq(shore_there.prompt_id_for(mine), RitePoint.PROMPT_FLOWER)
	# Saying so on the client holds nothing.
	shore_there.interacted.emit(mine)
	await wait_process_frames(5)
	assert_true(Luto.carries(host.body(id).meters))
	assert_false(_keeper(host).points[0].held)
	# The client's player holds it, on the host, with the wood for a cross.
	host.body(id).inventory.add(tuning.cross_item_id, tuning.cross_item_count)
	_keeper(host).points[0].interacted.emit(host.body(id))
	assert_false(Luto.carries(host.body(id).meters))
	assert_eq(_keeper(host).crosses.size(), 1, "a cross by the water")
	assert_true(await wait_until(func() -> bool: return not Luto.carries(mine.meters), TIMEOUT_S), "lifted on the client too")
	assert_true(await wait_until(func() -> bool: return _keeper(client).points[0].cross_planted, TIMEOUT_S))
	assert_eq(_keeper(client).crosses.size(), 1)
	assert_eq(_keeper(client).crosses[0].position, _keeper(host).crosses[0].position)
	assert_false(shore_there.usable_by(mine), "nothing left to lift")
	# The memorial: tended on the host, tended everywhere.
	var last: int = _keeper(host).points.size() - 1
	_keeper(host).points[last].interacted.emit(host.body(CoopSession.HOST_ID))
	assert_true(_keeper(host).points[last].memorial.tended)
	assert_true(await wait_until(func() -> bool: return _keeper(client).points[last].held, TIMEOUT_S))
	assert_true(_keeper(client).points[last].memorial.tended)
	assert_eq(_keeper(client).points[last].memorial.animo_aura_id, tuning.rite_aura_id)
	var late := await net.join(_setup)
	assert_not_null(late)
	if late == null:
		return
	assert_true(await wait_until(func() -> bool: return _keeper(late).points[last].held and _keeper(late).points[0].cross_planted, TIMEOUT_S), "a joiner finds both rites held")
	assert_eq(_keeper(late).crosses.size(), 1)
