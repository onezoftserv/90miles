extends GutTest
## el-hotel with exactly 1 player, offline, through the game shell (island-generation "The half-built
## hotel", "The resort's pool"; crafting-inventory "Pool water and boiled water", "An item names the
## word its sticks prompt says"; art-pass "A shelter drawn per chain variant", "The resort's art";
## ui-shell "Telling the half-built hotel", "The pool's prompt"). On a line of the sandbar, the storm key
## and the final bar, pinned to the hotel: the lone player lands on "El hotel a medio hacer" (the map
## page names it so) and says the hotel's line once; the hotel's shell, the pool and the generator shed
## stand, drawn, and Rosita does not; the weather window and the player's own line still tell the
## hurricane; the pool's prompt reads "Sacar agua de la piscina", a full bag takes nothing and the pool
## never runs dry; the player boils the pool water on a fire's sticks ("Hervir:") and drinks it; under
## the shell's roof the hurricane neither pushes nor hurts them and no bolt can pick them; the
## almendrón's hint is the hotel's. Nothing needs a teammate.

# The player's scene first: a test that loads the fire's script before the player's leaks scripts at
# exit (the two name each other), as test_a_la_brasa.gd's order shows.
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MAP_PAGE_SCENE: PackedScene = preload("res://scenes/shell/map_page.tscn")
const CICLON_SOLO: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const CHAIN: StringName = &"storm_family"
const HOTEL: StringName = &"hotel"
const SHELL: StringName = &"hotel_a_medio_hacer"
const POOL: StringName = &"piscina"
const SHED: StringName = &"planta_electrica"
const HOUSE: StringName = &"casa_de_la_familia"
const POOL_WATER: StringName = &"agua_de_piscina"
const BOILED: StringName = &"agua_hervida"
const LINE_ES: String = "¡Un hotel a medio hacer, allá pa'l sur! Si aguantó tanto ciclón, aguanta otro conmigo adentro."
const RUN_SEED: int = 1
const LAND_S: float = 20.0
const FRAME_S: float = 1.0 / 60.0
## Seconds of the warning (weather/huracan.tres).
const WARNING_S: float = 150.0
var settings_path: String = UserTmp.path("test_el_hotel_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(CICLON_SOLO.storm_journey())
	ChainVariants.pin(CHAIN, HOTEL)


func after_each() -> void:
	get_tree().paused = false
	EffectApplier.roll = Callable()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the hotel's storm key, the lone player's input off and no creatures, with the sky's
# clock stopped (the test turns it). Null when the travel did not land there.
func _at_the_hotel() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON_SOLO.on_the_key(shell), LAND_S)
	if not CICLON_SOLO.on_the_key(shell):
		return null
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	await wait_physics_frames(2)
	return shell


static func _clear(body: PlayerBody) -> void:
	for index: int in body.inventory.slots.size():
		body.inventory.take_stack(index)


static func _slot_of(body: PlayerBody, id: StringName) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			return index
	return -1


# A roofed cell of the shell's floor other than its anchor, or (-1, -1).
static func _under_the_roof(shell: GameShell) -> Vector2i:
	var anchor: Vector2i = shell.island.built.poi_cells.get(SHELL, Vector2i(-1, -1))
	if anchor.x < 0:
		return anchor
	for cell: Vector2i in SandbarIsland.shelter_block(shell.island.built):
		if cell != anchor and shell.session.terrain.is_sheltered(cell):
			return cell
	return Vector2i(-1, -1)


func test_a_lone_player_lands_at_the_half_built_hotel() -> void:
	var shell: GameShell = await _at_the_hotel()
	assert_not_null(shell, "the lone player lands on the storm key")
	if shell == null:
		return
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	var layout: IslandLayoutData = shell.island.layout
	assert_eq(ChainVariants.variant_id(layout), HOTEL, "the hotel")
	assert_eq(IslandSource.source_id(layout), CHAIN, "still the storm key")
	assert_eq(layout.get_display_name("es"), "El hotel a medio hacer", "its name")
	var built: IslandLayout = shell.island.built
	for id: StringName in [SHELL, POOL, SHED, &"casuarinas", &"campo_de_restos"]:
		assert_true(built.poi_cells.has(id), "%s stands" % id)
	assert_false(built.poi_cells.has(HOUSE), "no family's house")
	assert_null(NpcKeeper.of(shell.session).body_of(&"rosita"), "Rosita is not on the island")
	# The hotel's shell stands behind its roofed floor, drawn as the hotel.
	var art := shell.island.get_node_or_null(NodePath(String(SandbarIsland.SHELTER_NAME))) as Node2D
	assert_not_null(art, "the shelter is drawn")
	if art != null and built.poi_cells.has(SHELL):
		assert_eq(art.scene_file_path, "res://scenes/art/hotel_shell.tscn", "as the half-built hotel")
		var floor_cell: Vector2i = built.poi_cells[SHELL]
		assert_eq(art.position, Vector2((floor_cell.x + 0.5) * IslandLayout.TILE, (floor_cell.y - 1) * IslandLayout.TILE), "on its roofed floor's back edge, centred")
	# The pool is fitted and drawn as the pool; the shed stands upright from its own picture.
	var pool := shell.session.get_node_or_null(NodePath("%s%s" % [Well.NAME_PREFIX, POOL])) as Well
	assert_not_null(pool, "the pool is fitted")
	if pool != null:
		assert_eq(pool.frames(), (GameState.content.get_entry(&"pois", POOL) as PoiData).fitting_frames, "drawn as the pool")
		assert_eq(pool.capacity, 0, "endless")
	var view := shell.island.get_node_or_null(^"Decor") as DecorView
	assert_not_null(view)
	if view != null and built.poi_cells.has(SHED):
		var piece: Dictionary = view.piece_for({"decor_id": SHED, "cell": built.poi_cells[SHED]})
		assert_eq(piece["kind"], DecorView.PIECE_UPRIGHT, "the shed is drawn upright")
		var look := piece["look"] as DecorLook
		assert_true(look != null and look.texture != null and look.texture.resource_path.ends_with("%s.png" % SHED), "from its own picture")
	# The almendrón's hint is the hotel's, whether or not this run offers it.
	var routes := shell.session.get_node("Routes") as IslandRoutes
	assert_true(routes.hint_of(&"almendron", "es").begins_with("Detrás de la playa del hotel"), "the hotel's almendrón")
	assert_true(routes.hint_of(&"tabla", "en").begins_with("The hotel's rental shack"), "and its board")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_the_lone_player_says_the_hotels_line_once_and_the_map_names_it() -> void:
	var shell: GameShell = await _at_the_hotel()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var watch: VariantWatch = shell.hud.variant_watch
	assert_not_null(watch, "the run HUD watches the island's variant")
	if watch == null:
		return
	watch.step(VariantWatch.DELAY_S + 0.1)
	assert_eq(watch.told, [HOTEL] as Array[StringName], "told once")
	assert_eq(watch.last_line, LINE_ES)
	var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble, "the lone player says it")
	if bubble != null:
		assert_eq(bubble.text, LINE_ES)
	watch.step(60.0)
	await wait_physics_frames(10)
	assert_eq(watch.told.size(), 1, "once only")
	var page := MAP_PAGE_SCENE.instantiate() as MapPage
	add_child_autofree(page)
	page.bind(shell.session)
	assert_true(page.where_line().begins_with("El hotel a medio hacer · "), "the map page names it: %s" % page.where_line())


func test_with_nobody_to_call_them_in_the_weather_window_and_the_player_tell_the_storm() -> void:
	var shell: GameShell = await _at_the_hotel()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := HurricaneKeeper.of(shell.session)
	assert_not_null(keeper, "the hotel's key has its hurricane")
	if keeper == null:
		return
	assert_true(keeper.is_warned(), "warned at the landing")
	var hud := shell.hud
	CICLON_SOLO._turn(shell, 30.0)
	hud.hurricane_watch.step()
	hud.refresh()
	assert_eq(hud.weather_label.text, "Ciclón 2:00", "the countdown in the weather window")
	assert_eq(hud.hurricane_watch.told, [HurricaneWatch.WARNED] as Array[StringName], "the warning told once")
	assert_eq(hud.hurricane_watch.last_line, keeper.tuning.line(HurricaneWatch.NO_RAFT, "es"), "in the lone player's voice, with no raft on this beach")


func test_the_lone_player_scoops_the_pool_boils_it_on_the_sticks_and_drinks_it() -> void:
	var shell: GameShell = await _at_the_hotel()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var pool := shell.session.get_node_or_null(NodePath("%s%s" % [Well.NAME_PREFIX, POOL])) as Well
	assert_not_null(pool, "the pool is fitted")
	if pool == null:
		return
	body.global_position = pool.global_position + Vector2(0.0, 12.0)
	_clear(body)
	var words := HudText.load_default()
	assert_eq(InteractPrompt.head_text(pool, body, "E", words, "es"), "[E] Sacar agua de la piscina")
	assert_eq(InteractPrompt.head_text(pool, body, "E", words, "en"), "[E] Draw water from the pool")
	assert_eq(pool.hold_time_for(body), Well.HOLD_S, "a 1 s hold")
	# Room for three cups: every slot full but one that holds a cup already.
	body.inventory.add(POOL_WATER, 1)
	for index: int in body.inventory.slots.size():
		var slot := body.inventory.slots[index]
		if slot.item_id.is_empty():
			slot.item_id = &"rope"
			slot.count = 1
			slot.uses_left = 0
	for press: int in 4:
		assert_true(pool.enabled, "offered")
		pool.use(body)
	assert_eq(body.inventory.count_id(POOL_WATER), 4, "three more cups, the fourth press took nothing")
	assert_eq(pool.drawn, 3)
	assert_true(pool.bucket_up, "the pool is as it was")
	assert_false(pool.is_dry(), "and never runs dry")
	# A fire beside the pool, lit: the sticks over it say "Hervir:" for the cups.
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == &"rope":
			body.inventory.slots[index].clear()
	var fire := FIRE_SCENE.instantiate() as Fire
	shell.session.add_child(fire)
	fire.global_position = body.global_position + Vector2(10.0, 0.0)
	fire.light()
	var sticks: Asador = fire.roast
	sticks.set_physics_process(false)
	body.held_slot = _slot_of(body, POOL_WATER)
	assert_eq(InteractPrompt.head_text(sticks.interactable, body, "E", words, "es"), "[E] Hervir: Vaso de agua de piscina")
	sticks.interactable.interacted.emit(body)
	assert_eq(sticks.count, 3, "three cups go on the sticks, the most they hold")
	assert_eq(body.inventory.count_id(POOL_WATER), 1, "one stays in hand")
	sticks.advance(20.1)
	assert_true(sticks.cooked, "boiled in 20 s")
	body.held_slot = -1
	sticks.interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(BOILED), 3, "three cups of boiled water")
	# Safe to drink: thirst up and no sickness, whatever the dice.
	EffectApplier.roll = func() -> float: return 0.0
	body.meters.thirst = 40.0
	assert_true(shell.session.use_for(CoopSession.HOST_ID, _slot_of(body, BOILED), 0, 0), "drunk")
	assert_almost_eq(body.meters.thirst, 65.0, 0.001, "25 thirst")
	assert_false(body.meters.has_status(DataEnums.Status.POISON), "boiled water is safe")
	assert_eq(body.inventory.count_id(BOILED), 2)


func test_under_the_hotels_roof_the_hurricane_spares_the_lone_player() -> void:
	var shell: GameShell = await _at_the_hotel()
	assert_not_null(shell)
	if shell == null:
		return
	CICLON_SOLO._turn(shell, WARNING_S + 1.0)
	assert_true(HurricaneKeeper.of(shell.session).is_blowing(), "the hurricane is in")
	var body := shell.session.body(1)
	var roof: Vector2i = _under_the_roof(shell)
	assert_gte(roof.x, 0, "a roofed cell under the shell")
	if roof.x < 0:
		return
	body.global_position = IslandLayout.cell_center(roof)
	var from: Vector2 = body.global_position
	for i: int in 60:
		body.intent = MoveIntent.new()
		body.advance(FRAME_S)
	assert_almost_eq(body.global_position.distance_to(from), 0.0, 0.5, "no wind under the slab")
	var health: float = body.meters.health
	for i: int in 30:
		body.meters.tick(1.0, body._meter_context())
	assert_almost_eq(body.meters.health, health, 0.01, "no harm under the slab")
	assert_false(LightningKeeper.is_exposed(body), "not out in it")
	assert_false(LightningKeeper.can_strike(body), "no bolt can pick them")
	# Out in the open the storm is the storm.
	var open: Vector2i = CICLON_SOLO._open_scrub(shell)
	assert_gte(open.x, 0, "open scrub")
	body.global_position = IslandLayout.cell_center(open)
	assert_true(LightningKeeper.is_exposed(body), "exposed in the open")
