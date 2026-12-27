extends GutTest
## fire-anywhere (crafting-inventory "Ground craft", "Feeding a fire", "Fire" as modified;
## island-generation "Reef contents" tinder), with exactly 1 player, offline (no hosting, no port, no
## second peer): on a generated reef a lone player picks up 2 driftwood and 1 dry grass, holds
## interact on the beach and has a fogatica; it cannot be made in water or beside the raft's site;
## the night raid's crabs stay out of its light while it burns and come once it dies; a fire burning
## low takes one driftwood for 90 s more; the night's morale drain stops beside it; a squall puts it
## out; and at a workbench the bench is still what a press reaches. The test steps the body, the
## fire and the raid by hand in 0.1 s steps, so the times are exact.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const T := DataEnums.Terrain
const REEF: StringName = &"reef_traps"
const SMALL_FIRE: StringName = &"small_fire"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const STEP_S: float = 0.1
const NIGHT: DataEnums.DayPhase = DataEnums.DayPhase.NIGHT

var settings_path: String = UserTmp.path("test_fire_anywhere_solo_settings.cfg")
var island: GeneratedIsland
var recipe: RecipeData
var tuning: CraftingTuning = load("res://resources/crafting_tuning.tres") as CraftingTuning
var threat: ThreatTuning = load(ThreatTuning.STANDARD_PATH) as ThreatTuning
var shell: GameShell
var session: CoopSession
var body: PlayerBody


func before_all() -> void:
	# parajes-del-arrecife: the reef as a run builds it, dressed with its parajes.
	island = ReefSamples.dressed(1)
	recipe = GameState.content.get_entry(&"recipes", SMALL_FIRE) as RecipeData


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


# A solo run standing on island 3 of the reef for run seed 1, landed the way the host's travel lands;
# the body and the creatures are stepped by hand from here on.
func _on_the_reef() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	session.world_state["run_seed"] = 1
	session.travel_to(String(REEF), 3, island.island_hash, {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	_spawner().set_physics_process(false)
	FoodReef.lift_arrivals(session, _built())


func _spawner() -> CreatureSpawner:
	return session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner


func _built() -> IslandLayout:
	return shell.travel.island.built


# The body walks to pick-ups of `item_id` lying on the island until it carries `units` of it.
func _gather(item_id: StringName, units: int) -> void:
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item == null or item.item_id != item_id or item.is_queued_for_deletion():
			continue
		if body.inventory.count_id(item_id) >= units:
			break
		body.global_position = item.global_position
		item.interactable.interacted.emit(body)
	assert_gte(body.inventory.count_id(item_id), units, "%d %s found on the reef" % [units, item_id])
	while body.inventory.count_id(item_id) > units:
		body.inventory.remove_id(item_id, 1)


func _stand_on(cell: Vector2i) -> void:
	body.global_position = session.to_global(IslandLayout.cell_center(cell))
	_let_go()


# One step with interact up: the ground craft point comes to the body.
func _let_go() -> void:
	body.intent = MoveIntent.create()
	body.advance(STEP_S)
	body.crafter.ground_point._physics_process(STEP_S)


# Interact held for `seconds`, the body standing still.
func _hold(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		body.advance(STEP_S)
		body.crafter.ground_point._physics_process(STEP_S)


func _fires() -> Array[Fire]:
	var found: Array[Fire] = []
	for node: Node in session.entities.get_children():
		if node is Fire and not node.is_queued_for_deletion():
			found.append(node as Fire)
	return found


# What a press would reach now, as the host's hold and the HUD's prompt pick it.
func _pick() -> Interactable:
	var nearby: Array[Interactable] = []
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		nearby.append(node as Interactable)
	return InteractionPicker.pick(body.global_position, nearby, body)


# The body carries a fogatica's inputs from the reef and stands on the first landing cell (beach).
func _ready_to_light() -> void:
	_gather(&"driftwood", 2)
	_gather(&"dry_grass", 1)
	_stand_on(_built().landing_cells()[0])


# A fogatica made where the body stands, by the whole friction hold.
func _lit_fogatica() -> Fire:
	_ready_to_light()
	_hold(recipe.time_s)
	_let_go()
	var fires := _fires()
	assert_eq(fires.size(), 1, "one fogatica")
	if fires.is_empty():
		return null
	fires[0].set_physics_process(false)
	return fires[0]


func _run_raid(seconds: float, fire: Fire) -> void:
	var raid: RaidDirector = _spawner().raid
	for i: int in roundi(seconds / STEP_S):
		raid.step(STEP_S)
		for raider: Creature in raid.raiders():
			raider.set_physics_process(false)
			raider.advance(STEP_S)
		if is_instance_valid(fire) and not fire.is_queued_for_deletion():
			fire.advance(STEP_S)


func _nearest_raider_px(at: Vector2) -> float:
	var nearest: float = INF
	for raider: Creature in _spawner().raid.raiders():
		nearest = minf(nearest, raider.global_position.distance_to(at))
	return nearest


func _cell_of(terrain: DataEnums.Terrain, beside: DataEnums.Terrain) -> Vector2i:
	var cells: Dictionary = _built().terrain.cells
	for cell: Vector2i in cells:
		if cells[cell] != terrain:
			continue
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if cells.get(cell + step, T.DEEP) == beside:
				return cell
	return Vector2i(-1, -1)


# --- the numbers (data) -----------------------------------------------------------------------------

func test_the_fogatica_is_data_2_driftwood_and_tinder_12_s_10_energy_150_s() -> void:
	assert_not_null(recipe)
	assert_eq(recipe.inputs, {&"driftwood": 2} as Dictionary[StringName, int])
	assert_eq(recipe.input_tags, {DataEnums.ItemTag.TINDER: 1} as Dictionary[DataEnums.ItemTag, int])
	assert_true(recipe.ground_craft)
	assert_false(recipe.build_site, "no site: the hold makes it")
	assert_eq(recipe.time_s, 12.0, "12 s by friction")
	assert_eq(recipe.ground_energy, 10.0)
	assert_eq(recipe.fast_tool, DataEnums.Capability.LIGHT_FIRE, "a lighter or flint makes it quicker")
	assert_eq(recipe.burn_s, 150.0)
	# el-manglar: and the hardwood hammock, the mangrove maze's dry ground; lo-armado-cumple: and the cliff top;
	# la-otra-mitad: and the buoy's steel deck.
	assert_eq(recipe.placement_terrain, [T.BEACH, T.DUNE, T.ROCK, T.SCRUB, T.SHINGLE, T.HAMMOCK, T.CLIFF, T.STEEL_DECK] as Array[DataEnums.Terrain])
	assert_eq(recipe.name_es, "Fogatica")
	assert_true(SitePlacer.grounds(recipe))
	assert_false(SitePlacer.places(recipe), "never a bench site")
	assert_false(CraftList.offers(recipe), "and never on the bench's list")
	var bench_fire := GameState.content.get_entry(&"recipes", &"fire") as RecipeData
	assert_false(SitePlacer.grounds(bench_fire), "the bench's fire stays a bench site")
	assert_true(CraftList.offers(bench_fire))
	assert_eq(bench_fire.inputs, {&"driftwood": 3} as Dictionary[StringName, int], "and keeps its cost")
	assert_eq(tuning.fire_burn_s, 360.0, "and its 360 s")
	assert_eq(tuning.fire_low_s, 60.0)
	assert_eq(tuning.fire_feed_item_id, &"driftwood")
	assert_eq(tuning.fire_feed_s, 90.0)
	assert_eq(tuning.fire_feed_hold_s, 1.0)
	assert_lt(recipe.burn_s, 300.0, "less than a night")
	assert_gt(recipe.burn_s, threat.warning_for(0) + threat.raid_length_s, "longer than a warning and its raid")


func test_every_reef_holds_two_dry_grass_in_the_scrub_for_a_lone_player() -> void:
	for run_seed: int in range(1, 21):
		var reef := ReefSamples.island(run_seed)
		var grass: int = 0
		var wood: int = 0
		for pickup: Dictionary in reef.built.pickups:
			if pickup["item_id"] == &"dry_grass":
				grass += int(pickup["count"])
				assert_eq(reef.built.terrain.cells[pickup["cell"]], T.SCRUB, "run seed %d: in the scrub" % run_seed)
			elif pickup["item_id"] == &"driftwood":
				wood += int(pickup["count"])
		assert_eq(grass, 2, "run seed %d: 2 dry grass" % run_seed)
		assert_eq(wood, 8, "run seed %d: 8 driftwood, 2 more than a raft" % run_seed)


# --- making it --------------------------------------------------------------------------------------

func test_solo_makes_a_fogatica_on_the_reef_from_what_lies_there() -> void:
	await _on_the_reef()
	_ready_to_light()
	body.meters.morale = 50.0
	var here: Vector2 = body.position
	var point: GroundCraft = body.crafter.ground_point
	assert_eq(_pick(), point, "nothing else in reach: the press goes to the ground")
	assert_eq(point.prompt_id_for(body), &"ground_craft")
	assert_eq(point.prompt_target(body, "es"), "Fogatica")
	assert_eq(InteractPrompt.head_text(point, body, "E", HudText.load_default(), "es"), "[E] Armar Fogatica")
	assert_eq(InteractPrompt.head_text(point, body, "E", HudText.load_default(), "en"), "[E] Make Small fire")
	assert_eq(point.hold_time_for(body), 12.0, "no lighter: 12 s of friction")
	_hold(11.9)
	assert_eq(_fires().size(), 0, "no fire at 11.9 s")
	assert_eq(body.inventory.count_id(&"driftwood"), 2, "nothing spent yet")
	var energy: float = body.meters.energy
	_hold(0.1)
	var fires := _fires()
	assert_eq(fires.size(), 1, "the fogatica burns after 12 s")
	if fires.is_empty():
		return
	var fire := fires[0]
	assert_eq(fire.position, IslandLayout.cell_center(SitePlacer.cell_at(here)), "on the centre of the cell under the player")
	assert_true(fire.lit)
	assert_true(fire.is_in_group(PlayerBody.FIRE_GROUP), "one of the lit fires")
	assert_true(fire.is_in_group(PlayerBody.STRUCTURE_GROUP))
	assert_eq(fire.burn_left_s, 150.0)
	assert_true(fire.leaves_nothing)
	assert_eq(body.inventory.count_id(&"driftwood"), 0, "2 driftwood spent")
	assert_eq(body.inventory.count_id(&"dry_grass"), 0, "and the dry grass")
	assert_almost_eq(body.meters.energy, energy - 10.0, 0.001, "friction costs 10 energy")
	assert_eq(body.meters.morale, 55.0, "a fire lit beside you: +5")
	assert_true(_spawner().world.lit_fires().has(fire), "the island's creatures see it")
	assert_true(session.events.smoke_sources().has(fire), "and so would a patrol")
	_let_go()
	assert_null(body.crafter.ground_recipe(body.position), "nothing left to make another")


func test_a_lighter_makes_it_in_one_second_for_one_use_and_no_energy() -> void:
	await _on_the_reef()
	_ready_to_light()
	body.inventory.add(&"lighter", 1)
	var slot: int = body.inventory.capability_slot(DataEnums.Capability.LIGHT_FIRE)
	assert_eq(body.crafter.ground_point.hold_time_for(body), 1.0)
	var energy: float = body.meters.energy
	_hold(0.9)
	assert_eq(_fires().size(), 0, "no fire at 0.9 s")
	_hold(0.1)
	assert_eq(_fires().size(), 1, "the fogatica burns after 1 s")
	assert_eq(body.inventory.slots[slot].uses_left, 19, "the lighter has 19 uses left")
	assert_almost_eq(body.meters.energy, energy, 0.001, "no friction, no energy")


func test_it_cannot_be_made_in_water_beside_the_raft_site_or_short_of_materials() -> void:
	await _on_the_reef()
	_ready_to_light()
	var point: GroundCraft = body.crafter.ground_point
	var shallows: Vector2i = _cell_of(T.SHALLOWS, T.BEACH)
	_stand_on(shallows)
	assert_false(point.usable_by(body), "standing in the shallows")
	assert_null(_pick(), "no press to make")
	_hold(recipe.time_s + 1.0)
	assert_eq(_fires().size(), 0, "13 s held in the water: no fire")
	assert_eq(body.inventory.count_id(&"driftwood"), 2, "and nothing spent")
	var site := session.get_node("RaftSite") as BuildSite
	var site_cell: Vector2i = SitePlacer.cell_at(session.to_local(site.global_position))
	_stand_on(site_cell)
	assert_false(point.usable_by(body), "on the raft's site")
	assert_eq(_pick(), site.interactable, "the press goes to the site")
	_stand_on(site_cell + Vector2i.RIGHT)
	assert_false(point.usable_by(body), "one tile from the raft's site")
	var beach: Vector2i = _built().landing_cells()[0]
	_stand_on(beach)
	assert_true(point.usable_by(body), "on the beach, clear of it")
	body.inventory.remove_id(&"dry_grass", 1)
	assert_false(point.usable_by(body), "no tinder")
	body.inventory.add(&"dry_grass", 1)
	body.inventory.remove_id(&"driftwood", 1)
	assert_false(point.usable_by(body), "one driftwood short")
	body.inventory.add(&"driftwood", 1)
	body.set_downed(true)
	assert_false(point.usable_by(body), "down")
	body.set_downed(false)
	assert_true(point.usable_by(body))


func test_walking_off_drops_the_hold_and_a_pick_up_underfoot_is_pressed_first() -> void:
	await _on_the_reef()
	_ready_to_light()
	_hold(6.0)
	body.global_position += Vector2(3.0 * PlayerBody.TILE_SIZE, 0.0)
	_hold(7.0)
	assert_eq(_fires().size(), 0, "13 s held, but the player walked 3 tiles off after 6")
	assert_eq(body.inventory.count_id(&"driftwood"), 2)
	_let_go()
	var item: WorldItem = null
	for node: Node in session.pickups.get_children():
		if node is WorldItem and (node as WorldItem).item_id == &"driftwood" and not node.is_queued_for_deletion():
			item = node as WorldItem
	assert_not_null(item, "more driftwood lies on the reef")
	if item == null:
		return
	body.global_position = item.global_position
	_let_go()
	assert_true(body.crafter.ground_point.usable_by(body), "a fogatica could be made here")
	assert_eq(_pick(), item.interactable, "but the press takes the driftwood")


# --- the raid ---------------------------------------------------------------------------------------

func test_the_raid_stays_out_of_its_light_while_it_burns_and_comes_once_it_dies() -> void:
	await _on_the_reef()
	var fire := _lit_fogatica()
	if fire == null:
		return
	# Bait: the wave crosses the island for a player who carries food. The reef's own food on the
	# ground is already eaten, so no crab leaves with a lobster before the fire dies.
	body.inventory.add(&"coco", 2)
	body.meters.health = 100.0
	var spawner := _spawner()
	for item: WorldItem in spawner.world.food_pickups():
		item.get_parent().remove_child(item)
		item.queue_free()
	var raid: RaidDirector = spawner.raid
	assert_not_null(raid.nest_brain(), "island 3 has a nest")
	var light_px: float = spawner.world.light_radius_px()
	assert_eq(light_px, 5.0 * PlayerBody.TILE_SIZE, "its light is the company radius, 5 tiles")
	# Lit at dusk, 100 s before the wave is let out: it dies 50 s into the 90 s raid.
	spawner.apply_phase(NIGHT)
	while raid.state == RaidDirector.Stage.WAITING or raid.state == RaidDirector.Stage.WARNING:
		_run_raid(STEP_S, null)
	assert_eq(raid.state, RaidDirector.Stage.RAID)
	assert_gt(raid.raiders().size(), 0, "the wave is out")
	fire.advance(100.0)
	assert_almost_eq(fire.burn_left_s, 50.0, 0.001)
	var closest: float = INF
	for i: int in 499:
		_run_raid(STEP_S, fire)
		closest = minf(closest, _nearest_raider_px(fire.global_position))
	assert_true(fire.lit, "49.9 s on, it still burns")
	assert_gte(closest, light_px, "no crab came into its light")
	assert_gt(raid.raiders().size(), 0, "and the wave is still out, waiting")
	assert_eq(body.meters.health, 100.0, "not one bite")
	assert_eq(body.inventory.count_id(&"coco"), 2, "nothing stolen")
	_run_raid(0.2, fire)
	assert_eq(_fires().size(), 0, "burnt out: the fogatica is gone")
	assert_eq(spawner.world.lit_fires().size(), 0)
	_run_raid(30.0, null)
	assert_lt(body.meters.health, 100.0, "the crabs came once it died")
	assert_lt(body.inventory.count_id(&"coco"), 2, "and took food")


func test_a_fire_lit_at_the_warning_outlasts_the_whole_raid() -> void:
	await _on_the_reef()
	var spawner := _spawner()
	var raid: RaidDirector = spawner.raid
	spawner.apply_phase(NIGHT)
	while raid.state == RaidDirector.Stage.WAITING:
		_run_raid(STEP_S, null)
	assert_eq(raid.state, RaidDirector.Stage.WARNING, "the crabs are massing")
	var fire := _lit_fogatica()
	if fire == null:
		return
	body.inventory.add(&"coco", 2)
	body.meters.health = 100.0
	while raid.state != RaidDirector.Stage.IDLE and fire.burn_left_s > 1.0:
		_run_raid(STEP_S, fire)
	assert_eq(raid.state, RaidDirector.Stage.IDLE, "the raid is over")
	assert_true(fire.lit, "and the fogatica still burns")
	assert_eq(body.meters.health, 100.0, "not one bite")
	assert_eq(body.inventory.count_id(&"coco"), 2, "nothing stolen")


# --- feeding, burning out, the squall ---------------------------------------------------------------

func test_a_low_fire_takes_one_driftwood_for_90_s_more() -> void:
	await _on_the_reef()
	var fire := _lit_fogatica()
	if fire == null:
		return
	_gather(&"driftwood", 2)
	body.global_position = fire.global_position
	_let_go()
	assert_false(fire.low)
	assert_false(fire.feed_point.enabled, "burning well: it takes no wood")
	assert_eq(_pick(), fire.interactable, "the press would put it out")
	fire.advance(89.9)
	assert_false(fire.low, "60.1 s left")
	fire.advance(0.1)
	assert_true(fire.low, "60 s left: burning low")
	assert_eq(_pick(), fire.feed_point, "now the press feeds it")
	assert_eq(fire.feed_point.prompt_id_for(body), &"feed_fire")
	assert_eq(InteractPrompt.head_text(fire.feed_point, body, "E", HudText.load_default(), "es"), "[E] Echarle leña a la candela")
	_hold(0.9)
	assert_eq(body.inventory.count_id(&"driftwood"), 2, "not fed at 0.9 s")
	_hold(0.1)
	assert_eq(body.inventory.count_id(&"driftwood"), 1, "one driftwood on the fire")
	assert_almost_eq(fire.burn_left_s, 150.0, 0.001, "60 s left and 90 s more")
	assert_false(fire.low)
	assert_true(fire.lit)
	_let_go()
	assert_eq(_pick(), fire.interactable, "fed: the press would put it out again")
	fire.advance(100.0)
	body.inventory.remove_id(&"driftwood", 1)
	assert_true(fire.low)
	assert_eq(_pick(), fire.interactable, "low, but the player carries no wood: put out")
	assert_false(fire.feed(body), "and the host feeds nothing")


func test_a_fogatica_burns_150_s_and_leaves_nothing_and_a_put_out_one_goes_too() -> void:
	await _on_the_reef()
	var fire := _lit_fogatica()
	if fire == null:
		return
	fire.advance(149.9)
	assert_true(fire.lit, "149.9 s")
	fire.advance(0.1)
	assert_false(fire.lit, "150 s: out")
	assert_eq(_fires().size(), 0, "and gone: no embers")
	await wait_physics_frames(2)
	assert_false(is_instance_valid(fire))
	assert_true(body.crafter._taken_spots().size() == 1, "only the raft's site is left standing")
	var second := _lit_fogatica()
	assert_not_null(second, "another can be made on the same cell")
	if second == null:
		return
	body.global_position = second.global_position
	_let_go()
	_hold(tuning.fire_put_out_hold_s)
	assert_eq(_fires().size(), 0, "put out by hand: gone too")


func test_the_night_drain_stops_beside_a_fogatica_and_returns_when_it_dies() -> void:
	await _on_the_reef()
	var fire := _lit_fogatica()
	if fire == null:
		return
	var sky: WorldSky = WeatherManager.sky
	sky.start_at(DayClock.NIGHT_START_S + 1.0)
	assert_eq(body.climate.phase, NIGHT)
	body.global_position = fire.global_position + Vector2(3.0 * PlayerBody.TILE_SIZE, 0.0)
	body.meters.morale = 50.0
	# recetas-de-oficio (2026-12-10): a fresh install plays the Pescador, whose manía wears 0.5
	# morale a minute ashore. This measures the fire and the night alone, so the body has no
	# background here (a player with none has no manía); the numbers stay as pinned.
	body.background_id = &""
	for i: int in 600:
		body._tick_meters(STEP_S)
	assert_almost_eq(body.meters.morale, 54.0, 0.001, "60 s of night 3 tiles from the fogatica: +4 (al-lao-de-la-candela)")
	fire.advance(recipe.burn_s)
	for i: int in 600:
		body._tick_meters(STEP_S)
	assert_almost_eq(body.meters.morale, 49.0, 0.01, "60 s alone in the dark: -5")


func test_a_squall_puts_a_fire_out_after_5_s() -> void:
	await _on_the_reef()
	var fire := _lit_fogatica()
	if fire == null:
		return
	assert_eq(fire.climate, session.climate, "the fire is under the session's sky")
	var squall := GameState.content.get_entry(&"weather", &"squall") as WeatherData
	assert_eq(squall.fire_extinguish_s, 5.0)
	session.climate.weather_id = &"squall"
	fire.advance(4.9)
	assert_true(fire.lit, "4.9 s of squall")
	session.climate.weather_id = &"calm"
	fire.advance(1.0)
	session.climate.weather_id = &"squall"
	fire.advance(4.9)
	assert_true(fire.lit, "the rain must fall 5 s in a row")
	fire.advance(0.1)
	assert_false(fire.lit, "5 s of squall: out")
	assert_eq(_fires().size(), 0)


# --- the bench is unchanged -------------------------------------------------------------------------

func test_at_a_workbench_the_press_still_opens_the_bench() -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	var bench := Workbench.new()
	bench.position = IslandLayout.cell_center(Vector2i(6, 6))
	session.add_child(bench)
	body.inventory.add(&"driftwood", 3)
	body.inventory.add(&"dry_grass", 1)
	body.global_position = bench.global_position + Vector2(0.0, 10.0)
	_let_go()
	assert_true(body.crafter.ground_point.usable_by(body), "a fogatica could be made here")
	assert_eq(_pick(), bench.interactable, "but the press opens the bench")
	assert_true(session.craft_for(1, &"fire", session.get_path_to(bench)), "which still places the fire's site")
	assert_false(session.craft_for(1, SMALL_FIRE, session.get_path_to(bench)), "and never the fogatica's")
	assert_eq(body.inventory.count_id(&"driftwood"), 3, "nothing spent")
