extends GutTest
## el-galleguito over ENet on localhost (NetHarness) (creatures-ai "The final gull's lines", "A perch
## rider's theft reaches every peer"): the host runs the shipped galleguito on a final crossing and
## every peer runs its own perch watch over every player. When it lands on the client's player, both
## peers put the rider line over the client's player and, a moment later, the seen line over the
## host's; a sure theft from the client's head reaches the client (a coconut gone from its strip, the
## count and the robbed peer on its gull) and both peers put the theft line over the client's player.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const GULL: StringName = &"galleguito"
const RIDER_ES: String = "Una gaviota se me sentó en la cabeza como si tuviera visa."
const SEEN_ES: String = "No lo espantes. Si un pájaro de costa se monta aquí, es que la costa 'tá cerca."
const THEFT_ES: String = "¡Oye, que eso era mío! ...Bueno. Peaje es peaje."
const TIMEOUT_S: float = 6.0
const STEP_S: float = 0.1

var net: NetHarness
var host: CoopSession
var islands: Array[SandbarIsland] = []
var rng := RandomNumberGenerator.new()


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Habla.soft = false


func after_each() -> void:
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()


func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.with_creatures = false
	add_child(island)
	islands.append(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.furnish(session)


# A host (`host`) and a client on the sandbar, input off; the client, or null when it did not join.
func _pair() -> CoopSession:
	host = net.add_host(_setup)
	var client := await net.join(_setup)
	if client == null or not await net.settle():
		return null
	net.silence_input()
	return client


# A watch over `session`'s players, as its HUD makes one.
func _watch(session: CoopSession) -> PerchWatch:
	var watch := PerchWatch.new()
	add_child_autofree(watch)
	watch.bind(session)
	return watch


# A final crossing for every player in `sessions` (the host first), launched on each, with the shipped
# galleguito rolled on the host (every die taking when `sure_theft`). The host's crossing.
func _final_crossing(sessions: Array[CoopSession], sure_theft: bool = false) -> Crossing:
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var riders: Array[int] = sessions[0].peer_ids()
	for index: int in range(sessions.size() - 1, 0, -1):
		Crossing.launch(sessions[index], route, riders, 100.0, DataEnums.DistanceBand.COAST, rng)
	var crossing := Crossing.launch(sessions[0], route, riders, 100.0, DataEnums.DistanceBand.COAST, rng)
	crossing.plan = CrossingPlan.create(600.0)
	var shipped := GameState.content.get_entry(&"creatures", GULL) as CreatureData
	CrossingCreatures.attach(crossing, DataEnums.ChainFamily.FINAL, DataEnums.DistanceBand.COAST, [shipped] as Array[CreatureData])
	var gull := _gull_on(sessions[0])
	if sure_theft and gull != null:
		var sure := gull.data.duplicate() as CreatureData
		sure.steal_chance = 1.0
		gull.data = sure
	return crossing


func _gull_on(session: CoopSession) -> Creature:
	for child: Node in session.entities.get_children():
		var creature := child as Creature
		if creature != null and creature.data.id == GULL and not creature.is_queued_for_deletion():
			return creature
	return null


# Waits until both peers have the gull circling and have looked at it, so they see it land.
func _seen_circling(client: CoopSession) -> bool:
	if not await wait_until(func() -> bool: return _gull_on(client) != null, TIMEOUT_S):
		return false
	await wait_frames(3)
	return true


# Steps the host's crossing and gull by hand until it is perched.
func _perch(crossing: Crossing, gull: Creature) -> void:
	var waited: float = 0.0
	while gull.state_name() != &"PERCH" and waited < 30.0:
		crossing.advance(STEP_S)
		gull.advance(STEP_S)
		waited += STEP_S


func _bubble_text(session: CoopSession, peer: int) -> String:
	var body := session.body(peer)
	var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble if body != null else null
	return bubble.text if bubble != null else ""


# Takes the bubble off `peer`'s player on `session` at once, as its time running out would.
func _clear_bubble(session: CoopSession, peer: int) -> void:
	var body := session.body(peer)
	var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) if body != null else null
	if bubble != null:
		body.remove_child(bubble)
		bubble.free()


func test_both_peers_hear_the_client_land_it_and_the_host_answer() -> void:
	var client: CoopSession = await _pair()
	assert_not_null(client)
	if client == null:
		return
	var client_id: int = net.peer_id(client)
	host.body(client_id).inventory.add(&"coco", 3)
	var host_watch := _watch(host)
	var client_watch := _watch(client)
	var crossing := _final_crossing([host, client] as Array[CoopSession])
	var gull := _gull_on(host)
	assert_not_null(gull, "the shipped gull rides the final crossing")
	if gull == null:
		return
	assert_true(await _seen_circling(client), "the client has it circling")
	_perch(crossing, gull)
	assert_eq(gull.perch_peer, client_id, "the client holds the most food")
	var both := func() -> bool: return host_watch.said.size() >= 2 and client_watch.said.size() >= 2
	assert_true(await wait_until(both, TIMEOUT_S), "both peers hear the landing and the answer")
	for watch: PerchWatch in [host_watch, client_watch]:
		assert_eq(watch.said, [&"galleguito_rider", &"galleguito_seen"] as Array[StringName])
		assert_eq(watch.said_by, [client_id, CoopSession.HOST_ID] as Array[int], "the client's player lands it, the host's answers")
	for session: CoopSession in [host, client]:
		assert_eq(_bubble_text(session, client_id), RIDER_ES, "the rider line over the client's player")
		assert_eq(_bubble_text(session, CoopSession.HOST_ID), SEEN_ES, "the answer over the host's player")
	await wait_frames(5)
	assert_eq(client_watch.said.size(), 2, "each said once")


func test_a_theft_from_the_clients_head_reaches_the_client() -> void:
	var client: CoopSession = await _pair()
	assert_not_null(client)
	if client == null:
		return
	var client_id: int = net.peer_id(client)
	host.body(client_id).inventory.add(&"coco", 3)
	var own := net.own_body(client)
	assert_true(await wait_until(func() -> bool: return own.inventory.count_id(&"coco") == 3, TIMEOUT_S), "the client sees its coconuts")
	var host_watch := _watch(host)
	var client_watch := _watch(client)
	var crossing := _final_crossing([host, client] as Array[CoopSession], true)
	var gull := _gull_on(host)
	if gull == null:
		fail_test("no galleguito")
		return
	assert_true(await _seen_circling(client))
	_perch(crossing, gull)
	assert_eq(gull.perch_peer, client_id)
	var landed := func() -> bool: return host_watch.said.has(&"galleguito_rider") and client_watch.said.has(&"galleguito_rider")
	assert_true(await wait_until(landed, TIMEOUT_S))
	for session: CoopSession in [host, client]:
		_clear_bubble(session, client_id)
	for i: int in roundi(60.5 / STEP_S):
		crossing.advance(STEP_S)
		gull.advance(STEP_S)
	assert_eq([gull.theft_serial, gull.theft_peer], [1, client_id], "the host counts the theft with the client")
	var counted := func() -> bool:
		var mirror := _gull_on(client)
		return mirror != null and mirror.theft_serial == 1
	assert_true(await wait_until(counted, TIMEOUT_S), "the count reaches the client")
	assert_eq(_gull_on(client).theft_peer, client_id, "with the robbed peer")
	assert_true(await wait_until(func() -> bool: return own.inventory.count_id(&"coco") == 2, TIMEOUT_S), "a coconut gone from the client's strip")
	var told := func() -> bool: return host_watch.said.has(&"galleguito_theft") and client_watch.said.has(&"galleguito_theft")
	assert_true(await wait_until(told, TIMEOUT_S), "both peers tell it")
	for watch: PerchWatch in [host_watch, client_watch]:
		var at: int = watch.said.find(&"galleguito_theft")
		assert_eq(watch.said_by[at] if at >= 0 else 0, client_id, "over the client's player")
		assert_eq(watch.said.count(&"galleguito_theft"), 1, "once for one theft")
	assert_eq(_bubble_text(client, client_id), THEFT_ES)
