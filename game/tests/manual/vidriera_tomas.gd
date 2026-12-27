extends Vidriera
## la-vidriera: the takes themselves, one function each (`--toma=rayo` plays _toma_rayo). What each is
## for, and in which order the trailer shows them, is in tools/page/cut.json. A take leaves some frames
## on each side of the action: the cut says how many seconds of it are used.

const K := CrossingBeat.Kind
## Where the batter stands on the village's island: grass and sand ahead, and nothing to trip on.
const PLATE: Vector2i = Vector2i(27, 20)


## One person rowing on the evening sea, until the first bolt of the squall takes the sail.
func _toma_mar() -> void:
	await ashore(&"sandbar", 1, 392.0)
	await at_sea(&"raft", [CrossingBeat.create(4.0, K.SQUALL_WARN), CrossingBeat.create(8.0, K.SQUALL)], [&"raft_vela"])
	hour(392.0)
	place(1, crossing.deck_center() + Vector2(24.0, 2.0))
	# The first bolt is the one that finds the mast: with the sail burnt, the others fall in open water.
	crossing.lightning.fell.connect(func(_point: Vector2, _strike: int) -> void:
		# The flash washes the colours out for a moment: by now they are back, and the bolt is still whole.
		await frames(8)
		still("mar_rayo"), CONNECT_ONE_SHOT)
	await frames(2)
	holds(1)
	while crossing.elapsed_s < 2.5:
		await frames(1)
	rolls()
	while crossing.elapsed_s < 7.6:
		await frames(1)
	halt(1)
	crossing.tie(1)
	await _stills("mar", 4.0)


## Four in a fifties car, out at sea, and the only rock for miles.
func _toma_almendron() -> void:
	await ashore(&"sandbar", 1, 150.0, 4)
	await at_sea(&"almendron", [CrossingBeat.create(9.0, K.ROCK, 0)])
	rolls()
	await _stills("almendron", 10.0)


## Two on a turtle's back.
func _toma_caguama() -> void:
	await ashore(&"sandbar", 1, 200.0, 2)
	await at_sea(&"turtle", [])
	rolls()
	await _stills("caguama", 6.0)


## A waterspout comes down over the raft, and the one aboard holds on.
func _toma_tromba() -> void:
	await ashore(&"sandbar", 1, 300.0)
	await at_sea(&"raft", [CrossingBeat.create(9.0, K.ROCK, 4, CrossingBeat.WATERSPOUT)])
	place(1, crossing.deck_center() + Vector2(24.0, 2.0))
	while crossing.elapsed_s < 5.0:
		await frames(1)
	rolls()
	await seconds(0.8)
	holds(1)
	await _stills("tromba", 6.0)


## Four on the lashings as the wave comes, on the fourth day, with the meters and the bag of a run that has got that far.
func _toma_aguanta() -> void:
	await ashore(&"mangrove_maze", 4, 300.0, 4)
	WeatherManager.sky.clock.set_time(300.0, 4)
	for id: StringName in [&"spear", &"plastic_jug", &"fish_raw", &"coco", &"rope", &"lighter"]:
		body(1).inventory.add(id, 2 if id in [&"fish_raw", &"coco", &"rope"] else 1)
	body(1).meters.thirst = 44.0
	body(1).meters.hunger = 58.0
	body(1).meters.energy = 71.0
	body(1).meters.health = 82.0
	# What they say of their thirst has had its time.
	await seconds(8.0)
	await at_sea(&"raft", [CrossingBeat.create(9.0, K.SWELL, 0, CrossingBeat.Side.EAST)], [&"raft_vela"])
	crossing.integrity.value = 64.0
	var spots: Array[Vector2] = [Vector2(-8.0, 6.0), Vector2(-21.0, 3.0), Vector2(21.0, 3.0), Vector2(9.0, 6.0)]
	for peer: int in [1, 2, 3, 4]:
		place(peer, crossing.deck_center() + spots[peer - 1])
	await frames(2)
	holds(2)
	holds(3)
	while crossing.elapsed_s < 5.0:
		await frames(1)
	rolls()
	while crossing.elapsed_s < 7.0:
		await frames(1)
	halt(2)
	halt(3)
	await frames(6)
	for peer: int in [1, 2, 3, 4]:
		holds(peer)
	await _stills("aguanta", 5.0)


## Baseball with a coconut while the raft waits for the night: one pitches, one bats and the other two run for it.
func _toma_pelota() -> void:
	await ashore(&"coast_cay", 2, 150.0, 4, [], &"caserio")
	var plate: Vector2 = cell_px(PLATE)
	tidy(plate + Vector2(5.0, 0.0) * TILE, 9.0)
	place(1, plate)
	place(2, plate + Vector2(4.0, 0.0) * TILE)
	place(3, plate + Vector2(9.5, -3.0) * TILE)
	place(4, plate + Vector2(10.0, 3.0) * TILE)
	body(1).inventory.add(&"driftwood", 1)
	for slot: int in body(1).inventory.slots.size():
		if body(1).inventory.slots[slot].item_id == &"driftwood":
			# The hand is the strip's: it would take the first slot's thing again.
			shell.hud.strip.select(slot)
	body(2).inventory.add(&"coco", 1)
	await seconds(1.0)
	var game := AlBate.of(session)
	keeps("¡Esa llega a la Yuma primero que la balsa!", "That one gets to la Yuma before the raft does!")
	# The lines go round: the pitch is the fourth and the hit the fifth, which is that one.
	game.set(&"_said", 3)
	rolls()
	await seconds(0.3)
	for slot: int in body(2).inventory.slots.size():
		if body(2).inventory.slots[slot].item_id == &"coco":
			game.pitch(2, slot, 1)
			break
	await seconds(0.4)
	go(3, Vector2.LEFT)
	await seconds(game.tuning.pitch_s - 0.4)
	game.swing(1)
	go(3, Vector2(-1.0, 0.9).normalized(), true)
	go(4, Vector2(-1.0, -0.9).normalized(), true)
	# The stick is still going round and the ball has just left it: five frames more and the words hide it.
	await frames(5)
	still("pelota_bateada")
	await seconds(0.31)
	halt(3)
	await seconds(0.3)
	halt(4)
	await seconds(3.0)


## The cutter's light on a raft with two people, and what its captain has to say.
func _toma_guardacostas() -> void:
	await ashore(&"sandbar", 1, 460.0, 2)
	await at_sea(&"raft", [CrossingBeat.create(5.0, K.CUTTER, 0, CrossingBeat.Side.EAST)], [&"raft_vela"])
	place(1, crossing.deck_center() + Vector2(-21.0, 3.0))
	place(2, crossing.deck_center() + Vector2(21.0, 3.0))
	await frames(2)
	holds(1)
	holds(2)
	while crossing.elapsed_s < 4.0:
		await frames(1)
	rolls()
	# The trailer says it again in its own letters.
	expects("tres copias, y no hay papel carbón.", "three copies, and there's no carbon paper.")
	_captain_beside_his_ship()
	await _stills("guardacostas", 14.0)


# The trailer shows the middle of the view twice as large, and the captain speaks from its foot. His face, as the
# game draws it, comes up beside his ship: a joke needs somebody to tell it.
func _captain_beside_his_ship() -> void:
	var panel: ScenePanel = shell.hud.scene_panel
	while not panel.visible:
		await frames(1)
	await frames(2)
	var frame := panel.get(&"_frame") as Control
	var portrait := panel.get(&"_portrait") as Control
	for each: Control in [frame, portrait]:
		each.scale = Vector2(2.0, 2.0)
	frame.position = Vector2(125.0, 92.0)
	portrait.position = frame.position + (ScenePanel.FRAME_SIZE - ScenePanel.PORTRAIT_SIZE)


## The raid as the night falls: crabs out of the sand, and two players who make for the water, where they do not follow.
func _toma_cangrejos() -> void:
	await ashore(&"coast_cay", 2, 418.0, 2)
	var camp: Vector2 = ground_near(cell_px(poi(&"camp_ruin")))
	place(1, camp + Vector2(96.0, 10.0))
	place(2, camp + Vector2(74.0, 22.0))
	await seconds(1.0)
	for i: int in 9:
		var crab: Creature = creature_at(&"raid_crab", camp + Vector2(128.0 + 15.0 * (i % 3), -6.0 + 13.0 * (i / 3)))
		(crab.brain as NightRaid).release()
	rolls()
	await seconds(0.4)
	go(1, Vector2.LEFT)
	go(2, Vector2.LEFT)
	await _stills("cangrejos", 3.0)


## The village's wedding.
func _toma_boda() -> void:
	await _village(330.0, 4, &"the_wedding", [Vector2(-58.0, 6.0), Vector2(-44.0, 12.0), Vector2(44.0, 12.0), Vector2(58.0, 6.0)])
	tidy(_piece(&"the_wedding").global_position)
	rolls()
	await _stills("boda", 6.0)


## The dominoes night, played for real.
func _toma_domino() -> void:
	await ashore(&"coast_cay", 2, 446.0, 4)
	var camp: Vector2 = ground_near(body(1).global_position + Vector2(0.0, -40.0))
	tidy(camp)
	fire_at(camp + Vector2(0.0, -16.0))
	session.spawn_pickup(&"dominoes", 1, session.to_local(camp + Vector2(0.0, 8.0)))
	for peer: int in [1, 2, 3, 4]:
		place(peer, camp + [Vector2(-20.0, -4.0), Vector2(20.0, -4.0), Vector2(-34.0, 18.0), Vector2(34.0, 18.0)][peer - 1])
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
	# The second player has the face and the braids of the first one in the queue, so it is the third who asks.
	await _village(150.0, 3, &"la_cola", [Vector2(40.0, -18.0), Vector2(40.0, -160.0), Vector2(52.0, 74.0)])
	say(3, "¿Quién es el último?", "Who's last in line?")
	rolls()
	await _stills("cola", 6.0)


## The lighthouse at the last light, and one person alone at its foot.
func _toma_faro() -> void:
	await ashore(&"lighthouse_caridad", 4, 446.0)
	flag(&"caridad_lamp")
	flag(&"faro_prendido")
	var foot: Vector2 = cell_px(poi(&"lighthouse_tower") + Vector2i(0, 2))
	fire_at(foot)
	place(1, foot + Vector2(-22.0, -6.0))
	# The lamp whole, up to its roof.
	body(1).camera.position.y -= 28.0
	body(1).camera.reset_smoothing()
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
	var english: bool = language == "en"
	var patrol: PatrolData = boat.data.patrol
	calls_out("%s_squad_LAND" % boat.data.id, patrol.squad_land_lines_en if english else patrol.squad_land_lines_es,
			"The inspection has begun. Even the coconuts will be counted." if english else "Comienza la inspección. Se contarán hasta los cocos.")
	expects("Se contarán hasta los cocos.", "Even the coconuts will be counted.")
	# The arrow to the raft's place would cross their words.
	shell.hud.site_arrow.modulate.a = 0.0
	expects("Aquí no hay na' que ver, compañero.", "Nothing to see here, comrade.")
	var brain := boat.brain as PatrolRoute
	brain.set_clock(boat.data.patrol.horizon_warning_s + 30.0)
	boat.advance(0.0)
	brain.spot(body(1), &"sight")
	# He waits for them under the water, and nothing he would say of it may be over his head on the sand.
	shell.hud.meter_voices.set_process(false)
	var album := AlbumKeeper.of(session)
	album.set_process(false)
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
	# Of all he sees when he comes up, the soldiers are the news.
	for node: Node in get_tree().get_nodes_in_group(Creature.GROUP):
		if (node as Creature).data.id != &"shore_soldier":
			album.perfil.keep_seen((node as Creature).data.id)
	album.set_process(true)
	await seconds(0.15)
	rolls()
	# Long enough for both to be read before he takes to his heels: the camera goes with him, and their words out of it.
	await seconds(1.25)
	go(1, inland, true)
	await _stills("patrulla", 5.0)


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


## The raft is built by two people: the work of two minutes in under three seconds, a stage at a time.
func _toma_balsa() -> void:
	await ashore(&"sandbar", 1, 90.0, 2)
	var site: BuildSite = null
	for node: Node in get_tree().get_nodes_in_group(BuildSite.GROUP):
		site = node as BuildSite
	if site == null:
		fail("no raft site")
		return
	# What lies in reach is picked up before anything is built.
	tidy(site.global_position, 3.0)
	place(1, site.global_position + Vector2(-22.0, 17.0))
	place(2, site.global_position + Vector2(3.0, 17.0))
	await seconds(1.0)
	site.put_in(site.recipe.inputs)
	holds(1)
	holds(2)
	await frames(10)
	rolls()
	for stage: int in 4:
		for part: int in 25:
			if is_instance_valid(site):
				site.work(0.01)
			await frames(1)
			if stage == 2 and part == 16:
				# The two shares on screen are not the same one: the goal counts the whole raft, the prompt this stage.
				still("balsa_a_medias")
		await seconds(0.25)
	halt(1)
	halt(2)
	await seconds(2.0)


## The libreta of a third island: what they wrote on the way, the album's jokes and the route.
func _toma_libreta() -> void:
	await ashore(&"mangrove_maze", 3, 300.0)
	var menu: PauseMenu = shell.hud.pause_menu
	menu.open()
	menu.open_libreta()
	await frames(10)
	var page := menu.view as LibretaPage
	var book := LibretaKeeper.of(session).book()
	# The stage came straight to this island: the book is written again from the first landing on.
	book.entries.clear()
	book.write_arrival(2, 2)
	book.write_arrival(3, 3, {"isle": "mangrove_maze"})
	# From here the page is written by hand, not by the run.
	page.session = null
	page.apuntes = Apuntes.new()
	for id: StringName in [&"land_crab", &"reef_shark"]:
		page.apuntes.observe([id] as Array[StringName], page.apuntes.table.watch_s)
	page.album = Perfil.load_from(Perfil.path_beside(_settings_path))
	for id: StringName in [&"land_crab", &"reef_shark", &"morena", &"hutia", &"pelican"]:
		page.album.keep_seen(id)
	page.show_state(book, 3, -1.0, language, {1: &"coast_cay", 2: Journey.offers(2, book.run_seed)[0], 3: &"mangrove_maze"})
	await frames(6)
	page.scroll.scroll_vertical = 100000
	rolls()
	await _stills("libreta", 1.0)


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
