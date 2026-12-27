extends GutTest
## los-trastos-del-monte (art-pass "The places of the wild at a person's size", "A pit lies in the ground",
## "The almendrón shows its care", "What lies behind a big picture shows"):
## the almendrón, the bus stop, the billboard, the wells and the rest are as big as they are beside a person
## of 16x28, stand on the same foot as before and hide nobody. Drawing only: no cell, reach or deck moved.
## The last tests play it with exactly 1 player, offline.

const T := DataEnums.Terrain
const PERSON := Vector2i(16, 28)
const ART: String = "res://assets/art/structures/"
## Pictures that stand up, each with the least size its drawn part has beside a person.
const STANDING: Dictionary[String, Vector2i] = {
	"parada": Vector2i(64, 52), "valla": Vector2i(110, 80), "antena": Vector2i(44, 84), "faro_muerto": Vector2i(36, 92),
	"palo_de_los_nombres": Vector2i(28, 48), "planta_electrica": Vector2i(60, 52), "pozo_oxidado": Vector2i(36, 50),
	"colonia_de_aves": Vector2i(80, 34), "cueva_radio": Vector2i(80, 60), "escondite": Vector2i(64, 36),
	"boda_arco": Vector2i(60, 64), "boda_mesa": Vector2i(40, 30), "boda_radio": Vector2i(20, 24), "cola_lista": Vector2i(14, 26),
}
## What lies in the ground: no line round it, so it is with the ground's pictures.
const GROUND: PackedStringArray = ["turtle_nest", "piscina", "cantera", "pocetas"]
const CAR_ROUTE: StringName = &"test_car"
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	FixtureRoutes.put_in()


func after_each() -> void:
	FixtureRoutes.take_out()
	WeatherManager.stop()
	NetManager.leave()


func _drawn(texture: Texture2D) -> Rect2i:
	var atlas := texture as AtlasTexture
	if atlas == null:
		return ArtChecks.read_png(texture.resource_path).get_used_rect()
	return ArtChecks.read_png(atlas.atlas.resource_path).get_region(Rect2i(atlas.region)).get_used_rect()


func _decor(id: StringName, terrain: T = T.SCRUB) -> DecorLook:
	return DecorArtData.standard().look_for(id, terrain)


# --- sizes --------------------------------------------------------------------------------------

func test_what_stands_is_as_big_as_it_is_beside_a_person() -> void:
	for name: String in STANDING:
		var picture: Image = ArtChecks.read_png(ART + name + ".png")
		var used: Rect2i = picture.get_used_rect()
		assert_true(used.size.x >= STANDING[name].x and used.size.y >= STANDING[name].y, "%s is %s" % [name, used.size])
		assert_lte(picture.get_height() - used.end.y, 3, "%s stands on the foot of its frame" % name)
	assert_gte(_drawn(_decor(&"valla").texture).size.x, 4 * PERSON.y, "a billboard is a billboard")
	assert_gte(_drawn(_decor(&"faro_muerto").texture).size.y, 3 * PERSON.y, "a light tower stands over everyone")
	for name: StringName in [&"up", &"down", &"broken"]:
		assert_between(_drawn(Well.ART.get_frame_texture(name, 0)).size.y, PERSON.y, 60, "a well's frame is over a head, %s" % name)


func test_the_car_is_longer_than_people_lying_down_in_every_state() -> void:
	var beach: SpriteFrames = SightingArt.standard().route_frames[&"almendron"]
	for state: StringName in beach.get_animation_names():
		var size: Vector2i = _drawn(beach.get_frame_texture(state, 0)).size
		assert_true(size.x >= 3 * PERSON.y and size.y >= 40, "ashore, from the side, %s: %s" % [state, size])
	# At sea it is seen from behind, with its bow north (la-balsa-de-verdad D11).
	var deck: SpriteFrames = StructureArtData.standard().car
	for state: StringName in deck.get_animation_names():
		var size: Vector2i = _drawn(deck.get_frame_texture(state, 0)).size
		assert_true(size.x >= 4 * PERSON.x and size.y >= 2 * PERSON.y, "at sea, from behind, %s: %s" % [state, size])
	assert_ne(_region(beach, SightingArt.WRECK_SUNK), _region(beach, SightingArt.WRECK_BAILED), "the drums are seen going on")
	assert_ne(_region(beach, SightingArt.WRECK_BAILED), _region(beach, SightingArt.WRECK_MENDED), "and the deck")


func _region(frames: SpriteFrames, state: StringName) -> Rect2:
	return (frames.get_frame_texture(state, 0) as AtlasTexture).region


# --- places -------------------------------------------------------------------------------------

func test_what_lies_on_the_ground_is_under_everyone_and_the_rest_stands() -> void:
	for id: StringName in [&"red_fantasma", &"cangrejal", &"pocetas"]:
		var look: DecorLook = _decor(id)
		assert_false(look.upright, "%s lies flat" % id)
		# A flat picture ends on its cell's south edge: its offset lays its middle near the cell's.
		var middle: float = DecorView.TILE - look.texture.get_height() / 2.0 + look.offset.y
		assert_almost_eq(middle, DecorView.TILE / 2.0, 10.0, "%s lies round its cell" % id)
	for id: StringName in [&"piscina", &"cantera", &"lighthouse_well"]:
		var poi := GameState.content.get_entry(&"pois", id) as PoiData
		assert_not_null(poi, "%s" % id)
		var well := Well.new()
		add_child_autofree(well)
		well.setup(null, poi)
		assert_eq(well.z_index < 0, id != &"lighthouse_well", "%s: a pit is under whoever walks round it, a well stands" % id)
		assert_eq(poi.fitting_flat, id != &"lighthouse_well")


func test_what_lies_in_the_ground_has_no_line_round_it() -> void:
	var line: PackedStringArray = ["222034", "45283c", "323c39", "000000"]
	for name: String in GROUND:
		var picture: Image = ArtChecks.read_png("res://assets/art/terrain/%s.png" % name)
		assert_not_null(picture, name)
		var edge: int = 0
		var dark: int = 0
		for y: int in range(1, picture.get_height() - 1):
			for x: int in range(1, picture.get_width() - 1):
				if picture.get_pixel(x, y).a == 0.0:
					continue
				if picture.get_pixel(x - 1, y).a > 0.0 and picture.get_pixel(x + 1, y).a > 0.0 and picture.get_pixel(x, y - 1).a > 0.0 and picture.get_pixel(x, y + 1).a > 0.0:
					continue
				edge += 1
				dark += int(line.has(picture.get_pixel(x, y).to_html(false)))
		assert_gt(edge, 0, name)
		assert_lt(dark, edge / 2, "%s: %d of the %d pixels on its edge are the outline's" % [name, dark, edge])


func test_no_bush_grows_in_the_pool() -> void:
	var poi := GameState.content.get_entry(&"pois", &"piscina") as PoiData
	var size: Vector2 = poi.fitting_frames.get_frame_texture(Well.LOOK_UP, 0).get_size()
	var cells: Array[Vector2i] = GrowthRule.pit_cells(poi, Vector2i(10, 10))
	var over := Rect2(StructureArt.foot_rect(IslandLayout.cell_center(Vector2i(10, 10)), size))
	for y: int in range(4, 13):
		for x: int in range(5, 16):
			var cell := Rect2(Vector2(x, y) * IslandLayout.TILE, Vector2.ONE * IslandLayout.TILE)
			if over.intersects(cell) and y <= 10:
				assert_has(cells, Vector2i(x, y), "the picture lies on it")
	assert_true(GrowthRule.pit_cells(GameState.content.get_entry(&"pois", &"lighthouse_well") as PoiData, Vector2i.ZERO).is_empty(), "a well stands")
	var built := IslandLayout.new()
	built.poi_cells = {&"piscina": Vector2i(10, 10)}
	var clear: Dictionary = GrowthRule.clearings(built)[0]
	assert_true(clear.has(Vector2i(9, 7)), "nothing grows in the water")


func test_the_turtles_nest_draws_one_half_of_its_sheet() -> void:
	var sheet: Texture2D = StructureArtData.standard().still_for(TurtleNest.ART_KIND)
	var size := Vector2i(sheet.get_width() / TurtleNest.FRAMES, sheet.get_height())
	var picture: Image = ArtChecks.read_png(sheet.resource_path)
	for frame: int in TurtleNest.FRAMES:
		var used: Rect2i = picture.get_region(Rect2i(Vector2i(frame * size.x, 0), size)).get_used_rect()
		assert_gte(used.size.x, PERSON.x, "a nest a big turtle dug, frame %d" % frame)


func test_the_weddings_things_stand_clear_of_each_other() -> void:
	var look := (load("res://scenes/art/la_boda_look.tscn") as PackedScene).instantiate() as SetPiecePeople
	add_child_autofree(look)
	assert_eq(look.props.size(), 3)
	for a: int in look.props.size():
		for b: int in range(a + 1, look.props.size()):
			var one := Rect2(look.props[a].position + look.props[a].get_rect().position, look.props[a].get_rect().size)
			var other := Rect2(look.props[b].position + look.props[b].get_rect().position, look.props[b].get_rect().size)
			assert_false(one.intersects(other), "%d and %d" % [a, b])


# --- one player, offline ------------------------------------------------------------------------

func test_solo_the_car_sails_on_the_same_deck_with_its_side_in_the_sea() -> void:
	var crossing := CrossingRig.make(self, CAR_ROUTE, 1, 0.0, 90.0)
	crossing.tie(1)
	await wait_process_frames(2)
	assert_false(NetManager.is_online(), "one player, offline")
	var deck := crossing.get_node(^"Deck") as Sprite2D
	var car: SpriteFrames = StructureArtData.standard().car
	assert_eq(deck.texture, car.get_frame_texture(StructureArt.RAFT_WHOLE, 0))
	assert_eq(deck.position, crossing.deck_center(), "round the deck the rules know")
	var rules := Rect2(crossing.deck_center() - Vector2(32, 16), Vector2(64, 32))
	var picture := Rect2(deck.position - deck.texture.get_size() / 2.0, deck.texture.get_size())
	assert_true(picture.encloses(rules), "which it covers whole")
	var row: int = car.get_meta(&"water_row")
	assert_between(row, deck.texture.get_height() / 2 + 16, deck.texture.get_height() - 1, "the sea comes up to its bumper, under the deck")
	assert_eq((deck.material as ShaderMaterial).get_shader_parameter(&"water_line_y"), row - deck.texture.get_height() / 2.0)


func test_solo_a_player_and_a_sign_behind_the_bus_stop_are_seen() -> void:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var body: PlayerBody = session.body(1)
	body.player_input.enabled = false
	var stop := Sprite2D.new()
	stop.texture = _decor(&"parada").texture
	stop.centered = false
	stop.offset = StructureArt.frame_offset(stop.texture.get_size()) + _decor(&"parada").offset
	add_child_autofree(stop)
	var clear := SeeThrough.over(stop)
	assert_not_null(clear, "tall enough to hide somebody")
	var board := IslandSign.new()
	add_child_autofree(board)
	board.global_position = Vector2(-16, -24)
	body.global_position = Vector2(8, -16)
	SeeThrough._looked_at_ms = -1
	var points: PackedVector3Array = clear.points_behind()
	assert_has(points, Vector3(8, -16, GrowthView.PLAYER_RADIUS), "the player behind it")
	assert_eq(points.size(), 1, "and nobody else")
	var finds: PackedVector4Array = clear.finds_behind()
	assert_eq(finds.size(), 1, "and the sign there is to read")
	if finds.size() == 1:
		assert_eq(_hole(finds[0]), SeeThrough.picture_of(board).grow(SeeThrough.FIND_ROOM), "a hole as big as the sign")
		assert_true(_hole(finds[0]).has_point(board.global_position))
	stop.material = null
	clear._process(0.0)
	assert_true(stop.material is ShaderMaterial, "a look that took its material off gets it back")
	board.global_position = Vector2(-16, 24)
	body.global_position = Vector2(8, 16)
	assert_true(clear.points_behind().is_empty() and clear.finds_behind().is_empty(), "nobody behind it, it is whole")


func test_solo_the_bird_colony_opens_round_an_egg_and_not_round_a_person() -> void:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var body: PlayerBody = session.body(1)
	body.player_input.enabled = false
	var ridge := Sprite2D.new()
	ridge.texture = _decor(&"colonia_de_aves").texture
	ridge.centered = false
	ridge.offset = StructureArt.frame_offset(ridge.texture.get_size()) + _decor(&"colonia_de_aves").offset
	add_child_autofree(ridge)
	assert_null(SeeThrough.over(ridge), "too low to lose a person behind")
	var clear := SeeThrough.over_finds(ridge)
	assert_not_null(clear, "but not to lose an egg")
	body.global_position = Vector2(8, -16)
	session.spawn_pickup(&"bird_eggs", 1, Vector2(-16, -16))
	await wait_process_frames(2)
	SeeThrough._looked_at_ms = -1
	assert_true(clear.points_behind().is_empty(), "none round the person")
	var finds: PackedVector4Array = clear.finds_behind()
	assert_eq(finds.size(), 1, "one hole, %s" % finds)
	if finds.size() == 1:
		assert_almost_eq(_hole(finds[0]).get_center(), Vector2(-16, -16), Vector2(4, 8), "round the egg")
		assert_lte(_hole(finds[0]).size.x, 20.0, "no bigger than the egg and its edge")


func test_solo_the_hole_is_cut_on_the_pixel_grid() -> void:
	var code: String = FileAccess.get_file_as_string("res://scenes/art/see_through.gdshaderinc")
	assert_false(code.contains("smoothstep"), "no fade: the art has whole pixels")
	assert_true(code.contains("floor(world"), "the hole sits on the grid")
	assert_true(code.contains("vec3(34.0, 32.0, 52.0)"), "its edge is the outline's tone")
	assert_true(code.contains("uniform vec4 finds[POINTS]"), "a find's hole is its own shape")
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.spawn_pickup(&"driftwood", 1, Vector2(-16.4, -24.3))
	var ridge := Sprite2D.new()
	ridge.texture = _decor(&"parada").texture
	ridge.centered = false
	ridge.offset = StructureArt.frame_offset(ridge.texture.get_size()) + _decor(&"parada").offset
	add_child_autofree(ridge)
	var clear := SeeThrough.over(ridge)
	await wait_process_frames(2)
	SeeThrough._looked_at_ms = -1
	var finds: PackedVector4Array = clear.finds_behind()
	assert_eq(finds.size(), 1, "one player, offline: the driftwood behind the stop")
	for find: Vector4 in finds:
		assert_eq(find, find.round(), "whole pixels")
	for thing: Node2D in SeeThrough._everything(get_tree()):
		if thing is WorldItem:
			(thing as WorldItem).concealed = true
			(thing as WorldItem).revealed = false
	assert_true(clear.finds_behind().is_empty(), "what is concealed opens nothing")


func _hole(find: Vector4) -> Rect2:
	return Rect2(find.x, find.y, find.z - find.x, find.w - find.y)


func test_solo_the_beached_car_opens_like_any_place() -> void:
	var route := (GameState.content.get_entry(&"routes", &"almendron") as RouteData).duplicate() as RouteData
	route.requirements = [] as Array[ConditionData]
	var sighting := RouteSighting.new()
	sighting.name = RouteSighting.node_name(route.id)
	sighting.route = route
	sighting.climate = ClimateState.new()
	add_child_autofree(sighting)
	await wait_process_frames(3)
	var look := sighting.get_node_or_null(NodePath(RouteSightingLook.NODE_NAME)) as RouteSightingLook
	assert_not_null(look, "one offline player finds the car")
	if look == null:
		return
	assert_true(look.visible)
	assert_not_null(look.get_node_or_null(NodePath(SeeThrough.NODE)), "and nobody is lost behind it")


# --- what stands and hides somebody ------------------------------------------------------------

# A lone player `off` px from the foot of `thing`, and where `clear` is open for them.
func _open_for(session: CoopSession, clear: SeeThrough, thing: Node2D, off: Vector2) -> PackedVector3Array:
	session.body(1).player_input.enabled = false
	session.body(1).global_position = thing.global_position + off
	SeeThrough._looked_at_ms = -1
	return clear.points_behind()


func _session() -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	return session


## The shrine is taller than who walks behind it: it sorts with them by its foot and opens for them, and the
## promise's candle stands before its stones, where a lone player sees whether it burns.
func test_solo_the_shrine_opens_for_who_is_behind_it_and_shows_its_candle() -> void:
	var session := _session()
	var places := AnimoPlaces.new()
	session.add_child(places)
	assert_true(places.y_sort_enabled, "sorted with the people")
	places.promesa = PromesaTuning.standard()
	var shrine: AnimoPlace = places.stand(GameState.content.get_entry(&"set_pieces", AnimoPlace.SHAPE_SHRINE) as SetPieceData, Vector2(300, 300))
	assert_gte(shrine.picture_rect().size.y, SeeThrough.TALL_PX)
	var clear := shrine.get_node_or_null(NodePath(SeeThrough.NODE)) as SeeThrough
	assert_not_null(clear, "tall enough to hide a person")
	if clear == null:
		return
	assert_eq(_open_for(session, clear, shrine, Vector2(4, -20)).size(), 1, "one player, offline, behind it")
	assert_true(_open_for(session, clear, shrine, Vector2(4, 12)).is_empty(), "nobody behind it, it is whole")
	var candle: PromisePoint = places.promise_point
	assert_not_null(candle, "the promise's point")
	if candle != null:
		assert_gt(candle.global_position.y, shrine.global_position.y, "drawn after the stones")
		assert_eq(DrawOrder.absolute_z(candle), DrawOrder.absolute_z(shrine), "at their height")


func test_solo_the_comites_porch_stands_behind_its_keeper_and_opens() -> void:
	var session := _session()
	var post := ComitePost.new()
	post.data = ComiteData.of(&"fefa")
	post.position = Vector2(300, 300)
	session.add_child(post)
	assert_lt(DrawOrder.absolute_z(post.pool), DrawOrder.absolute_z(post.porch), "the lamp's light lies on the ground")
	assert_eq(DrawOrder.absolute_z(post.porch), 0, "the porch stands among the people")
	assert_not_null(post.porch.texture)
	assert_gte(post.porch.get_rect().size.y, SeeThrough.TALL_PX)
	var clear := post.porch.get_node_or_null(NodePath(SeeThrough.NODE)) as SeeThrough
	assert_not_null(clear)
	if clear != null:
		assert_eq(_open_for(session, clear, post, post.porch.get_rect().get_center() + Vector2(0, 10)).size(), 1, "one player, offline, behind it")
		assert_true(_open_for(session, clear, post, Vector2(0, 14)).is_empty())


func test_solo_a_well_an_arch_and_a_sign_open_and_a_pit_does_not() -> void:
	var session := _session()
	for id: StringName in [&"lighthouse_well", &"cantera"]:
		var well := Well.new()
		session.add_child(well)
		well.setup(session, GameState.content.get_entry(&"pois", id) as PoiData)
		assert_eq(well.has_node(NodePath(SeeThrough.NODE)), id == &"lighthouse_well", "%s" % id)
	var wedding := (load("res://scenes/art/la_boda_look.tscn") as PackedScene).instantiate() as SetPiecePeople
	session.add_child(wedding)
	for prop: Sprite2D in wedding.props:
		assert_eq(prop.has_node(NodePath(SeeThrough.NODE)), prop.get_rect().size.y >= SeeThrough.TALL_PX, "%s" % prop.get_rect())
	assert_true(wedding.props.any(func(prop: Sprite2D) -> bool: return prop.has_node(NodePath(SeeThrough.NODE))), "the arch")
	# lo-que-el-ciclon-se-lleva: a sign opens whatever its height.
	for look: StringName in [&"", &"tabla", &"boya"]:
		var board := IslandSign.new()
		board.look = look
		session.add_child(board)
		(board.get_node(^"Look") as StructureLook).step()
		assert_true((board.get_node(^"Look") as StructureLook).still.has_node(NodePath(SeeThrough.NODE)), "the sign '%s'" % look)


## A chest behind a big picture is seen whole through a hole of its own size.
func test_solo_what_draws_itself_says_where_it_is() -> void:
	var box := DominoBox.new()
	add_child_autofree(box)
	box.position = Vector2(100, 100)
	var texture: Texture2D = PropLook.frame_of(DominoBox.ART, box.look())
	assert_eq(SeeThrough.picture_of(box).size, texture.get_size())
	assert_true(SeeThrough.picture_of(box).has_point(Vector2(100, 96)))
	var plain := Node2D.new()
	add_child_autofree(plain)
	assert_eq(SeeThrough.picture_of(plain), SeeThrough.FIND_PICTURE, "the rest is a thing a tile big")
