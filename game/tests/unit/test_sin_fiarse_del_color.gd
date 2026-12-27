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
	Letra.size = Letra.Size.NORMAL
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
	var shallows: Texture2D = tuning.ground_art[TERRAIN.SHALLOWS]
	assert_eq({brush: 1, trees: 1, cliff: 1, shallows: 1}.size(), 4, "a pattern each")
	for swum: DataEnums.Terrain in [TERRAIN.DEEP, TERRAIN.BRACKISH] as Array[DataEnums.Terrain]:
		assert_false(tuning.ground_art.has(swum), "where one stands up in the water is drawn, and nowhere else in it")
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


# The smallest clump of brush hides whoever crouches in it, so it is on the map however small a cell is drawn.
func test_every_clump_shows_a_stroke_of_its_pattern() -> void:
	for island: int in [1, 5]:
		var page := _page(island)
		var keeper: MapKeeper = page.keeper
		keeper.chart()
		page._look_at_land()
		assert_gt(page._clumps.size(), 3)
		var in_runs: int = 0
		for clump: Array in page._clumps:
			in_runs += clump.size()
		assert_eq(in_runs, page._ground.size(), "every run in one clump")
		for scale: int in [1, FingerMap.MARK_SCALE]:
			if scale > 1:
				page.tuning = page.tuning.duplicate() as MapTuning
				var ground: Dictionary[DataEnums.Terrain, Texture2D] = {}
				for terrain: DataEnums.Terrain in page.tuning.ground_art:
					ground[terrain] = FingerMenus.bigger(page.tuning.ground_art[terrain], scale)
				page.tuning.ground_art = ground
			for px: int in [1, 2, 3, 4, 6]:
				var bare: int = 0
				var dotted: Dictionary[Vector2i, bool] = {}
				page._dots_px = 0
				for dot: Dictionary in page.lone_dots(px):
					dotted[dot["cell"]] = true
				for clump: Array in page._clumps:
					var told: bool = false
					for run: Dictionary in clump:
						var pattern: Image = page.tuning.ground_art[run["terrain"]].get_image()
						for x: int in int(run["cells"]):
							var cell: Vector2i = (run["cell"] as Vector2i) + Vector2i(x, 0)
							told = told or dotted.has(cell)
							for at: int in px * px:
								var pixel: Vector2i = cell * px + Vector2i(at % px, at / px)
								told = told or pattern.get_pixel(pixel.x % pattern.get_width(), pixel.y % pattern.get_height()).a > 0.0
					bare += 0 if told else 1
				assert_eq(bare, 0, "island %d, %d px a cell, pattern x%d" % [island, px, scale])


func test_the_shapes_stand_where_the_page_put_them_and_are_whole_in_the_phones_list() -> void:
	var session := CrossingRig.make_session(self, 4)
	var page := _page(1)
	page.session = session
	page.keeper.session = session
	page.set_deferred(&"size", Vector2(580.0, 322.0))
	await wait_process_frames(3)
	for id: int in range(1, 5):
		session.body(id).look_slot = id - 1
		# Side by side: each is moved off the ones before it.
		session.body(id).position = Vector2(400.0 + 8.0 * id, 400.0)
	var boxes: Array[Rect2] = []
	for mark: Array in page.party_marks():
		boxes.append(page.mark_box(mark[0], mark[1]))
	assert_eq(boxes.size(), 4)
	for i: int in boxes.size():
		for j: int in i:
			assert_false(boxes[i].grow(1.0).intersects(boxes[j]), "%s and %s: a pixel between them" % [boxes[i], boxes[j]])
	page.mate_scale = FingerMap.MARK_SCALE
	for kind: StringName in page.mates():
		assert_true(Rect2(Vector2.ZERO, FingerMap.NAMED_BY).encloses(Rect2(Vector2.ZERO, page.art_of(kind).get_size())), "%s fits beside its name" % kind)


func test_the_row_of_a_landings_steps_keeps_its_pixel_from_a_window() -> void:
	var over: float = ceilf((PatrolHorizon.row_px(4) - PatrolHorizon.CHIP_SIZE.x) / 2.0)
	assert_gt(over, 0.0, "four steps are wider than the boat over them")
	var clock := Rect2(206.0, 4.0, 228.0, 26.0)
	for from: float in [210.0, 420.0]:
		var left: float = PatrolHorizon.slide(from, [clock] as Array[Rect2], over)
		var window := Rect2(left - over - PatrolHorizon.FRAME_PX, 3.0, PatrolHorizon.CHIP_SIZE.x + 2.0 * (over + PatrolHorizon.FRAME_PX), 10.0)
		assert_false(window.grow(PatrolHorizon.CLEAR_PX).intersects(clock), "%s" % window)


# The dark line round the chosen row is inside the list that scrolls, at its first row and at its last.
func test_the_ring_is_whole_in_every_list_that_scrolls() -> void:
	for path: String in ["res://scenes/shell/lo_visto_page.tscn", "res://scenes/shell/balsa_page.tscn", "res://scenes/shell/keys_screen.tscn"]:
		var pad := ((load(path) as PackedScene).instantiate()).find_child("Pad", true, false) as MarginContainer
		autofree(pad.owner)
		for side: StringName in [&"margin_top", &"margin_bottom"]:
			assert_gte(float(pad.get_theme_constant(side)), MenuLook.RING_PX, "%s %s" % [path.get_file(), side])
		if not path.contains("keys"):
			assert_gte(float(pad.get_theme_constant(&"margin_left")), MenuLook.RING_PX, path.get_file())
	var theme := load("res://scenes/ui/theme/game_theme.tres") as Theme
	var note := theme.get_stylebox(&"focus", &"NoteButton") as StyleBoxTexture
	assert_eq(note.texture, (theme.get_stylebox(&"focus", &"Button") as StyleBoxTexture).texture, "a note of the libreta has the ring too")


# ni-el-agua: a list brings the row into view and not its ring.
func test_solo_going_up_to_a_note_shows_its_ring_and_its_first_line() -> void:
	for letters: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE] as Array[Letra.Size]:
		Letra.size = letters
		var page := (load("res://scenes/shell/libreta_page.tscn") as PackedScene).instantiate() as LibretaPage
		add_child_autofree(page)
		var notes := Apuntes.new()
		for row: Apunte in notes.table.rows:
			notes.observe([row.creature_id] as Array[StringName], notes.table.watch_s)
		page.apuntes = notes
		var book := Libreta.open(5, 0)
		for stop: int in range(2, 6):
			book.write_arrival(stop, stop, {})
		page.show_state(book, 5, -1.0)
		await wait_process_frames(4)
		var first: Button = page.apunte_buttons()[0]
		page.scroll.scroll_vertical = 100000
		page.back_button.grab_focus()
		await wait_process_frames(2)
		assert_lt(first.get_global_rect().position.y, page.scroll.get_global_rect().position.y, "%d notes: the first is above what is in view" % page.apunte_buttons().size())
		first.grab_focus()
		await wait_process_frames(3)
		var ring: Rect2 = first.get_global_rect().grow_side(SIDE_TOP, MenuLook.RING_PX)
		assert_true(page.scroll.get_global_rect().grow(0.5).encloses(ring), "%s in %s" % [ring, page.scroll.get_global_rect()])
		if page.head_cover.visible:
			assert_false(page.head_cover.get_global_rect().intersects(first.get_global_rect()), "its first line is read")
		page.scroll.scroll_vertical = 100000
		await wait_process_frames(2)
		var enter := InputEventAction.new()
		enter.action = &"ui_accept"
		enter.pressed = true
		get_viewport().push_input(enter)
		await wait_process_frames(3)
		ring = first.get_global_rect().grow_side(SIDE_TOP, MenuLook.RING_PX)
		assert_true(page.scroll.get_global_rect().grow(0.5).encloses(ring), "and when Enter brings it back")
		# Left under what is in view: its last row is the dark line under the ring.
		var last: Button = page.apunte_buttons()[-1]
		last.grab_focus()
		await wait_process_frames(2)
		page.scroll.scroll_vertical = 0
		await wait_process_frames(2)
		assert_gt(last.get_global_rect().end.y, page.scroll.get_global_rect().end.y)
		get_viewport().push_input(enter)
		await wait_process_frames(3)
		assert_lte(last.get_global_rect().end.y, page.scroll.get_global_rect().end.y, "and from below, whole")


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
	for lit: Color in [HudStyle.CREAM, HudStyle.ORANGE] as Array[Color]:
		assert_gte(_contrast(lit, TideMark.PIP_OFF), CLEAR, "the tide's dots, too low to be hollow")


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
	# All the way round, in degrees: a little over due east or west it stands on the top edge and points to the side.
	for degree: int in 360:
		arrow.to_hud = func(_at: Vector2) -> Vector2: return SiteArrow.CENTRE + Vector2.from_angle(deg_to_rad(degree)) * 900.0
		arrow.tick()
		assert_true(SiteArrow.FRAME.encloses(arrow.arrow_rect()) and arrow.picture_rect().has_area(), "%d degrees: %s" % [degree, arrow.arrow_rect()])
	assert_eq(arrow.picture(), arrow.raft)
	arrow.sheltering = true
	arrow.shelter = Vector2.ZERO
	arrow.tick()
	assert_true(arrow.shown() and arrow.picture_rect().has_area())
	assert_eq(arrow.picture(), arrow.goal, "the way to a roof carries the flag of the goal's row")
	assert_not_null(arrow.goal)


# A solo player who sees things: the arrow that is not there says no more than the one that is.
func test_the_false_arrow_carries_what_the_real_one_would() -> void:
	var hud := HUD_SCENE.instantiate() as RunHud
	var session := CrossingRig.make_session(self, 1)
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	hud.set_process(false)
	var view: AparecidosView = hud.aparecidos
	var arrow: SiteArrow = hud.site_arrow
	assert_eq(view.arrow_source, arrow)
	var site := Node2D.new()
	site.name = "RaftSite"
	session.add_child(site)
	arrow.shelter = Vector2.ZERO
	for octant: int in SiteArrow.DIRECTIONS.size():
		var seen := Aparecidos.Phantom.new()
		seen.kind = Aparecidos.Kind.FALSE_ARROW
		seen.octant = octant
		view._shown = seen
		arrow.to_hud = func(_at: Vector2) -> Vector2: return SiteArrow.CENTRE + Vector2(SiteArrow.DIRECTIONS[octant]) * 1000.0
		for sheltering: bool in [false, true]:
			arrow.sheltering = sheltering
			arrow.avoid = func() -> Array[Rect2]: return []
			arrow.tick()
			assert_eq(view.arrow_picture_rect(), arrow.picture_rect(), "octant %d" % octant)
			var words: Rect2 = arrow.picture_rect()
			arrow.avoid = func() -> Array[Rect2]: return [words] as Array[Rect2]
			arrow.tick()
			assert_eq(arrow.picture_rect(), Rect2())
			assert_eq(view.arrow_picture_rect(), Rect2(), "octant %d, under somebody's words" % octant)


func test_one_friends_arrow_says_whose_it_is_when_the_rafts_has_no_picture() -> void:
	var session := CrossingRig.make_session(self, 2)
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, false)
	hud.set_process(false)
	var site := Node2D.new()
	site.name = "RaftSite"
	session.add_child(site)
	session.roster[2] = "Papo"
	site.global_position = session.body(1).global_position + Vector2(3000.0, 0.0)
	session.body(2).global_position = session.body(1).global_position + Vector2(-3000.0, 0.0)
	var arrow: SiteArrow = hud.site_arrow
	arrow.sheltering = false
	arrow.avoid = func() -> Array[Rect2]: return []
	arrow.tick()
	hud.teammate_pointers.tick(1.0)
	assert_true(arrow.picture_rect().has_area())
	assert_eq(hud.teammate_pointers.pointer_of(2).player_name, "", "the raft's picture tells one from the other")
	var place: Rect2 = arrow.picture_rect()
	arrow.avoid = func() -> Array[Rect2]: return [place] as Array[Rect2]
	arrow.tick()
	hud.teammate_pointers.tick(1.0)
	assert_true(arrow.shown() and not arrow.picture_rect().has_area())
	assert_ne(hud.teammate_pointers.pointer_of(2).player_name, "")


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
