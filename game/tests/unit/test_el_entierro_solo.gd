extends GutTest
## el-entierro (island-generation "The funeral", survival-meters "Burying a companion" and "Leaving a
## companion unburied", npcs-dialogue "A buried companion's body") with exactly 1 player, offline (no
## hosting, no port, no second peer), through the real shell, the funeral pinned (the GUT hook holds it
## off elsewhere): Marisol, lost when the raft broke under her, washes up on the coast cay's shore; the
## lone player sees her, buries her by hand and is lifted, a cross stands, and the next island brings
## no second body. Dead ashore, she is buried beside where she fell, with the shovel, and her body goes
## into the grave. Left unburied, sailing on weighs on the lone player once; a capture that moves them
## costs nothing.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MARISOL: StringName = &"marisol"
const SANDBAR: StringName = &"sandbar"
const COAST: StringName = &"coast_cay"
const REEF: StringName = &"reef_traps"
const PIECE: StringName = &"the_funeral"
const SHOVEL: StringName = &"shovel_oar"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const L := Entierro.Line
const T := DataEnums.Terrain

var settings_path: String = UserTmp.path("test_el_entierro_solo_settings.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	SetPieceSites.hold_off()
	SetPieceSites.pin(PIECE, true)


func after_each() -> void:
	SetPieceSites.hold_off()
	Engine.time_scale = 1.0
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The first run seed whose lot stands Marisol on the sandbar.
func _seed() -> int:
	for run_seed: int in range(1, 200):
		if CompanionLot.plan_for(run_seed, GameState.content).has(MARISOL):
			return run_seed
	return 0


# A solo run on the sandbar, island 1, by day, with her seed.
func _run() -> PlayerBody:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.session.world_state["run_seed"] = _seed()
	shell.session.travel_to(String(SANDBAR), 1, "", {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	return body


func _keeper() -> CompanionKeeper:
	return CompanionKeeper.of(shell.session)


func _funeral() -> Entierro:
	return Entierro.of(shell.session)


func _route(id: StringName) -> RouteData:
	return GameState.content.get_entry(&"routes", id) as RouteData


# Talks Marisol into the party; returns her body.
func _join(body: PlayerBody) -> CompanionBody:
	var standing := NpcKeeper.of(shell.session).body_of(MARISOL)
	if standing == null:
		return null
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	PeopleRig.say_yes(body, standing)
	await wait_process_frames(2)
	return _keeper().body_of(MARISOL)


# A raft crossing of the lone player that broke on the way, with no spare tube.
func _broken_raft() -> CrossingResult:
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.broken = true
	result.tubes_left = 0
	result.riders[1] = {"health": 80.0, "energy": 40.0, "aboard": false, "dead": false}
	return result


# Marisol joins on the sandbar, boards the raft with the lone player, and the raft breaks under her on
# the way to the coast cay: she is lost, and the lone player lands there.
func _lose_her_at_sea(body: PlayerBody, landing: StringName = COAST) -> bool:
	var marisol := await _join(body)
	if marisol == null:
		return false
	marisol.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	_keeper().board(_route(&"raft"), body.global_position, [body] as Array[PlayerBody])
	shell.travel._results.append(_broken_raft())
	shell.session.travel_to(String(landing), 2, "", {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	await wait_physics_frames(2)
	return true


# A soldier's capture of the lone player, played to its end.
func _capture(body: PlayerBody) -> void:
	var patrol := (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	var capture := CaptureScene.of(shell.session)
	CaptureRules.capture(body, body, patrol)
	capture.on_captured(body, null)
	await wait_process_frames(2)
	var guard: int = 0
	while capture.playing and guard < 40:
		capture.skip()
		guard += 1
	await wait_process_frames(3)


func _cell_of(node: Node2D) -> Vector2i:
	return CreatureNav.cell_of(shell.session.to_local(node.global_position))


func _hand(body: PlayerBody, id: StringName) -> void:
	body.inventory.add(id, 1)
	body.held_slot = -1
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index


# lo-que-dice-la-regla: nobody ever died on the secret cay, and nobody is brought there.
func test_solo_the_sea_brings_nobody_to_the_secret_cay() -> void:
	var body := await _run()
	assert_true(await _lose_her_at_sea(body, &"cayo_sin_norte"), "she joined on the sandbar")
	assert_true(shell.island.layout.off_graph)
	assert_eq((_keeper().members[MARISOL] as CompanionKeeper.Member).where, CompanionKeeper.Where.GONE)
	assert_null(_funeral().grave_of(MARISOL), "no grave on the one untouched beach")
	shell.session.travel_to(String(COAST), 2, "", {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	await wait_physics_frames(2)
	assert_not_null(_funeral().grave_of(MARISOL), "she comes ashore on the next")


func test_solo_the_sea_brings_her_back_and_the_lone_player_buries_her() -> void:
	var body := await _run()
	assert_true(await _lose_her_at_sea(body), "she joined on the sandbar")
	var member: CompanionKeeper.Member = _keeper().members.get(MARISOL)
	if member == null:
		return
	assert_eq(shell.island.layout.id, COAST)
	assert_eq(member.where, CompanionKeeper.Where.GONE, "the sea took her")
	var grave := _funeral().grave_of(MARISOL)
	assert_not_null(grave, "the sea brought her back")
	if grave == null:
		return
	var run_seed: int = int(shell.session.world_state["run_seed"])
	var cell: Vector2i = _cell_of(grave)
	assert_eq(cell, Entierro.shore_cell(shell.island.built, run_seed, 2, MARISOL), "on the shore cell her dice chose")
	assert_eq(shell.island.built.terrain.terrain_at(cell), T.BEACH, "on the sand")
	assert_true(grave.figure, "her body lies on the sand")
	assert_null(_keeper().body_of(MARISOL), "no companion stands up from the sea")
	assert_true(shell.session.run_record.has_flag(Entierro.flag_of(MARISOL)))
	# The lone player walks down to her and sees her.
	var player := shell.session.body(1)
	player.global_position = grave.global_position
	await wait_physics_frames(2)
	assert_true(_funeral().said.has([L.SEEN, MARISOL]), "the sea brought her back, and the player reads it")
	# By hand: twelve spadefuls, a breath of energy each.
	player.meters.morale = 40.0
	var energy: float = player.meters.energy
	for i: int in 11:
		grave.use(player)
	assert_false(grave.closed, "eleven spadefuls are not a grave")
	grave.use(player)
	assert_true(grave.closed, "the twelfth closes it")
	assert_almost_eq(player.meters.energy, energy - 18.0, 0.01, "1.5 energy a spadeful")
	assert_almost_eq(player.meters.morale, 55.0, 0.01, "+15 for the one who buried her")
	assert_eq(AnimoPlaces.of(shell.session).crosses.size(), 1, "a cross on her grave")
	assert_true(shell.session.run_record.has_flag(Entierro.buried_flag_of(MARISOL)))
	assert_true(_funeral().said.has([L.BURIED, MARISOL]))
	assert_eq(_keeper().fates()[MARISOL], EndingRoleData.NpcEndState.DIED, "her fate stays for the endings")
	# The next island brings no second body.
	var island: GeneratedIsland = ReefSamples.dressed(shell.travel.run_seed(), 3)
	shell.session.travel_to(String(REEF), 3, island.island_hash, {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	await wait_physics_frames(2)
	assert_eq(_funeral().graves().size(), 0, "she was buried once")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_solo_dead_ashore_she_is_buried_beside_where_she_fell() -> void:
	var body := await _run()
	var marisol := await _join(body)
	assert_not_null(marisol)
	if marisol == null:
		return
	var keeper := _keeper()
	var member: CompanionKeeper.Member = keeper.members[MARISOL]
	member.state.alive = false
	marisol.show_state(member.state)
	keeper._died(member)
	await wait_physics_frames(2)
	var grave := _funeral().grave_of(MARISOL)
	assert_not_null(grave, "a grave beside her")
	if grave == null:
		return
	assert_false(grave.figure, "her own body lies where it fell")
	var fell: Vector2i = _cell_of(marisol)
	assert_eq(_cell_of(grave), Entierro.grave_cell(shell.island.built, fell), "the nearest ground that takes a shovel")
	assert_not_null(keeper.body_of(MARISOL), "her body is still there")
	# With the shovel: three spadefuls.
	var player := shell.session.body(1)
	player.global_position = grave.global_position
	_hand(player, SHOVEL)
	var uses: int = player.inventory.slots[player.held_slot].uses_left
	player.meters.morale = 40.0
	for i: int in 3:
		grave.use(player)
	assert_true(grave.closed, "the shovel digs four at a time")
	assert_eq(player.inventory.slots[player.held_slot].uses_left, uses - 3, "and wears")
	assert_almost_eq(player.meters.morale, 55.0, 0.01)
	await wait_process_frames(2)
	assert_null(keeper.body_of(MARISOL), "her body went into the grave")
	assert_null(member.body)
	assert_eq(keeper.fates()[MARISOL], EndingRoleData.NpcEndState.DIED)
	assert_eq(AnimoPlaces.of(shell.session).crosses.size(), 1)


func test_solo_sailing_on_with_her_unburied_weighs_once() -> void:
	var body := await _run()
	assert_true(await _lose_her_at_sea(body), "she joined on the sandbar")
	var grave := _funeral().grave_of(MARISOL)
	assert_not_null(grave)
	if grave == null:
		return
	var player := shell.session.body(1)
	player.meters.morale = 60.0
	var routes := shell.session.get_node(^"Routes") as IslandRoutes
	routes._depart(&"raft", [1] as Array[int])
	assert_almost_eq(player.meters.morale, 45.0, 0.01, "-15: she stays behind with no grave")
	assert_true(_funeral().said.has([L.LEFT, MARISOL]), "and the player reads it")
	assert_true(_funeral().paid(grave), "once")
	_funeral()._on_route_started(&"raft", [1] as Array[int])
	assert_almost_eq(player.meters.morale, 45.0, 0.01, "not twice")


func test_solo_a_capture_that_moves_the_party_costs_nothing() -> void:
	var body := await _run()
	assert_true(await _lose_her_at_sea(body), "she joined on the sandbar")
	var funeral := _funeral()
	assert_not_null(funeral.grave_of(MARISOL), "she washed up on the coast cay")
	var said: Array[Array] = funeral.said
	var player := shell.session.body(1)
	await _capture(player)
	assert_ne(shell.island.layout.id, COAST, "the capture moved the lone player off the coast cay")
	assert_false(said.has([L.LEFT, MARISOL]), "no line for leaving her: the capture took them")
	assert_true(shell.session.run_record.has_flag(Entierro.flag_of(MARISOL)), "her body's place was settled")
	await wait_physics_frames(2)
	assert_eq(_funeral().graves().size(), 0, "and no second body comes")
