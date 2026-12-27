extends GutTest
## sin-fiarse-del-color, with exactly 1 player, offline: nothing on the map, in the world or in the first windows is
## said by a colour alone. What the bag's pictures look like to each kind of sight is checked where they are drawn
## (tools/art/test_sights.py).

const MAP: PackedScene = preload("res://scenes/shell/map_page.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const TERRAIN := DataEnums.Terrain
## Two shades this far apart are told by whoever sees no colour at all (WCAG's step for what is not text).
const CLEAR: float = 3.0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


static func _light(color: Color) -> float:
	var linear: Color = color.srgb_to_linear()
	return linear.r * 0.2126 + linear.g * 0.7152 + linear.b * 0.0722


static func _contrast(one: Color, other: Color) -> float:
	var lights: Array[float] = [_light(one), _light(other)]
	return (maxf(lights[0], lights[1]) + 0.05) / (minf(lights[0], lights[1]) + 0.05)


func _page(island: int) -> MapPage:
	var keeper := MapKeeper.new()
	add_child_autofree(keeper)
	var made: Dictionary = IslandSource.resolve(Journey.offers(island, 5)[0], island, 5)
	var data := made["layout"] as IslandLayoutData
	keeper.use(IslandLayout.build(data), data)
	var page := MAP.instantiate() as MapPage
	page.keeper = keeper
	add_child_autofree(page)
	return page


func test_the_map_has_a_pattern_on_every_ground_that_matters() -> void:
	var tuning := MapTuning.standard()
	var brush: Texture2D = tuning.ground_art[TERRAIN.SCRUB]
	var trees: Texture2D = tuning.ground_art[TERRAIN.HAMMOCK]
	var cliff: Texture2D = tuning.ground_art[TERRAIN.CLIFF]
	assert_eq(tuning.ground_art[TERRAIN.CASUARINA], trees)
	assert_eq({brush: 1, trees: 1, cliff: 1}.size(), 3, "a pattern each")
	var page := _page(2)
	for terrain: DataEnums.Terrain in tuning.ground_art:
		for known: MapKeeper.Known in [MapKeeper.Known.SEEN, MapKeeper.Known.CHARTED]:
			var ground: Color = HudStyle.CREAM.blend(page._ink(terrain, known))
			var stroke: Color = ground.blend(page.stroke_on(terrain, known))
			assert_gte(_contrast(ground, stroke), CLEAR, "%s, %s: told by how light it is" % [TERRAIN.keys()[terrain], MapKeeper.Known.keys()[known]])


func test_the_pattern_lies_on_its_ground_and_nowhere_else() -> void:
	var page := _page(2)
	var keeper: MapKeeper = page.keeper
	keeper.see(keeper.layout.raft_site, 7.0)
	keeper.chart()
	await wait_process_frames(3)
	var laid: Dictionary[Vector2i, Dictionary] = {}
	for run: Dictionary in page._ground:
		for x: int in run["cells"]:
			var cell: Vector2i = (run["cell"] as Vector2i) + Vector2i(x, 0)
			assert_false(laid.has(cell), "%s once" % cell)
			laid[cell] = run
	var wrong: int = 0
	for y: int in keeper.layout.size.y:
		for x: int in keeper.layout.size.x:
			var cell := Vector2i(x, y)
			var terrain: DataEnums.Terrain = keeper.layout.terrain.terrain_at(cell)
			var known: MapKeeper.Known = keeper.known_at(cell)
			var wanted: bool = known != MapKeeper.Known.UNSEEN and page.tuning.ground_art.has(terrain)
			if laid.has(cell) != wanted or (wanted and (laid[cell]["terrain"] != terrain or laid[cell]["known"] != known)):
				wrong += 1
	assert_eq(wrong, 0)
	assert_gt(laid.size(), 20, "there is brush on this island")
	assert_lt(page._ground.size(), laid.size(), "drawn in runs, not a cell at a time")


func test_each_place_in_the_party_has_a_shape_on_the_map() -> void:
	var shapes: Dictionary[PackedByteArray, bool] = {}
	var tuning := MapTuning.standard()
	assert_eq(tuning.mate_art.size(), 4)
	for slot: int in 4:
		var filled: Image = MapPage._filled(tuning.mate_art[slot], TeammateBlock.chip_color(slot), 1).get_image()
		var shape := PackedByteArray()
		for y: int in 11:
			for x: int in 11:
				var inside: bool = x < filled.get_width() and y < filled.get_height()
				shape.append(1 if inside and filled.get_pixel(x, y).is_equal_approx(TeammateBlock.chip_color(slot)) else 0)
		shapes[shape] = true
		assert_gt(shape.count(1), 30, "place %d: enough of the colour of their clothes" % slot)
		var large: Texture2D = MapPage._filled(tuning.mate_art[slot], TeammateBlock.chip_color(slot), 2)
		assert_eq(large.get_size(), Vector2(filled.get_size() * 2), "twice as large on a phone")
	assert_eq(shapes.size(), 4)


func test_empty_and_full_are_not_one_shape_in_two_colours() -> void:
	for lit: bool in [true, false]:
		assert_eq(CrossingHazards.bow_inks(lit)[0] == CrossingHazards.bow_inks(lit)[1], lit, "the bow: whole while somebody watches, hollow while nobody does")
		assert_eq(PatrolHorizon.pip_inks(lit)[0] == PatrolHorizon.pip_inks(lit)[1], lit, "a step of the landing")
	assert_gte(_contrast(CrossingHazards.bow_inks(false)[0], CrossingHazards.bow_inks(false)[1]), CLEAR)
	assert_gte(_contrast(PatrolHorizon.pip_inks(false)[0], PatrolHorizon.pip_inks(false)[1]), CLEAR)


func test_the_porchs_light_has_a_second_ring_once_somebody_was_seen() -> void:
	var post := ComitePost.new()
	add_child_autofree(post)
	assert_eq(post.rings().size(), 1)
	post.alarmed = true
	assert_eq(post.rings().size(), 2)
	assert_eq(post.rings()[0], 1.0, "the edge of the light is where it was")


func test_the_part_of_health_that_is_going_is_hollow() -> void:
	var bar := (load("res://scenes/ui/meter_bar.tscn") as PackedScene).instantiate() as MeterBar
	add_child_autofree(bar)
	bar.show_owed(30.0)
	assert_true(bar._owed_part.visible)
	assert_eq(bar._owed_part.position.y, 1.0)
	assert_eq(bar._owed_part.size.y, MeterBar.FILL_SIZE.y - 2.0, "the fill's own rows run on over it and under it")


# A solo player, offline, with the raft's site off the screen.
func test_the_rafts_arrow_carries_the_raft() -> void:
	var hud := HUD_SCENE.instantiate() as RunHud
	var session := CrossingRig.make_session(self, 1)
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	hud.set_process(false)
	var site := Node2D.new()
	site.name = "RaftSite"
	session.add_child(site)
	var arrow: SiteArrow = hud.site_arrow
	arrow.sheltering = false
	assert_not_null(arrow.raft)
	arrow.avoid = func() -> Array[Rect2]: return []
	for way: Vector2i in SiteArrow.DIRECTIONS:
		arrow.to_hud = func(_at: Vector2) -> Vector2: return SiteArrow.CENTRE + Vector2(way) * 900.0
		arrow.tick()
		assert_true(arrow.shown())
		var mark: Rect2 = arrow.picture_rect()
		assert_eq(mark.size, SiteArrow.PICTURE_SIZE, "%s" % way)
		assert_true(SiteArrow.FRAME.encloses(arrow.arrow_rect()), "%s: inside the edge the arrows keep to" % way)
		assert_true(arrow.arrow_rect().encloses(mark), "%s: what keeps off the arrow keeps off its picture" % way)
		var alone := SiteArrow.place(SiteArrow.CENTRE + Vector2(way) * 900.0)
		assert_false(mark.intersects(alone), "%s: beside it" % way)
		# Something stands where the picture goes: the arrow says where all the same.
		arrow.avoid = func() -> Array[Rect2]: return [mark] as Array[Rect2]
		arrow.tick()
		assert_true(arrow.shown() and not arrow.picture_rect().has_area(), "%s: the arrow without it" % way)
		arrow.avoid = func() -> Array[Rect2]: return []
	arrow.sheltering = true
	arrow.shelter = Vector2.ZERO
	arrow.tick()
	assert_true(arrow.shown())
	assert_false(arrow.picture_rect().has_area(), "the way to a roof has no raft beside it")


func test_with_no_blinking_a_fallen_friends_arrow_stays_large() -> void:
	for calm: bool in [true, false]:
		HurtCues.reduce_flashes = calm
		var session := CrossingRig.make_session(self, 3)
		var hud := HUD_SCENE.instantiate() as RunHud
		add_child_autofree(hud)
		hud.bind(session, 1, false)
		hud.set_process(false)
		var pointers: TeammatePointers = hud.teammate_pointers
		pointers.avoid = func() -> Array[Rect2]: return []
		for peer_id: int in [2, 3]:
			session.body(peer_id).global_position = session.body(1).global_position + Vector2(3000.0, 1500.0 * (peer_id - 2))
		session.body(2).meters.downed = true
		for second: int in 20:
			pointers.tick(1.0)
		assert_eq(pointers.pointer_of(2).emphasised, calm)
		assert_eq(pointers.pointer_of(2).rect.size, SiteArrow.ARROW_SIZE * (2.0 if calm else 1.0))
		assert_false(pointers.pointer_of(2).rect.intersects(pointers.pointer_of(2).name_rect), "their name is beside all of it")
		assert_false(pointers.pointer_of(3).emphasised, "whoever is on their feet is as ever")
	HurtCues.reduce_flashes = false
