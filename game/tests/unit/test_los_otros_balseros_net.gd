extends GutTest
## los-otros-balseros over the network (coop-networking "The other balseros on every peer"), with real
## shells over ENet on localhost (ShellHarness, as test_el_fardo_net.gd): Yuni hosting and Papo land on
## the coast cay with the camp there; Papo sees the same people at the same spots with the same pile; a
## mate's walk shows on Papo's screen and what it brings shows in Papo's pile; Papo's hold on the pile
## robs it on the host, both lose the Ánimo and both read the notice, Yuni with Papo's name in it
## (la-gente-distingue); Tito, joining after, finds the camp robbed with no line read, and whoever of it is out
## gathering out there. The 1-player cases are in test_los_otros_balseros_solo.gd.

const GROUP: StringName = &"otros_balseros"
const PIECE: StringName = &"balseros_camp"
const ROBBED: StringName = &"balseros_robados"
const MOTOR: StringName = &"los_del_motor"
const TUBE: StringName = &"inner_tube"
const COCO: StringName = &"coco"
const COAST: StringName = &"coast_cay"
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const MORNING_S: float = 120.0
const FAR: Vector2 = Vector2(-4000.0, -4000.0)

var shells: ShellHarness


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(MORNING_S)
	ChainVariants.pin(COAST, &"")
	SetPieceSites.pin(PIECE, true)
	SetPieceSites.pin(&"other_raft", true)


func after_each() -> void:
	if shells != null:
		shells.teardown()
		shells = null
	SetPieceSites.hold_off()
	ChainVariants.unpin_all()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


static func _group(shell: GameShell) -> BalserosKeeper:
	var keeper := NpcKeeper.of(shell.session) if is_instance_valid(shell.session) else null
	return keeper.balseros if keeper != null else null


static func _camped(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_index() == 2 \
		and is_instance_valid(shell.island) and _group(shell) != null and _group(shell).pile_of(GROUP) != null


func test_the_camp_a_find_a_robbery_and_a_joiner() -> void:
	NetManager.start_solo()
	shells = ShellHarness.new(self)
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	assert_true(await shells.begin_run(), "both in the run")
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool:
		return _camped(host) and _camped(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the coast cay, the camp on both")
	if not landed.call():
		return
	shells.silence_input()
	var hosts := _group(host)
	var papos := _group(papo)
	hosts.set_physics_process(false)
	var papo_id: int = shells.peer_id(papo)
	for peer_id: int in host.session.peer_ids():
		host.session.body(peer_id).set_physics_process(false)
		host.session.body(peer_id).global_position = FAR
	var camp := hosts.camp_of(GROUP)
	for at: int in camp.looks.size():
		assert_eq(papos.mate_of(GROUP, at).look_id, hosts.mate_of(GROUP, at).look_id, "the same people")
		assert_almost_eq(papos.mate_of(GROUP, at).position, hosts.mate_of(GROUP, at).position, Vector2(0.01, 0.01))
	assert_eq(papos.pile_of(GROUP).goods, hosts.pile_of(GROUP).goods, "the same pile")
	# la-balsa-del-motor: set piece 2 beside it: the broken raft and a line of the argument on both.
	assert_almost_eq(papos.raft_of(MOTOR).global_position, hosts.raft_of(MOTOR).global_position, Vector2(0.01, 0.01), "the same raft")
	hosts.bicker.rpc(String(MOTOR), 1)
	assert_true(await shells.wait(func() -> bool: return papos.last_argued == hosts.last_argued and papos.last_argued != &"", SYNC_S), "and the same argument")
	# One process holds both peers' sky: the host stops sending it on a change (as test_el_fardo_net.gd).
	if host.session.sky.changed.is_connected(host.session.send_sky):
		host.session.sky.changed.disconnect(host.session.send_sky)
	WeatherManager.stop()
	await wait_seconds(0.5)
	WeatherManager.sky.start_at(MORNING_S)
	# A mate goes for a coconut: both screens walk it, and the pile grows on both.
	var palm: Palm = host.island.palms[-1]
	palm.coconuts = 3
	for lying: WorldItem in host.island.laid_pickups():
		if lying.item_id == &"driftwood":
			lying.count = 0
	camp.wait_s = 0.0
	hosts.step(0.1)
	assert_not_null(camp.trip)
	assert_true(await shells.wait(func() -> bool: return papos.mate_of(GROUP, 0).is_walking(), SYNC_S), "Papo sees it walk")
	while camp.trip != null:
		hosts.step(1.0)
	var grown := func() -> bool: return papos.pile_of(GROUP).goods.get(COCO, 0) == 3
	assert_true(await shells.wait(grown, SYNC_S), "and the coconut in the pile")
	# Papo holds the pile until it is robbed.
	var yuni_morale: float = host.session.body(1).meters.value(DataEnums.Meter.MORALE)
	var papo_body := host.session.body(papo_id)
	var papo_morale: float = papo_body.meters.value(DataEnums.Meter.MORALE)
	PeopleRig.empty_hands(papo_body)
	hosts.pile_of(GROUP).use(papo_body)
	assert_true(host.session.run_record.has_flag(ROBBED))
	assert_almost_eq(host.session.body(1).meters.value(DataEnums.Meter.MORALE), yuni_morale - 20.0, 0.5, "Yuni pays for it too")
	assert_almost_eq(papo_body.meters.value(DataEnums.Meter.MORALE), papo_morale - 20.0, 0.5)
	var told := func() -> bool:
		return not papos.pile_of(GROUP).enabled and not papos.last_notice.is_empty() and papos.was_robbed(GROUP) \
			and papo.session.body(papo_id).inventory.count_id(TUBE) == 2
	assert_true(await shells.wait(told, SYNC_S), "the pile gone, the notice read and the tubes in Papo's bag on Papo's screen")
	# la-gente-distingue: whoever did it reads that they did, and the others who it was.
	assert_eq(papos.last_notice, "Les robaste a los otros balseros. A nadie le cae bien.")
	assert_eq(hosts.last_notice, "Papo le robó a la gente del campamento. Eso no le cayó bien a nadie.")
	hosts.tell_robbed.rpc(String(MOTOR), 1)
	assert_eq(hosts.last_notice, "Les robaste las cámaras. Por fin se callaron los tres.")
	assert_true(await shells.wait(func() -> bool: return papos.last_notice == "Yuni les robó las cámaras a los del motor. Por fin se callaron los tres.", SYNC_S), papos.last_notice)
	# At sea Papo reads nothing: he pays nothing for it either. The host's next word tells when the first has come.
	var after: Array[StringName] = []
	papos.keeper.favour_changed.connect(func(_id: StringName, quest_id: StringName, _done: bool) -> void: after.append(quest_id))
	papos.last_notice = ""
	papo.session.body(papo_id).left_island = true
	hosts.tell_robbed.rpc(String(MOTOR), 1)
	hosts.keeper.set_favour.rpc("ramon", "ramon_la_foto", false)
	assert_true(await shells.wait(func() -> bool: return not after.is_empty(), SYNC_S))
	assert_eq(papos.last_notice, "", "off the island")
	papo.session.body(papo_id).left_island = false
	# con-algo-en-la-mano: Tito joins after, with one of them out.
	camp.wait_s = 0.0
	hosts.step(0.1)
	assert_not_null(camp.trip, "another goes for a coconut")
	var out: int = camp.trip.mate
	var tito := shells.add_client("Tito")
	var joined := func() -> bool: return _camped(tito) and tito.session.body(shells.peer_id(tito)) != null and _group(tito).was_robbed(GROUP)
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the coast cay and has the camp")
	assert_false(_group(tito).pile_of(GROUP).enabled, "with no pile")
	assert_eq(_group(tito).last_notice, "", "a joiner reads no notice")
	var same_way := func() -> bool:
		var theirs := _group(tito).mate_of(GROUP, out)
		return not theirs.is_walking() and theirs.position.distance_to(hosts.mate_of(GROUP, out).position) < 1.0
	assert_true(await shells.wait(same_way, LAND_S), "who is out is out on Tito's screen")
	assert_false(_group(tito).mate_of(GROUP, out).is_home(), "and not at home")


func test_a_malformed_message_is_ignored() -> void:
	NetManager.start_solo()
	shells = ShellHarness.new(self)
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	assert_true(await shells.begin_run())
	host.travel.travel(host.travel.next_id())
	assert_true(await shells.wait(func() -> bool: return _camped(host), LAND_S))
	var group := _group(host)
	var mates: int = group.camp_of(GROUP).looks.size()
	group.set_camp(String(GROUP), 2, PackedStringArray(["nobody"]), PackedVector2Array([Vector2.ZERO]), Vector2.ZERO, PackedVector2Array())
	group.set_camp(String(GROUP), 2, PackedStringArray(["balsero_gorra"]), PackedVector2Array(), Vector2.ZERO, PackedVector2Array())
	group.set_camp(String(GROUP), 2, PackedStringArray(), PackedVector2Array(), Vector2(INF, 0.0), PackedVector2Array())
	group.walk(String(GROUP), 9, PackedVector2Array([Vector2.ZERO]), "")
	group.walk(String(GROUP), 0, PackedVector2Array([Vector2(NAN, 0.0)]), "")
	assert_false(group.mate_of(GROUP, 0).is_walking(), "a path that is no path is ignored")
	assert_null(group.mate_of(GROUP, mates), "and so is a camp that is none")
