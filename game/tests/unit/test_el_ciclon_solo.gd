extends GutTest
## el-ciclon with exactly 1 player, offline, through the game shell (weather-daynight "Hurricane boss",
## "The surge"; player-movement "The hurricane's wind"; survival-meters "The hurricane's harm";
## structures "What the storm breaks", "The tie"; escape-routes "The sea closed by the hurricane";
## island-generation "Storm key contents"; crafting-inventory "The pit by hand"; npc "Rosita"; ui-shell
## "Telling the hurricane"): on a line of the sandbar, the storm key and the final bar, the lone player
## lands on the storm key with the hurricane warned; Rosita says it is coming, the weather window counts
## it down and the player says it once; an empty hand digs a pit in the dune while it is warned and
## never after; out in the storm the wind pushes and the storm harms, and the family's house shelters;
## the surge takes three rings and gives them back, putting out a fire and taking a pick-up; an untied
## raft is smashed and a still taken, a tied one holds and loses a quarter; no launch until it passes,
## and the raft's prompt says why; after it the wreck field holds three times its pickings; the storm
## bar shows the time left; the hurricane goes in the album when it blows and in the libreta when it
## is watched from shelter.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const T := DataEnums.Terrain
const CHAIN: StringName = &"storm_family"
const RUN_SEED: int = 1
const LAND_S: float = 20.0
const FRAME_S: float = 1.0 / 60.0
const HOUSE: StringName = &"casa_de_la_familia"
const FIELD: StringName = &"campo_de_restos"
## Seconds of the warning, then of the storm (weather/huracan.tres).
const WARNING_S: float = 150.0
const STORM_S: float = 240.0
var settings_path: String = UserTmp.path("test_el_ciclon_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(storm_journey())
	# el-hotel: the family's storm key, whatever the run seed draws (one in three is the resort).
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


## The sandbar, the storm key, then the final bar: one crossing reaches the storm key, which is not the
## last island, as in a run.
static func storm_journey() -> JourneyData:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN, &"final_sandbar"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 50, 70])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	return journey


## Whether `shell` stands on the storm key.
static func on_the_key(shell: GameShell) -> bool:
	return shell.travel != null and shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN)


# A solo shell, the lone player on the sandbar with input off.
func _solo_shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	return shell


# A solo shell on the storm key with the sky's clock stopped (the test turns it). Null when the travel
# did not land there.
func _on_the_key(with_creatures: bool = false) -> GameShell:
	var shell: GameShell = _solo_shell()
	shell.island.with_creatures = with_creatures
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return on_the_key(shell), LAND_S)
	if not on_the_key(shell):
		return null
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	return shell


static func sky_of(shell: GameShell) -> WorldSky:
	return shell.session.sky if shell.session.sky != null else WeatherManager.sky


# The sky `seconds` on, a second at a time so every change is heard in order; then the island's tide
# reads it.
static func _turn(shell: GameShell, seconds: float) -> void:
	var sky: WorldSky = sky_of(shell)
	var left: float = seconds
	while left > 0.0:
		var step: float = minf(left, 1.0)
		sky.advance(step)
		left -= step
	var tide := TideKeeper.of(shell.session)
	if tide != null:
		tide.step()


# The first cell of the built island, row by row, that `fits`.
static func _find(shell: GameShell, fits: Callable) -> Vector2i:
	var built: IslandLayout = shell.island.built
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			if fits.call(cell):
				return cell
	return Vector2i(-1, -1)


# Open scrub with open scrub west of it, the wind's way: three cells west and one either side.
static func _open_scrub(shell: GameShell) -> Vector2i:
	var terrain := shell.session.terrain
	return _find(shell, func(cell: Vector2i) -> bool:
		for dx: int in range(-3, 2):
			for dy: int in range(-1, 2):
				var near: Vector2i = cell + Vector2i(dx, dy)
				if terrain.terrain_at(near) != T.SCRUB or terrain.is_sheltered(near):
					return false
		return true)


# A cell of the surge's ring `ring` that the day tide's band never covers.
static func _ring_cell(tide: TideKeeper, ring: int, skip: Array[Vector2i] = []) -> Vector2i:
	for cell: Vector2i in tide.rings:
		if tide.rings[cell] == ring and not tide.band.has(cell) and not skip.has(cell):
			return cell
	return Vector2i(-1, -1)


static func _build_raft(shell: GameShell) -> Raft:
	var body := shell.session.body(1)
	var site := shell.session.get_node(NodePath(SandbarIsland.RAFT_SITE_NAME)) as BuildSite
	body.global_position = site.global_position
	for id: StringName in site.recipe.inputs:
		body.inventory.add(id, site.recipe.inputs[id])
	site.deposit(body)
	site.work(1.0)
	return shell.session.get_node_or_null(NodePath(SandbarIsland.RAFT_NAME)) as Raft


# Ties `raft` down through its job, as player `peer` does at its work point.
static func _tie(shell: GameShell, raft: Raft, peer: int = CoopSession.HOST_ID) -> bool:
	var body := shell.session.body(peer)
	var tie := GameState.content.get_entry(&"recipes", &"raft_amarrar") as RecipeData
	body.global_position = raft.work_point.global_position
	body.inventory.add(&"rope", tie.inputs[&"rope"])
	if not raft.open_job_for(body, tie):
		return false
	raft.job.deposit(body)
	if not body.crafter.start_work(raft.job):
		return false
	body.crafter.advance(tie.time_s + 1.0)
	return raft.tied


# The count of each of `ids` lying on the island as pick-ups.
static func _lying(shell: GameShell, ids: Array[StringName]) -> Dictionary[StringName, int]:
	var counts: Dictionary[StringName, int] = {}
	for id: StringName in ids:
		counts[id] = 0
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and counts.has(item.item_id):
			counts[item.item_id] += item.count
	return counts


static func _gone(node: Node) -> bool:
	return not is_instance_valid(node) or node.is_queued_for_deletion() or not node.is_inside_tree()


func test_the_landing_warns_it_rosita_says_it_and_the_hud_counts_it_down() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell, "the lone player lands on the storm key")
	if shell == null:
		return
	var keeper := HurricaneKeeper.of(shell.session)
	assert_not_null(keeper, "the storm key's hurricane")
	if keeper == null:
		return
	assert_true(keeper.is_warned(), "warned at the landing")
	assert_almost_eq(keeper.warned_left_s(), WARNING_S, 1.0, "two and a half minutes off")
	assert_true(shell.session.run_record.has_flag(HurricaneKeeper.WARNED_FLAG))
	assert_false(shell.session.run_record.has_flag(HurricaneKeeper.PASSED_FLAG))
	# Rosita stands at the family's door and says what is coming.
	var npcs := NpcKeeper.of(shell.session)
	var rosita := npcs.body_of(&"rosita")
	assert_not_null(rosita, "Rosita on the storm key")
	if rosita != null:
		var house: Vector2i = shell.island.built.poi_cells.get(HOUSE, Vector2i(-1, -1))
		var at: Vector2i = CreatureNav.cell_of(rosita.position)
		assert_lte(maxi(absi(at.x - house.x), absi(at.y - house.y)), 3, "at the house")
		var lone := shell.session.body(1)
		lone.global_position = rosita.global_position + Vector2(8.0, 0.0)
		rosita.interactable.use(lone)
		assert_eq(npcs.last_heard.slice(0, 3), [&"rosita_greet_1", &"rosita_greet_2", &"rosita_greet_3"] as Array[StringName], "her warning")
		npcs.panel.close()
	# The weather window counts it down and the lone player says it once.
	var hud := shell.hud
	_turn(shell, 30.0)
	hud.hurricane_watch.step()
	hud.refresh()
	assert_eq(hud.weather_label.text, "Ciclón 2:00", "the countdown in the weather window")
	assert_eq(hud.hurricane_watch.told, [HurricaneWatch.WARNED] as Array[StringName], "the warning told once")
	assert_eq(hud.hurricane_watch.last_line, keeper.tuning.line(HurricaneWatch.NO_RAFT, "es"), "in the lone player's voice, with no raft on this beach")
	_turn(shell, WARNING_S - 30.0 + 1.0)
	assert_true(keeper.is_blowing(), "the storm comes in at two and a half minutes")
	assert_true(keeper.came)
	hud.hurricane_watch.step()
	_turn(shell, STORM_S)
	assert_false(keeper.is_blowing())
	assert_true(keeper.gone, "and passes four minutes later")
	assert_eq(sky_of(shell).weather.current.id, &"brisa", "the trade wind follows it")
	assert_true(shell.session.run_record.has_flag(HurricaneKeeper.PASSED_FLAG))
	assert_false(keeper.sea_closed(), "the sea opens")
	AlbumRig.free_bubble_in(shell.session)
	hud.hurricane_watch.step()
	assert_eq(hud.hurricane_watch.told, [HurricaneWatch.WARNED, HurricaneWatch.STARTED, HurricaneWatch.PASSED] as Array[StringName], "each moment told once")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_an_empty_hand_digs_a_pit_in_the_dune_while_it_is_warned_and_never_after() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var recipe := GameState.content.get_entry(&"recipes", &"hueco_a_mano") as RecipeData
	var terrain := shell.session.terrain
	var dune: Vector2i = _find(shell, func(cell: Vector2i) -> bool: return terrain.terrain_at(cell) == T.DUNE and terrain.terrain_at(cell + Vector2i(0, 4)) == T.DUNE)
	assert_gte(dune.x, 0, "a dune")
	body.global_position = IslandLayout.cell_center(dune)
	body.held_slot = -1
	assert_eq(body.crafter.ground_recipe(body.position), recipe, "an empty hand on the dune: the pit by hand")
	# The ground point follows the player in the physics step.
	await wait_physics_frames(1)
	var words := HudText.load_default()
	assert_eq(InteractPrompt.head_text(body.crafter.ground_point, body, "E", words, "es"), "[E] Cavar Hueco a mano")
	assert_eq(InteractPrompt.head_text(body.crafter.ground_point, body, "E", words, "en"), "[E] Dig Pit by hand")
	# Something in hand: no pit by hand.
	body.inventory.add(&"coco", 1)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == &"coco":
			body.held_slot = index
	assert_ne(body.crafter.ground_recipe(body.position), recipe, "not with a coconut in hand")
	body.held_slot = -1
	var energy: float = body.meters.energy
	var pit := body.crafter.make_on_ground(body.position) as Hueco
	assert_not_null(pit, "a pit where the player stands")
	assert_almost_eq(body.meters.energy, energy - 10.0, 0.001, "10 energy, no tool")
	assert_true(terrain.is_sheltered(dune), "the pit shelters its cell")
	# After the storm the hand digs no more.
	_turn(shell, WARNING_S + STORM_S + 1.0)
	assert_false(HurricaneKeeper.of(shell.session).sea_closed(), "it passed")
	body.global_position = IslandLayout.cell_center(dune + Vector2i(0, 4))
	assert_ne(body.crafter.ground_recipe(body.position), recipe, "no pit by hand once it passed")


func test_no_pit_by_hand_on_the_sandbar() -> void:
	var shell: GameShell = _solo_shell()
	await wait_process_frames(2)
	var body := shell.session.body(1)
	var terrain := shell.session.terrain
	var beach: Vector2i = _find(shell, func(cell: Vector2i) -> bool: return terrain.terrain_at(cell) == T.BEACH)
	assert_gte(beach.x, 0)
	body.global_position = IslandLayout.cell_center(beach)
	body.held_slot = -1
	assert_null(HurricaneKeeper.of(shell.session), "no hurricane on the sandbar")
	assert_ne(body.crafter.ground_recipe(body.position), GameState.content.get_entry(&"recipes", &"hueco_a_mano"), "no pit by hand where no hurricane is warned")


func test_out_in_the_storm_the_wind_pushes_and_harms_and_the_house_shelters() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	_turn(shell, WARNING_S + 1.0)
	assert_true(HurricaneKeeper.of(shell.session).is_blowing())
	var body := shell.session.body(1)
	var terrain := shell.session.terrain
	var open: Vector2i = _open_scrub(shell)
	assert_gte(open.x, 0, "open scrub")
	body.global_position = IslandLayout.cell_center(open)
	var from: Vector2 = body.global_position
	for i: int in 60:
		body.intent = MoveIntent.new()
		body.advance(FRAME_S)
	assert_almost_eq(body.global_position.x - from.x, -PlayerBody.TILE_SIZE, 1.0, "standing in the open, the wind takes a tile a second westward")
	assert_almost_eq(body.global_position.y, from.y, 0.5)
	# A minute in the open costs 30 health, of the storm.
	body.global_position = IslandLayout.cell_center(open)
	var health: float = body.meters.health
	for i: int in 60:
		body.meters.tick(1.0, body._meter_context())
	assert_almost_eq(health - body.meters.health, 30.0, 0.01, "half a point a second")
	assert_eq(body.meters._last_harm, DeathCause.HURRICANE, "the storm is what harms")
	# Under the family's roof: no wind, no harm.
	var house: Vector2i = shell.island.built.poi_cells.get(HOUSE, Vector2i(-1, -1))
	assert_gte(house.x, 0, "the family's house stands")
	var roof := Vector2i(-1, -1)
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			var cell: Vector2i = house + Vector2i(dx, dy)
			if roof.x < 0 and cell != house and terrain.is_sheltered(cell):
				roof = cell
	assert_gte(roof.x, 0, "a roofed cell")
	body.global_position = IslandLayout.cell_center(roof)
	from = body.global_position
	for i: int in 60:
		body.intent = MoveIntent.new()
		body.advance(FRAME_S)
	assert_almost_eq(body.global_position.distance_to(from), 0.0, 0.5, "no wind under the roof")
	# bien-comio-y-dormio: hungry, so nothing mends while the harm is looked for.
	body.meters.hunger = 40.0
	health = body.meters.health
	for i: int in 30:
		body.meters.tick(1.0, body._meter_context())
	assert_almost_eq(body.meters.health, health, 0.01, "no harm under the roof")
	# A body down on the ground is not out in it.
	body.global_position = IslandLayout.cell_center(open)
	body.downed = true
	assert_false(body.storm_out_in_it())
	assert_eq(body._meter_context().storm_harm_per_s, 0.0, "nothing more from the storm while down")
	body.downed = false


# A roofed cell beside the family's house, or (-1, -1).
static func _roofed_cell(shell: GameShell) -> Vector2i:
	var house: Vector2i = shell.island.built.poi_cells.get(HOUSE, Vector2i(-1, -1))
	if house.x < 0:
		return house
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			var cell: Vector2i = house + Vector2i(dx, dy)
			if cell != house and shell.session.terrain.is_sheltered(cell):
				return cell
	return Vector2i(-1, -1)


func test_the_hurricane_goes_in_the_album_when_it_blows_and_in_the_libreta_from_shelter() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var album := AlbumKeeper.of(shell.session)
	var notes := ApuntesKeeper.of(shell.session)
	assert_not_null(album, "the album keeper")
	assert_not_null(notes, "the notes keeper")
	if album == null or notes == null:
		return
	AlbumRig.hush(album)
	album.perfil.album_seen = PackedStringArray()
	var boss := GameState.content.get_entry(&"creatures", &"el_ciclon") as CreatureData
	var body := shell.session.body(1)
	body.velocity = Vector2.ZERO
	# Warned, not come in: nothing is seen and nothing is written.
	album.step(AlbumKeeper.GAP_S + AlbumKeeper.LOOK_S)
	assert_false(album.perfil.has_seen(&"el_ciclon"), "a warning is not the hurricane")
	_turn(shell, WARNING_S + 1.0)
	assert_true(HurricaneKeeper.of(shell.session).is_blowing())
	# lo-que-el-ciclon-se-lleva: once they have said what to do about it.
	shell.hud.hurricane_watch.step()
	AlbumRig.free_bubble(album)
	album.step(AlbumKeeper.GAP_S + AlbumKeeper.LOOK_S)
	assert_true(album.perfil.has_seen(&"el_ciclon"), "it is seen once it blows")
	assert_eq(album.said, [boss.sight_line_es] as Array[String], "and its line is said, once")
	album.step(AlbumKeeper.GAP_S + AlbumKeeper.LOOK_S)
	assert_eq(album.said.size(), 1, "never twice")
	# Out in the open the storm is no thing to watch: the note waits for shelter.
	var open: Vector2i = _open_scrub(shell)
	assert_gte(open.x, 0, "open scrub")
	body.global_position = IslandLayout.cell_center(open)
	for i: int in 12:
		notes.step(1.0)
	assert_false(notes.apuntes.has(&"el_ciclon"), "not written from the open")
	# Under the family's roof, still: the table's seconds write it.
	var roof: Vector2i = _roofed_cell(shell)
	assert_gte(roof.x, 0, "a roofed cell")
	body.global_position = IslandLayout.cell_center(roof)
	for i: int in ceili(notes.table.watch_s) - 1:
		notes.step(1.0)
	assert_false(notes.apuntes.has(&"el_ciclon"), "not before the table's seconds")
	notes.step(1.5)
	assert_true(notes.apuntes.has(&"el_ciclon"), "written from shelter")
	assert_eq(multiplayer.get_peers(), PackedInt32Array(), "no second peer")


func test_the_surge_takes_three_rings_and_gives_them_back() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var tide := TideKeeper.of(shell.session)
	assert_not_null(tide.surge, "the island's tide takes the hurricane's surge")
	var built: IslandLayout = shell.island.built
	var live := shell.session.terrain
	var one: Vector2i = _ring_cell(tide, 1)
	var one_more: Vector2i = _ring_cell(tide, 1, [one] as Array[Vector2i])
	var three: Vector2i = _ring_cell(tide, 3)
	var four: Vector2i = _ring_cell(tide, 4)
	assert_true(one.x >= 0 and one_more.x >= 0 and three.x >= 0 and four.x >= 0, "rings 1 to 4 on land")
	var recipe := GameState.content.get_entry(&"recipes", &"small_fire") as RecipeData
	var fire := shell.session.spawn_structure(recipe, IslandLayout.cell_center(one)) as Fire
	var stick := shell.session.spawn_pickup(&"rope", 1, IslandLayout.cell_center(one_more))
	assert_true(fire != null and fire.lit and stick != null, "a fire and a rope on the first ring")
	_turn(shell, WARNING_S + 45.0)
	assert_eq(tide.surge_level, 1, "45 s in: one ring")
	assert_eq(live.terrain_at(one), T.SHALLOWS, "the first ring is under water")
	assert_ne(built.terrain.terrain_at(one), T.SHALLOWS, "the built layout is never changed")
	assert_true(fire == null or _gone(fire) or not fire.lit, "the fire there is out")
	assert_true(_gone(stick), "the sea took the rope")
	assert_gte(tide.swept_count, 1)
	_turn(shell, 80.0)
	assert_eq(tide.surge_level, 3, "two minutes in: three rings")
	assert_eq(live.terrain_at(three), T.SHALLOWS)
	assert_eq(live.terrain_at(four), built.terrain.terrain_at(four), "the fourth ring stays dry")
	_turn(shell, 60.0)
	assert_eq(tide.surge_level, 2, "three minutes in it falls")
	assert_eq(live.terrain_at(three), built.terrain.terrain_at(three), "the third ring is its own ground again")
	_turn(shell, 60.0)
	assert_eq(tide.surge_level, 0, "gone with the storm")
	assert_eq(live.terrain_at(one), built.terrain.terrain_at(one), "each ring is its own ground again")


func test_an_untied_raft_is_smashed_and_the_still_is_taken() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var raft := _build_raft(shell)
	assert_not_null(raft, "a raft on the site")
	if raft == null:
		return
	var terrain := shell.session.terrain
	var ground: Vector2i = _find(shell, func(cell: Vector2i) -> bool: return terrain.terrain_at(cell) == T.SCRUB)
	var still_recipe := GameState.content.get_entry(&"recipes", &"destilador") as RecipeData
	var still := shell.session.spawn_structure(still_recipe, IslandLayout.cell_center(ground))
	assert_not_null(still, "a solar still")
	var before: Dictionary[StringName, int] = _lying(shell, [&"driftwood", &"rope"] as Array[StringName])
	await wait_process_frames(2)
	_turn(shell, WARNING_S + 1.0)
	assert_true(HurricaneKeeper.of(shell.session).is_blowing())
	assert_true(_gone(still), "the still goes with the storm")
	assert_true(_gone(raft), "the untied raft is smashed")
	var site := shell.session.get_node_or_null(NodePath(SandbarIsland.RAFT_SITE_NAME)) as BuildSite
	assert_not_null(site, "a fresh build site in its place")
	if site != null:
		assert_true(site.deposited.is_empty(), "nothing in it yet")
	assert_eq(shell.island.smashed_count, 1)
	var after: Dictionary[StringName, int] = _lying(shell, [&"driftwood", &"rope"] as Array[StringName])
	assert_eq(after[&"driftwood"] - before[&"driftwood"], 2, "two planks of it lie about")
	assert_eq(after[&"rope"] - before[&"rope"], 1, "and a rope")
	assert_eq(_told_after(shell), PackedStringArray([
		"El ciclón se llevó la balsa: no 'taba amarrá. Lo que quedó 'tá en la orilla, y la mar lo viene a buscar.",
		"El ciclón arrancó lo que había puesto pa' coger agua."]), "and the lone player reads both, one after the other")


# lo-que-se-llevo-el-ciclon: what the lone player reads of what the storm took, once it has come in.
func _told_after(shell: GameShell) -> PackedStringArray:
	var told: PackedStringArray = []
	var hud: RunHud = shell.hud
	hud.storm_toll.step(StormToll.SETTLE_S, shell.session, 1)
	while not hud.storm_toll.due.is_empty():
		hud.notice.clear()
		assert_true(hud.storm_toll.say(hud.notice, HudText.load_default(), "es"))
		told.append(hud.notice.shown_text())
		assert_false(hud.storm_toll.say(hud.notice, HudText.load_default(), "es"), "the next waits for the row")
	return told


func test_a_tied_raft_holds_and_loses_a_quarter() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var raft := _build_raft(shell)
	assert_not_null(raft)
	if raft == null:
		return
	var body := shell.session.body(1)
	var tie := GameState.content.get_entry(&"recipes", &"raft_amarrar") as RecipeData
	raft.integrity = 60.0
	shell.hud.craft_list.open_raft(raft)
	assert_eq(shell.hud.craft_list._recipes[shell.hud.craft_list.highlighted], tie, "the list opens on what the goal asks for, before the mend")
	shell.hud.craft_list.close()
	assert_true(_tie(shell, raft), "the lone player ties the raft down while it is warned")
	assert_eq(body.inventory.count_id(&"rope"), 0, "two ropes spent")
	assert_false(raft.open_job_for(body, tie), "tied once")
	var before: float = raft.integrity
	await wait_process_frames(2)
	_turn(shell, WARNING_S + 1.0)
	assert_false(_gone(raft), "the tied raft stands")
	assert_true(raft.tied)
	assert_almost_eq(raft.integrity, maxf(before - 25.0, 5.0), 0.01, "25 off")
	assert_eq(shell.island.smashed_count, 0)
	assert_eq(_told_after(shell), PackedStringArray(["El ciclón le quitó 25 a la balsa. Amarrá, aguantó."]))
	for i: int in 4:
		raft.storm_damage(25.0, 5.0)
	assert_almost_eq(raft.integrity, 5.0, 0.01, "never below 5")
	assert_false(raft.open_job_for(body, tie), "no tie once it came in")


func test_nothing_leaves_until_it_passes_and_the_raft_says_why() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var raft := _build_raft(shell)
	assert_not_null(raft)
	if raft == null:
		return
	assert_true(_tie(shell, raft))
	var body := shell.session.body(1)
	_turn(shell, 30.0)
	body.global_position = raft.global_position
	var integrity: float = raft.integrity
	assert_false(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "no launch while it is warned")
	assert_eq(raft.integrity, integrity, "nothing spent")
	assert_true(shell.crossings.is_empty(), "no crossing")
	var words := HudText.load_default()
	var sea_closed: String = words.refusal(RouteRefusal.SEA_CLOSED, "es")
	assert_eq(sea_closed, "Hasta que no pase el ciclón no sale na'.", "the sky of the warning is quiet: no rough sea yet")
	assert_true(Array(InteractPrompt.raft_lines(raft, words, "es")).has(sea_closed), "the raft's prompt says why")
	_turn(shell, WARNING_S - 30.0 + STORM_S + 1.0)
	assert_false(HurricaneKeeper.of(shell.session).sea_closed(), "it passed")
	assert_false(Array(InteractPrompt.raft_lines(raft, words, "es")).has(sea_closed), "the prompt drops the line")
	body.global_position = raft.global_position
	var launched: bool = shell.session.start_route_for(CoopSession.HOST_ID, &"raft")
	if not launched:
		# primera-hora: a first press a patrol boat would see by day only warns.
		launched = shell.session.start_route_for(CoopSession.HOST_ID, &"raft")
	assert_true(launched, "after it the raft sails")


# la-espera-del-ciclon: the storm keeps the party ashore six and a half minutes, by which the norte was at
# its worst: the trade wind the game promises after it came with "Norte duro" and the roughest crossing.
func test_the_wait_the_storm_forces_is_not_the_partys() -> void:
	var shell: GameShell = await _on_the_key(true)
	assert_not_null(shell)
	if shell == null:
		return
	var raft := _build_raft(shell)
	assert_not_null(raft)
	if raft == null:
		return
	assert_true(_tie(shell, raft))
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	assert_not_null(spawner)
	spawner._physics_process(200.0)
	assert_eq(spawner.world.stay_s, 0.0, "warned: nobody can leave")
	_turn(shell, WARNING_S + 1.0)
	assert_true(HurricaneKeeper.of(shell.session).is_blowing())
	spawner._physics_process(200.0)
	assert_eq(spawner.world.stay_s, 0.0, "nor while it blows")
	_turn(shell, STORM_S + 1.0)
	assert_eq(sky_of(shell).norte, 0, "the sea is as calm as on landing")
	assert_eq(Crossing.norte_stages(shell.session), 0, "and the crossing out as rough as the island makes it")
	assert_false(LaunchSight.waits_for_dark(shell.session, raft.global_position), "no boat sees her now")
	spawner._physics_process(2.0)
	assert_eq(spawner.world.stay_s, 2.0, "from then on the wait is the party's")


func test_after_it_the_wreck_field_holds_three_times_its_pickings() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var ids: Array[StringName] = [&"driftwood", &"rope", &"inner_tube"]
	var field: Dictionary[StringName, int] = {}
	for entry: Dictionary in shell.island._placed:
		var spec: Dictionary = entry["spec"]
		if spec.get("group", &"") == FIELD and ids.has(spec["item_id"]):
			field[spec["item_id"]] = field.get(spec["item_id"], 0) + int(spec["count"])
	assert_eq(field, {&"driftwood": 3, &"rope": 1, &"inner_tube": 1} as Dictionary[StringName, int], "the wreck field's pickings")
	var before: Dictionary[StringName, int] = _lying(shell, ids)
	_turn(shell, WARNING_S + STORM_S + 1.0)
	assert_true(HurricaneKeeper.of(shell.session).gone)
	var lying: Dictionary[StringName, int] = {&"driftwood": 0, &"rope": 0, &"inner_tube": 0}
	for entry: Dictionary in shell.island._placed:
		var spec: Dictionary = entry["spec"]
		var node: Variant = entry["node"]
		if spec.get("group", &"") == FIELD and ids.has(spec["item_id"]) and is_instance_valid(node) and not (node as Node).is_queued_for_deletion():
			lying[spec["item_id"]] += (node as WorldItem).count
	assert_eq(lying, {&"driftwood": 9, &"rope": 3, &"inner_tube": 3} as Dictionary[StringName, int], "three times what it held, cast up by the storm")
	var after: Dictionary[StringName, int] = _lying(shell, ids)
	assert_gte(after[&"driftwood"], before[&"driftwood"] + 6, "more on the island than before")


func test_the_storm_bar_shows_the_time_it_has_left() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var bar := shell.hud.storm_bar
	assert_not_null(bar)
	if bar == null:
		return
	bar.step()
	assert_false(bar.shown, "no bar while it is only warned")
	_turn(shell, WARNING_S + 60.0)
	bar.step()
	assert_true(bar.shown, "the bar while it blows")
	assert_almost_eq(bar.share, 0.75, 0.01, "a minute in: three quarters left")
	assert_eq(bar.title, "El ciclón")
	assert_eq(bar.line, "Sube el mar: lejos de la orilla", "the sea rising")
	_turn(shell, 130.0)
	bar.step()
	assert_eq(bar.line, "Baja el mar... aguanta", "and going down")
	_turn(shell, 60.0)
	bar.step()
	assert_false(bar.shown, "gone with the storm")


func test_the_familys_house_the_grove_and_the_wreck_field_are_drawn() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var built: IslandLayout = shell.island.built
	# The family's house stands behind its roofed porch: the island's shelter, by its chain.
	var house := shell.island.get_node_or_null(NodePath(String(SandbarIsland.SHELTER_NAME))) as Node2D
	assert_not_null(house, "the family's house stands")
	if house != null:
		assert_eq(house.scene_file_path, "res://scenes/art/casa_familia.tscn")
		var porch: Vector2i = built.poi_cells[HOUSE]
		assert_eq(house.position, Vector2((porch.x + 0.5) * IslandLayout.TILE, (porch.y - 1) * IslandLayout.TILE), "on the porch's back edge, centred")
	assert_eq(built.shelter_cells.size(), 9, "the roofed porch, three by three, and no other roof")
	# The grove and the wreck field stand on their cells, drawn upright.
	var view := shell.island.get_node_or_null(^"Decor") as DecorView
	assert_not_null(view)
	if view == null:
		return
	for id: StringName in [&"casuarinas", FIELD]:
		assert_true(built.poi_cells.has(id), "%s stands" % id)
		var piece: Dictionary = view.piece_for({"decor_id": id, "cell": built.poi_cells.get(id, Vector2i.ZERO)})
		assert_eq(piece["kind"], DecorView.PIECE_UPRIGHT, "%s is drawn upright" % id)
		var look := piece["look"] as DecorLook
		assert_true(look != null and look.texture != null and look.texture.resource_path.ends_with("%s.png" % id), "%s from its own picture" % id)


## lo-que-hace-el-jefe (ui-shell "The objective follows the hurricane"): the row asks for the tie, then for
## a roof and which way it lies, then to stay put; it never says to set off while the sea is closed.
func test_the_objective_follows_the_storm() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var text: HudText = HudText.load_default()
	var body := shell.session.body(1)
	var goal := func(locale: String = "es") -> Objective.Goal: return Objective.from(shell.session, 1, shell.island.layout, text, locale)
	body.global_position = shell.session.to_global(IslandLayout.cell_center(_open_scrub(shell)))
	assert_eq((goal.call() as Objective.Goal).step, Objective.Step.GATHER, "two minutes and a half left: the raft's parts still count")
	var raft := _build_raft(shell)
	assert_not_null(raft)
	if raft == null:
		return
	assert_eq((goal.call() as Objective.Goal).line, "Amarra la balsa ya")
	_turn(shell, 5.0)
	raft.tied = true
	assert_eq((goal.call() as Objective.Goal).line, "Espera que pase el ciclón", "tied, with time to spare")
	_turn(shell, WARNING_S - 45.0)
	var near: Objective.Goal = goal.call()
	assert_eq(near.step, Objective.Step.STORM_ROOF, "less than a minute left, in the open")
	assert_true(near.line.begins_with("Busca techo al "), near.line)
	assert_true((goal.call("en") as Objective.Goal).line.begins_with("Find a roof: "))
	raft.tied = false
	assert_eq((goal.call() as Objective.Goal).step, Objective.Step.STORM_TIE, "an untied raft first, while there is time for both")
	raft.tied = true
	body.global_position = shell.session.to_global(IslandLayout.cell_center(_roofed_cell(shell)))
	assert_eq((goal.call() as Objective.Goal).line, "Aguanta aquí a que pase", "under the family's roof")
	_turn(shell, 60.0)
	assert_true(HurricaneKeeper.of(shell.session).is_blowing())
	assert_eq((goal.call() as Objective.Goal).step, Objective.Step.STORM_HOLD, "and while it blows")
	body.global_position = shell.session.to_global(IslandLayout.cell_center(_open_scrub(shell)))
	assert_eq((goal.call() as Objective.Goal).step, Objective.Step.STORM_ROOF, "out in it")
	_turn(shell, STORM_S)
	assert_true(HurricaneKeeper.of(shell.session).gone)
	assert_false([Objective.Step.STORM_TIE, Objective.Step.STORM_ROOF, Objective.Step.STORM_HOLD, Objective.Step.STORM_WAIT].has((goal.call() as Objective.Goal).step), "it passed: the usual goals")
	for way: String in ["north", "south", "east", "west", "northeast", "northwest", "southeast", "southwest"]:
		for locale: String in ["es", "en"]:
			var line: String = text.objective_line(&"storm_roof", locale) % text.line(StringName("heading_%s" % way), locale)
			assert_lte(line.length(), 27, line)


# lo-que-hay-aqui: nothing advances under a warned hurricane, so a squall the party lands in would never end.
func test_solo_landing_in_a_squall_the_hurricanes_calm_comes_at_once() -> void:
	var shell: GameShell = _solo_shell()
	shell.island.with_creatures = false
	sky_of(shell).weather.rolls_enabled = false
	sky_of(shell).weather.start_weather(&"squall")
	assert_true(sky_of(shell).climate.rain, "they sail under a squall")
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return on_the_key(shell), LAND_S)
	assert_true(on_the_key(shell))
	if not on_the_key(shell):
		return
	WeatherManager.stop()
	shell.session.body(1).player_input.enabled = false
	var keeper := HurricaneKeeper.of(shell.session)
	assert_true(keeper.is_warned())
	assert_almost_eq(keeper.warned_left_s(), WARNING_S, 1.0, "its whole warning")
	assert_eq(sky_of(shell).weather.current.id, WeatherCycle.DEFAULT_ID, "the squall is over")
	assert_false(shell.session.climate.rain, "and the rain with it")
	var lightning := LightningKeeper.of(shell.session)
	var fallen: Array[int] = [0]
	if lightning != null:
		lightning.fell.connect(func(_point: Vector2, _strike: int) -> void: fallen[0] += 1)
	for i: int in 100:
		_turn(shell, 1.0)
		if lightning != null:
			lightning.step(1.0)
	assert_eq(fallen[0], 0, "no bolt in the first 100 s of the warning: the storm's own come 30 s before it")
	assert_true(keeper.is_warned())
	_turn(shell, WARNING_S)
	assert_true(keeper.is_blowing(), "and the hurricane comes on its hour")
