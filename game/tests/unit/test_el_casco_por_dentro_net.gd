extends GutTest
## el-casco-por-dentro over the network (coop-networking "Broken plates on every peer"): real shells for
## a host and clients over ENet on localhost (ShellHarness), landed on the shipwreck reef. A rotten
## plate that gives under Papo gives on the host, which takes his health there and tells every peer
## which plate and whose fall: Papo's copy has the hole, his own fall and its line, and predicts his
## own walk on the hole's ground; Yuni's screen counts none of her own. Tito, joining after, finds the
## hole and no fall. A wall stops Papo's own prediction where it stops him on the host. The 1-player
## cases are in test_el_casco_por_dentro_solo.gd.

const CARGUERO_SOLO: GDScript = preload("res://tests/unit/test_el_carguero_solo.gd")
const T := DataEnums.Terrain
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const CHAIN: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"

var shells: ShellHarness
var plan: HullPlanData = load("res://resources/hull_carguero.tres") as HullPlanData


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


static func _on(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == CHAIN \
		and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN)


static func _deck(shell: GameShell) -> DeckKeeper:
	return DeckKeeper.of(shell.session) if is_instance_valid(shell.session) else null


func test_a_plate_gives_on_every_peer_and_a_joiner_finds_the_hole() -> void:
	Journey.use(CARGUERO_SOLO._carguero_journey())
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on(host) and _on(papo) and papo.session.body(shells.peer_id(papo)) != null and _deck(papo) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the reef")
	if not landed.call():
		return
	shells.silence_input()
	var peer: int = shells.peer_id(papo)
	var origin: Vector2i = plan.origin_from(host.island.built.poi_cells[HULL])
	assert_eq(plan.origin_from(papo.island.built.poi_cells[HULL]), origin, "the same ship on both")
	var plate: Vector2i = origin + Vector2i(12, 4)
	var there := host.session.body(peer)
	var mine := papo.session.body(peer)
	# A wall on both: the host's copy of his player and his own prediction stop at the same face.
	var by_wall: Vector2 = IslandLayout.cell_center(origin + Vector2i(7, 1))
	for body: PlayerBody in [there, mine]:
		var reach: Vector2 = by_wall + Bulkheads.clip(body.terrain, by_wall, Vector2(0.0, -40.0))
		assert_almost_eq(reach.y, (origin.y + 1) * 16.0 + Bulkheads.FEET.y, 0.1, "the galley's wall stops him")
	var health: float = there.meters.health
	there.global_position = IslandLayout.cell_center(plate)
	mine.global_position = there.global_position
	assert_true(await shells.wait(func() -> bool: return _deck(host).broken.has(plate), SYNC_S), "the plate gives on the host under a player who stands on it")
	assert_almost_eq(there.meters.health, health - _deck(host).tuning.fall_health, 1.0, "the host takes his health")
	assert_true(await shells.wait(func() -> bool: return _deck(papo).broken.has(plate), SYNC_S), "Papo's copy hears which plate")
	assert_eq(_deck(papo).falls_of(peer), 1, "and that it was he who fell")
	assert_eq(_deck(host).falls_of(CoopSession.HOST_ID), 0, "Yuni fell nowhere")
	assert_eq(papo.session.terrain.terrain_at(plate), _deck(host).tuning.hole_terrain, "his own ground has the hole")
	assert_eq(mine.terrain.terrain_at(plate), _deck(host).tuning.hole_terrain, "and so does his prediction")
	var tito := shells.add_client("Tito")
	var joined := func() -> bool: return _on(tito) and tito.session.body(shells.peer_id(tito)) != null and _deck(tito) != null
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the reef")
	if not joined.call():
		return
	assert_true(await shells.wait(func() -> bool: return _deck(tito).broken.has(plate), SYNC_S), "Tito finds the hole")
	assert_eq(_deck(tito).falls_of(peer), 0, "an old hole is nobody's fall to him")
	var look := tito.island.get_node_or_null(NodePath(SandbarIsland.SHELTER_NAME)) as HullLook
	assert_not_null(look)
	if look != null:
		look.step(0.0)
		assert_eq(look.plates.get(plate - origin, -1), HullLook.HOLE_FRAME, "and sees it")
