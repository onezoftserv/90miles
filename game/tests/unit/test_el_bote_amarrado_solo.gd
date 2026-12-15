extends GutTest
## el-bote-amarrado with exactly 1 player, offline, through the game shell: no hosting, no port, no
## second peer (escape-routes "The family's boat", "Tying the family's boat down", "The family's
## boat's crossing"; npcs-dialogue "La familia de Bahamas"; design D10, digging in with an oar). On a
## line of the sandbar, the storm key and the final bar, the lone player finds the family's boat on the
## shore water nearest the family's house, ties it alone with an 8 s hold and nothing spent while the
## hurricane is warned, reads the tie's line, waits out the storm (no sailing while it is warned or
## blowing, and the prompt says why), then sails on a boat of 160 and lands on the final bar with no
## vessel and the bar's leftover parts in the raft's site. An untied boat is lost when the storm comes
## in, with its line, and carries nobody after; within the last 2 s no tie is offered and a hold the host
## hears then ties nothing. Rosita asks for the help, drops the ask once it is tied, and after the
## storm offers the ride or mourns the boat. The shovel oar digs its pit in the dune while the storm is
## warned, and in the pit the storm neither pushes nor harms.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CICLON := preload("res://tests/unit/test_el_ciclon_solo.gd")
const T := DataEnums.Terrain
const CHAIN: StringName = &"storm_family"
const BOAT: StringName = &"bote_familia"
const HOUSE: StringName = &"casa_de_la_familia"
const TIED_FLAG: StringName = &"bote_familia_amarrado"
const LOST_FLAG: StringName = &"bote_familia_perdido"
const SHOVEL: StringName = &"shovel_oar"
const RUN_SEED: int = 1
const LAND_S: float = 20.0
const FRAME_S: float = 1.0 / 60.0
## Seconds of the warning, then of the storm (weather/huracan.tres).
const WARNING_S: float = 150.0
const STORM_S: float = 240.0
## The final bar: the line's third island.
const BAR_LAYOUT: StringName = &"final_sandbar_3"
## The rings of land the hurricane's surge covers (weather/huracan.tres `water_rise_tiles`).
const SURGE_RINGS: int = 3
## Rosita's warnings and her talk after the storm, as el-ciclon wrote them.
const WARN_LINES: Array[StringName] = [&"rosita_warn_1", &"rosita_warn_2", &"rosita_warn_3", &"rosita_warn_4", &"rosita_warn_5"]
const AFTER_LINES: Array[StringName] = [&"rosita_after_1", &"rosita_after_2", &"rosita_after_3", &"rosita_after_4", &"rosita_after_5"]
## Talks after the storm in which she says each line of her after-talk once (the boat's and five).
## Re-pinned 2026-12-15 (la-cama): 7, with her offer of the bed, the last of each after-storm talk.
const AFTER_TALKS: int = 7
const BED_OFFER: StringName = &"rosita_after_cama"
var settings_path: String = UserTmp.path("test_el_bote_amarrado_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(CICLON.storm_journey())
	# el-hotel: the family's storm key, whatever the run seed draws.
	ChainVariants.pin(CHAIN, &"")


func after_each() -> void:
	get_tree().paused = false
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the storm key with the sky's clock stopped (the test turns it) and an empty bag.
# Null when the travel did not land there.
func _on_the_key() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON.on_the_key(shell), LAND_S)
	if not CICLON.on_the_key(shell):
		return null
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	return shell


static func _routes(shell: GameShell) -> IslandRoutes:
	return shell.session.get_node_or_null(^"Routes") as IslandRoutes


static func _boat(shell: GameShell) -> RouteSighting:
	var routes := _routes(shell)
	return routes.sightings.get(BOAT) as RouteSighting if routes != null else null


# Holds interact for `seconds`, then lets go.
static func _hold(body: PlayerBody, seconds: float) -> void:
	for i: int in roundi(seconds / FRAME_S):
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		body.advance(FRAME_S)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	body.advance(FRAME_S)


static func _bag_empty(body: PlayerBody) -> bool:
	for slot: InventorySlot in body.inventory.slots:
		if not slot.is_empty():
			return false
	return true


static func _slot_of(body: PlayerBody, id: StringName) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			return index
	return -1


# Player 1 talks to Rosita from beside her; the line ids heard, the panel closed again.
static func _talk(shell: GameShell) -> Array[StringName]:
	var npcs := NpcKeeper.of(shell.session)
	var rosita := npcs.body_of(&"rosita")
	if rosita == null:
		return [] as Array[StringName]
	var lone := shell.session.body(1)
	lone.global_position = rosita.global_position + Vector2(8.0, 0.0)
	npcs.last_heard = [] as Array[StringName]
	rosita.interactable.use(lone)
	var heard: Array[StringName] = npcs.last_heard.duplicate()
	if npcs.panel != null and is_instance_valid(npcs.panel):
		npcs.panel.close()
	return heard


# The lines player 1 hears over `talks` talks with Rosita, in order.
static func _talks(shell: GameShell, talks: int) -> Array[StringName]:
	var heard: Array[StringName] = []
	for i: int in talks:
		heard.append_array(_talk(shell))
	return heard


# Sails off in the carrier of `route_id` as player 1 (a first press the patrol would see only warns).
static func _sail(shell: GameShell, route_id: StringName) -> bool:
	if shell.session.start_route_for(CoopSession.HOST_ID, route_id):
		return true
	return shell.session.start_route_for(CoopSession.HOST_ID, route_id)


func test_solo_ties_the_familys_boat_and_sails_in_it_after_the_storm() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell, "the lone player lands on the storm key")
	if shell == null:
		return
	var routes := _routes(shell)
	var boat := _boat(shell)
	assert_not_null(boat, "the family's boat floats off the key")
	if boat == null:
		return
	var built: IslandLayout = shell.island.built
	var house: Vector2i = built.poi_cells.get(HOUSE, Vector2i(-1, -1))
	assert_gte(house.x, 0, "the family's house stands")
	assert_eq(built.route_starts.get(BOAT, Vector2i(-2, -2)), house, "the boat starts at the house")
	var none: Array[Vector2i] = []
	var cell: Vector2i = CreatureNav.cell_of(boat.global_position)
	assert_eq(cell, IslandRoutes.shore_water_cell(built.terrain, built.size, house, none, IslandRoutes.STARTER_WATER), "on the shore water nearest the house")
	assert_true(TerrainQuery.is_water(built.terrain.terrain_at(cell)), "on the water")
	var body := shell.session.body(1)
	body.global_position = boat.global_position
	routes.discover_check()
	assert_true(routes.is_discovered(BOAT), "found beside it")
	assert_eq(boat.stage(), RouteSighting.Stage.FREE, "moored loose")
	assert_eq(boat.hold_time_for(body), 8.0, "an 8 s tie")
	# Thirty seconds after the landing, with an empty bag.
	CICLON._turn(shell, 30.0)
	await wait_process_frames(1)
	assert_true(boat.enabled, "the tie is offered while it is warned")
	var words := HudText.load_default()
	assert_eq(" ".join(InteractPrompt.head_parts(boat, body, "E", words, "es")), "[E] Amarrar el bote")
	assert_eq(" ".join(InteractPrompt.head_parts(boat, body, "E", words, "en")), "[E] Tie down the boat")
	assert_false(routes.start_for(1, BOAT), "loose, it carries nobody")
	_hold(body, 4.0)
	assert_eq(boat.stage(), RouteSighting.Stage.FREE, "half a hold ties nothing")
	_hold(body, 8.2)
	assert_eq(boat.stage(), RouteSighting.Stage.RIDE, "tied by one player alone")
	assert_true(_bag_empty(body), "nothing spent: the family has the rope")
	assert_true(shell.session.run_record.has_flag(TIED_FLAG), "the tie's flag")
	await wait_process_frames(1)
	assert_eq(shell.hud.note_label.shown_text(), words.flag_line(TIED_FLAG, "es"), "they read the tie's line")
	# No sailing while it is warned, and the prompt says why.
	var sea_closed: String = words.refusal(RouteRefusal.SEA_CLOSED, "es")
	assert_false(shell.session.start_route_for(CoopSession.HOST_ID, BOAT), "no sailing while it is warned")
	assert_true(Array(InteractPrompt.sea_closed_lines(shell.session, words, "es")).has(sea_closed), "the boat's prompt says why")
	assert_true(shell.crossings.is_empty(), "no crossing")
	var keeper := HurricaneKeeper.of(shell.session)
	CICLON._turn(shell, WARNING_S - 30.0 + 1.0)
	assert_true(keeper.is_blowing(), "the storm comes in")
	assert_false(boat.gone, "tied, the boat holds")
	assert_false(shell.session.run_record.has_flag(LOST_FLAG))
	assert_false(shell.session.start_route_for(CoopSession.HOST_ID, BOAT), "nor while it blows")
	CICLON._turn(shell, STORM_S)
	assert_false(keeper.sea_closed(), "it passed")
	assert_true(InteractPrompt.sea_closed_lines(shell.session, words, "es").is_empty(), "the prompt drops the line")
	assert_eq(" ".join(InteractPrompt.head_parts(boat, body, "E", words, "es")), "[E] Zarpar en el bote")
	body.global_position = boat.global_position
	assert_true(_sail(shell, BOAT), "after it the boat sails")
	assert_true(routes.has_left(1), "gone in the family's boat")
	assert_eq(shell.crossings.size(), 1)
	if shell.crossings.size() != 1:
		return
	var crossing := shell.crossings[0] as Crossing
	assert_eq(crossing.route.id, BOAT)
	assert_eq(crossing.integrity.value, 160.0, "a boat of integrity 160")
	crossing.plan = CrossingPlan.create(60.0)
	CrossingRig.run(crossing, 60.0)
	await wait_until(func() -> bool: return shell.flow == GameShell.Flow.RUN and is_instance_valid(shell.island) and shell.island.layout.id == BAR_LAYOUT, LAND_S)
	assert_eq(shell.flow, GameShell.Flow.RUN, "the lone player lands")
	assert_eq(shell.island.layout.id, BAR_LAYOUT, "on the final bar")
	assert_null(shell.session.get_node_or_null(NodePath(SandbarIsland.RAFT_NAME)), "nothing beached: the husband took his boat home")
	var site := shell.session.get_node_or_null(NodePath(SandbarIsland.RAFT_SITE_NAME)) as BuildSite
	assert_not_null(site, "the raft's site")
	if site != null:
		assert_eq(site.deposited, site.recipe.inputs, "the bar's leftover parts lie in it")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_an_untied_boat_is_lost_when_the_storm_comes_in() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var boat := _boat(shell)
	assert_not_null(boat)
	if boat == null:
		return
	var keeper := HurricaneKeeper.of(shell.session)
	CICLON._turn(shell, WARNING_S + 1.0)
	assert_true(keeper.is_blowing(), "the storm comes in")
	assert_true(boat.gone, "the storm took the loose boat")
	assert_eq(boat.stage(), RouteSighting.Stage.GONE)
	assert_true(shell.session.run_record.has_flag(LOST_FLAG), "the loss's flag")
	assert_false(shell.session.run_record.has_flag(TIED_FLAG))
	await wait_process_frames(1)
	var words := HudText.load_default()
	assert_eq(shell.hud.note_label.shown_text(), words.flag_line(LOST_FLAG, "es"), "they read the loss's line")
	CICLON._turn(shell, STORM_S)
	assert_false(keeper.sea_closed(), "it passed")
	shell.session.body(1).global_position = boat.global_position
	assert_false(_sail(shell, BOAT), "the boat carries nobody")
	assert_true(shell.crossings.is_empty(), "no crossing")
	# Rosita greets them after the storm; her talk after it, each line once, mourns the boat.
	assert_eq(_talk(shell), [&"rosita_after_greet"] as Array[StringName], "her greeting after it")
	var after: Array[StringName] = _talks(shell, AFTER_TALKS)
	assert_has(after, &"rosita_after_perdido", "one of her lines: the storm took the boat")
	assert_does_not_have(after, &"rosita_after_bote", "and none offers the ride")
	for id: StringName in after:
		assert_true(id == &"rosita_after_perdido" or id == BED_OFFER or AFTER_LINES.has(id), "%s: her talk after the storm" % id)


func test_no_tie_once_the_storm_is_on_it() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var routes := _routes(shell)
	var boat := _boat(shell)
	assert_not_null(boat)
	if boat == null:
		return
	var keeper := HurricaneKeeper.of(shell.session)
	CICLON._turn(shell, WARNING_S - 1.5)
	assert_true(keeper.is_warned(), "still warned")
	assert_false(keeper.ties_open(), "a second and a half off: the ties are closed")
	assert_false(routes.storm_tie_open())
	await wait_process_frames(1)
	assert_false(boat.enabled, "no tie offered")
	assert_true(boat.shown(), "the boat is still there, loose")
	var body := shell.session.body(1)
	body.global_position = boat.global_position
	_hold(body, 8.2)
	assert_eq(boat.stage(), RouteSighting.Stage.FREE, "a hold ties nothing")
	# A hold the host hears now (a client's that ended inside the margin) ties nothing either.
	boat.interacted.emit(body)
	assert_eq(boat.stage(), RouteSighting.Stage.FREE)
	assert_false(routes.tie_against_storm(BOAT))
	assert_false(shell.session.run_record.has_flag(TIED_FLAG))
	CICLON._turn(shell, 2.0)
	assert_true(keeper.is_blowing())
	assert_true(boat.gone, "and the storm takes it")


func test_rosita_asks_for_the_boat_drops_it_once_tied_and_offers_the_ride_after() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var boat := _boat(shell)
	assert_not_null(boat)
	assert_not_null(NpcKeeper.of(shell.session).body_of(&"rosita"), "Rosita on the storm key")
	if boat == null:
		return
	assert_eq(_talk(shell), [&"rosita_greet_1", &"rosita_greet_2", &"rosita_greet_3", &"rosita_greet_bote"] as Array[StringName], "her warning, then the boat")
	# Her chat states share one count of visits (NpcTalk counts them by the state's name), so the line
	# a state lists first is heard first only on a first chat, as this one is.
	assert_eq(_talk(shell), [&"rosita_warn_bote"] as Array[StringName], "while it is loose, the boat first")
	boat.use(shell.session.body(1))
	assert_true(shell.session.run_record.has_flag(TIED_FLAG), "tied")
	var warned: Array[StringName] = _talks(shell, WARN_LINES.size())
	for id: StringName in warned:
		assert_true(WARN_LINES.has(id), "%s: tied, her warnings without the boat" % id)
	CICLON._turn(shell, WARNING_S + STORM_S + 1.0)
	assert_false(HurricaneKeeper.of(shell.session).sea_closed(), "it passed")
	var after: Array[StringName] = _talks(shell, AFTER_TALKS)
	assert_has(after, &"rosita_after_bote", "one of her lines after it: the ride to the last bar")
	assert_does_not_have(after, &"rosita_after_perdido")
	for id: StringName in after:
		assert_true(id == &"rosita_after_bote" or id == BED_OFFER or AFTER_LINES.has(id), "%s: her talk after the storm" % id)


func test_tied_before_meeting_her_she_does_not_ask() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var boat := _boat(shell)
	assert_not_null(boat)
	if boat == null:
		return
	boat.use(shell.session.body(1))
	assert_eq(_talk(shell), [&"rosita_greet_1", &"rosita_greet_2", &"rosita_greet_3"] as Array[StringName], "her warning alone")


func test_the_shovel_oar_digs_in_on_the_dune_and_the_pit_keeps_the_storm_off() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var terrain := shell.session.terrain
	var tide := TideKeeper.of(shell.session)
	# A dune cell above the surge's rings and the day tide's band that nothing already shelters.
	var dune: Vector2i = CICLON._find(shell, func(cell: Vector2i) -> bool:
		if terrain.terrain_at(cell) != T.DUNE or terrain.is_sheltered(cell):
			return false
		return tide == null or (tide.rings.get(cell, 0) > SURGE_RINGS and not tide.band.has(cell)))
	assert_gte(dune.x, 0, "a dune above the surge")
	if dune.x < 0:
		return
	body.inventory.add(SHOVEL, 1)
	var slot: int = _slot_of(body, SHOVEL)
	shell.hud.strip.select(slot)
	await wait_process_frames(2)
	assert_eq(body.held_slot, slot, "the shovel oar in hand")
	body.global_position = IslandLayout.cell_center(dune)
	var recipe := GameState.content.get_entry(&"recipes", &"hueco") as RecipeData
	assert_true(HurricaneKeeper.of(shell.session).is_warned(), "while it is warned")
	assert_eq(body.crafter.ground_recipe(body.position), recipe, "the shovel oar on the dune: its pit")
	var uses: int = body.inventory.slots[slot].uses_left
	var pit := body.crafter.make_on_ground(body.position) as Hueco
	assert_not_null(pit, "a pit where the player stands")
	if pit == null:
		return
	assert_eq(pit.cell(), dune)
	assert_eq(body.inventory.slots[slot].uses_left, uses - 1, "one use of the oar")
	assert_true(terrain.is_sheltered(dune), "the pit shelters its cell")
	CICLON._turn(shell, WARNING_S + 1.0)
	assert_true(HurricaneKeeper.of(shell.session).is_blowing(), "the storm comes in")
	body.global_position = IslandLayout.cell_center(dune)
	assert_true(terrain.is_sheltered(dune), "above the surge the pit still shelters its cell")
	var from: Vector2 = body.global_position
	for i: int in 60:
		body.intent = MoveIntent.new()
		body.advance(FRAME_S)
	assert_almost_eq(body.global_position.distance_to(from), 0.0, 0.5, "no wind in the pit")
	var health: float = body.meters.health
	for i: int in 30:
		body.meters.tick(1.0, body._meter_context())
	assert_almost_eq(body.meters.health, health, 0.01, "no harm in the pit")
