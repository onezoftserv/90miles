extends Vidriera
## la-vidriera: the takes themselves, one function each (`--toma=rayo` plays _toma_rayo). What each is
## for, and in which order the trailer shows them, is in tools/page/cut.json. A take leaves some frames
## on each side of the action: the cut says how many seconds of it are used.

const K := CrossingBeat.Kind


## The raft alone on the evening sea.
func _toma_mar() -> void:
	await ashore(&"sandbar", 1, 392.0)
	await at_sea(&"raft", [], [&"raft_vela"])
	hour(396.0)
	await seconds(1.0)
	rolls()
	await _stills("mar", 10.0)


## A bolt on the mast.
func _toma_rayo() -> void:
	await ashore(&"sandbar", 1, 300.0)
	await at_sea(&"raft", [CrossingBeat.create(3.0, K.SQUALL_WARN), CrossingBeat.create(6.0, K.SQUALL)], [&"raft_vela"])
	crossing.tie(1)
	var strikes: Array[int] = [0]
	crossing.lightning.fell.connect(func(_point: Vector2, _strike: int) -> void:
		strikes[0] += 1
		var strike: int = strikes[0]
		# The flash hides the raft for a moment: by now it lets it be seen again, and the bolt is still whole.
		await frames(3)
		still("rayo_%d" % strike))
	while crossing.elapsed_s < 7.0:
		await frames(1)
	rolls()
	await _stills("tormenta", 12.0)


## A fin, a tell and a bite.
func _toma_aleta() -> void:
	await ashore(&"sandbar", 1, 130.0)
	await at_sea(&"raft", [CrossingBeat.create(6.5, K.SHARK_PASS, 0, CrossingBeat.Side.EAST), CrossingBeat.create(9.0, K.SHARK_PASS, 0, CrossingBeat.Side.WEST)])
	while crossing.elapsed_s < 2.0:
		await frames(1)
	rolls()
	await _stills("aleta", 9.0)


## Four in a fifties car, out at sea.
func _toma_almendron() -> void:
	await ashore(&"sandbar", 1, 150.0, 4)
	await at_sea(&"almendron", [CrossingBeat.create(9.0, K.ROCK, 6)])
	rolls()
	await _stills("almendron", 8.0)


## Two on a turtle's back.
func _toma_caguama() -> void:
	await ashore(&"sandbar", 1, 200.0, 2)
	await at_sea(&"turtle", [])
	rolls()
	await _stills("caguama", 6.0)


## Swimming with the pod.
func _toma_delfines() -> void:
	await ashore(&"sandbar", 1, 60.0, 2)
	await at_sea(&"dolphins", [])
	rolls()
	await _stills("delfines", 6.0)


## A swell on the beam and a waterspout ahead.
func _toma_tromba() -> void:
	await ashore(&"sandbar", 1, 300.0)
	await at_sea(&"raft", [CrossingBeat.create(12.0, K.ROCK, 5, CrossingBeat.WATERSPOUT), CrossingBeat.create(8.0, K.SWELL, 0, CrossingBeat.Side.EAST)], [&"raft_vela"])
	while crossing.elapsed_s < 4.0:
		await frames(1)
	rolls()
	await _stills("tromba", 9.0)


## The cutter's light on the water, looking for a raft with four people lying low.
func _toma_guardacostas() -> void:
	await ashore(&"sandbar", 1, 460.0, 2)
	await at_sea(&"raft", [CrossingBeat.create(5.0, K.CUTTER, 0, CrossingBeat.Side.EAST)], [&"raft_vela"])
	while crossing.elapsed_s < 4.0:
		await frames(1)
	rolls()
	await _stills("guardacostas", 14.0)


## Four round a fire at night.
func _toma_fogata() -> void:
	await ashore(&"sandbar", 1, 470.0, 4)
	var middle: Vector2 = body(1).global_position
	fire_at(middle)
	var round_it: Array[Vector2] = [Vector2(0, 26), Vector2(-28, 2), Vector2(28, 2), Vector2(4, -22)]
	for peer: int in [1, 2, 3, 4]:
		place(peer, middle + round_it[peer - 1])
	await seconds(4.0)
	rolls()
	await _stills("fogata", 6.0)


## The raid as the night falls: crabs out of the sand, and a player who makes for the water, where they do not follow.
func _toma_cangrejos() -> void:
	await ashore(&"coast_cay", 2, 418.0, 2)
	var camp: Vector2 = ground_near(cell_px(poi(&"camp_ruin")))
	place(2, camp + Vector2(-50.0, 10.0))
	place(1, camp + Vector2(96.0, 10.0))
	await seconds(1.0)
	for i: int in 9:
		var crab: Creature = creature_at(&"raid_crab", camp + Vector2(128.0 + 15.0 * (i % 3), -6.0 + 13.0 * (i / 3)))
		(crab.brain as NightRaid).release()
	rolls()
	await seconds(0.4)
	go(1, Vector2.LEFT)
	for i: int in 12:
		await seconds(0.5)
		if body(1).global_position.x < camp.x - 60.0:
			halt(1)
		still("cangrejos_%02d" % i)


## The village's wedding.
func _toma_boda() -> void:
	await _village(330.0, 4, &"the_wedding", [Vector2(-34.0, 22.0), Vector2(-14.0, 28.0), Vector2(14.0, 28.0), Vector2(34.0, 22.0)])
	rolls()
	await _stills("boda", 6.0)


## The dominoes night, played for real.
func _toma_domino() -> void:
	await ashore(&"coast_cay", 2, 446.0, 4)
	var camp: Vector2 = ground_near(body(1).global_position + Vector2(0.0, -40.0))
	fire_at(camp + Vector2(0.0, 12.0))
	for peer: int in [1, 2, 3, 4]:
		place(peer, camp + [Vector2(-14.0, -10.0), Vector2(14.0, -10.0), Vector2(-34.0, 6.0), Vector2(34.0, 6.0)][peer - 1])
	await seconds(1.5)
	var rest := session.get_node_or_null(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	if rest == null or rest.sit_at_table([1, 2, 3, 4]).is_empty():
		fail("nobody sat at the table")
		return
	await seconds(1.0)
	rolls()
	await _stills("domino", 6.0)


## The queue nobody remembers the reason of.
func _toma_cola() -> void:
	await _village(150.0, 2, &"la_cola", [Vector2(40.0, -18.0), Vector2(38.0, 6.0)])
	rolls()
	await _stills("cola", 6.0)


## The lighthouse, at the last light.
func _toma_faro() -> void:
	await ashore(&"lighthouse_caridad", 4, 446.0, 2)
	flag(&"caridad_lamp")
	flag(&"faro_prendido")
	var foot: Vector2 = cell_px(poi(&"lighthouse_tower") + Vector2i(0, 2))
	fire_at(foot + Vector2(0.0, 0.0))
	place(1, foot + Vector2(-22.0, -6.0))
	place(2, foot + Vector2(22.0, -2.0))
	await seconds(2.0)
	clear_papers()
	rolls()
	await _stills("faro", 6.0)


## The guard's squad comes ashore for a player who ran.
func _toma_patrulla() -> void:
	await ashore(&"sandbar", 1, 100.0)
	var spawns := spawner()
	spawns.apply_phase(WeatherManager.phase())
	if spawns.creatures(&"patrol_boat").is_empty():
		# The stage lands as after a capture, when the patrol stands off in port (el-acta).
		(spawns.get(&"_in_port") as Dictionary).clear()
		spawns.call_patrol()
	var boat: Creature = spawns.creatures(&"patrol_boat")[0]
	var brain := boat.brain as PatrolRoute
	brain.set_clock(boat.data.patrol.horizon_warning_s + 30.0)
	boat.advance(0.0)
	brain.spot(body(1), &"sight")
	place(1, Vector2(2.5, 2.5) * TILE)
	body(1).stealth_state = MovementStep.Stealth.SUBMERGED
	for i: int in 2400:
		if boat.squad_state == PatrolRoute.Squad.ASHORE:
			break
		await frames(1)
	if boat.squad_state != PatrolRoute.Squad.ASHORE:
		fail("the squad never landed")
		return
	var landing: Vector2 = cell_px(boat.landing)
	var inland: Vector2 = (ground_near(Vector2(shell.island.built.size) * TILE * 0.5) - landing).normalized()
	place(1, landing + inland * 4.5 * TILE)
	await seconds(0.6)
	rolls()
	go(1, inland, true)
	await _stills("patrulla", 6.0)


## The hurricane over the storm key.
func _toma_ciclon() -> void:
	await ashore(&"storm_family", 5, 200.0, 2)
	var house: Vector2 = cell_px(poi(&"casa_de_la_familia") + Vector2i(0, 4))
	place(1, house + Vector2(-60.0, 0.0))
	place(2, house + Vector2(-84.0, 6.0))
	breaks(&"huracan")
	await seconds(5.0)
	rolls()
	go(1, Vector2.RIGHT, true)
	go(2, Vector2.RIGHT, true)
	await _stills("ciclon", 6.0)


## The raft is built: two people, two inner tubes and what they found.
func _toma_balsa() -> void:
	await ashore(&"sandbar", 1, 90.0, 2)
	var site: BuildSite = null
	for node: Node in get_tree().get_nodes_in_group(BuildSite.GROUP):
		site = node as BuildSite
	if site == null:
		fail("no raft site")
		return
	place(1, site.global_position + Vector2(-34.0, 12.0))
	place(2, site.global_position + Vector2(36.0, 14.0))
	await seconds(1.0)
	rolls()
	await seconds(1.0)
	still("balsa_0")
	site.put_in(RAFT_BILL)
	# The work of two minutes in four seconds, a stage at a time.
	for stage: int in 4:
		for part: int in 25:
			if is_instance_valid(site):
				site.work(0.01)
			await frames(2)
		still("balsa_%d" % (stage + 1))
		await seconds(0.3)
	await seconds(2.0)


## The title's own sea and logo, with the menu out of the way.
func _toma_titulo() -> void:
	await open()
	var title := shell.screen as TitleScreen
	for node: Node in title.get_children():
		if node is Control and node != title.sea and node != title.logo and node != title.raft and not (node as Control).is_ancestor_of(title.logo):
			(node as Control).visible = false
	await seconds(1.0)
	rolls()
	await _stills("titulo", 8.0)


# --- helpers ----------------------------------------------------------------------------------------

# A still each half second for `length_s`.
func _stills(prefix: String, length_s: float) -> void:
	for i: int in roundi(length_s * 2.0):
		await seconds(0.5)
		still("%s_%02d" % [prefix, i])


# The fishing village at `clock` with set piece `id` on, and the players round it at `spots`.
func _village(clock: float, party: int, id: StringName, spots: Array[Vector2]) -> void:
	await ashore(&"coast_cay", 2, clock, party, [String(id)], &"caserio")
	var site: Node2D = _piece(id)
	if site == null:
		fail("%s is not on the village" % id)
		return
	for i: int in party:
		place(i + 1, site.global_position + spots[i])
	await seconds(1.5)


# Set piece `id` as it stands on this island, or null.
func _piece(id: StringName) -> Node2D:
	for node: Node in get_tree().root.find_children("*", "SetPieceSite", true, false):
		var data := node.get(&"piece") as SetPieceData
		if data != null and data.id == id:
			return node as Node2D
	return null
