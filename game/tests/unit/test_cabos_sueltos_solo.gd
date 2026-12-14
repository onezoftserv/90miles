extends GutTest
## cabos-sueltos "The other four recipes are taught" through the shell with exactly 1 player, offline
## (no hosting, no port, no second peer): each of the four found pages (the clinic's prescription,
## the teacher's notebook, the songbook, the reservist's manual) teaches its background's recipe to a
## player of another background, says so on the notice row and stays in the bag to hand on; and a
## solo run lays each page once, beside its point of interest, no earlier than its island.
## The list's rows and the fittings' lines are tested in test_craft_list.gd and test_raft_list.gd,
## also with 1 player, offline.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const REEF: StringName = &"reef_traps"
const COAST: StringName = &"coast_cay"
const RUN_SEED: int = 7
## page -> [recipe it teaches, the recipe's Spanish name, its point of interest, its first island].
const PAGES: Dictionary[StringName, Array] = {
	&"receta_suero": [&"suero_casero", "Suero casero", &"flotsam_line", 4],
	&"cuaderno_maestra": [&"agua_de_sereno", "Agua de sereno", &"limestone_cave", 4],
	&"cancionero": [&"maracas", "Maracas de coco", &"palm_grove", 4],
	&"manual_reservista": [&"pala_de_campana", "Pala de campaña", &"balsa_vacia", 5],
}

var settings_path: String = UserTmp.path("test_cabos_sueltos_solo_settings.cfg")


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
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
	var reef := GameState.content.get_entry(&"chains", REEF) as ChainData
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
		var rows: Array[FoundPage] = []
		for page: FoundPage in table.pages:
			if page.item_id == page_id:
				rows.append(page)
		assert_eq(rows.size(), 1, "one row lays %s" % page_id)
		if rows.size() == 1:
			assert_eq(rows[0].poi_id, PAGES[page_id][2])
			assert_eq(rows[0].islands_per_run, 1, "once a run")
			assert_eq(rows[0].from_island, PAGES[page_id][3])
			# Islands 5 and 6 are always the reef, so every run reaches the page however island 4 went.
			assert_has(reef.guaranteed_poi_ids, rows[0].poi_id, "%s lies beside a point every reef has" % page_id)
			assert_lte(rows[0].from_island, 5, "no later than the last sure reef but one")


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


func test_a_solo_run_lays_each_page_once_beside_its_point_no_earlier_than_its_island() -> void:
	var shell := _shell(&"el_recomendado")
	assert_eq(_pages_here(shell).size(), 0, "none on the sandbar")
	await _go(shell, COAST)
	assert_eq(_pages_here(shell).size(), 0, "none on the coast cay")
	var seen: Dictionary[StringName, int] = {}
	for island_number: int in [3, 4, 5, 6]:
		await _go(shell, REEF)
		assert_eq(shell.travel.history.current_index(), island_number, "on island %d" % island_number)
		var reef := GameState.content.get_entry(&"chains", REEF) as ChainData
		var island: GeneratedIsland = IslandSource.generated_island(reef, island_number, RUN_SEED, GameState.content)
		var reachable: Dictionary = shell.island.built.reachable_from(shell.island.built.landing_cells()[0])
		for page: WorldItem in _pages_here(shell):
			assert_false(seen.has(page.item_id), "%s is laid once a run" % page.item_id)
			seen[page.item_id] = island_number
			assert_gte(island_number, PAGES[page.item_id][3], "%s waits for island %d" % [page.item_id, PAGES[page.item_id][3]])
			var anchor: Vector2i = NpcPlacement.anchor_of(island.pois, PAGES[page.item_id][2])
			assert_lte(page.position.distance_to(IslandLayout.cell_center(anchor)), 6.0 * IslandLayout.TILE, "%s lies beside its point" % page.item_id)
			assert_true(reachable.has(SitePlacer.cell_at(page.position)), "%s lies where a player can walk" % page.item_id)
	assert_eq(seen.size(), PAGES.size(), "a solo run lays all four: %s" % [seen])
	shell.travel.restart()
	await wait_process_frames(2)
