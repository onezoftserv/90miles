extends GutTest
## el-faro-apagado with exactly 1 player, offline, through the game shell (island-generation "The dark
## lighthouse", "Fixing the broken well", "What a chain variant changes"; npcs-dialogue "An NPC a chain
## variant leaves out"; ui-shell "The broken well's prompt", "Telling a chain variant"). On a journey
## whose second stop is the lighthouse key, pinned to its dark variant: the lone player lands on "El
## faro a oscuras" (the map page names it so) and says the dark house's line once, or the notice row
## shows it while the player lies at 0 health; Caridad stands nowhere, the keeper's house still
## shelters and keeps its rope, the well gives nothing and says what it needs; the house's rope fixes
## it in 6 s (3 s with Papo beside it) and the well then draws as on the standard island; a day and a
## night there print no error. Pinned to the standard, Caridad stands at her house, the well draws at
## once and nobody says a word about the island.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MAP_PAGE_SCENE: PackedScene = preload("res://scenes/shell/map_page.tscn")
const FARO_SOLO: GDScript = preload("res://tests/unit/test_el_faro_solo.gd")
const CHAIN: StringName = &"lighthouse_caridad"
const DARK: StringName = &"apagado"
const CARIDAD: StringName = &"caridad"
const PAPO: StringName = &"papo"
const ROPE: StringName = &"rope"
## pa-donde-queda: with the way the house lies on this seed.
const LINE_ES: String = "La casa del farero, allá pa'l este, 'tá a oscuras... Ahí no queda nadie."
## What the standard lighthouse says: somebody lives in the same house.
const LIVED_IN_ES: String = "Allá pa'l este 'tá la casa del farero, y hay alguien viviendo ahí."
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const NIGHT_10PM: float = 480.0
var settings_path: String = UserTmp.path("test_el_faro_apagado_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(FARO_SOLO._faro_journey())


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the lighthouse key pinned to `variant_id` (&"" the standard), creatures off. Null
# when the travel did not land there.
func _on_the_lighthouse(variant_id: StringName) -> GameShell:
	ChainVariants.pin(CHAIN, variant_id)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	if shell.travel.history.current_id() != CHAIN:
		return null
	shell.session.body(1).player_input.enabled = false
	await wait_physics_frames(2)
	return shell


# The rope pick-ups lying within `tiles` of `cell`.
static func _ropes_near(shell: GameShell, cell: Vector2i, tiles: float) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item == null or item.item_id != ROPE or item.is_queued_for_deletion():
			continue
		if Vector2(CreatureNav.cell_of(item.global_position) - cell).length() <= tiles + 0.01:
			found.append(item)
	return found


func test_a_lone_player_lands_on_the_dark_lighthouse() -> void:
	var shell: GameShell = await _on_the_lighthouse(DARK)
	assert_not_null(shell, "the lone player lands on the lighthouse key")
	if shell == null:
		return
	var layout: IslandLayoutData = shell.island.layout
	assert_eq(ChainVariants.variant_id(layout), DARK, "the dark lighthouse")
	assert_eq(IslandSource.source_id(layout), CHAIN, "still the lighthouse key")
	assert_eq(layout.get_display_name("es"), "El faro a oscuras", "its name")
	# Nobody in the house.
	assert_null(NpcKeeper.of(shell.session).body_of(CARIDAD), "Caridad stands nowhere")
	# The house still shelters, and keeps its rope.
	var built: IslandLayout = shell.island.built
	var house := shell.island.get_node_or_null(NodePath(String(SandbarIsland.SHELTER_NAME))) as Node2D
	assert_not_null(house, "the keeper's house stands")
	assert_false(built.shelter_cells.is_empty(), "its porch is a shelter")
	assert_eq(_ropes_near(shell, built.poi_cells[&"keepers_house"], 3.0).size(), 1, "the house's rope within 3 tiles")
	# The chain's places stand.
	for id: StringName in [&"keepers_house", &"lighthouse_dock", &"lighthouse_tower", &"lighthouse_well", &"old_garden"]:
		assert_true(built.poi_cells.has(id), "%s stands" % id)
	assert_not_null(shell.session.get_node_or_null("Lookout_lighthouse_tower"), "the tower is climbable")
	var well := shell.session.get_node_or_null("Well_lighthouse_well") as Well
	assert_not_null(well, "the well is fitted")
	if well == null:
		return
	assert_true(well.broken, "its rope has rotted")
	assert_false(well.bucket_up, "the bucket lies at the bottom")
	assert_eq(well.look(), Well.LOOK_BROKEN)


func test_the_lone_player_says_the_dark_house_line_once() -> void:
	var shell: GameShell = await _on_the_lighthouse(DARK)
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var watch: VariantWatch = shell.hud.variant_watch
	assert_not_null(watch, "the run HUD watches the island's variant")
	if watch == null:
		return
	watch.step(VariantWatch.DELAY_S + 0.1)
	assert_eq(watch.told.size(), 1, "told once")
	if not watch.told.is_empty():
		assert_eq(watch.told[0], DARK, "the dark lighthouse's line")
	assert_eq(watch.last_line, LINE_ES)
	var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble, "the lone player says it")
	if bubble != null:
		assert_eq(bubble.text, LINE_ES)
		assert_eq(bubble.show_s, VariantWatch.show_s(LINE_ES))
	# Never again on this island.
	watch.step(60.0)
	await wait_physics_frames(10)
	assert_eq(watch.told.size(), 1, "once only")
	# The map page names it.
	var page := MAP_PAGE_SCENE.instantiate() as MapPage
	add_child_autofree(page)
	page.bind(shell.session)
	assert_true(page.where_line().begins_with("El faro a oscuras · "), "the map page names it: %s" % page.where_line())


func test_a_player_lying_down_reads_the_line_on_the_notice_row() -> void:
	var shell: GameShell = await _on_the_lighthouse(DARK)
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	# A watch that has not told this island yet, as the HUD's is on landing, with the player at 0
	# health and unable to say it.
	var watch := VariantWatch.new()
	add_child_autofree(watch)
	watch.bind(shell.session, 1, shell.hud.notice)
	var old := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME))
	if old != null:
		body.remove_child(old)
		old.free()
	body.meters.last_stand = true
	assert_false(ConditionCheck.can_speak(body), "the player cannot speak")
	watch.step(VariantWatch.DELAY_S + 0.1)
	var shown: String = shell.hud.notice.shown_text()
	var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME))
	body.meters.last_stand = false
	assert_eq(watch.told.size(), 1, "told once")
	assert_eq(shown, LINE_ES, "on the notice row")
	assert_null(bubble, "and no bubble")


func test_the_well_gives_nothing_until_the_house_rope_fixes_it() -> void:
	var shell: GameShell = await _on_the_lighthouse(DARK)
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var well := shell.session.get_node("Well_lighthouse_well") as Well
	var words := HudText.load_default()
	while body.inventory.count_id(ROPE) > 0:
		body.inventory.remove_id(ROPE, 1)
	body.global_position = well.global_position
	# No rope: it says what it needs, and a press does nothing.
	assert_eq(InteractPrompt.head_text(well, body, "E", words, "es"), "[E] Falta una soga pa'l pozo")
	assert_eq(InteractPrompt.head_text(well, body, "E", words, "en"), "[E] Needs a rope for the well")
	assert_eq(well.hold_time_for(body), 0.0, "nothing to hold")
	well.use(body)
	well.advance(30.0)
	assert_true(well.broken, "still broken")
	assert_eq(body.inventory.count_id(&"well_cup"), 0, "no water")
	# The house's rope.
	var rope: WorldItem = _ropes_near(shell, shell.island.built.poi_cells[&"keepers_house"], 3.0)[0]
	body.global_position = rope.global_position
	rope.interactable.use(body)
	assert_eq(body.inventory.count_id(ROPE), 1, "the rope in hand")
	body.global_position = well.global_position
	assert_eq(InteractPrompt.head_text(well, body, "E", words, "es"), "[E] Amarrar soga nueva al cubo")
	assert_eq(InteractPrompt.head_text(well, body, "E", words, "en"), "[E] Tie a new rope to the bucket")
	assert_almost_eq(well.hold_time_for(body), 6.0, 0.0001, "a 6 s hold")
	well.use(body)
	assert_false(well.broken, "fixed")
	assert_eq(well.fixed_count, 1)
	assert_eq(body.inventory.count_id(ROPE), 0, "the rope is spent")
	assert_true(well.bucket_up, "the bucket comes up full")
	assert_eq(well.look(), Well.LOOK_UP)
	# From now on, the lighthouse well's own.
	assert_eq(InteractPrompt.head_text(well, body, "E", words, "es"), "[E] Sacar agua del pozo")
	assert_eq(well.hold_time_for(body), Well.HOLD_S)
	well.use(body)
	assert_eq(body.inventory.count_id(&"well_cup"), 1, "a cup")
	assert_false(well.bucket_up)
	well.advance(20.0)
	assert_true(well.bucket_up, "up again after 20 s")
	well.use(body)
	assert_eq(body.inventory.count_id(&"well_cup"), 2, "and it never runs dry")


func test_papo_beside_the_well_halves_the_fix() -> void:
	var shell: GameShell = await _on_the_lighthouse(DARK)
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var well := shell.session.get_node("Well_lighthouse_well") as Well
	body.global_position = well.global_position
	body.inventory.add(ROPE, 1)
	assert_almost_eq(well.hold_time_for(body), 6.0, 0.0001, "alone, 6 s")
	var keeper := CompanionKeeper.of(shell.session)
	keeper.join_later(PAPO, well.global_position + Vector2(8.0, 0.0))
	await wait_physics_frames(3)
	var papo := keeper.body_of(PAPO)
	assert_not_null(papo, "Papo stands beside the well")
	if papo == null:
		return
	papo.global_position = well.global_position + Vector2(8.0, 0.0)
	assert_almost_eq(CompanionSkill.repair_factor_at(well), 2.0, 0.0001, "he mends twice as fast")
	assert_almost_eq(well.hold_time_for(body), 3.0, 0.0001, "the fix takes 3 s")
	well.use(body)
	assert_false(well.broken, "fixed")


func test_a_day_and_a_night_on_the_dark_island_print_no_error() -> void:
	var shell: GameShell = await _on_the_lighthouse(DARK)
	assert_not_null(shell)
	if shell == null:
		return
	await wait_physics_frames(30)
	var sky := WeatherManager.sky
	sky.clock.set_time(NIGHT_10PM, sky.clock.day)
	sky.advance(0.0)
	await wait_physics_frames(30)
	assert_null(NpcKeeper.of(shell.session).body_of(CARIDAD), "nobody came at night either")
	assert_true((shell.session.get_node("Well_lighthouse_well") as Well).broken, "the well waits for its rope")


func test_the_standard_lighthouse_keeps_caridad_and_its_well() -> void:
	var shell: GameShell = await _on_the_lighthouse(&"")
	assert_not_null(shell)
	if shell == null:
		return
	var layout: IslandLayoutData = shell.island.layout
	assert_eq(ChainVariants.variant_id(layout), &"", "the standard")
	assert_eq(layout.get_display_name("es"), "El cayo del faro")
	assert_not_null(NpcKeeper.of(shell.session).body_of(CARIDAD), "Caridad stands at her house")
	var well := shell.session.get_node("Well_lighthouse_well") as Well
	assert_false(well.broken, "the well is whole")
	assert_true(well.bucket_up)
	var body := shell.session.body(1)
	body.global_position = well.global_position
	well.use(body)
	assert_eq(body.inventory.count_id(&"well_cup"), 1, "it draws at once")
	# pa-donde-queda: the house is out of the picture here too, and there is somebody in it.
	var watch: VariantWatch = shell.hud.variant_watch
	watch.step(VariantWatch.DELAY_S + 0.1)
	await wait_physics_frames(10)
	assert_eq(watch.told, [CHAIN] as Array[StringName], "the chain's own line, never the dark house's")
	assert_eq(watch.last_line, LIVED_IN_ES)
