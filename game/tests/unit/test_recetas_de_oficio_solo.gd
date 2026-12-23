extends GutTest
## recetas-de-oficio through the shell with exactly 1 player, offline (no hosting, no port, no second
## peer): the run starts with the background the install saved; the bench lists that background's
## recipe and none of the others'; the host refuses a craft of another background whatever was
## asked; Ramón's favour teaches the fisherman's recipe and the page on the empty raft teaches the
## mechanic's, each said on the notice row; and a solo player of any background still has every
## recipe a run needs.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RAMON: StringName = &"ramon"
const REEF: StringName = &"reef_traps"
const COAST: StringName = &"coast_cay"
const RUN_SEED: int = 7
const BENCH: NodePath = ^"HutWorkbench"
## Loaded when a test asks, never preloaded.
const OFICIO_SCENE: String = "res://scenes/shell/oficio_screen.tscn"
const SETTINGS_SCENE: String = "res://scenes/shell/settings_screen.tscn"

var settings_path: String = UserTmp.path("test_recetas_de_oficio_solo_settings.cfg")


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


# A solo run whose install saved `background` (empty: a fresh install).
func _shell(background: StringName = &"") -> GameShell:
	if not background.is_empty():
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


func _at_bench(shell: GameShell) -> Workbench:
	var bench := shell.session.get_node(BENCH) as Workbench
	shell.session.body(1).global_position = bench.global_position + Vector2(0.0, 10.0)
	return bench


func test_a_fresh_install_plays_the_pescador() -> void:
	var shell := _shell()
	var body := shell.session.body(1)
	assert_eq(body.background_id, &"pescador")
	assert_eq(multiplayer.get_peers(), PackedInt32Array(), "no second peer")
	assert_not_null(body.crafter.recipe_for(&"pescado_salao"))
	assert_null(body.crafter.recipe_for(&"suero_casero"))


func test_the_run_starts_with_the_saved_background() -> void:
	var shell := _shell(&"medico")
	var body := shell.session.body(1)
	assert_eq(body.background_id, &"medico")
	assert_eq(Habla.field(Oficio.of(body).background(), "name"), "Médico")


func test_the_bench_lists_only_what_this_player_can_make() -> void:
	var shell := _shell(&"medico")
	var bench := _at_bench(shell)
	shell.hud.craft_list.open(bench)
	assert_true(shell.hud.craft_list.is_open())
	var rows: String = "\n".join(shell.hud.craft_list.row_texts())
	var listed := PackedStringArray()
	for recipe: RecipeData in shell.hud.craft_list._recipes:
		listed.append(String(recipe.id))
	assert_has(listed, "suero_casero", "the Médico's own")
	assert_has(listed, "rope_twist", "and everyone's")
	for other: String in ["maracas", "pescado_salao", "agua_de_sereno", "pala_de_campana"]:
		assert_does_not_have(listed, other, "not %s" % other)
	assert_false(rows.contains("Maracas"), "no row for another background's recipe")
	shell.hud.craft_list.close()


func test_the_host_refuses_another_backgrounds_recipe() -> void:
	var shell := _shell(&"medico")
	var body := shell.session.body(1)
	var bench := _at_bench(shell)
	var path: NodePath = shell.session.get_path_to(bench)
	body.inventory.add(&"coco", 2)
	body.inventory.add(&"driftwood", 1)
	assert_false(shell.session.craft_for(1, &"maracas", path), "a Médico makes no maracas, inputs or not")
	assert_false(body.crafter.is_crafting())
	# Re-pinned 2026-12-12 (todo-aparece): the suero takes salt, not a sea grape (the grape grows only
	# on the reefs, which have no bench).
	body.inventory.add(&"salt", 1)
	assert_true(shell.session.craft_for(1, &"suero_casero", path), "their own starts")
	body.crafter.advance(12.1)
	assert_eq(body.inventory.count_id(&"suero_casero"), 1)
	assert_eq(body.inventory.count_id(&"coco"), 1)


func test_the_suero_is_a_drink_that_heals() -> void:
	var shell := _shell(&"medico")
	var body := shell.session.body(1)
	body.inventory.add(&"suero_casero", 1)
	body.meters.thirst = 40.0
	body.meters.health = 50.0
	assert_true(shell.session.use_for(1, _slot_of(body, &"suero_casero"), 0, 0))
	assert_almost_eq(body.meters.thirst, 75.0, 0.5)
	# Re-pinned 2026-12-11 (la-practica): a Médico starts with Medicina 1, so the suero's 10 health
	# is 10.8 in his hands; it was 60.0.
	assert_almost_eq(body.meters.health, 60.8, 0.05)
	assert_eq(body.inventory.count_id(&"suero_casero"), 0, "drunk")


func test_the_page_teaches_the_caulking_and_stays() -> void:
	var shell := _shell(&"maestro")
	var body := shell.session.body(1)
	var oficio := Oficio.of(body)
	assert_null(body.crafter.recipe_for(&"raft_calafateo"), "a Maestro does not caulk")
	body.inventory.add(&"receta_calafateo", 1)
	var slot: int = _slot_of(body, &"receta_calafateo")
	assert_eq(EffectLine.text(body.inventory.item_for(&"receta_calafateo").uses[0], body, null, HudText.load_default(), "es"), "Enseña: Calafateo")
	assert_true(shell.session.use_for(1, slot, 0, 0), "the host takes the read")
	assert_true(oficio.has_learned(&"raft_calafateo"), "read on the host: learned")
	assert_eq(body.inventory.count_id(&"receta_calafateo"), 1, "the page is kept to hand on")
	assert_eq(shell.hud.notice.shown_text(), "Aprendiste: Calafateo")
	assert_not_null(body.crafter.recipe_for(&"raft_calafateo"), "now the host lets them caulk")
	var on_raft := PackedStringArray()
	for recipe: RecipeData in body.crafter.known_recipes():
		if CraftList.offers_on_raft(recipe):
			on_raft.append(String(recipe.id))
	assert_has(on_raft, "raft_calafateo", "the raft's list offers it")
	assert_has(on_raft, "raft_mend")


func test_ramons_favour_teaches_salting_the_catch() -> void:
	var shell := _shell(&"medico")
	var body := shell.session.body(1)
	await _go(shell, COAST)
	await _go(shell, REEF)
	LibretaKeeper.of(shell.session).card.clear()
	var keeper := NpcKeeper.of(shell.session)
	var ramon := keeper.body_of(RAMON)
	assert_not_null(ramon, "Ramón on the first reef")
	if ramon == null:
		return
	body.global_position = ramon.global_position + Vector2(8.0, 0.0)
	ramon.interactable.use(body)
	keeper.panel.close()
	assert_false(Oficio.of(body).has_learned(&"pescado_salao"), "meeting him teaches nothing")
	body.inventory.add(&"driftwood", 2)
	ramon.interactable.use(body)
	assert_has(keeper.last_heard, &"ramon_la_nasa_done_teach", "he says how")
	assert_eq(keeper.talk_of(RAMON).line(&"ramon_la_nasa_done_teach").speaker_id, RAMON)
	keeper.panel.close()
	assert_true(Oficio.of(body).has_learned(&"pescado_salao"), "the favour taught it")
	assert_not_null(body.crafter.recipe_for(&"pescado_salao"))
	assert_null(body.crafter.recipe_for(&"maracas"), "and nothing else")


func _pages(shell: GameShell) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == &"receta_calafateo":
			found.append(item)
	return found


func test_the_page_lies_beside_the_first_empty_raft_once_a_run() -> void:
	var shell := _shell()
	assert_eq(_pages(shell).size(), 0, "none on the sandbar")
	await _go(shell, COAST)
	assert_eq(_pages(shell).size(), 0, "none on the coast cay")
	await _go(shell, REEF)
	var pages := _pages(shell)
	assert_eq(pages.size(), 1, "one page on the first reef")
	if pages.size() == 1:
		var chain := GameState.content.get_entry(&"chains", REEF) as ChainData
		var island: GeneratedIsland = IslandSource.generated_island(chain, 3, RUN_SEED, GameState.content)
		var anchor: Vector2i = NpcPlacement.anchor_of(island.pois, &"balsa_vacia")
		assert_lte(pages[0].position.distance_to(IslandLayout.cell_center(anchor)), 6.0 * IslandLayout.TILE, "beside the empty raft")
		assert_true(shell.island.built.reachable_from(shell.island.built.landing_cells()[0]).has(SitePlacer.cell_at(pages[0].position)), "where a player can walk")
	await _go(shell, REEF)
	assert_eq(shell.travel.history.current_index(), 4)
	assert_eq(_pages(shell).size(), 0, "the second reef has none: once a run")
	shell.travel.restart()
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_index(), 3)
	assert_eq(_pages(shell).size(), 1, "a restart of its island lays it again")


func test_a_solo_player_of_any_background_has_what_a_run_needs() -> void:
	for background: StringName in [&"ex_militar", &"maestro", &"mecanico", &"medico", &"musico", &"pescador"]:
		_forget()
		var shell := _shell(background)
		var body := shell.session.body(1)
		assert_eq(body.background_id, background)
		for id: StringName in [&"raft", &"raft_mend", &"fire", &"small_fire", &"rain_catcher", &"rope_twist", &"rope_braid", &"wood_split"]:
			assert_not_null(body.crafter.recipe_for(id), "a solo %s can make %s" % [background, id])
		var own: int = 0
		for recipe: RecipeData in body.crafter.known_recipes():
			if recipe.is_oficio():
				own += 1
				assert_has(recipe.backgrounds, background)
		assert_eq(own, 1, "and their own background's recipe, alone")
		shell.back_to_title()
		shell.free()
		NetManager.start_solo()


# --- choosing (the menu) ---------------------------------------------------------------------------

func test_the_oficio_window_lists_the_six_and_keeps_the_pick() -> void:
	var settings := GameSettings.new(settings_path)
	var screen := (load(OFICIO_SCENE) as PackedScene).instantiate() as OficioScreen
	add_child_autofree(screen)
	watch_signals(screen)
	screen.ask(settings)
	var names := PackedStringArray()
	for button: Button in screen.buttons():
		names.append(button.text)
	# Re-pinned 2026-12-10 (el-recomendado): the hard background a landed run opens is listed last,
	# closed on an install that has not landed yet.
	assert_eq(names, PackedStringArray(["Ex-militar", "Maestro", "Mecánico", "Médico", "Músico", "Pescador  ✓", "El Recomendado  (cerrado)"]), "by Spanish name, the kept one marked")
	assert_true(screen.buttons()[5].has_focus(), "the kept one has the focus")
	assert_eq(screen.knows.text, "Sabe hacer: Salar la pesca")
	assert_string_contains(screen.mania.text, "Manía: En tierra se desespera")
	screen.buttons()[3].grab_focus()
	assert_string_contains(screen.description.text, "consultorio")
	# Re-pinned 2026-12-12 (oficio-cierto): the line says what the Médico does (no plant is unknown).
	# Re-pinned 2026-12-13 (fruta-roja): plants are unknown now, and the Médico knows them on sight.
	assert_eq(screen.skill.text, "Medicina: cura mejor, conoce las plantas y, con ánimo, convence una vez a los guardias")
	assert_eq(screen.knows.text, "Sabe hacer: Suero casero")
	assert_eq(screen.kit.text, "Lleva: Sábila ×2, Trapo ×2")
	assert_eq(screen.mania.text, "Manía: Manos de consultorio: remienda más despacio.")
	screen.buttons()[3].pressed.emit()
	assert_signal_emitted(screen, "closed")
	assert_eq(settings.background_id, &"medico")
	assert_eq(GameSettings.load_from(settings_path).background_id, &"medico", "saved at once")


func test_closing_the_oficio_window_keeps_what_it_had() -> void:
	var settings := GameSettings.new(settings_path)
	settings.background_id = &"musico"
	var screen := (load(OFICIO_SCENE) as PackedScene).instantiate() as OficioScreen
	add_child_autofree(screen)
	watch_signals(screen)
	screen.ask(settings)
	screen.back_button.pressed.emit()
	assert_signal_emitted(screen, "closed")
	assert_eq(settings.background_id, &"musico")


func test_ajustes_opens_the_oficio_window_and_hides_the_row_in_a_run() -> void:
	var settings := GameSettings.new(settings_path)
	var screen := (load(SETTINGS_SCENE) as PackedScene).instantiate() as SettingsScreen
	add_child_autofree(screen)
	screen.bind(settings)
	assert_eq(screen.oficio_button.text, "Oficio: Pescador")
	screen.oficio_button.pressed.emit()
	assert_not_null(screen.oficio_screen, "the window is open over Ajustes")
	screen.oficio_screen.pick(&"ex_militar")
	await wait_process_frames(2)
	assert_null(screen.oficio_screen)
	assert_eq(screen.oficio_button.text, "Oficio: Ex-militar")
	assert_true(screen.oficio_button.has_focus(), "the focus comes back to the row")
	screen.hide_name()
	assert_false(screen.oficio_button.visible, "inside a run the background is already sent")
