extends GutTest
## la-chalupa (island-generation "The patrol dinghy"; escape-routes "Steal the guard's dinghy";
## guardacostas-stealth "A boat whose dinghy was stolen"; content-data "The patrol dinghy's data";
## art-pass "The patrol logbook page's icon"). Its data, words and page; its fit read by the island's own
## family; one stay in two on dice of its own, never at run seed 0 or before island 2; furnished whatever
## the run flag; the compass point of its line. Then, with exactly 1 player, offline, on the real
## sandbar with its patrol boat (the keeper made by hand there, the squad landed and its soldiers held by
## hand): not left alone while a soldier is within 10 tiles of it; left alone, the route granted beside
## the dinghy, already found, and the line from the player's place; nothing while nobody is on the
## island; nothing in a run that stole one; once a stay; the squad heading back takes it away; a soldier
## within 4 tiles guards it (its hold and a start request alike); four seats, none left for a grown
## companion when four ride; the theft (the flag, the page, the raft site left, the boat told); a full bag
## gets no page; a captive rider goes free; the boat without its dinghy (drawn nowhere, aboard with no
## row, no second landing). The capture scene's lines are in test_la_chalupa_solo.gd, the co-op cases in
## test_la_chalupa_net.gd.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PIECE: StringName = &"patrol_dinghy"
const ROUTE: StringName = &"chalupa"
const FLAG: StringName = &"set_piece:patrol_dinghy:robada"
const PAGE: StringName = &"bitacora_guardia"
const F := DataEnums.ChainFamily
const ROLL_SEEDS: int = 2000
const RUN_SEED: int = 7
const TILE: float = 16.0
## Two in the afternoon, by day (DayClock: 06:00 at 0 s, 30 s an hour).
const DAY_S: float = 240.0
const LINES: Array[StringName] = [&"chalupa_sola_n", &"chalupa_sola_s", &"chalupa_sola_e", &"chalupa_sola_w", &"chalupa_vuelve"]
const CONTRACTIONS: Array[String] = ["pa'", "'tá", "'toy", "na'", "to'", "'taba"]

var catalog: ContentCatalog
var piece: SetPieceData
var tuning: ChalupaTuning
var route: RouteData
var words: HudText = HudText.load_default()
var settings_path: String = UserTmp.path("test_la_chalupa_settings.cfg")
var shell: GameShell
var session: CoopSession
var me: PlayerBody
var spawner: CreatureSpawner
var boat: Creature
var brain: PatrolRoute
var routes: IslandRoutes


func before_all() -> void:
	catalog = GameState.content


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DAY_S)
	piece = catalog.get_entry(&"set_pieces", PIECE) as SetPieceData
	tuning = ChalupaTuning.standard()
	route = catalog.get_entry(&"routes", ROUTE) as RouteData


func after_each() -> void:
	SetPieceSites.hold_off()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the sandbar at 14:00 with its creatures (one patrol boat, held still), the lone
# player's input and frames off, the weather's rolls off.
func _on_the_sandbar() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DAY_S)
	await wait_physics_frames(3)
	me.set_physics_process(false)
	spawner = session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	boat = spawner.creatures(&"patrol_boat")[0]
	brain = boat.brain as PatrolRoute
	boat.set_physics_process(false)
	routes = session.get_node("Routes") as IslandRoutes


# The patrol dinghy's keeper made by hand on the shell's sandbar as island 2, its frames off (the test
# steps it).
func _keeper() -> Chalupa:
	var keeper := Chalupa.new()
	keeper.name = Chalupa.NAME
	session.add_child(keeper)
	keeper.setup(session, 2)
	keeper.set_physics_process(false)
	return keeper


# The boat docks for smoke on the player's spot and beaches its dinghy: its squad ashore and searching,
# every soldier held still (no frames of its own) and, with `far`, sent to the land cell farthest from
# the landing.
func _squad_ashore(far: bool = true) -> void:
	brain._raise(&"smoke", me.global_position, null)
	brain._beach()
	for soldier: Creature in brain.soldiers:
		soldier.set_physics_process(false)
	if far:
		_soldiers_at(_far_land_px())


func _soldiers_at(at_px: Vector2) -> void:
	for soldier: Creature in brain.soldiers:
		soldier.position = at_px


# The centre of the land cell of the island farthest from the dinghy's landing.
func _far_land_px() -> Vector2:
	var landing: Vector2i = brain.landing_cell()
	var best := Vector2i(-1, -1)
	var best_d: float = -1.0
	var size: Vector2i = shell.island.built.size
	for y: int in size.y:
		for x: int in size.x:
			var cell := Vector2i(x, y)
			if TerrainQuery.is_water(session.terrain.terrain_at(cell)):
				continue
			var d: float = Vector2(cell - landing).length()
			if d > best_d:
				best_d = d
				best = cell
	return IslandLayout.cell_center(best)


func _sighting() -> RouteSighting:
	return routes.sightings.get(ROUTE) as RouteSighting


# The lone player on the dinghy's landing cell, beside its carrier.
func _at_the_dinghy() -> void:
	me.global_position = IslandLayout.cell_center(brain.landing_cell())


# --- data ----------------------------------------------------------------------------------------

func test_the_pieces_data_loads() -> void:
	assert_not_null(piece, "the set piece is content")
	if piece == null:
		return
	assert_eq(piece.chain_families, [F.SANDBAR, F.COAST, F.MANGROVE, F.REEF, F.ROCK] as Array[DataEnums.ChainFamily])
	assert_true(piece.chain_ids.is_empty(), "no chain ids")
	assert_true(piece.distance_bands.is_empty(), "no bands")
	assert_eq(piece.min_island, 2)
	assert_almost_eq(piece.chance, 0.5, 0.0001)
	assert_true(piece.once_per_run, "once a run")
	assert_eq(piece.placement, DataEnums.Placement.POINT)
	assert_eq(piece.context, DataEnums.SceneContext.ISLAND)
	assert_true(piece.spawns.is_empty() and piece.contents.is_empty() and piece.choices.is_empty(), "nothing it brings or lays, no choices")
	assert_eq(piece.animo_aura_id, &"")
	for text: String in [piece.name_es, piece.name_en, piece.description_es, piece.description_en]:
		assert_false(text.strip_edges().is_empty(), "named and described in both languages")


func test_the_tuning_and_its_route() -> void:
	assert_eq(tuning.piece_id, PIECE)
	assert_eq(tuning.route_id, ROUTE)
	assert_eq(tuning.flag, FLAG)
	assert_eq(tuning.alone_tiles, 10.0)
	assert_same(Chalupa.piece_of(tuning), piece, "the tuning names the piece")
	assert_eq(SetPieceSites.flag_of(PIECE, &"robada"), FLAG, "a set piece's flag")
	assert_not_null(route, "the route is content")
	if route == null:
		return
	assert_eq(route.starter_kind, RouteData.StarterKind.SIGHTING)
	assert_true(route.requirements.is_empty(), "no requirement")
	assert_eq(route.capacity_mode, RouteData.CapacityMode.FIXED)
	assert_eq(route.capacity, 4)
	assert_eq(route.board_radius_for([] as Array[StringName]), 5, "boarding within 5 tiles")
	assert_false(route.seen_at_launch, "the boat is watching its squad")
	assert_eq(route.vessel, DataEnums.Vessel.BOAT)
	assert_eq(route.vessel_integrity, 120)
	assert_false(route.vessel_kept_on_arrival, "nothing beached on arrival")
	assert_eq(route.duration_s, Vector2(75.0, 90.0))
	assert_almost_eq(route.shark_multiplier, 0.75, 0.0001)
	assert_almost_eq(route.success_chance, 1.0, 0.0001, "it always takes them")
	assert_true(route.carrier_leaves, "its carrier's going is the host's and every peer's")
	assert_eq(route.guard_radius_tiles, 4.0)
	assert_false(route.needs_care(), "nothing to mend")
	var kinds: Array[int] = []
	var refs: Array[StringName] = []
	for effect: EffectData in route.on_start_effects:
		kinds.append(effect.kind)
		refs.append(effect.ref_id)
	assert_eq(kinds, [EffectData.Kind.SET_FLAG, EffectData.Kind.GIVE_ITEM] as Array[int], "the flag, then the page")
	assert_eq(refs, [FLAG, PAGE] as Array[StringName])
	for text: String in [route.name_es, route.name_en, route.description_es, route.description_en]:
		assert_false(text.strip_edges().is_empty())
	assert_eq(ContentValidator.validate(catalog), PackedStringArray(), "the content validates")


func test_four_aboard_leave_no_seat_for_a_grown_companion() -> void:
	# escape-routes "Four aboard": four seats; a companion who takes one boards only with room left, and
	# Yunior (who takes none) with anyone.
	var dayana := catalog.get_entry(&"npcs", &"dayana") as NpcData
	var yunior := catalog.get_entry(&"npcs", &"yunior") as NpcData
	assert_eq(dayana.companion.seats, 1)
	assert_true(CompanionKeeper.may_ride(dayana.companion, route, 3), "three aboard: room for one more")
	assert_false(CompanionKeeper.may_ride(dayana.companion, route, 4), "four aboard: no seat left")
	assert_eq(yunior.companion.seats, 0)
	assert_true(CompanionKeeper.may_ride(yunior.companion, route, 4), "the boy rides on a lap")


func test_other_routes_neither_leave_nor_are_guarded() -> void:
	for id: StringName in catalog.list_ids(&"routes"):
		if id == ROUTE:
			continue
		var other := catalog.get_entry(&"routes", id) as RouteData
		assert_false(other.carrier_leaves, "%s: not marked as leaving by this field" % id)
		assert_eq(other.guard_radius_tiles, 0.0, "%s: no guard radius" % id)


func test_the_logbook_page() -> void:
	var page := catalog.get_entry(&"items", PAGE) as TextData
	assert_not_null(page, "a found text")
	if page == null:
		return
	assert_eq(page.presentation, TextData.Presentation.LOGBOOK)
	assert_eq(page.pick_mode, TextData.PickMode.NEXT_UNREAD, "one entry a read, in order")
	assert_eq(page.generation, TextData.Generation.HANDWRITTEN)
	assert_eq(page.entries.size(), 4)
	assert_eq(page.morale_on_first_read, 10, "+10 Ánimo on the first read, as every found text")
	assert_almost_eq(page.weight, 0.1, 0.0001)
	assert_eq(page.spawn_weight, 0.0, "laid by no island")
	assert_eq(page.uses.size(), 1)
	assert_eq(page.uses[0].action, ItemUseData.UseAction.READ)
	assert_false(page.uses[0].spends_use, "read again and again")
	assert_eq(page.sprite.resource_path, "res://assets/art/items/%s.png" % PAGE, "its own icon")
	for entry: TextEntryData in page.entries:
		for text: String in [entry.heading_es, entry.heading_en, entry.body_es, entry.body_en]:
			assert_false(text.strip_edges().is_empty(), "%s in both languages" % entry.id)
		for contraction: String in CONTRACTIONS:
			assert_false(entry.body_es.contains(contraction), "%s is a formal log: %s" % [entry.id, entry.body_es])
	for text: String in [page.name_es, page.name_en, page.description_es, page.description_en]:
		assert_false(text.strip_edges().is_empty())


func test_its_words() -> void:
	for key: StringName in LINES:
		assert_false(words.line(key, "es").strip_edges().is_empty(), "%s in Spanish" % key)
		assert_false(words.line(key, "en").strip_edges().is_empty(), "%s in English" % key)
	assert_string_contains(words.line(&"chalupa_sola_n", "es"), "norte")
	assert_string_contains(words.line(&"chalupa_sola_s", "es"), "sur")
	assert_string_contains(words.line(&"chalupa_sola_e", "es"), "este")
	assert_string_contains(words.line(&"chalupa_sola_w", "es"), "oeste")
	assert_string_contains(words.line(&"chalupa_sola_w", "en"), "west")
	assert_eq(words.flag_line(FLAG, "es"), "Se llevaron la chalupa de la guardia. Rodríguez no se va a olvidar de esto.")
	assert_false(words.flag_line(FLAG, "en").is_empty())
	var prompt := StringName("route_%s" % ROUTE)
	assert_eq(words.prompt_verbs.get(prompt, PackedStringArray()), PackedStringArray(["Robar", "Steal"]))
	assert_eq(words.prompt_labels.get(prompt, PackedStringArray()), PackedStringArray(["la chalupa de la guardia", "the guard's dinghy"]))
	var art := SightingArt.standard()
	assert_true(art.drawn_elsewhere.has(ROUTE), "the squad's dinghy is its look")
	assert_eq(art.animation_for_route(route, RouteSighting.Stage.RIDE), SightingArt.NO_ANIMATION, "its carrier draws nothing")
	var other := catalog.get_entry(&"routes", &"bote_remos") as RouteData
	assert_ne(art.animation_for_route(other, RouteSighting.Stage.RIDE), SightingArt.NO_ANIMATION, "another boat still draws")


# --- where and how often -------------------------------------------------------------------------

func test_it_fits_by_the_islands_own_family() -> void:
	for family: DataEnums.ChainFamily in [F.SANDBAR, F.COAST, F.MANGROVE, F.REEF, F.ROCK]:
		assert_true(SetPieceSites.fits_family(piece, family), "fits family %d" % family)
	for family: DataEnums.ChainFamily in [F.LIGHTHOUSE, F.STORM, F.SHIPWRECK, F.FINAL]:
		assert_false(SetPieceSites.fits_family(piece, family), "not family %d: no squad lands there" % family)


func test_one_stay_in_two_never_at_seed_0_nor_on_island_1() -> void:
	SetPieceSites.unpin_all()
	var held: int = 0
	for run_seed: int in range(1, ROLL_SEEDS + 1):
		if Chalupa.stands(piece, F.COAST, run_seed, 2):
			held += 1
		assert_false(SetPieceSites.rolled(piece, run_seed, 1), "never on island 1 (seed %d)" % run_seed)
	var share: float = float(held) / float(ROLL_SEEDS)
	assert_between(share, 0.46, 0.54, "about one stay in two (%.3f)" % share)
	assert_false(Chalupa.stands(piece, F.COAST, 0, 2), "never at run seed 0")
	assert_false(Chalupa.stands(piece, F.STORM, 1, 5), "never on the storm key")


func test_it_is_furnished_where_it_stands_whatever_the_flag() -> void:
	await _on_the_sandbar()
	SetPieceSites.pin(PIECE, false)
	assert_null(Chalupa.furnish(session, F.COAST, 2), "its roll does not hold")
	SetPieceSites.pin(PIECE, true)
	assert_null(Chalupa.furnish(session, F.LIGHTHOUSE, 4), "not on the lighthouse")
	session.run_record.set_flag(FLAG)
	var keeper := Chalupa.furnish(session, F.COAST, 2)
	assert_not_null(keeper, "it stands on the coast cay, the flag or not: the host reads it at the moment")
	if keeper == null:
		return
	assert_same(Chalupa.of(session), keeper, "a session child by its name")
	assert_eq(keeper.journey_index, 2)
	assert_false(keeper.was_left())
	keeper.free()


func test_the_compass_point_of_its_line() -> void:
	assert_eq(Chalupa.alone_line(Vector2(5.0, -30.0) * TILE), &"chalupa_sola_n", "30 north, 5 east: north")
	assert_eq(Chalupa.alone_line(Vector2(-3.0, 20.0) * TILE), &"chalupa_sola_s")
	assert_eq(Chalupa.alone_line(Vector2(40.0, 10.0) * TILE), &"chalupa_sola_e")
	assert_eq(Chalupa.alone_line(Vector2(-40.0, -39.0) * TILE), &"chalupa_sola_w")
	assert_eq(Chalupa.alone_line(Vector2(10.0, 10.0) * TILE), &"chalupa_sola_e", "a tie reads east or west")


# --- the dinghy left alone, with 1 player on the real sandbar --------------------------------------

func test_solo_not_left_alone_while_a_soldier_is_near_it() -> void:
	await _on_the_sandbar()
	var keeper := _keeper()
	_squad_ashore(false)
	assert_eq(boat.squad_state, PatrolRoute.Squad.ASHORE, "the squad ashore")
	assert_false(brain.soldiers.is_empty(), "with its soldiers")
	keeper.step(0.1)
	assert_false(keeper.was_left(), "the soldiers stepping off it: not alone")
	assert_false(routes.is_discovered(ROUTE), "no route")
	_soldiers_at(IslandLayout.cell_center(brain.landing_cell()) + Vector2(9.5, 0.0) * TILE)
	keeper.step(0.1)
	assert_false(keeper.was_left(), "9.5 tiles off: still near")
	_soldiers_at(_far_land_px())
	keeper.step(0.1)
	assert_true(keeper.was_left(), "every soldier more than 10 tiles off: left alone")


func test_solo_left_alone_the_route_is_granted_beside_it_and_the_player_reads_where() -> void:
	await _on_the_sandbar()
	var keeper := _keeper()
	_squad_ashore()
	var landing: Vector2i = brain.landing_cell()
	keeper.step(0.1)
	assert_true(keeper.was_left())
	assert_eq(keeper.dinghy_px, IslandLayout.cell_center(landing), "where the dinghy lies")
	assert_same(keeper.boat, boat)
	assert_true(keeper.done, "once a stay")
	assert_true(routes.is_discovered(ROUTE), "offered and already found")
	var sighting := _sighting()
	assert_not_null(sighting, "its carrier")
	if sighting == null:
		return
	var cell := CreatureNav.cell_of(sighting.global_position)
	assert_true(TerrainQuery.is_water(session.terrain.terrain_at(cell)), "on the shore water")
	assert_lte(Vector2(cell - landing).length(), 3.0, "beside the beached dinghy")
	assert_true(routes.leaves_with_riders(ROUTE), "it leaves with its riders")
	assert_eq(keeper.said, [Chalupa.alone_line(keeper.dinghy_px - me.position)] as Array[StringName], "the player reads where it lies")
	assert_eq(shell.hud.note_label.shown_text(), words.line(keeper.said[0], "es"), "on their note label")
	assert_eq(keeper.sent_count, 0, "solo: nothing sent")
	var look := sighting.get_node(^"Look") as RouteSightingLook
	look.step()
	assert_false(look.visible, "the carrier draws nothing of its own")
	var squad_look := boat.get_node(^"SquadLook") as SquadLook
	squad_look.step(0.1)
	assert_true(squad_look.dinghy_visible, "the squad's dinghy is drawn on its landing")
	assert_eq(squad_look.dinghy_px, IslandLayout.cell_center(landing))
	_at_the_dinghy()
	assert_eq(" ".join(InteractPrompt.head_parts(sighting, me, "E", words, "es")), "[E] Robar la chalupa de la guardia")
	assert_eq(" ".join(InteractPrompt.head_parts(sighting, me, "E", words, "en")), "[E] Steal the guard's dinghy")
	assert_eq(sighting.hold_time_for(me), 1.0, "a 1 s hold")


func test_solo_nothing_while_nobody_is_on_the_island() -> void:
	await _on_the_sandbar()
	var keeper := _keeper()
	_squad_ashore()
	me.left_island = true
	keeper.step(0.1)
	assert_false(keeper.was_left(), "the party gone: nothing offered")
	assert_false(keeper.done)
	me.left_island = false
	keeper.step(0.1)
	assert_true(keeper.was_left(), "offered once somebody is back on the island")


func test_solo_a_run_that_stole_one_never_meets_it_again() -> void:
	await _on_the_sandbar()
	var keeper := _keeper()
	session.run_record.set_flag(FLAG)
	_squad_ashore()
	keeper.step(0.1)
	assert_true(keeper.done, "its moment came")
	assert_false(keeper.was_left(), "nothing offered")
	assert_false(routes.is_discovered(ROUTE), "no route")
	assert_true(keeper.said.is_empty(), "no line")


func test_solo_the_squad_heading_back_takes_it_away_once_a_stay() -> void:
	await _on_the_sandbar()
	var keeper := _keeper()
	_squad_ashore()
	keeper.step(0.1)
	assert_true(keeper.was_left())
	brain._leaving = true
	keeper.step(0.1)
	assert_true(keeper.back, "the squad heads back for it")
	var sighting := _sighting()
	assert_true(sighting.gone, "its carrier is gone")
	assert_false(sighting.shown())
	assert_eq(keeper.said.back(), Chalupa.BACK_LINE, "the player reads it")
	_at_the_dinghy()
	assert_false(session.start_route_for(CoopSession.HOST_ID, ROUTE), "nobody can take it now")
	assert_false(session.has_left(CoopSession.HOST_ID))
	# The squad aboard, a new landing: nothing more this stay.
	brain._squad_gone()
	keeper.step(0.1)
	assert_eq(keeper.said.count(Chalupa.BACK_LINE), 1, "once")
	_squad_ashore()
	keeper.step(0.1)
	assert_eq(keeper.said.size(), 2, "no second offer this stay")


func test_solo_a_soldier_within_4_tiles_guards_it() -> void:
	await _on_the_sandbar()
	var keeper := _keeper()
	_squad_ashore()
	keeper.step(0.1)
	var sighting := _sighting()
	assert_not_null(sighting)
	if sighting == null:
		return
	sighting._refresh()
	assert_false(sighting.guarded())
	assert_true(sighting.enabled, "usable with every soldier away")
	var one: Creature = brain.soldiers[0]
	one.position = sighting.global_position + Vector2(3.5, 0.0) * TILE
	sighting._refresh()
	assert_true(sighting.guarded(), "a soldier 3.5 tiles off")
	assert_false(sighting.enabled, "not usable: a hold under way stops")
	_at_the_dinghy()
	sighting.use(me)
	assert_false(session.has_left(CoopSession.HOST_ID), "a use does nothing")
	assert_false(routes.carrier_ready(route), "the host's start check reads the guard too")
	assert_false(session.start_route_for(CoopSession.HOST_ID, ROUTE), "so a start request does nothing either")
	assert_false(session.has_left(CoopSession.HOST_ID))
	one.position = sighting.global_position + Vector2(4.5, 0.0) * TILE
	sighting._refresh()
	assert_false(sighting.guarded())
	assert_true(sighting.enabled, "usable again once every soldier is more than 4 tiles off")
	assert_true(routes.carrier_ready(route))
	keeper.step(0.1)
	assert_false(keeper.back, "a soldier walking by is not the squad heading back")


func test_solo_the_theft() -> void:
	await _on_the_sandbar()
	var keeper := _keeper()
	_squad_ashore()
	keeper.step(0.1)
	var site := session.get_node_or_null("RaftSite")
	assert_not_null(site, "the sandbar's raft site, unfinished")
	var sighting := _sighting()
	_at_the_dinghy()
	sighting.use(me)
	assert_true(session.has_left(CoopSession.HOST_ID), "gone in the guard's dinghy")
	assert_eq(routes.route_left_by(CoopSession.HOST_ID), ROUTE)
	assert_true(session.run_record.has_flag(FLAG), "the run flag")
	assert_eq(me.inventory.count_id(PAGE), 1, "the patrol's logbook page")
	assert_true(keeper.stolen, "the keeper heard it")
	assert_true(sighting.gone, "its carrier left with its rider")
	assert_true(boat.dinghy_stolen, "the boat is told")
	assert_true(brain.squad_leaving(), "its squad heads back")
	assert_true(is_instance_valid(site) and not site.is_queued_for_deletion(), "the raft site stays on the island")
	assert_null(session.get_node_or_null("Raft"), "no raft goes with them")
	assert_eq(shell.crossings.size(), 1, "a crossing")
	if not shell.crossings.is_empty():
		var crossing := shell.crossings[0] as Crossing
		assert_eq(crossing.route.id, ROUTE)
		assert_eq(crossing.integrity.value, 120.0, "a boat of integrity 120")
	assert_eq(shell.hud.note_label.shown_text(), words.flag_line(FLAG, "es"), "the flag's line")


func test_solo_a_full_bag_gets_no_page() -> void:
	await _on_the_sandbar()
	var keeper := _keeper()
	_squad_ashore()
	keeper.step(0.1)
	var full := me.inventory.tuning.duplicate() as CraftingTuning
	full.weight_limit = me.inventory.weight()
	me.inventory.tuning = full
	assert_ne(me.inventory.room_for(PAGE), Inventory.Room.ROOM_OK, "no room for the page")
	_at_the_dinghy()
	_sighting().use(me)
	assert_true(session.has_left(CoopSession.HOST_ID), "they leave in it")
	assert_eq(me.inventory.count_id(PAGE), 0, "and get no page")
	assert_true(session.run_record.has_flag(FLAG), "the flag all the same")


func test_solo_a_captive_rider_goes_free() -> void:
	await _on_the_sandbar()
	var keeper := _keeper()
	_squad_ashore()
	keeper.step(0.1)
	# The rule as the theft runs it: a rider who was a captive is freed as the dinghy leaves.
	CaptureRules.capture(me, brain.soldiers[0], brain._patrol)
	assert_true(me.captive)
	keeper._on_route_started(ROUTE, [CoopSession.HOST_ID] as Array[int])
	assert_false(me.captive, "freed")
	assert_true(keeper.stolen)
	assert_true(boat.dinghy_stolen)


func test_solo_the_boat_without_its_dinghy() -> void:
	await _on_the_sandbar()
	var keeper := _keeper()
	_squad_ashore()
	keeper.step(0.1)
	var look := boat.get_node(^"SquadLook") as SquadLook
	_at_the_dinghy()
	_sighting().use(me)
	assert_true(boat.dinghy_stolen)
	look.step(0.1)
	assert_false(look.dinghy_visible, "drawn nowhere once stolen")
	assert_eq(boat.squad_state, PatrolRoute.Squad.ASHORE, "the soldiers still ashore")
	assert_false(brain._lands_squad(&"smoke", me.global_position), "no second landing")
	# The soldiers back at the beach: aboard with no row.
	for soldier: Creature in brain.soldiers:
		soldier.queue_free()
	boat.advance(0.1)
	assert_eq(boat.squad_state, PatrolRoute.Squad.NONE, "aboard with no row")
	assert_eq(brain.state, PatrolRoute.State.LAP, "the boat resumes its lap")
	assert_false(brain._lands_squad(&"smoke", me.global_position), "still no landing this stay")
	brain._raise(&"smoke", IslandLayout.cell_center(shell.island.built.raft_site), null)
	assert_false(brain.squad_ashore(), "smoke brings no squad")


func test_solo_without_the_theft_the_squad_rows_out() -> void:
	await _on_the_sandbar()
	_squad_ashore()
	brain._leaving = true
	for soldier: Creature in brain.soldiers:
		soldier.queue_free()
	boat.advance(0.1)
	assert_eq(boat.squad_state, PatrolRoute.Squad.ROWING_OUT, "the dinghy rows out as ever")
	assert_false(boat.dinghy_stolen)
