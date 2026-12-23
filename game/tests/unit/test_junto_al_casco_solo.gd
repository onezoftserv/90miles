extends GutTest
## la-balsa-de-verdad (art-pass "What goes by a hull is drawn beside it"): the hulls are drawn past the deck the
## rules know, and what is in the water beside them is still seen: flotsam, sights, a swimmer, a fin, the float of
## a line; and a sail or an awning never hides what comes down the lanes. Drawing only: no place in the rules
## moves. With exactly 1 player, offline (no hosting, no port, no second peer).

const K := CrossingBeat.Kind
const STEP_S: float = 1.0 / 30.0
const DECKS: Array[StringName] = [&"raft", &"fishing_boat", &"turtle", &"almendron"]


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(120.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _make(route: StringName, beats: Array[RefCounted] = [], fitted: Array[StringName] = []) -> Crossing:
	var crossing := CrossingRig.make(self, route, 1, 100.0, 60.0, beats, fitted)
	crossing.set_physics_process(false)
	_draw(crossing, 0.0)
	return crossing


func _draw(crossing: Crossing, delta: float) -> void:
	CrossingHits.of(crossing).step(delta)
	CrossingRide.of(crossing).step(delta)
	# Asked once a frame of the engine, and a test runs many in one.
	(crossing.get_node(^"Hazards") as CrossingHazards)._rects_at = -1
	if crossing.sail.mast != null:
		crossing.sail.mast._process(delta)
	var fittings := crossing.get_node_or_null(NodePath(RaftFittingsLook.NODE_NAME)) as RaftFittingsLook
	if fittings != null:
		fittings._process(delta)


func _run(crossing: Crossing, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		crossing.advance(STEP_S)
		_draw(crossing, STEP_S)


func _awning(crossing: Crossing) -> Sprite2D:
	for piece: Node in crossing.get_node(NodePath(RaftFittingsLook.NODE_NAME)).get_children():
		if piece is Sprite2D and (piece as Sprite2D).texture == RaftFittingsLook.ART.get_frame_texture(&"toldo", 0):
			return piece as Sprite2D
	return null


func test_the_sail_and_the_awning_open_for_a_rock_and_close_behind_it() -> void:
	assert_false(NetManager.is_online(), "one player, offline: no host, no port, no second peer")
	var fitted: Array[StringName] = [&"raft_vela", &"raft_toldo"]
	var crossing := _make(&"raft", [CrossingBeat.create(8.0, K.ROCK, 0)] as Array[RefCounted], fitted)
	var cloth := crossing.sail.mast.get_node(^"Cloth") as Node2D
	var awning := _awning(crossing)
	assert_not_null(awning, "the awning is up")
	if awning == null:
		return
	_run(crossing, 3.0)
	assert_eq(cloth.modulate.a, 1.0, "nothing near: a whole sail")
	assert_eq(awning.modulate.a, 1.0, "and a whole awning")
	var hazards := crossing.get_node(^"Hazards") as CrossingHazards
	var behind: int = 0
	while crossing.elapsed_s < 7.9:
		_run(crossing, STEP_S)
		for rect: Rect2 in hazards.drawn_rects():
			if crossing.sail.mast.cloth_rect().intersects(rect):
				behind += 1
				assert_almost_eq(cloth.modulate.a, ClothSight.THROUGH, 0.01, "the rock is seen through it at %.2f" % crossing.elapsed_s)
				assert_almost_eq(awning.modulate.a, ClothSight.THROUGH, 0.01)
	assert_gt(behind, 5, "it did come down behind the sail")
	_run(crossing, 3.0)
	assert_eq(cloth.modulate.a, 1.0, "closed again")
	assert_eq(awning.modulate.a, 1.0)


func test_flotsam_goes_by_beside_the_picture_and_is_taken_where_it_was() -> void:
	for route: StringName in DECKS:
		for lane: int in [2, -2]:
			var beat := CrossingBeat.create(6.0, K.FLOTSAM, lane)
			var crossing := _make(route, [beat] as Array[RefCounted])
			var hazards := crossing.get_node(^"Hazards") as CrossingHazards
			var place: float = crossing.beat_center(beat).x
			while crossing.elapsed_s < 7.2:
				_run(crossing, STEP_S)
				assert_almost_eq(crossing.beat_center(beat).x, place, 0.01, "its place in the rules is what it was")
				var look := hazards.piece_look(beat)
				var hull: Rect2 = CrossingRide.drawn_rect(crossing, 0)
				var at: Rect2 = Rect2(Vector2(look["at"]) + hazards.global_position, (look["region"] as Rect2).size)
				if crossing.elapsed_s > 5.6 and hull.intersects(at):
					fail_test("%s: a piece in lane %d is under the hull at %.2f s" % [route, lane, crossing.elapsed_s])
					break
			assert_lt(absf(CrossingHits.of(crossing).aside_of(crossing, place, 8.0, crossing.elapsed_s - 6.0)), 25.0, "%s: a few px, no more" % route)


func test_a_sight_the_crew_steers_to_goes_by_beside_them() -> void:
	var crossing := _make(&"raft")
	var sights := crossing.get_node(^"Sights") as CrossingSights
	var widest: SeaSightData = sights.table.sights[0]
	for sight: SeaSightData in sights.table.sights:
		if sight.region.size.x > widest.region.size.x:
			widest = sight
	var entry: Dictionary = {"sight": widest, "time_s": crossing.elapsed_s, "lane": sights.table.lane_tiles.x, "peer": 1}
	for steered: float in [0.0, 2.0, 4.0, 6.0]:
		crossing.steer.position = steered
		var hull: Rect2 = CrossingRide.drawn_rect(crossing, 0)
		var at: Vector2 = sights.spot_of(entry, crossing)
		assert_gte(at.x - widest.region.size.x / 2.0, hull.end.x, "steered %d tiles over to it" % int(steered))


func test_a_swimmer_holds_the_hull_that_is_drawn_and_leaves_it_little_by_little() -> void:
	for route: StringName in DECKS:
		var crossing := _make(route)
		var deck: Rect2 = crossing.deck_rect()
		var hull: Rect2 = CrossingRide.drawn_rect(crossing, 0)
		var east: Vector2 = Vector2(deck.end.x + 1.0, deck.get_center().y)
		assert_gte((east + CrossingRide.beside(crossing, 1, east)).x, hull.end.x, "%s: east" % route)
		var west: Vector2 = Vector2(deck.position.x - 1.0, deck.get_center().y)
		assert_lte((west + CrossingRide.beside(crossing, 1, west)).x, hull.position.x, "%s: west" % route)
		var south: Vector2 = Vector2(deck.get_center().x, deck.end.y + 1.0)
		assert_gte((south + CrossingRide.beside(crossing, 1, south)).y, hull.end.y, "%s: south" % route)
		var north: Vector2 = Vector2(deck.get_center().x, deck.position.y - 1.0)
		assert_eq(CrossingRide.beside(crossing, 1, north), Vector2.ZERO, "%s: they go under it to the north" % route)
		for way: Vector2 in [Vector2.RIGHT, Vector2.DOWN, Vector2(1.0, 1.0)]:
			var from: Vector2 = deck.get_center()
			var last: Vector2 = from + CrossingRide.beside(crossing, 1, from)
			for px: int in range(1, 120):
				var place: Vector2 = from + way * px
				var drawn: Vector2 = place + CrossingRide.beside(crossing, 1, place)
				assert_true((drawn - last).dot(way) > -0.01 and drawn.distance_to(last) < 4.0, "%s: no jump at %s" % [route, place])
				last = drawn
			assert_eq(last, from + way * 119.0, "%s: in their own place out there" % route)


func test_solo_whoever_falls_in_is_drawn_there_and_has_not_moved() -> void:
	var crossing := _make(&"raft")
	var body := crossing.body_of(1)
	crossing.throw_in(1)
	var edge := Vector2(crossing.deck_rect().end.x + 1.0, crossing.deck_center().y)
	body.global_position = edge
	_draw(crossing, STEP_S)
	var look := body.get_node(^"Look") as PlayerLook
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER)
	assert_eq(look.ride_px, CrossingRide.beside(crossing, 1, edge), "drawn at the tube's side")
	assert_gt(look.ride_px.x, 8.0)
	assert_eq(body.global_position, edge, "the body is where the rules have it")


func test_nothing_of_the_turtle_covers_the_fin_that_circles_her() -> void:
	var frames := StructureArtData.standard().deck_frames(GameState.content.get_entry(&"routes", &"turtle") as RouteData)
	# One tile off the deck's side, at the height of its middle: the fin and the back under it.
	var out: float = CrossingRig.make(self, &"turtle", 1, 100.0, 60.0).deck_rect().size.x / 2.0 + Crossing.TILE_PX
	for state: StringName in [StructureArt.RAFT_WHOLE, StructureArt.RAFT_WORN, StructureArt.RAFT_BREAKING]:
		var image: Image = frames.get_frame_texture(state, 0).get_image()
		for side: int in [-1, 1]:
			for y: int in range(-6, 6):
				for x: int in range(-2, 3):
					var pixel := Vector2i((Vector2(image.get_size()) / 2.0 + Vector2(side * out + x, y)).floor())
					assert_lt(image.get_pixelv(pixel).a, 0.5, "%s: %s" % [state, pixel])


func test_the_tow_line_lies_over_the_sail_and_is_made_fast_to_the_mast() -> void:
	for sails: bool in [false, true]:
		var fitted: Array[StringName] = []
		if sails:
			fitted.append(&"raft_vela")
		var crossing := _make(&"raft", [CrossingBeat.create(1.0, K.FISHERMAN, 0)] as Array[RefCounted], fitted)
		_run(crossing, 3.0)
		var boat: CrossingFishermanLook = null
		for child: Node in crossing.get_children():
			if child is CrossingFishermanLook:
				boat = child as CrossingFishermanLook
		assert_eq(FishermanTow.phase(crossing), FishermanTow.Phase.TOWING)
		var points: PackedVector2Array = boat.rope_points()
		assert_gt(points.size(), 1, "his line is on")
		if points.is_empty():
			continue
		assert_gt(DrawOrder.absolute_z(boat.line), SailPoint.CLOTH_Z, "over the cloth")
		assert_lt(DrawOrder.absolute_z(boat.line), SailPoint.MAST_Z, "under the mast")
		if sails:
			assert_almost_eq(points[-1].x, crossing.sail.mast.global_position.x, 4.0, "to the mast")
		else:
			assert_almost_eq(points[-1].y, crossing.deck_rect().position.y, 6.0, "to the bow")


func test_a_hooked_fish_comes_up_to_the_stern_and_not_onto_the_planks() -> void:
	for route: StringName in DECKS:
		var crossing := _make(route)
		var point := TrollPoint.new()
		point.crossing = crossing
		crossing.add_child(point)
		point.global_position = crossing.deck_center() + Vector2(0.0, 14.0)
		var hull: Rect2 = CrossingRide.drawn_rect(crossing, 0)
		assert_gt(point.global_position.y + point._near_px(), hull.end.y, "%s" % route)


func test_the_manchineel_stands_on_a_foot_shade_and_not_on_a_rafts() -> void:
	var entry: CreatureArtEntry = (load("res://assets/art/creatures/creature_art.tres") as Resource).get("entries").get(&"manzanillo_arbol") as CreatureArtEntry
	assert_not_null(entry)
	if entry == null:
		return
	var shadow := (load("res://scenes/art/shadow.tscn") as PackedScene).instantiate() as DropShadow
	autofree(shadow)
	shadow.size = entry.shadow_size
	assert_eq(shadow.texture.get_size(), Vector2(30.0, 11.0), "smaller than its crown: no shade to stand in")
