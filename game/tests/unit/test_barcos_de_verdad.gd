extends GutTest
## barcos-de-verdad (art-pass "Boats are as big as the people who ride them", "A boat lies in the
## water", "A dock runs out over the water", "A wrecked boat has a deck"): boats against a person of
## 16x28, the lamps and seats the looks hang things on, water lines, docks on every shore, and that the
## place each is called or reached from is what it was. Solo, offline: one player, no peer.

const T := DataEnums.Terrain
const PERSON := Vector2(16.0, 28.0)
## The shortest a boat may be, in people side by side, by its sheet.
const ABOARD: Dictionary[String, int] = {
	"fishing_boat": 5, "bote_del_68": 5, "wreck": 5, "bote_familia": 5, "esquife": 3, "bote_remos": 3, "patrol_boat": 6, "dinghy": 3, "jet_ski": 2,
	"lancha_lancheros": 5, "cutter": 9, "cutter_us": 9,
}
const DOCKS: Array[String] = ["muelle_faro", "muelle_pescadores"]
const DECKED: Array[String] = ["lancha_turistica", "lancha_de_pasaje", "campo_de_restos"]
## The bow post's light over a black outline, or a lens: what a lamp pixel may show.
const LIT: Array[Color] = [Color("fbf236"), Color("ffffff")]


func after_each() -> void:
	NetManager.leave()
	WeatherManager.stop()


func _frames(sheet: String) -> SpriteFrames:
	return load("res://assets/art/creatures/%s_frames.tres" % sheet) as SpriteFrames


func _used(texture: Texture2D) -> Rect2i:
	return texture.get_image().get_used_rect()


func _route(id: StringName) -> RouteData:
	return GameState.content.get_entry(&"routes", id) as RouteData


# A pier on its own cell of an island whose sea lies on `side` of it, `tiles` away.
func _pier(scene: String, side: Vector2i, tiles: int) -> Pier:
	var ground := GridTerrain.new()
	for y: int in range(-12, 13):
		for x: int in range(-12, 13):
			var out: int = x * side.x + y * side.y
			ground.set_cell(Vector2i(x, y), T.SHALLOWS if out >= tiles else T.BEACH)
	var pier := (load("res://scenes/art/%s.tscn" % scene) as PackedScene).instantiate() as Pier
	pier.position = IslandLayout.cell_center(Vector2i.ZERO)
	pier.look_for_water(ground, Vector2i.ZERO)
	var found: Array = [pier.side, pier.tiles_to_water]
	add_child_autofree(pier)
	assert_eq(found, [side, tiles], "%s finds its water" % scene)
	return pier


# --- against a person ------------------------------------------------------------------------------

func test_every_boat_is_as_long_as_its_people() -> void:
	for sheet: String in ABOARD:
		var frames: SpriteFrames = _frames(sheet)
		assert_not_null(frames, sheet)
		for animation: StringName in frames.get_animation_names():
			var count: int = frames.get_frame_count(animation)
			assert_between(count, 1, ArtTuning.standard().max_creature_frames, "%s %s" % [sheet, animation])
			for index: int in count:
				var used: Rect2i = _used(frames.get_frame_texture(animation, index))
				# del-agua-a-la-balsa: seen from its bow or its stern its length goes up the picture.
				var end_on: bool = String(animation).ends_with("_up") or String(animation).ends_with("_down")
				if end_on:
					assert_between(float(used.size.x), PERSON.x * 1.2, float(used.size.y), "%s %s %d is seen end-on" % [sheet, animation, index])
				else:
					assert_gte(float(used.size.x), PERSON.x * float(ABOARD[sheet]), "%s %s %d" % [sheet, animation, index])
				assert_gte(float(used.size.y), PERSON.y * 0.75, "%s %s %d stands out of the water" % [sheet, animation, index])


func test_a_ship_is_bigger_than_a_launch_and_a_launch_than_a_dinghy() -> void:
	var widths: Array[int] = []
	for sheet: String in ["jet_ski", "dinghy", "esquife", "bote_familia", "fishing_boat", "patrol_boat", "cutter"]:
		var frames: SpriteFrames = _frames(sheet)
		widths.append(_used(frames.get_frame_texture(frames.get_animation_names()[0], 0)).size.x)
	var sorted: Array[int] = widths.duplicate()
	sorted.sort()
	assert_eq(widths, sorted, "each longer than the one before it")


# --- the pixels things hang on ----------------------------------------------------------------------

func test_the_searchlights_start_at_a_lamp() -> void:
	var art := GuardacostasArt.standard()
	for index: int in art.hull_frames.get_frame_count(&"move"):
		var frame: Image = art.hull_frames.get_frame_texture(&"move", index).get_image()
		assert_has(LIT, frame.get_pixelv(art.hull_lamp_px), "the launch's lens, frame %d" % index)
	for frames: SpriteFrames in [art.cutter_frames, art.american_cutter_frames]:
		assert_has(LIT, frames.get_frame_texture(&"sweep", 0).get_image().get_pixelv(art.cutter_lamp_px), "the cutter's lens")
	var middle: float = float(art.hull_lamp_px.x) / float(art.hull_cell.x)
	assert_between(middle, 0.4, 0.6, "the launch's place is over the middle of what a player sees coming")


func test_the_dinghy_seats_its_crew_inside_it() -> void:
	var art := GuardacostasArt.standard()
	assert_eq(art.dinghy_seats.size(), 2)
	var hull: Rect2i = _used(art.dinghy_frames.get_frame_texture(&"row", 0))
	for seat: Vector2i in art.dinghy_seats:
		assert_true(hull.has_point(seat), "%s on board" % seat)
	assert_gte(absi(art.dinghy_seats[0].x - art.dinghy_seats[1].x), int(PERSON.x), "side by side, not one in the other")
	var look := DinghyLook.new()
	add_child_autofree(look)
	look.show_at(Vector2(100, 100), false)
	look.step_crew(0.1, 3, false)
	assert_eq(look.crew.figures.size(), 3, "the squad rows it in (la-gente-tambien)")
	for index: int in 3:
		var at: Vector2i = Vector2i(look.place_of(index, false) - look.global_position - look.sprite.offset)
		assert_true(hull.has_point(at), "soldier %d on board" % index)
	assert_gt(look.near.polygon.size(), 0, "behind its near side")
	assert_false(look.shadow.visible, "no shadow on the water")
	look.show_at(Vector2(90, 100), true)
	look.step_crew(0.1, 0, false)
	assert_null(look.crew, "ashore they are the squad")
	assert_true(look.shadow.visible, "it lies on the sand")


# --- in the water -----------------------------------------------------------------------------------

func test_every_boat_called_from_the_shore_has_its_water_line() -> void:
	var art := SightingArt.standard()
	var boats: int = 0
	for listed: StringName in GameState.content.list_ids(&"routes"):
		var route: RouteData = _route(listed)
		if route.vessel != DataEnums.Vessel.BOAT or art.drawn_elsewhere.has(route.id):
			continue
		var id: StringName = route.id
		boats += 1
		assert_true(art.water_rows.has(id) and art.keeps_off.has(id), "%s" % id)
		if not art.water_rows.has(id) or not art.keeps_off.has(id):
			continue
		var size: Vector2 = art.frames_for_route(route).get_frame_texture(art.animation_for_route(route, RouteSighting.Stage.RIDE), 0).get_size()
		var top: float = art.offset_for_route(route).y - size.y * 0.5
		assert_eq(top + float(art.water_rows[id]), art.float_px, "%s floats on its cell" % id)
		assert_true(art.afloat_rect(route).size.x <= art.keeps_off[id] * 2.0, "%s can get clear of the sand it is called from" % id)
	assert_gte(boats, 7, "the fishing boat, the Esperanza II, the stranded launch, the skiff, the rowboat, the family's")


func test_a_solo_player_hails_the_boat_from_the_place_it_always_was() -> void:
	NetManager.start_solo()
	var route: RouteData = _route(&"fishing_boat").duplicate() as RouteData
	route.requirements = [] as Array[ConditionData]
	var sighting := RouteSighting.new()
	sighting.route = route
	sighting.climate = ClimateState.new()
	sighting.position = Vector2(200, 200)
	add_child_autofree(sighting)
	var look := sighting.get_node(NodePath(RouteSightingLook.NODE_NAME)) as RouteSightingLook
	look.step()
	assert_true(look.visible)
	assert_eq(sighting.position, Vector2(200, 200), "the rule's place does not follow the picture")
	assert_not_null(look.material as ShaderMaterial, "cut at its water line")
	assert_eq((look.material as ShaderMaterial).get_shader_parameter(&"water_line_y"), SightingArt.standard().float_px)
	assert_true(look.has_node(^"SeeThrough"), "a swimmer behind it still shows")


func test_a_boat_lies_along_a_dock_and_not_under_it() -> void:
	var ground := GridTerrain.new()
	for y: int in 30:
		for x: int in 30:
			ground.set_cell(Vector2i(x, y), T.BEACH if x < 8 else T.SHALLOWS)
	var art := SightingArt.standard()
	var route: RouteData = _route(&"bote_remos")
	var at: Vector2 = IslandLayout.cell_center(Vector2i(8, 14))
	var dock := Rect2(at + Vector2(-34, -28), Vector2(64, 35))
	var alone: Vector2 = art.shift_for(route, at, ground)
	var beside: Vector2 = art.shift_for(route, at, ground, [dock] as Array[Rect2])
	assert_ne(beside, alone, "the dock pushes it on")
	assert_lte(beside.length(), art.keeps_off[&"bote_remos"] + 1.0, "no further than its reach")
	var size: Vector2 = art.frames_for_route(route).get_frame_texture(SightingArt.WRECK_MENDED, 0).get_size()
	var drawn := Rect2(at + beside + art.offset_for_route(route) - size * 0.5, size)
	assert_lte(dock.intersection(drawn).get_area(), SightingArt.DOCK_BRUSH_PX2, "and all of it shows")


# --- docks and decks -------------------------------------------------------------------------------

func test_a_dock_runs_out_over_the_water_on_every_shore() -> void:
	for scene: String in DOCKS:
		for tiles: int in [1, 2, 3]:
			for side: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT]:
				var pier: Pier = _pier(scene, side, tiles)
				var whole: Rect2 = pier.boards_rect()
				var shore: float = 8.0 + float(side.x) * 16.0 * (float(tiles) - 0.5)
				assert_between(shore, whole.position.x + 1.0, whole.end.x - 1.0, "%s reaches across the shore line" % scene)
				var out: float = (whole.end.x - shore) if side == Vector2i.RIGHT else (shore - whole.position.x)
				assert_gt(out, PERSON.x * 2.0, "%s stands over the water, not on the sand" % scene)
				assert_gte(whole.size.y, PERSON.y, "%s is as wide as a person is tall" % scene)
				var land := pier.get_node(NodePath(Pier.LAND_NAME)) as Sprite2D
				assert_eq(land.z_index, DecorView.FLAT_Z, "its land end is walked over")
				assert_eq(land.region_rect.size.x + pier.region_rect.size.x, pier.texture.get_size().x, "two parts of one picture")
				assert_false(pier.flip_h, "a picture for each shore, so the light is always from the same corner")
				_check_shade(pier, land, "%s %s %d" % [scene, side, tiles])
	for side: Vector2i in [Vector2i.DOWN, Vector2i.UP]:
		var pier: Pier = _pier("muelle_faro", side, 2)
		var whole: Rect2 = pier.boards_rect()
		var shore: float = 8.0 + float(side.y) * 24.0
		assert_eq(pier.texture, pier.across if side == Vector2i.DOWN else pier.north, "its own picture for a north and a south shore")
		_check_shade(pier, pier.get_node(NodePath(Pier.LAND_NAME)) as Sprite2D, "%s" % side)
		assert_between(shore, whole.position.y + 1.0, whole.end.y - 1.0, "across that shore line too")


# The boards throw a shadow, seen under their near edge, and none of it on the sand or on the land end.
func _check_shade(pier: Pier, land: Sprite2D, what: String) -> void:
	var shade := pier.get_node(NodePath(Pier.SHADE_NAME)) as Polygon2D
	assert_not_null(shade, "%s has a shadow on the water" % what)
	if shade == null:
		return
	assert_true(shade.show_behind_parent, "%s: under the boards" % what)
	assert_eq(shade.color, HullShadow.DARK, "%s: as dark as a hull's" % what)
	var fallen := Rect2(shade.polygon[0], shade.polygon[2] - shade.polygon[0])
	assert_eq(fallen, Rect2(fallen.position.round(), fallen.size.round()), "%s: on whole pixels" % what)
	assert_false(fallen.intersects(Rect2(land.offset, land.region_rect.size)), "%s: not on its land end" % what)


func test_no_dock_stands_on_piles_where_it_lies_on_the_land() -> void:
	# Below the front beam of an east or a west dock there are only piles and their weed, and those stand in water.
	for scene: String in DOCKS:
		for side: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT]:
			var pier: Pier = _pier(scene, side, 2)
			var picture: Image = pier.texture.get_image()
			var size: Vector2i = picture.get_size()
			var land_x: int = 0 if side == Vector2i.RIGHT else size.x - pier.land_px
			var under: int = size.y - pier.piles_px + 3
			var ashore: Rect2i = picture.get_region(Rect2i(land_x, under, pier.land_px, size.y - under)).get_used_rect()
			var sea_x: int = pier.land_px if side == Vector2i.RIGHT else 0
			var wet: Rect2i = picture.get_region(Rect2i(sea_x, under, size.x - pier.land_px, size.y - under)).get_used_rect()
			assert_false(ashore.has_area(), "%s %s: none on the sand" % [scene, side])
			assert_true(wet.has_area(), "%s %s: some in the water" % [scene, side])


func test_a_wrecked_boat_has_a_deck_underfoot() -> void:
	for scene: String in DECKED:
		var boat := (load("res://scenes/art/%s.tscn" % scene) as PackedScene).instantiate() as DeckedBoat
		boat.position = Vector2(160, 160)
		add_child_autofree(boat)
		var deck := boat.get_node(NodePath(DeckedBoat.DECK_NAME)) as Sprite2D
		assert_eq(deck.z_index, DecorView.FLAT_Z, "%s: whoever is there stands on it" % scene)
		assert_lt(boat.position.y, 160.0, "%s: what stands on it is behind them" % scene)
		var width: float = boat.texture.get_size().x / float(DeckedBoat.PARTS)
		assert_gte(width, PERSON.x * 5.0, "%s is a boat for several" % scene)
		assert_eq(boat.offset + boat.position, deck.offset + boat.position, "both parts on one place")
		assert_eq(boat.position.y + boat.offset.y + boat.texture.get_size().y, 160.0 + float(boat.bottom_px), "%s: its bottom under its cell" % scene)


# --- who is past them ------------------------------------------------------------------------------

func _swimmer(at: Vector2) -> PlayerBody:
	var body := CoopSession.PLAYER_SCENE.instantiate() as PlayerBody
	body.name = "1"
	add_child_autofree(body)
	body.set_physics_process(false)
	body.player_input.enabled = false
	body.global_position = at
	return body


## Nothing solid lies under a boat, a dock or a deck's cabin, so a lone player swims right up to its foot: it opens
## for them there, and not seven pixels further on as a house does.
func test_solo_a_swimmer_is_never_lost_under_a_dock_or_a_hull() -> void:
	NetManager.start_solo()
	assert_false(NetManager.is_online(), "one player, offline: no host, no port, no second peer")
	var pieces: Array[Sprite2D] = []
	for scene: String in DOCKS + DECKED:
		var piece := (load("res://scenes/art/%s.tscn" % scene) as PackedScene).instantiate() as Sprite2D
		assert_not_null(SeeThrough.over(piece), "%s is tall enough to hide somebody" % scene)
		piece.position = Vector2(1000.0 * (pieces.size() + 1), 160.0)
		add_child_autofree(piece)
		pieces.append(piece)
	var hull := Sprite2D.new()
	hull.texture = _frames("fishing_boat").get_frame_texture(_frames("fishing_boat").get_animation_names()[0], 0)
	hull.position = Vector2(9000.0, 160.0)
	add_child_autofree(hull)
	BoatAfloat.put(hull, 3.0)
	pieces.append(hull)
	for piece: Sprite2D in pieces:
		var through := piece.get_node(NodePath(SeeThrough.NODE)) as SeeThrough
		var middle: float = SeeThrough.rect_of(piece).get_center().x
		for behind: float in [0.0, 1.0, 4.0, 12.0]:
			var body: PlayerBody = _swimmer(piece.global_position + Vector2(middle, -behind))
			assert_eq(through.points_behind().size(), 1, "%s: %d px past its foot" % [piece.name, int(behind)])
			through.look_behind()
			var foot: float = (piece.material as ShaderMaterial).get_shader_parameter(&"foot")
			assert_gt(foot - SeeThrough.BEHIND_PX, body.global_position.y, "%s: it opens for them" % piece.name)
			body.free()
		assert_eq(through.points_behind().size(), 0, "nobody there")
	var house := Sprite2D.new()
	house.texture = hull.texture
	add_child_autofree(house)
	assert_eq(SeeThrough.over(house).behind_px, 0.0, "what stands on solid ground opens past its foot, not on its row")


func test_a_boat_drawn_off_the_beach_sorts_where_it_lies() -> void:
	var sighting := RouteSighting.new()
	autofree(sighting)
	assert_true(sighting.y_sort_enabled, "and not at the cell it is called from")


# --- in the air ------------------------------------------------------------------------------------

func test_the_plane_and_the_drone_are_drawn_in_whole_frames() -> void:
	var plane := load("res://assets/art/structures/avioneta.png") as Texture2D
	var drone := load("res://assets/art/structures/dron.png") as Texture2D
	assert_eq(Vector2i(plane.get_size()), Vector2i(AvionetaView.FRAME.x * AvionetaView.FRAMES, AvionetaView.FRAME.y))
	assert_eq(Vector2i(drone.get_size()), Vector2i(DroneView.FRAME.x * DroneView.FRAMES, DroneView.FRAME.y))
	for index: int in DroneView.FRAMES:
		var frame: Image = drone.get_image().get_region(Rect2i(Vector2i(DroneView.FRAME.x * index, 0), DroneView.FRAME))
		var lamp := Vector2i(DroneView.FRAME.x / 2, DroneView.FRAME.y) + Vector2i(DroneView.LIGHT_OFFSET)
		var red: Color = frame.get_pixelv(lamp)
		assert_true(red.r > 0.5 and red.g < 0.4 and red.b < 0.4, "the light is over the lamp drawn on it, frame %d" % index)


func test_a_long_shadow_steps_on_whole_pixels() -> void:
	var rows: Array[Rect2] = HullShadow.rows(Vector2(24, 5))
	assert_eq(rows.size(), 10)
	for row: Rect2 in rows:
		assert_eq(row, Rect2(row.position.round(), row.size.round()))
		assert_lte(row.size.x, 48.0)
