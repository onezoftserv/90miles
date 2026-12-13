extends GutTest
## el-mapa (ui-shell "The map page", "What the map remembers", "The charts chart the island", "What
## the map marks", "Nothing secret on the map"): the island map's memory and its page on island 3 of
## the reef for run seed 1, as a run builds it, with exactly 1 player, offline. The keeper is stepped
## by hand. The menu and the map key through the real shell are in test_el_mapa_solo.gd; a host and
## a client in test_el_mapa_net.gd.

const PAGE_SCENE: PackedScene = preload("res://scenes/shell/map_page.tscn")
const CAY_PATH: String = "res://resources/islands/cayo_sin_norte.tres"
const CHARTS: StringName = &"charts"
const SECRET_PIECES: Array[StringName] = [&"brujula_rota", &"mapa_sin_norte"]
const KINDS: Array[StringName] = [&"raft", &"bench", &"shelter", &"water", &"pool", &"palm", &"sign"]
const WORDS: Array[StringName] = [&"title", &"seen", &"charted", &"at_sea", &"no_island"]
const P := DataEnums.DayPhase
const K := MapKeeper.Known

var settings_path: String = UserTmp.path("test_el_mapa_settings.cfg")
var tuning: MapTuning = MapTuning.standard()
var reef: FoodReef
var keeper: MapKeeper
var _phase_before: DataEnums.DayPhase = DataEnums.DayPhase.DAY


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()


func after_each() -> void:
	if reef.session != null and is_instance_valid(reef.session):
		reef.session.climate.phase = _phase_before
		reef.session.locale = CoopSession.DEFAULT_LOCALE
	keeper = null
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


# Lands on the reef; the run HUD has made the session's map, which the tests step by hand from a
# blank memory of the reef.
func _land() -> void:
	await reef.land(self, settings_path)
	_phase_before = reef.session.climate.phase
	keeper = reef.session.get_node_or_null(NodePath(MapKeeper.NODE_NAME)) as MapKeeper
	assert_not_null(keeper, "the run HUD made the session's map")
	keeper.set_process(false)
	keeper.use(reef.built(), _data())


func _data() -> IslandLayoutData:
	return reef.shell.travel.island.layout


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


# The island's middle cell: 10 tiles round it lie inside the island on every side.
func _middle() -> Vector2i:
	var middle: Vector2i = reef.built().size / 2
	assert_true(middle.x > 11 and middle.y > 11, "the reef is big enough: %s" % reef.built().size)
	return middle


# One look of the map in `phase`.
func _look(phase: DataEnums.DayPhase = P.DAY) -> void:
	reef.session.climate.phase = phase
	keeper.step()


# The cells within `tiles` of a cell, as the map counts them.
func _disk(tiles: float) -> int:
	var reach: int = ceili(tiles)
	var total: int = 0
	for dy: int in range(-reach, reach + 1):
		for dx: int in range(-reach, reach + 1):
			if float(dx * dx + dy * dy) <= tiles * tiles:
				total += 1
	return total


func _count(marks: Array[Dictionary], kind: StringName) -> int:
	var total: int = 0
	for mark: Dictionary in marks:
		if mark["kind"] == kind:
			total += 1
	return total


func _listed(marks: Array[Dictionary], kind: StringName, cell: Vector2i) -> bool:
	for mark: Dictionary in marks:
		if mark["kind"] == kind and mark["cell"] == cell:
			return true
	return false


func _page() -> MapPage:
	var page := PAGE_SCENE.instantiate() as MapPage
	add_child_autofree(page)
	return page


func test_the_data() -> void:
	assert_eq(tuning.seen_tiles(P.DAY), 10.0, "ten tiles round the player by day")
	assert_eq(tuning.seen_tiles(P.DAWN), 6.0, "six at dawn")
	assert_eq(tuning.seen_tiles(P.DUSK), 6.0, "and at dusk")
	assert_eq(tuning.seen_tiles(P.NIGHT), 3.0, "three at night")
	assert_eq(tuning.scan_s, 0.25, "four looks a second")
	assert_eq(tuning.charted_alpha, 0.45, "a charted cell is drawn lighter than a seen one")
	var palette: Dictionary = ArtChecks.palette_from_image(ArtChecks.read_png(ArtTuning.standard().master_palette.resource_path))
	for terrain: int in DataEnums.Terrain.values():
		var named: String = DataEnums.Terrain.keys()[terrain]
		assert_true(tuning.terrain_inks.has(terrain), "%s has an ink" % named)
		assert_true(palette.has(ArtChecks.rgb_key(tuning.terrain_inks.get(terrain, Color.MAGENTA))), "%s's ink is from the master palette" % named)
	for kind: StringName in MapPage.LEGEND:
		assert_true(palette.has(ArtChecks.rgb_key(tuning.mark_inks.get(kind, Color.MAGENTA))), "the %s mark's ink is from the master palette" % kind)
		assert_gt(tuning.mark_px.get(kind, 0), 0, "the %s mark has a size" % kind)
		assert_ne(tuning.word(kind, "es"), "", "the %s mark is named" % kind)
		assert_ne(tuning.word(kind, "en"), "", "and in English")
	for key: StringName in WORDS:
		assert_ne(tuning.word(key, "es"), "", "%s in Spanish" % key)
		assert_ne(tuning.word(key, "en"), "", "%s in English" % key)
	assert_eq(tuning.word(&"title", "es"), "Mapa")
	assert_eq(tuning.word(&"title", "en"), "Map")
	assert_gt(tuning.mark_px[&"you"], tuning.mark_px[&"palm"], "the player's mark stands out")
	assert_true(_item(CHARTS).capabilities.has(DataEnums.Capability.REVEAL_LAYOUT), "the charts reveal the layout")
	for piece: StringName in SECRET_PIECES:
		assert_false(_item(piece).capabilities.has(DataEnums.Capability.REVEAL_LAYOUT), "%s is no chart" % piece)
	assert_true(InputMap.has_action(PauseMenu.MAP_ACTION), "the map key")
	var keys: Array[Key] = []
	for event: InputEvent in InputMap.action_get_events(PauseMenu.MAP_ACTION):
		if event is InputEventKey:
			keys.append((event as InputEventKey).physical_keycode)
	assert_eq(keys, [KEY_M] as Array[Key], "is M")


func test_the_map_fills_in_round_the_player_by_day_dusk_and_night() -> void:
	await _land()
	var middle: Vector2i = _middle()
	reef.stand_on(middle)
	for case: Array in [[P.NIGHT, 3], [P.DAWN, 6], [P.DUSK, 6], [P.DAY, 10]]:
		var tiles: int = case[1]
		keeper.use(reef.built(), _data())
		assert_eq(keeper.count_known(K.CHARTED), 0, "a blank map")
		_look(case[0])
		var named: String = P.keys()[case[0]]
		assert_eq(keeper.count_known(), _disk(tiles), "%s: every cell within %d tiles" % [named, tiles])
		assert_eq(keeper.known_at(middle), K.SEEN)
		assert_eq(keeper.known_at(middle + Vector2i(0, tiles)), K.SEEN, "%s: %d tiles away is seen" % [named, tiles])
		assert_eq(keeper.known_at(middle + Vector2i(0, tiles + 1)), K.UNSEEN, "%s: %d tiles away is not" % [named, tiles + 1])
		assert_eq(keeper.count_known(K.CHARTED), keeper.count_known(), "nothing charted without the charts")
	assert_false(keeper.charted)


func test_walking_fills_it_in_and_the_map_keeps_what_was_seen() -> void:
	await _land()
	var middle: Vector2i = _middle()
	var start: Vector2i = middle - Vector2i(10, 0)
	var path: Array[Vector2i] = []
	for step: int in 21:
		path.append(start + Vector2i(step, 0))
	for cell: Vector2i in path:
		reef.stand_on(cell)
		_look()
	var size: Vector2i = reef.built().size
	var missed: Array[Vector2i] = []
	var beyond: Array[Vector2i] = []
	for y: int in size.y:
		for x: int in size.x:
			var cell := Vector2i(x, y)
			var near: float = INF
			for on_path: Vector2i in path:
				near = minf(near, Vector2(cell - on_path).length())
			if near <= 10.0 and keeper.known_at(cell) != K.SEEN:
				missed.append(cell)
			elif near > 10.0 and keeper.known_at(cell) != K.UNSEEN:
				beyond.append(cell)
	assert_eq(missed, [] as Array[Vector2i], "every cell within 10 tiles of the 20-tile walk is seen")
	assert_eq(beyond, [] as Array[Vector2i], "and no cell beyond every look")
	assert_eq(keeper.known_at(middle + Vector2i(0, 15)), K.UNSEEN, "15 tiles off the path is not")
	# The map keeps it: back at the start, at night, nothing is forgotten.
	var seen: int = keeper.count_known()
	reef.stand_on(start)
	_look(P.NIGHT)
	assert_eq(keeper.count_known(), seen, "what was seen stays for the stay")


func test_the_charts_chart_the_whole_island_and_charted_stays() -> void:
	await _land()
	var middle: Vector2i = _middle()
	reef.stand_on(middle)
	reef.body.inventory.add(CHARTS, 1)
	assert_true(MapKeeper.carries_charts(reef.body), "carried, not even in hand")
	_look()
	var cells: int = reef.built().size.x * reef.built().size.y
	assert_true(keeper.charted, "the charts drew it")
	assert_eq(keeper.count_known(K.CHARTED), cells, "every cell of the reef is known")
	assert_eq(keeper.count_known(), _disk(10.0), "only the cells round the player are seen")
	assert_eq(keeper.known_at(middle), K.SEEN)
	assert_eq(keeper.known_at(Vector2i.ZERO), K.CHARTED, "a far corner is charted")
	var marks: Array[Dictionary] = keeper.landmarks()
	assert_eq(_count(marks, &"palm"), reef.built().palms.size(), "the palms of the whole reef are marked")
	assert_eq(_count(marks, &"raft"), 1, "and the raft's site")
	# Out of the bag, the island stays charted for the stay.
	for slot: InventorySlot in reef.body.inventory.slots:
		slot.clear()
	assert_false(MapKeeper.carries_charts(reef.body))
	var corner := Vector2i(3, 3)
	reef.stand_on(corner)
	_look()
	assert_true(keeper.charted, "still charted")
	assert_eq(keeper.count_known(K.CHARTED), cells)
	assert_eq(keeper.known_at(corner), K.SEEN, "walking there sees it")
	assert_eq(keeper.known_at(Vector2i(reef.built().size.x - 1, 0)), K.CHARTED)


func test_a_new_island_starts_a_blank_map() -> void:
	await _land()
	var cay := load(CAY_PATH) as IslandLayoutData
	# The map of another island, half seen, as a crossing leaves it.
	keeper.use(IslandLayout.build(cay), cay, false)
	keeper.see(Vector2i(4, 4), 10.0)
	assert_gt(keeper.count_known(), 0)
	var middle: Vector2i = _middle()
	reef.stand_on(middle)
	_look()
	assert_eq(keeper.layout, reef.built(), "the map follows the island the player stands on")
	assert_eq(keeper.layout_data, _data())
	assert_eq(keeper.count_known(K.CHARTED), _disk(10.0), "blank but for the first look round the player")
	assert_false(keeper.charted)


func test_only_what_the_map_knows_is_marked() -> void:
	await _land()
	var built: IslandLayout = reef.built()
	assert_true(keeper.landmarks().is_empty(), "a blank map marks nothing")
	assert_gt(built.palms.size(), 1, "the reef has palms")
	var landing: Vector2i = built.landing_cells()[0]
	reef.stand_on(landing)
	_look()
	var marks: Array[Dictionary] = keeper.landmarks()
	var far_palms: int = 0
	for palm: Vector2i in built.palms:
		var near: bool = Vector2(palm - landing).length() <= 10.0
		assert_eq(_listed(marks, &"palm", palm), near, "the palm at %s is marked only if seen" % palm)
		far_palms += 0 if near else 1
	assert_gt(far_palms, 0, "the far end's palms are not marked")
	assert_eq(_listed(marks, &"raft", built.raft_site), Vector2(built.raft_site - landing).length() <= 10.0, "the raft's site only if seen")
	for mark: Dictionary in marks:
		assert_eq(keeper.known_at(mark["cell"]), K.SEEN, "%s at %s is where the map knows" % [mark["kind"], mark["cell"]])
	# With the whole reef known, every landmark is marked, and nothing else.
	reef.body.inventory.add(CHARTS, 1)
	_look()
	marks = keeper.landmarks()
	var expected: int = (1 if built.raft_site.x >= 0 else 0) + (1 if built.workbench.x >= 0 else 0)
	expected += built.shelter_cells.size() + built.hut_cells.size() + built.drink_spots.size() + built.tide_pools.size() + built.palms.size() + built.signs.size()
	assert_eq(marks.size(), expected, "the raft's site, the bench, shelters and huts, water, pools, palms and signs, nothing more")
	for mark: Dictionary in marks:
		assert_has(KINDS, mark["kind"], "never a pick-up, a hiding spot, a route's start or a creature")
	# A pick-up's cell is marked only when a landmark stands there too.
	var landmark_cells: Array[Vector2i] = [built.raft_site, built.workbench]
	for cells: Array[Vector2i] in [built.shelter_cells, built.hut_cells, built.drink_spots, built.tide_pools, built.palms]:
		landmark_cells.append_array(cells)
	for entry: Dictionary in built.signs:
		landmark_cells.append(entry.get("cell", Vector2i(-1, -1)) as Vector2i)
	var marked_cells: Array[Vector2i] = []
	for mark: Dictionary in marks:
		marked_cells.append(mark["cell"])
	var lying: int = 0
	for node: Node in reef.session.pickups.get_children():
		var item := node as WorldItem
		if item == null or item.is_queued_for_deletion():
			continue
		var cell := Vector2i((item.position / float(IslandLayout.TILE)).floor())
		if not landmark_cells.has(cell):
			lying += 1
			assert_does_not_have(marked_cells, cell, "%s lying at %s is not marked" % [item.item_id, cell])
	assert_gt(lying, 0, "the reef has pick-ups lying about")
	assert_eq(_count(marks, &"palm"), built.palms.size())
	assert_eq(_count(marks, &"pool"), built.tide_pools.size())
	assert_eq(_count(marks, &"water"), built.drink_spots.size())


func test_the_hidden_cay_is_never_charted() -> void:
	await _land()
	var cay := load(CAY_PATH) as IslandLayoutData
	assert_true(cay.secret, "the hidden cay is a secret island")
	var built := IslandLayout.build(cay)
	keeper.use(built, cay)
	reef.body.inventory.add(CHARTS, 1)
	reef.stand_on(built.size / 2)
	_look()
	assert_false(keeper.charted, "the charts show nothing of it")
	assert_gt(keeper.count_known(), 0, "the player's own look fills it in")
	assert_eq(keeper.count_known(K.CHARTED), keeper.count_known(), "only the cells round the player are known")
	keeper.chart()
	assert_false(keeper.charted, "even asked straight")
	assert_eq(keeper.count_known(K.CHARTED), keeper.count_known())
	for mark: Dictionary in keeper.landmarks():
		assert_eq(keeper.known_at(mark["cell"]), K.SEEN, "only landmarks the player saw")


func test_the_secret_pieces_are_no_charts() -> void:
	await _land()
	var middle: Vector2i = _middle()
	reef.stand_on(middle)
	for piece: StringName in SECRET_PIECES:
		reef.body.inventory.add(piece, 1)
	assert_false(MapKeeper.carries_charts(reef.body), "the broken compass and the map with no north")
	_look()
	assert_false(keeper.charted)
	assert_eq(keeper.count_known(K.CHARTED), _disk(10.0), "only the cells round the player are known")


func test_the_page_shows_the_reef_in_spanish_and_english() -> void:
	await _land()
	var middle: Vector2i = _middle()
	reef.stand_on(middle)
	_look()
	var page := _page()
	page.bind(reef.session)
	await wait_process_frames(2)
	assert_eq(page.keeper, keeper, "the session's own map")
	assert_eq(page.title_label.text, "Mapa")
	assert_eq(page.where_label.text, "%s · Lo que has visto" % _data().get_display_name("es"))
	var chart := page.get_node(^"%Chart") as Control
	var px: int = page.cell_px()
	assert_between(px, tuning.cell_px_min, tuning.cell_px_max)
	assert_lte(reef.built().size.x * px, int(chart.size.x), "the reef fits the chart across")
	assert_lte(reef.built().size.y * px, int(chart.size.y), "and down")
	var marks: Array = page.party_marks()
	assert_eq(marks.size(), 1, "one player, one mark")
	assert_eq(marks[0][0], &"you")
	assert_eq(marks[0][1], Vector2i(page.chart_point(reef.body.position).round()))
	var cell_rect := Rect2(page.chart_origin(px) + Vector2(middle * px), Vector2(px, px))
	assert_true(cell_rect.grow(0.5).has_point(Vector2(marks[0][1] as Vector2i)), "the player's mark on their cell: %s in %s" % [marks[0][1], cell_rect])
	reef.session.locale = "en"
	page.follow()
	assert_eq(page.title_label.text, "Map")
	assert_eq(page.where_label.text, "%s · What you have seen" % _data().get_display_name("en"))
	reef.body.inventory.add(CHARTS, 1)
	_look()
	page.follow()
	assert_eq(page.where_label.text, "%s · With the charts: the whole island" % _data().get_display_name("en"))
	reef.session.locale = "es"
	page.follow()
	assert_eq(page.where_label.text, "%s · Con las cartas: la isla entera" % _data().get_display_name("es"))
	reef.body.left_island = true
	page.follow()
	assert_eq(page.where_label.text, "En el mar", "off the island, at sea")
	assert_true(page.party_marks().is_empty(), "nobody on the island to mark")
	reef.body.left_island = false


func test_the_map_reads_and_changes_nothing() -> void:
	await _land()
	reef.body.inventory.add(CHARTS, 1)
	var state_before: Dictionary = reef.session.world_state.duplicate(true)
	var bag_before: Array = []
	for slot: InventorySlot in reef.body.inventory.slots:
		bag_before.append([slot.item_id, slot.count])
	var position_before: Vector2 = reef.body.position
	_look()
	var page := _page()
	page.bind(reef.session)
	await wait_process_frames(2)
	page.follow()
	assert_eq(reef.session.world_state, state_before, "nothing of the run changes")
	var bag_after: Array = []
	for slot: InventorySlot in reef.body.inventory.slots:
		bag_after.append([slot.item_id, slot.count])
	assert_eq(bag_after, bag_before, "the bag is as it was")
	assert_eq(reef.body.position, position_before)
	for script: Script in [keeper.get_script() as Script, page.get_script() as Script]:
		assert_eq((script.get_rpc_config() as Dictionary).size(), 0, "%s sends nothing" % script.resource_path.get_file())


func test_without_an_island_the_page_says_so() -> void:
	var page := _page()
	page.keeper = MapKeeper.new()
	autofree(page.keeper)
	page.follow()
	assert_eq(page.title_label.text, "Mapa")
	assert_eq(page.where_label.text, "Sin isla a la vista")
	assert_true(page.party_marks().is_empty())
	assert_true(page.keeper.landmarks().is_empty())
	assert_eq(page.keeper.known_at(Vector2i.ZERO), K.UNSEEN)
