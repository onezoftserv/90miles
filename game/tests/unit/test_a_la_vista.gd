extends GutTest
## a-la-vista with exactly 1 player, offline, through the game shell (art-pass "Raft site and raft", "Nobody is
## lost behind a building", "Island signs have looks"; crossing "The raft astern"): the raft a boat tows is drawn
## whole and clear of the boat, whichever boat it is; what says it is a page under a stone or a scratched plank is
## drawn as one, low enough to hide nothing; words written on a boat, a door or a bus stop are read from it, with
## no board before it; and nothing is put on the ground the hotel hides.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const HOTEL_SHELL: Texture2D = preload("res://assets/art/structures/hotel_shell.png")
const COPY_ID: StringName = &"test_sandbar_a_la_vista"
const WRECK: StringName = &"wreck_repair"
const HOTEL: StringName = &"hotel"
const HOTEL_POI: StringName = &"hotel_a_medio_hacer"
const TILE: int = IslandLayout.TILE

var settings_path: String = UserTmp.path("test_a_la_vista_settings.cfg")
var rig: PeopleRig = null


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The lone player at sea in the mended launch, a raft of `integrity` left on the beach.
func _towing(integrity: float) -> Crossing:
	NetManager.start_solo()
	WeatherManager.stop()
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = [&"raft", WRECK] as Array[StringName]
	GameState.content._cache["islands/%s" % COPY_ID] = copy
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.travel_to(String(COPY_ID), 1, "", {1: {"health": 100.0, "energy": 100.0}}, integrity)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	var body: PlayerBody = shell.session.body(1)
	body.player_input.enabled = false
	var routes := shell.session.get_node("Routes") as IslandRoutes
	routes.share_care(WRECK, true, 7, false)
	var wreck := routes.sightings.get(WRECK) as RouteSighting
	body.global_position = wreck.global_position
	routes.discover_check()
	wreck.use(body)
	return shell.crossings[0] as Crossing if not shell.crossings.is_empty() else null


func test_solo_the_raft_in_tow_is_whole_behind_every_boat() -> void:
	var crossing: Crossing = await _towing(90.0)
	assert_not_null(crossing, "gone in the launch")
	if crossing == null:
		return
	crossing.plan = CrossingPlan.create(60.0)
	var look := crossing.get_node(^"Tow") as CrossingTowLook
	var frames: SpriteFrames = StructureArtData.standard().raft
	var own: RouteData = crossing.route
	var boats: int = 0
	for id: StringName in GameState.content.list_ids(&"routes"):
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		if not route.tows_raft:
			continue
		boats += 1
		crossing.route = route
		look._process(0.1)
		assert_true(look.visible, "%s tows it" % id)
		var boat: Rect2 = CrossingRide.drawn_rect(crossing, 0)
		var raft: Rect2 = look.raft_rect()
		assert_eq(raft.size, DeckArt.hull(frames, CrossingTowLook.DECK).size, "%s: as big as it is on the beach" % id)
		assert_almost_eq(raft.position.y - boat.end.y, CrossingTowLook.ROPE_PX, 1.0, "%s: a rope's length behind the stern" % id)
		var line: float = (look.hull.material as ShaderMaterial).get_shader_parameter(&"water_line_y")
		var sunk: float = raft.end.y - (look.position.y + look.hull.position.y + line)
		assert_between(sunk, -1.0, 6.0, "%s: the sea comes up to its foot and not to its deck" % id)
	crossing.route = own
	assert_gt(boats, 4, "every boat was looked at")


func test_solo_what_lies_on_the_ground_is_drawn_lying() -> void:
	rig = PeopleRig.new(self, "test_a_la_vista")
	rig.before()
	var shell := rig.shell()
	var art := StructureArtData.standard()
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	var left := LibretaKeeper.of(shell.session).left_note()
	assert_not_null(left, "the last run's note is on the first beach")
	assert_eq(left.look, &"papel", "a page under a stone, as it says")
	await rig.go_to(shell, 5)
	var hint := NpcKeeper.of(shell.session).consignas.hint()
	assert_not_null(hint, "the slogans' note lies on island 5")
	assert_eq(hint.look, &"papel", "and so is this one")
	var locks: DominoKeeper = NpcKeeper.of(shell.session).locks
	for index: int in [2, 3, 4, 5, 6]:
		if locks.clue() == null:
			await rig.go_to(shell, index)
	assert_not_null(locks.clue(), "an island with a padlocked box")
	assert_eq(locks.clue().look, &"tabla", "the clue is scratched on a plank")
	for look: StringName in [&"papel", &"tabla"]:
		var picture: Texture2D = art.sign_texture(look)
		assert_ne(picture, art.still_for(StructureArt.KIND_SIGN), "%s has a picture of its own" % look)
		assert_lt(float(picture.get_height()), SeeThrough.LOW_PX, "%s is too low to hide anything" % look)
		assert_gte(picture.get_height(), 12, "%s is big enough to be seen" % look)
	rig.after()


func test_only_the_places_with_words_of_their_own_carry_them() -> void:
	var art := DecorArtData.standard()
	var words: Dictionary[String, bool] = {}
	var places: PackedStringArray = PackedStringArray()
	for id: StringName in GameState.content.list_ids(ParajeDresser.CATALOG_TYPE):
		var paraje := GameState.content.get_entry(ParajeDresser.CATALOG_TYPE, id) as ParajeData
		var look: DecorLook = art.look_for(paraje.landmark_id, -1)
		if look == null or not look.carries_words:
			continue
		places.append(id)
		assert_false(paraje.sign_es.is_empty(), "%s has words" % id)
		words[paraje.sign_es] = true
		for line: String in paraje.more_signs_es:
			words[line] = true
	assert_eq(places.size(), 11, "the places whose words are on the thing itself: %s" % places)
	var on_things: int = 0
	for seed_value: int in range(1, 13):
		for built: IslandLayout in [IslandLayout.build(_dressed(&"sandbar", 1, seed_value)), IslandLayout.build(_dressed(&"coast_cay", 2, seed_value)), IslandLayout.build(ReefSamples.dressed(seed_value).layout)]:
			for entry: Dictionary in built.signs:
				var line: String = (entry["sign"] as IslandSignData).text_es
				assert_eq(art.words_on(built, entry) != DecorArtData.NOWHERE, words.has(line), "seed %d: only its own words are on it: %s" % [seed_value, line])
				on_things += 1 if words.has(line) else 0
	assert_gt(on_things, 10, "met often")


# Handmade island `id` as run `seed_value` dresses it.
func _dressed(id: StringName, index: int, seed_value: int) -> IslandLayoutData:
	return IslandSource.resolve(id, index, seed_value)["layout"] as IslandLayoutData


func test_solo_what_is_written_on_a_thing_is_read_from_it() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var read: int = 0
	for index: int in [3, 4]:
		shell.travel.call(&"_relocate", &"reef_traps", index)
		assert_true(await wait_until(func() -> bool: return shell.travel.island != null and shell.travel.island.built != null and String(shell.travel.island.layout.id) == "reef_traps_%d" % index, 8.0), "reef %d" % index)
		await wait_process_frames(2)
		var built: IslandLayout = shell.travel.island.built
		var body: PlayerBody = shell.session.body(1)
		var reached: Dictionary[Vector2i, int] = built.walk_distances_from(CreatureNav.cell_of(body.global_position))
		for number: int in built.signs.size():
			var thing: Vector2i = DecorArtData.standard().words_on(built, built.signs[number])
			var board := shell.session.get_node(NodePath(SandbarIsland.SIGN_NAME % number)) as IslandSign
			assert_eq(board.on_thing, thing != DecorArtData.NOWHERE)
			if not board.on_thing:
				continue
			read += 1
			var look: String = board.line_es.left(24)
			assert_eq(board.global_position, IslandLayout.cell_center(thing), "%s: read where it stands" % look)
			assert_eq((board.find_children("*", "StructureLook", false, false)[0] as StructureLook).frame(), StructureArt.NO_FRAME, "%s: no board before it" % look)
			assert_false(board.is_in_group(SeeThrough.PLAIN_SIGHT), "%s does not open for its own words" % look)
			assert_true(built.taken_cells().has(built.signs[number]["cell"]), "%s: what was laid round it stays" % look)
			var near: bool = false
			for cell: Vector2i in reached:
				near = near or IslandLayout.cell_center(cell).distance_to(board.global_position) <= InteractionPicker.REACH_PX
			assert_true(near, "%s: the lone player gets within reach" % look)
	assert_gt(read, 1, "places with words of their own were met")


func test_nothing_is_put_behind_the_hotel() -> void:
	var chain := GameState.content.get_entry(&"chains", &"storm_family") as ChainData
	var hotel: ChainVariantData = chain.variant(HOTEL)
	var table := ConsignaTable.standard()
	var half: int = floori(HOTEL_SHELL.get_width() / 2.0 / TILE)
	var rows: int = floori(float(HOTEL_SHELL.get_height()) / TILE) - 1
	for seed_value: int in [7, 31, 34]:
		var built: IslandLayout = IslandGenerator.generate(seed_value, 5, chain, null, Callable(), hotel).built
		var anchor: Vector2i = built.poi_cells[HOTEL_POI]
		# The wall stands on the porch's north edge, the row before the anchor's.
		var hidden: Array[Vector2i] = NpcPlacement.hidden_cells(built)
		var behind := Rect2i(anchor.x - half, anchor.y - 1 - rows, half * 2 + 1, rows)
		for cell: Vector2i in [behind.position, behind.end - Vector2i.ONE, Vector2i(anchor.x, behind.position.y)]:
			assert_true(hidden.has(cell) or built.shelter_cells.has(cell), "seed %d: %s is behind the hotel's picture" % [seed_value, cell])
		var free: Array[Vector2i] = NpcPlacement.free_cells(built)
		assert_gt(free.size(), 400, "seed %d: with room all over the key" % seed_value)
		var spots: Dictionary = ConsignaKeeper.spots(built, table, hash(Vector2i(seed_value, 5)))
		assert_eq((spots["cells"] as Array[Vector2i]).size(), table.per_island, "seed %d: every slogan stands" % seed_value)
		for cell: Vector2i in spots["cells"]:
			assert_false(behind.has_point(cell), "seed %d: no slogan behind it (%s)" % [seed_value, cell])
