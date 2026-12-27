extends GutTest
## agua-dulce (crafting-inventory "The solar still", "Taking the still down", "Distilling seawater",
## "Water structures"; island-generation "The nailon at the landing"; ui-shell "Spoken water
## know-how"), with exactly 1 player, offline (no hosting, no port, no second peer): on a reef with no
## bench a lone player finds the nailon by the landing, sets a still in the sun with a plastic jug
## in hand and drinks what it drips; distils seawater with the jug over the empty pot on a fire, which
## burns faster for it; and hears how, once, when thirsty with the parts in the bag.

const STILL_SCENE: PackedScene = preload("res://scenes/structures/destilador.tscn")
const DAY: DataEnums.DayPhase = DataEnums.DayPhase.DAY
const NIGHT: DataEnums.DayPhase = DataEnums.DayPhase.NIGHT
const JUG: StringName = &"plastic_jug"
const NAILON: StringName = &"nailon"
const CUP: StringName = &"still_cup"
const POT: StringName = &"caldero"

var settings_path: String = UserTmp.path("test_agua_dulce_solo_settings.cfg")
var tuning: CraftingTuning = preload("res://resources/crafting_tuning.tres")
var table: CalderoTable = CalderoTable.standard()
var reef: FoodReef


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


# A still on its own, stepped by hand under its own sky, on the cell (0, 0) of its own ground.
func _still() -> SolarStill:
	var still := STILL_SCENE.instantiate() as SolarStill
	still.climate = ClimateState.new()
	still.climate.phase = DAY
	still.terrain = GridTerrain.new()
	still.position = IslandLayout.cell_center(Vector2i.ZERO)
	add_child_autofree(still)
	still.set_physics_process(false)
	return still


func _run(still: SolarStill, seconds: float) -> void:
	for i: int in roundi(seconds):
		still.advance(1.0)


# --- data --------------------------------------------------------------------------------------

func test_the_nailon_and_the_still_load_from_data() -> void:
	var nailon := GameState.content.get_entry(&"items", NAILON) as ItemData
	assert_not_null(nailon)
	assert_not_null(nailon.sprite, "it has its icon")
	assert_true(nailon.tags.has(DataEnums.ItemTag.MATERIAL))
	assert_false(nailon.description_es.is_empty())
	assert_false(nailon.description_en.is_empty())
	var recipe := GameState.content.get_entry(&"recipes", &"destilador") as RecipeData
	assert_not_null(recipe)
	assert_true(SitePlacer.grounds(recipe), "made on the ground, no bench")
	assert_eq(recipe.inputs, {JUG: 1, NAILON: 1} as Dictionary[StringName, int])
	assert_eq(recipe.time_s, 3.0)
	assert_true(recipe.ground_in_hand_ids.has(JUG) and recipe.ground_in_hand_ids.has(NAILON), "either in hand")
	assert_eq(recipe.dismantle_s, 2.0)
	assert_eq(recipe.dismantle_returns, {JUG: 1} as Dictionary[StringName, int], "the nailon tears")
	assert_eq(recipe.produces_item_id, CUP)
	assert_true(ResourceLoader.exists(BuildSite.STRUCTURE_PATH % recipe.id), "its structure scene")
	assert_eq(tuning.still_sun_s, 150.0)
	assert_eq(tuning.still_max_cups, 2)
	assert_eq(tuning.rain_max_cups, 3)
	assert_eq(table.distil_item_id, JUG)
	assert_eq(table.distil_cup_id, CUP)
	assert_eq(table.distil_hold_s, 10.0)
	assert_eq(table.distil_burn_s, 60.0)
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.contains("nailon") or line.contains("destilador"), line)


# --- the still ---------------------------------------------------------------------------------

func test_solo_sets_up_a_still_on_a_reef_and_drinks_from_it() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var recipe := GameState.content.get_entry(&"recipes", &"destilador") as RecipeData
	body.inventory.add(NAILON, 1)
	reef.stand_on(reef.cell_of([DataEnums.Terrain.BEACH]))
	assert_null(body.crafter.ground_recipe(body.position), "carried but neither in hand: nothing is offered")
	reef.in_hand(JUG)
	reef.let_go()
	assert_eq(body.crafter.ground_recipe(body.position), recipe, "the jug in hand offers the still")
	reef.hold(recipe.time_s)
	reef.let_go()
	var stills: Array[Node2D] = reef.structures(&"destilador")
	assert_eq(stills.size(), 1, "a still stands on their cell")
	if stills.is_empty():
		return
	assert_eq(body.inventory.count_id(JUG), 0, "the jug went into it")
	assert_eq(body.inventory.count_id(NAILON), 0, "and the nailon")
	var still := stills[0] as SolarStill
	still.set_physics_process(false)
	still.climate = ClimateState.new()
	still.climate.phase = DAY
	_run(still, 149.0)
	assert_eq(still.cups, 0)
	_run(still, 1.0)
	assert_eq(still.cups, 1, "150 s of clear day give a cup")
	still.interactable.use(body)
	assert_eq(body.inventory.count_id(CUP), 1, "a press puts it in the bag")
	assert_eq(still.cups, 0)


func test_night_rain_and_shade_do_not_distil() -> void:
	var still := _still()
	_run(still, 100.0)
	assert_eq(still.cups, 0)
	assert_true(still.dripping, "it drips while it counts")
	still.climate.phase = NIGHT
	_run(still, 300.0)
	assert_false(still.dripping)
	still.climate.phase = DAY
	still.climate.rain = true
	still.climate.weather_id = &"squall"
	_run(still, 120.0)
	assert_eq(still.cups, 0, "night and rain pause it")
	still.climate.rain = false
	still.climate.weather_id = &"calm"
	_run(still, 50.0)
	assert_eq(still.cups, 1, "and keep what it counted")


func test_dawn_and_dusk_count_like_the_day() -> void:
	var still := _still()
	still.climate.phase = DataEnums.DayPhase.DAWN
	_run(still, 60.0)
	still.climate.phase = DataEnums.DayPhase.DUSK
	_run(still, 60.0)
	assert_eq(still.cups, 0)
	still.climate.phase = DAY
	_run(still, 30.0)
	assert_eq(still.cups, 1, "the sun is up from dawn to dusk")


func test_two_at_most() -> void:
	var still := _still()
	_run(still, 600.0)
	assert_eq(still.cups, 2)
	assert_false(still.dripping, "full, it stops")


func test_a_still_in_the_shade() -> void:
	var still := _still()
	(still.terrain as GridTerrain).set_shaded(Rect2i(Vector2i.ZERO, Vector2i.ONE))
	_run(still, 300.0)
	assert_eq(still.cups, 0)


func test_solo_takes_an_empty_still_down() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var recipe := GameState.content.get_entry(&"recipes", &"destilador") as RecipeData
	var still := reef.session.spawn_structure(recipe, IslandLayout.cell_center(reef.cell_of([DataEnums.Terrain.BEACH]))) as SolarStill
	assert_not_null(still)
	if still == null:
		return
	still.set_physics_process(false)
	var point := still.get_node(NodePath(Dismantle.NODE_NAME)) as Dismantle
	still.cups = 1
	assert_false(point.usable_by(body), "a still holding water gives the water first")
	still.cups = 0
	assert_true(point.usable_by(body))
	assert_eq(point.hold_time_for(body), 2.0)
	assert_true(point.take_down(body))
	assert_eq(body.inventory.count_id(JUG), 1, "the jug comes back")
	assert_eq(body.inventory.count_id(NAILON), 0, "the nailon tears")
	assert_true(still.is_queued_for_deletion())


# --- the nailon --------------------------------------------------------------------------------

func test_one_nailon_lies_by_the_landing_of_the_reef() -> void:
	await reef.land(self, settings_path, true)
	var sheets: Array[WorldItem] = reef.pickups(NAILON)
	assert_eq(sheets.size(), 1, "one for one player")
	if sheets.is_empty():
		return
	var landing: Vector2i = reef.built().landing_cells()[0]
	var cell := SitePlacer.cell_at(reef.session.to_local(sheets[0].global_position))
	assert_lte(maxi(absi(cell.x - landing.x), absi(cell.y - landing.y)), tuning.nailon_within_tiles, "by the landing")
	assert_true(reef.built().walk_distances_from(landing).has(cell), "on land a player walks to")
	var site: Vector2i = reef.built().raft_site
	assert_gt(maxi(absi(cell.x - site.x), absi(cell.y - site.y)), 1, "clear of the raft's site")
	assert_eq(sheets[0].harvest_hold_s, 0.0, "picked up at once")


## Seeds 1-5 on island 3 (the shared reef samples), and seeds 1-2 on islands 4-6 (each generated
## here once, which is slow).
func test_seeds_one_to_five_lay_one_on_each_reef_and_none_before() -> void:
	var chain := ReefSamples.chain()
	for run_seed: int in range(1, 6):
		for index: int in range(3, 7):
			if index > ReefSamples.INDEX and run_seed > 2:
				continue
			var island: GeneratedIsland = ReefSamples.island(run_seed) if index == ReefSamples.INDEX else IslandGenerator.generate(run_seed, index, chain)
			var before: Array = island.built.pickups.duplicate(true)
			var cells: Array[Vector2i] = NailonFinds.cells(island.built, island.layout, index, 1, tuning)
			assert_eq(cells.size(), 1, "seed %d island %d" % [run_seed, index])
			assert_eq(island.built.pickups, before, "nothing else moves")
			var four: Array[Vector2i] = NailonFinds.cells(island.built, island.layout, index, 4, tuning)
			assert_eq(four.size(), 4, "four players, four nailons (seed %d island %d)" % [run_seed, index])
			assert_eq(four.size(), _unique(four), "on four cells")
		var first: GeneratedIsland = ReefSamples.island(run_seed)
		for index: int in [1, 2]:
			assert_true(NailonFinds.cells(first.built, first.layout, index, 1, tuning).is_empty(), "none on island %d" % index)
	assert_eq(NailonFinds.cells(ReefSamples.island(1).built, ReefSamples.island(1).layout, 3, 1, tuning), NailonFinds.cells(ReefSamples.island(1).built, ReefSamples.island(1).layout, 3, 1, tuning), "the island's own dice")


func _unique(cells: Array[Vector2i]) -> int:
	var seen: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in cells:
		seen[cell] = true
	return seen.size()


# --- distilling --------------------------------------------------------------------------------

# A fogatica lit on the reef by the player, the empty pot standing on it, the jug in hand.
func _fogatica_with_pot() -> Fire:
	var body := reef.body
	var recipe := GameState.content.get_entry(&"recipes", &"small_fire") as RecipeData
	var cell := reef.cell_of([DataEnums.Terrain.BEACH])
	reef.stand_on(cell)
	var fire := reef.session.spawn_structure(recipe, IslandLayout.cell_center(cell)) as Fire
	assert_not_null(fire)
	if fire == null:
		return null
	fire.set_physics_process(false)
	assert_eq(fire.burn_left_s, 150.0, "a fresh fogatica")
	reef.in_hand(POT)
	fire.pot.mount(body)
	assert_true(fire.pot.mounted)
	reef.in_hand(JUG)
	_refresh(fire.pot)
	return fire


# The host's hot flag as a physics frame sets it.
func _refresh(pot: Caldero) -> void:
	pot.hot = pot.is_hot()


func test_solo_distils_two_cups_from_a_fogatica() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var fire := _fogatica_with_pot()
	if fire == null:
		return
	var pot: Caldero = fire.pot
	assert_eq(pot.point_prompt(body), Caldero.PROMPT_DISTIL, "the jug in hand over the empty pot")
	assert_eq(pot.point_hold(body), 10.0)
	assert_eq(pot.prompt_target(body, "es"), (GameState.content.get_entry(&"items", CUP) as ItemData).name_es)
	# The real hold: nothing at 9.5 s, the cup at 10 s.
	pot.set_physics_process(false)
	reef.hold(9.5)
	assert_eq(body.inventory.count_id(CUP), 0, "no cup at 9.5 s")
	reef.hold(0.6)
	reef.let_go()
	assert_eq(body.inventory.count_id(CUP), 1, "a cup when the hold completes")
	fire.advance(10.0)
	assert_eq(fire.burn_left_s, 80.0, "150 less 10 burning and 60 for the cup")
	_refresh(pot)
	assert_true(pot.distil(body), "again")
	fire.advance(10.0)
	assert_eq(body.inventory.count_id(CUP), 2)
	assert_eq(body.inventory.count_id(JUG), 1, "the jug stays in hand")
	assert_eq(fire.burn_left_s, 10.0, "the fire has 10 s left")
	_refresh(pot)
	assert_eq(pot.point_prompt(body), &"", "too low for a third")


func test_a_fire_too_low_offers_nothing_until_fed() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var fire := _fogatica_with_pot()
	if fire == null:
		return
	var pot: Caldero = fire.pot
	fire.advance(100.0)
	assert_eq(fire.burn_left_s, 50.0)
	_refresh(pot)
	assert_eq(pot.point_prompt(body), &"", "50 s left: the pot offers nothing")
	assert_false(pot.distil(body), "and the host does nothing")
	assert_eq(body.inventory.count_id(CUP), 0)
	body.inventory.add(&"driftwood", 1)
	assert_true(fire.feed(body))
	_refresh(pot)
	assert_eq(pot.point_prompt(body), Caldero.PROMPT_DISTIL, "fed, it offers to distil")


func test_a_full_pot_does_not_distil() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var fire := _fogatica_with_pot()
	if fire == null:
		return
	var pot: Caldero = fire.pot
	reef.in_hand(&"fish_raw")
	assert_true(pot.add_from(body))
	reef.in_hand(JUG)
	_refresh(pot)
	assert_eq(pot.point_prompt(body), &"", "a fish in the pot: the jug offers nothing")


func test_a_cooled_fire_spends_nothing() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var fire := _fogatica_with_pot()
	if fire == null:
		return
	var pot: Caldero = fire.pot
	# The prompt still says hot, but the fire cooled before the hold ended.
	fire.burn_left_s = 55.0
	assert_false(pot.distil(body))
	assert_eq(fire.burn_left_s, 55.0)
	assert_eq(body.inventory.count_id(CUP), 0)


func test_the_raft_stove_distils_too_and_tells_the_clients() -> void:
	var session := CrossingRig.make_session(self, 1)
	var body := session.body(1)
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var stove := RaftStove.new()
	session.add_child(stove)
	stove.set_physics_process(false)
	stove.global_position = body.global_position
	stove.lit = true
	stove.burn_left_s = stove.tuning.stove_burn_s
	stove.pot.mounted = true
	body.inventory.add(JUG, 1)
	body.held_slot = 0
	_refresh(stove.pot)
	assert_eq(stove.pot.point_prompt(body), Caldero.PROMPT_DISTIL)
	assert_true(stove.pot.distil(body))
	assert_eq(stove.burn_left_s, stove.tuning.stove_burn_s - 60.0)
	assert_eq(body.inventory.count_id(CUP), 1)
	assert_eq(stove._state().size(), 5, "lit, the pot, and whether it is hot")
	# A client's copy takes the host's hot flag from the relay.
	var copy := RaftStove.new()
	session.add_child(copy)
	copy.set_physics_process(false)
	copy.receive_state(true, true, "", false, true)
	assert_true(copy.pot.hot)
	copy.receive_state(true, true, "", false)
	assert_false(copy.pot.hot, "an old relay without it reads cold")


# --- the rain catcher (the rest is test_rain_catcher.gd) ---------------------------------------

func test_a_solo_catcher_left_up_through_a_squall_gives_three_cups() -> void:
	var session := CrossingRig.make_session(self, 1)
	var body := session.body(1)
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var catcher := (preload("res://scenes/structures/rain_catcher.tscn") as PackedScene).instantiate() as RainCatcher
	catcher.climate = ClimateState.new()
	session.add_child(catcher)
	catcher.set_physics_process(false)
	catcher.climate.weather_id = &"squall"
	for second: int in 120:
		catcher.advance(1.0)
	catcher.interactable.use(body)
	assert_eq(body.inventory.count_id(&"rain_cup"), 3)


# --- the spoken know-how -----------------------------------------------------------------------

func _voices(session: CoopSession, said: Array[StringName]) -> MeterVoices:
	var voices := MeterVoices.new()
	add_child_autofree(voices)
	voices.set_process(false)
	voices.bind(session)
	voices.line_spoken.connect(func(_peer: int, key: StringName, _line: StringName) -> void: said.append(key))
	return voices


func _hush(body: PlayerBody) -> void:
	for child: Node in body.get_children():
		if child is SpeechBubble:
			body.remove_child(child)
			child.free()


func test_solo_thirsty_with_the_still_parts_says_how_once() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var said: Array[StringName] = []
	var voices := _voices(reef.session, said)
	body.inventory.add(JUG, 1)
	body.inventory.add(NAILON, 1)
	voices.tick(0.1)
	assert_false(said.has(MeterVoices.STILL_HINT_KEY), "not thirsty yet")
	body.meters.thirst = 45.0
	voices.tick(0.1)
	assert_true(said.has(MeterVoices.STILL_HINT_KEY), "thirsty with a nailon and a jug")
	_hush(body)
	body.meters.thirst = 80.0
	voices.tick(0.1)
	body.meters.thirst = 40.0
	said.clear()
	voices.tick(0.1)
	_hush(body)
	voices.tick(30.0)
	assert_false(said.has(MeterVoices.STILL_HINT_KEY), "once per island")


## habla-claro: at sea there is no sand to build it on, so the hint waits for land and is not spent.
func test_solo_thirsty_at_sea_keeps_the_hint_for_land() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var said: Array[StringName] = []
	var voices := _voices(reef.session, said)
	body.inventory.add(JUG, 1)
	body.inventory.add(NAILON, 1)
	body.left_island = true
	body.meters.thirst = 45.0
	voices.tick(0.1)
	_hush(body)
	voices.tick(30.0)
	assert_false(said.has(MeterVoices.STILL_HINT_KEY), "not between two rocks")
	_hush(body)
	body.left_island = false
	voices.tick(30.0)
	assert_true(said.has(MeterVoices.STILL_HINT_KEY), "ashore, still thirsty")


## habla-claro (ui-shell "Heat at sea"): the same mark, other words.
func test_solo_the_heat_at_sea_has_its_own_words() -> void:
	await reef.land(self, settings_path)
	var said: Array[StringName] = []
	var voices := _voices(reef.session, said)
	voices.tick(voices.tuning.settle_s + 0.1)
	_hush(reef.body)
	reef.body.left_island = true
	reef.body.meters.heat = 60.0
	voices.tick(30.0)
	assert_true(said.has(&"heat_50_at_sea"), str(said))
	assert_false(said.has(&"heat_50"), "not the palm's")


func test_a_still_already_up_says_nothing() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var recipe := GameState.content.get_entry(&"recipes", &"destilador") as RecipeData
	var still := reef.session.spawn_structure(recipe, IslandLayout.cell_center(reef.cell_of([DataEnums.Terrain.BEACH])))
	assert_not_null(still)
	var said: Array[StringName] = []
	var voices := _voices(reef.session, said)
	body.inventory.add(JUG, 1)
	body.inventory.add(NAILON, 1)
	body.meters.thirst = 45.0
	voices.tick(0.1)
	assert_false(said.has(MeterVoices.STILL_HINT_KEY))


func test_solo_thirsty_at_a_fire_with_the_pot_and_a_jug_says_how() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var fire := _fogatica_with_pot()
	if fire == null:
		return
	var said: Array[StringName] = []
	var voices := _voices(reef.session, said)
	body.meters.thirst = 45.0
	voices.tick(0.1)
	assert_true(said.has(MeterVoices.DISTIL_HINT_KEY), "the pot on the fire beside them and a jug")


func test_the_squall_warning_with_a_kit_says_the_rain_line_once() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var said: Array[StringName] = []
	var voices := _voices(reef.session, said)
	body.inventory.add(&"rain_catcher_kit", 1)
	voices.tick(0.1)
	assert_false(said.has(MeterVoices.RAIN_HINT_KEY), "no warning, nothing")
	var weather: WeatherCycle = WeatherManager.sky.weather
	weather.pending = GameState.content.get_entry(&"weather", &"squall") as WeatherData
	weather.pending_in_s = 90.0
	voices.tick(0.1)
	assert_eq(said.count(MeterVoices.RAIN_HINT_KEY), 1, "the warning with the packed catcher")
	_hush(body)
	voices.tick(30.0)
	assert_eq(said.count(MeterVoices.RAIN_HINT_KEY), 1, "once per warning")
	weather.pending = null
	weather.pending_in_s = -1.0
	voices.tick(0.1)
	weather.pending = GameState.content.get_entry(&"weather", &"squall") as WeatherData
	weather.pending_in_s = 90.0
	_hush(body)
	voices.tick(30.0)
	assert_eq(said.count(MeterVoices.RAIN_HINT_KEY), 2, "the next warning says it again")


func test_the_know_how_lines_are_in_the_dialogue() -> void:
	var lines := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
	for key: StringName in [MeterVoices.STILL_HINT_KEY, MeterVoices.DISTIL_HINT_KEY, MeterVoices.RAIN_HINT_KEY]:
		assert_eq(lines.count(key), 2, String(key))
