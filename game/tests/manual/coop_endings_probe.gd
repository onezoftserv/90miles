extends GutTest
## el-mismo-final, by hand: the same ending read by everybody. A host, a client who dropped and
## came back, and a player who joined late, with a fourth who was removed and a party of companions, end a
## run on a short journey's last island in each way it can end; what each one's summary holds is compared with the host's
## and every difference is one "ENDING" line. About 40 s an ending:
##   ENDING=todos godot --headless --path game -s res://addons/gut/gut_cmdln.gd -gconfig= \
##     -gtest=res://tests/manual/coop_endings_probe.gd -gexit | grep ENDING

const LAST: StringName = &"coast_cay"
const FAMILY: StringName = &"storm_family"
const LAND_S: float = 40.0
## Each peer's own: its album, profile and points, and the libreta it wrote.
const OWN: Array[String] = ["libreta", "album_seen", "texts_found", "points_earned", "points_banked", "experiencia_before", "experiencia_after", "prizes", "album_new", "carried", "length_s"]

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	ShortJourney.restore()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


static func kinds() -> Array:
	var only: String = OS.get_environment("ENDING")
	return ["muertos", "todos", "mitad", "solo", "devuelto", "quedan", "partidos"] if only.is_empty() else [only]


func test_everybody_reads_the_same_ending(kind: String = use_parameters(kinds())) -> void:
	var chain: StringName = FAMILY if kind == "quedan" else LAST
	if kind != "quedan":
		ShortJourney.use()
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	var beto := await shells.join_lobby("Beto")
	for shell: GameShell in [papo, beto]:
		shell.session.sky = null
	assert_true(await shells.begin_run(), "in the run")
	host.travel.travel(chain)
	var here := func(s: GameShell) -> bool:
		return s.flow == GameShell.Flow.RUN and s.travel != null and s.travel.history.current_id() == chain and is_instance_valid(s.island) and s.session.body(shells.peer_id(s)) != null
	assert_true(await shells.wait(func() -> bool: return here.call(host) and here.call(papo) and here.call(beto), LAND_S), "all there")
	shells.silence_input()
	var companions := CompanionKeeper.of(host.session)
	for id: StringName in [&"papo", &"tomas", &"ramon"]:
		if GameState.content.has_entry(&"npcs", id):
			companions._join(id, host.session.body(1).global_position)
	host.session.run_record.set_flag(&"almendron_a_bordo")
	await _run(host, 1.0)
	var beto_peer: int = shells.peer_id(beto)
	shells.go_home(beto)
	await _run(host, 1.0)
	host.session.shorten_drop(beto_peer, 0.2)
	await _run(host, 1.5)
	var tito := shells.add_client("Tito")
	tito.session.sky = null
	assert_true(await shells.wait(func() -> bool: return here.call(tito), LAND_S), "Tito lands")
	shells.go_home(papo)
	await _run(host, 1.0)
	shells.rejoin(papo)
	papo.session.sky = null
	assert_true(await shells.wait(func() -> bool: return here.call(papo), LAND_S), "Papo is back")
	shells.silence_input()
	await _run(host, 2.0)
	print("ENDING %s players %s companions %s" % [kind, host.session.peer_ids(), companions.members.keys()])
	await _end(kind, host, papo, tito)
	var three: Array[GameShell] = [host, papo, tito]
	var over := func() -> bool: return three.all(func(s: GameShell) -> bool: return s.flow == GameShell.Flow.SUMMARY)
	assert_true(await shells.wait(over, LAND_S), "everybody reads the summary: %s" % [three.map(func(s: GameShell) -> int: return s.flow)])
	if not over.call():
		return
	var said: RunSummary = (host.screen as SummaryScreen).summary
	print("ENDING %s id %d stands %s" % [kind, said.ending_id, said.entries.map(func(e: Dictionary) -> String: return "%s/%s" % [e["name"], e["cause"]])])
	for other: GameShell in [papo, tito]:
		var theirs: RunSummary = (other.screen as SummaryScreen).summary
		for info: Dictionary in said.get_property_list():
			var prop: String = info["name"]
			if not (info["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE) or OWN.has(prop):
				continue
			var a: String = str(said.get(prop))
			var b: String = str(theirs.get(prop))
			if a != b:
				print("ENDING %s DIFF %s.%s: %s | %s" % [kind, other.session.local_name, prop, a.left(500), b.left(500)])


func _run(host: GameShell, seconds: float) -> void:
	var until: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		await get_tree().physics_frame
		for id: int in host.session.peer_ids():
			if not host.session.body(id).meters.dead:
				host.session.body(id).meters.health = 100.0


func _kill(host: GameShell, peer: int, cause: StringName) -> void:
	var meters := host.session.body(peer).meters
	meters.death_cause = cause
	meters.dead = true


func _sail(host: GameShell, others: Array[GameShell], riders: Array[int], caught: bool) -> void:
	var number: int = Crossing.next_serial(host.session)
	for shell: GameShell in [host] + others:
		shell.island.beach_raft(100.0)
	var routes := host.session.get_node(^"Routes") as IslandRoutes
	routes.receive_departure.rpc(&"raft", riders)
	routes._depart(&"raft", riders)
	var path := NodePath(Crossing.node_name_for(number))
	assert_true(await shells.wait(func() -> bool: return others.all(func(s: GameShell) -> bool: return s.session.has_node(path) and (s.session.get_node(path) as Crossing).plan != null), LAND_S), "they sail")
	await _run(host, 1.0)
	var crossing := host.session.get_node(path) as Crossing
	if caught:
		crossing.catch_all()
	else:
		crossing.plan = CrossingPlan.create(crossing.elapsed_s + 0.5)
	await _run(host, 1.5)


func _end(kind: String, host: GameShell, papo: GameShell, tito: GameShell) -> void:
	var others: Array[GameShell] = [papo, tito]
	var p: int = shells.peer_id(papo)
	var t: int = shells.peer_id(tito)
	match kind:
		"muertos":
			_kill(host, 1, DeathCause.THIRST)
			_kill(host, p, DeathCause.LIGHTNING)
			await _run(host, 1.0)
			_kill(host, t, &"crocodile")
		"todos":
			await _sail(host, others, [1, p, t], false)
		"mitad":
			_kill(host, p, DeathCause.HUNGER)
			await _sail(host, others, [1, t], false)
		"solo":
			_kill(host, 1, DeathCause.HUNGER)
			_kill(host, t, DeathCause.FALL)
			await _sail(host, others, [p], false)
		"partidos":
			await _sail(host, others, [p], false)
			await _sail(host, others, [1], false)
			_kill(host, t, DeathCause.FALL)
		"devuelto":
			await _sail(host, others, [1, p, t], true)
		"quedan":
			host.session.run_record.set_flag(&"huracan_paso")
			host.session.run_record.set_flag(&"cama_familia_dormida")
			await _run(host, 1.0)
			var chair := host.session.find_children("Stay_*", "", true, false)[0] as StayChair
			for id: int in host.session.peer_ids():
				host.session.body(id).global_position = chair.global_position
				chair.use(host.session.body(id))
