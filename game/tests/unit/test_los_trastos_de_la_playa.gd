extends GutTest
## los-trastos-de-la-playa (art-pass "Things at a person's size"): what people use, leave and read on the
## beach is drawn at its size beside a person of 16x28, stands where the old drawing stood, and moves no
## rule: with exactly 1 player, offline, a camp's things keep their feet, their reach and their state.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const REEF_INDEX: int = 4
const PERSON: Vector2i = Vector2i(16, 28)
const TILE: float = 16.0
const LOW_S: float = 100.0
const HIGH_S: float = 10.0
const ROOT: String = "res://assets/art/structures/%s.png"
## Every sign a layout can name, and the plain board.
const SIGNS: Array[StringName] = [&"", &"radio", &"sticks", &"slogan", &"muro_vigilancia", &"muro_avanzada", &"muro_plan", &"pintada", &"boya", &"pilote"]

var data: StructureArtData = StructureArtData.standard()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# What is drawn of a texture, clear pixels left out.
func _drawn(texture: Texture2D) -> Vector2i:
	return texture.get_image().get_used_rect().size


func _has(image: Image, color: Color) -> bool:
	for y: int in image.get_height():
		for x: int in image.get_width():
			if image.get_pixel(x, y).is_equal_approx(color):
				return true
	return false


func _still(sheet: String) -> Vector2i:
	return ArtChecks.read_png(ROOT % sheet).get_used_rect().size


func test_things_are_at_their_size_beside_a_person() -> void:
	assert_gte(_drawn(data.still_for(StructureArt.KIND_WORKBENCH)).x, 2 * PERSON.x, "a bench is as wide as two people")
	assert_lte(_drawn(data.still_for(StructureArt.KIND_WORKBENCH)).y, PERSON.y, "and nobody hides behind it")
	var chest: Vector2i = _drawn(PropLook.frame_of(Chest.ART, &"closed"))
	assert_lte(chest.y, PERSON.y * 0.6, "a chest is low")
	assert_gt(chest.x, PERSON.x, "and wider than a person")
	assert_gt(_drawn(PropLook.frame_of(Chest.ART, &"open")).y, chest.y, "its lid stands up")
	assert_gt(_still("refri").y, PERSON.y, "a fridge is over a person's shoulder")
	assert_gt(_drawn(data.tide_mark).y, PERSON.y, "the tide's staff is over a person")
	assert_gt(_still("hamaca_dura").y, 2 * PERSON.y, "the hammock hangs between trees")
	assert_gt(_drawn(PropLook.frame_of(Tendedero.ART, &"rack")).x, 2 * PERSON.x, "four fish hang on a rack")
	assert_lte(_drawn(PropLook.frame_of(Caldero.ART, &"empty")).y, PERSON.y / 2.0, "a pot is a pot, up to a knee")


func test_every_sign_is_wide_enough_to_read_as_one() -> void:
	for look: StringName in SIGNS:
		var texture: Texture2D = data.sign_texture(look)
		assert_not_null(texture, look)
		if texture == null:
			continue
		if not look.is_empty():
			assert_ne(texture, data.sign_texture(&""), "%s has a picture of its own" % look)
		var size: Vector2i = _drawn(texture)
		assert_gt(size.x, PERSON.x, "%s: wider than a person" % look)
		assert_gt(size.y, PERSON.y * 0.6, "%s: not lost in the sand" % look)


## Ten slogans, ten walls: a player alone tells them apart, and matches the found note's marks, before reading.
func test_every_slogan_has_a_wall_of_its_own() -> void:
	var seen: Array[Texture2D] = [data.sign_texture(&""), data.sign_texture(&"slogan")]
	for slogan: ConsignaData in ConsignaTable.standard().slogans:
		var wall: Texture2D = data.sign_texture(slogan.look)
		assert_false(seen.has(wall), "%s: a wall of its own" % slogan.id)
		seen.append(wall)
		var image: Image = wall.get_image()
		var charcoal: int = 0
		for y: int in range(18, 26):
			for x: int in range(3, 27):
				charcoal += int(image.get_pixel(x, y).is_equal_approx(Color("222034")))
		assert_between(charcoal, 14, 50, "%s: its mark is drawn under the word" % slogan.id)


func test_a_pit_and_an_emptied_cache_are_two_dark_holes_flat_on_the_sand() -> void:
	NetManager.start_solo()
	var pit: Image = PropLook.frame_of(Hueco.ART, Hueco.LOOK_OPEN).get_image()
	var cache: Image = PropLook.frame_of(BuriedCache.ART, &"dug").get_image()
	var dark: Color = Color("222034")
	var wide: Dictionary[Image, int] = {}
	for hole: Image in [pit, cache] as Array[Image]:
		var row: int = 0
		for y: int in hole.get_height():
			var run: int = 0
			for x: int in hole.get_width():
				run += int(hole.get_pixel(x, y).is_equal_approx(dark))
			row = maxi(row, run)
		wide[hole] = row
	assert_gte(wide[pit], PERSON.x + 4, "a person lies low in the pit")
	assert_between(wide[cache], 10, wide[pit] - 6, "the cache's hole is a small one")
	assert_false(_has(pit, Color("d95763")), "no rag by the pit")
	assert_true(_has(cache, Color("d95763")), "the rag lies by the emptied cache")


func test_a_robbed_trap_shows_the_sand_through_it() -> void:
	var torn: Dictionary[StringName, int] = {}
	for look: StringName in [&"empty", &"baited", &"full", &"full_2", &"robbed"]:
		var image: Image = PropLook.frame_of(Nasa.ART, look).get_image()
		# Clear pixels in the middle row of the trap, between its first and its last drawn one.
		var row: int = image.get_used_rect().get_center().y
		var drawn: Array[int] = []
		for x: int in image.get_width():
			if image.get_pixel(x, row).a > 0.0:
				drawn.append(x)
		torn[look] = drawn[-1] - drawn[0] + 1 - drawn.size()
	assert_gte(torn[&"robbed"], 5, "torn right through")
	for look: StringName in [&"empty", &"baited", &"full", &"full_2"]:
		assert_eq(torn[look], 0, "%s is whole" % look)


func test_what_must_be_read_is_dark_red_on_white() -> void:
	assert_gte(ArtChecks.contrast_ratio(Color("ac3232"), Color.WHITE), 3.0)
	for look: StringName in [&"boya", &"pintada"]:
		var image: Image = data.sign_texture(look).get_image()
		assert_true(_has(image, Color("ac3232")) and _has(image, Color.WHITE), "%s is painted so" % look)


func test_the_flowers_adrift_are_cut_ones_not_the_shores_tuft() -> void:
	var table := load("res://resources/sea_sights.tres") as SeaSightTable
	for sight: SeaSightData in table.sights:
		assert_true(Rect2(Vector2.ZERO, sight.texture.get_size()).encloses(sight.region), "%s: its cut-out is inside its picture" % sight.id)
		if sight.id == &"flores":
			assert_ne(sight.texture.resource_path, ROOT % "rite_flowers", "a picture of their own")
			assert_gt(sight.region.size.x, 2.0 * sight.region.size.y - 1.0, "lying flat")


func test_a_wider_picture_still_stands_on_its_feet() -> void:
	# Each class says how far under its position its picture's last row is, and that row is drawn.
	var stands: Dictionary[String, Texture2D] = {
		"chest": PropLook.frame_of(Chest.ART, &"closed"), "trap": PropLook.frame_of(Nasa.ART, &"empty"),
		"rack": PropLook.frame_of(Tendedero.ART, &"rack"), "pot": PropLook.frame_of(Caldero.ART, &"empty"),
		"still": PropLook.frame_of(SolarStill.ART, &"empty"), "domino": PropLook.frame_of(DominoBox.ART, &"locked"),
		"bench": data.still_for(StructureArt.KIND_WORKBENCH), "stake": data.still_for(StructureArt.KIND_STAKE),
	}
	for thing: String in stands:
		var image: Image = stands[thing].get_image()
		assert_gte(image.get_used_rect().end.y, image.get_height() - 1, "%s: nothing clear under its feet" % thing)
		var middle: float = image.get_used_rect().get_center().x
		assert_almost_eq(middle, image.get_width() / 2.0, 2.0, "%s: centred on its place" % thing)


func test_the_solo_camp_stands_where_it_was_built_and_keeps_its_state() -> void:
	NetManager.start_solo()
	assert_false(NetManager.is_online(), "one player, offline: no host, no port, no second peer")
	var bench := Workbench.new()
	bench.position = Vector2(40.0, 56.0)
	add_child_autofree(bench)
	var sign_node := IslandSign.new()
	sign_node.look = &"slogan"
	sign_node.position = Vector2(120.0, 56.0)
	add_child_autofree(sign_node)
	for thing: Node2D in [bench, sign_node] as Array[Node2D]:
		var look := thing.get_node(NodePath(StructureLook.NODE_NAME)) as StructureLook
		look.step()
		var size: Vector2 = look.still.texture.get_size()
		assert_true(look.still.visible)
		assert_eq(look.still.global_position + look.still.offset, thing.position - Vector2(floorf(size.x / 2.0), size.y), "bottom-centre on its feet")
	assert_eq(bench.position, Vector2(40.0, 56.0), "drawing moves nothing")


func test_a_solo_player_stands_in_front_of_and_behind_the_tide_staff() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var built: IslandLayout = _reef()
	assert_not_null(built, "a reef with a place for the staff")
	if built == null:
		return
	session.terrain = built.terrain
	var keeper := TideKeeper.new()
	session.add_child(keeper)
	keeper.setup(session, built, 7)
	assert_ne(keeper.mark, TideBand.NO_CELL)
	assert_not_null(keeper.mark_view)
	if keeper.mark_view == null:
		return
	assert_eq(keeper.mark_view.position, IslandLayout.cell_center(keeper.mark), "on the mark's cell")
	assert_true(keeper.y_sort_enabled, "it is sorted by its feet, like a person")
	assert_eq(DrawOrder.absolute_z(keeper.mark_view), 0, "among the people, not under them")
	session.climate.time_of_day_s = LOW_S
	keeper.step()
	var low: float = keeper.mark_level()
	session.climate.time_of_day_s = HIGH_S
	keeper.step()
	assert_gt(keeper.mark_level(), low, "the water climbs its face with the tide")
	assert_lte(TideKeeper.MARK_FACE.end.y, data.tide_mark.get_size().y, "the face is inside the picture")


func test_a_solo_board_is_drawn_round_its_rider_with_its_wake_at_its_ends() -> void:
	NetManager.start_solo()
	FixtureRoutes.put_in()
	var crossing := CrossingRig.make(self, &"test_board", 1, 0.0, 90.0)
	await wait_process_frames(2)
	var deck: Rect2 = crossing.deck_rect_of(1)
	assert_eq(deck.size, Vector2(TILE, 2.0 * TILE), "the board a rider stands on is as big as before")
	var one: Dictionary = CrossingArt.wakes(crossing)[0]
	assert_eq((one["bow"] as Rect2).end.y, deck.position.y - CrossingArt.BOARD_REACH_PX, "the ripple at the drawn nose")
	assert_gt((one["stern"] as Rect2).position.y, deck.end.y, "the V behind the drawn tail")
	FixtureRoutes.take_out()


# The first sample reef with a rock for the tide's staff.
func _reef() -> IslandLayout:
	for run_seed: int in range(1, 13):
		var built: IslandLayout = IslandLayout.build(IslandGenerator.generate(run_seed, REEF_INDEX, ReefSamples.chain()).layout)
		var chamber: Array[Vector2i] = TideBand.chamber(built, TideTuning.standard(), 7)
		if TideBand.mark_cell(built, chamber) != TideBand.NO_CELL:
			return built
	return null
