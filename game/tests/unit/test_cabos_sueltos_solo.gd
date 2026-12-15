extends GutTest
## cabos-sueltos "The other four recipes are taught" through the shell with exactly 1 player, offline
## (no hosting, no port, no second peer): each of the four found pages (the clinic's prescription,
## the teacher's notebook, the songbook, the reservist's manual) teaches its background's recipe to a
## player of another background, says so on the notice row and stays in the bag to hand on; and a
## solo run lays each page once, beside its point of interest, no earlier than its island, by island 5
## whichever island 5 it picks (the reef or the storm key, and the reef with no cave).
## The list's rows and the fittings' lines are tested in test_craft_list.gd and test_raft_list.gd,
## also with 1 player, offline.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const REEF: StringName = &"reef_traps"
const STORM: StringName = &"storm_family"
const RUN_SEED: int = 7
## The last island before the final bar, which deals the reef or the storm key (journey.tres).
const LAST_KEY: int = 5
## page -> [recipe it teaches, the recipe's Spanish name, its first island].
const PAGES: Dictionary[StringName, Array] = {
	&"receta_suero": [&"suero_casero", "Suero casero", 4],
	&"cuaderno_maestra": [&"agua_de_sereno", "Agua de sereno", 4],
	&"cancionero": [&"maracas", "Maracas de coco", 4],
	&"manual_reservista": [&"pala_de_campana", "Pala de campaña", 5],
}

var settings_path: String = UserTmp.path("test_cabos_sueltos_solo_settings.cfg")


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo run whose install saved `background`.
func _shell(background: StringName) -> GameShell:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.background_id = background
	saved.save()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	return shell


func _go(shell: GameShell, id: StringName) -> void:
	shell.travel.travel(id)
	await wait_process_frames(2)


func _slot_of(body: PlayerBody, item_id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == item_id:
			return i
	return -1


# The four pages lying on the island now, by item id.
func _pages_here(shell: GameShell) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and PAGES.has(item.item_id):
			found.append(item)
	return found


func test_the_four_pages_are_found_texts_laid_once_a_run_on_islands_every_run_reaches() -> void:
	var table := FoundPageTable.standard()
	var last := (load(Journey.PATH) as JourneyData).stops[LAST_KEY - 1]
	for page_id: StringName in PAGES:
		var item := GameState.content.get_entry(&"items", page_id) as ItemData
		assert_not_null(item, "%s's file" % page_id)
		if item == null:
			continue
		assert_has(item.tags, DataEnums.ItemTag.TEXT, "%s is a found text" % page_id)
		assert_eq(item.spawn_weight, 0.0, "%s is never a random find" % page_id)
		assert_eq(item.uses.size(), 1)
		assert_false(item.uses[0].spends_use, "%s can be handed on after reading" % page_id)
		assert_eq(item.uses[0].effects[0].kind, EffectData.Kind.TEACH_RECIPE)
		assert_eq(item.uses[0].effects[0].ref_id, PAGES[page_id][0], "%s teaches %s" % [page_id, PAGES[page_id][0]])
		assert_true((GameState.content.get_entry(&"recipes", PAGES[page_id][0]) as RecipeData).is_oficio(), "a background's own recipe")
		var points: Array[StringName] = []
		for page: FoundPage in table.pages:
			if page.item_id == page_id:
				points.append(page.poi_id)
				assert_eq(page.islands_per_run, 1, "once a run")
				assert_eq(page.from_island, PAGES[page_id][2], "%s waits for island %d" % [page_id, PAGES[page_id][2]])
		assert_gt(points.size(), 0, "a row lays %s" % page_id)
		# Island 5 is the reef or the storm key, in any of their variants: each has a point beside which
		# the page lies, so every run lays it by then.
		for chain_id: StringName in last.options:
			var chain := GameState.content.get_entry(&"chains", chain_id) as ChainData
			var drawn: Array[ChainVariantData] = [null]
			drawn.append_array(chain.variants)
			for variant: ChainVariantData in drawn:
				var guaranteed: Array[StringName] = ChainVariants.generating(chain, variant).guaranteed_poi_ids
				var name: String = "%s/%s" % [chain_id, variant.id if variant != null else &"standard"]
				assert_true(points.any(func(poi: StringName) -> bool: return guaranteed.has(poi)), "%s lies beside a point every %s has" % [page_id, name])


func test_each_page_teaches_a_pescador_its_recipe_and_stays_to_hand_on() -> void:
	var shell := _shell(&"pescador")
	var body := shell.session.body(1)
	var oficio := Oficio.of(body)
	var words := HudText.load_default()
	for page_id: StringName in PAGES:
		var recipe_id: StringName = PAGES[page_id][0]
		var recipe_name: String = PAGES[page_id][1]
		assert_null(body.crafter.recipe_for(recipe_id), "a Pescador does not know %s" % recipe_id)
		body.inventory.add(page_id, 1)
		var slot: int = _slot_of(body, page_id)
		assert_eq(EffectLine.text(body.inventory.item_for(page_id).uses[0], body, null, words, "es"), "Enseña: %s" % recipe_name)
		assert_true(shell.session.use_for(1, slot, 0, 0), "the host takes the read of %s" % page_id)
		assert_true(oficio.has_learned(recipe_id), "read on the host: %s learned" % recipe_id)
		assert_eq(body.inventory.count_id(page_id), 1, "%s is kept to hand on" % page_id)
		assert_eq(shell.hud.notice.shown_text(), "Aprendiste: %s" % recipe_name)
		var recipe := body.crafter.recipe_for(recipe_id)
		assert_not_null(recipe, "now the host lets them make %s" % recipe_id)
		if recipe != null:
			assert_true(CraftList.offers(recipe), "the bench lists %s" % recipe_id)


## A run of the sandbar, the coast cay, the mangrove, the lighthouse key, `fifth`, then the final bar.
static func _journey(fifth: StringName) -> JourneyData:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", &"coast_cay", &"mangrove_maze", &"lighthouse_caridad", fifth, &"final_sandbar"] as Array[StringName]
	journey.stops = [] as Array[JourneyStopData]
	return journey


# Plays islands 2 to 5 of `journey` and returns each page's island; asserts each lies once, beside a
# point it is listed for, where a player can walk, no earlier than its island.
func _play(journey: JourneyData) -> Dictionary[StringName, int]:
	Journey.use(journey)
	var shell := _shell(&"el_recomendado")
	assert_eq(_pages_here(shell).size(), 0, "none on the sandbar")
	var table := FoundPageTable.standard()
	var seen: Dictionary[StringName, int] = {}
	for island_number: int in range(2, LAST_KEY + 1):
		var chain_id: StringName = journey.islands[island_number - 1]
		await _go(shell, chain_id)
		assert_eq(shell.travel.history.current_index(), island_number, "on island %d" % island_number)
		var chain := GameState.content.get_entry(&"chains", chain_id) as ChainData
		var generated: bool = chain != null and GameState.content.get_entry(&"islands", chain_id) == null
		var island: GeneratedIsland = IslandSource.generated_island(chain, island_number, shell.travel.run_seed(), GameState.content) if generated else null
		var reachable: Dictionary = shell.island.built.reachable_from(shell.island.built.landing_cells()[0])
		for page: WorldItem in _pages_here(shell):
			assert_false(seen.has(page.item_id), "%s is laid once a run" % page.item_id)
			seen[page.item_id] = island_number
			assert_gte(island_number, PAGES[page.item_id][2], "%s waits for island %d" % [page.item_id, PAGES[page.item_id][2]])
			assert_true(reachable.has(SitePlacer.cell_at(page.position)), "%s lies where a player can walk" % page.item_id)
			if island == null:
				continue
			var near: bool = false
			for row: FoundPage in table.pages:
				var anchor: Vector2i = NpcPlacement.anchor_of(island.pois, row.poi_id) if row.item_id == page.item_id else NpcPlacement.NO_CELL
				if anchor != NpcPlacement.NO_CELL:
					near = near or page.position.distance_to(IslandLayout.cell_center(anchor)) <= 6.0 * IslandLayout.TILE
			assert_true(near, "%s lies beside one of its points on %s" % [page.item_id, chain_id])
	shell.travel.restart()
	await wait_process_frames(2)
	return seen


func test_a_solo_run_by_the_storm_key_lays_all_four_by_island_5() -> void:
	ChainVariants.pin(STORM, &"")
	var seen: Dictionary[StringName, int] = await _play(_journey(STORM))
	assert_eq(seen.size(), PAGES.size(), "a solo run lays all four: %s" % [seen])


func test_a_solo_run_by_the_blue_hole_reef_lays_all_four_by_island_5() -> void:
	ChainVariants.pin(REEF, &"hoyo")
	var seen: Dictionary[StringName, int] = await _play(_journey(REEF))
	assert_eq(seen.size(), PAGES.size(), "a solo run lays all four: %s" % [seen])
