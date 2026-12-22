extends GutTest
## la-balsa-de-verdad (art-pass "The raft is as big as the people on it"): every deck picture holds the
## 4x2 deck the rules know in its middle and reaches past it, so four people fit; whoever rides stands on
## drawn boards in every state; a swimmer north of it is still seen; its three states cannot be mistaken;
## a raft on the beach lies under whoever walks by; and nothing of it moves a rule. With exactly 1 player,
## offline (no hosting, no port, no second peer), and with 4 on the crossing rig.

const STATES: Array[StringName] = [StructureArt.RAFT_WHOLE, StructureArt.RAFT_WORN, StructureArt.RAFT_BREAKING]
## Integrity share that shows each state.
const SHARES: Array[float] = [1.0, 0.5, 0.2]
const DECK: Vector2 = Vector2(64.0, 32.0)
const PERSON: Vector2i = Vector2i(16, 28)
## The routes whose decks these are.
const ROUTES: Array[StringName] = [&"raft", &"fishing_boat", &"wreck_repair", &"esquife", &"bote_remos", &"bote_familia", &"chalupa", &"almendron", &"turtle"]


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _frames(route_id: StringName) -> SpriteFrames:
	return StructureArtData.standard().deck_frames(GameState.content.get_entry(&"routes", route_id) as RouteData)


func _image(frames: SpriteFrames, state: StringName) -> Image:
	return frames.get_frame_texture(state, 0).get_image()


# Whether the picture is drawn at `at`, in px from the deck's middle.
func _drawn_at(image: Image, at: Vector2) -> bool:
	var pixel := Vector2i((Vector2(image.get_size()) / 2.0 + at).floor())
	return Rect2i(Vector2i.ZERO, image.get_size()).has_point(pixel) and image.get_pixelv(pixel).a8 == 255


func test_every_deck_is_bigger_than_the_people_on_it() -> void:
	for route_id: StringName in ROUTES:
		var frames := _frames(route_id)
		assert_not_null(frames, route_id)
		if frames == null:
			continue
		var used: Rect2i = _image(frames, StructureArt.RAFT_WHOLE).get_used_rect()
		assert_gte(used.size.x, PERSON.x * 4, "%s: four people side by side: %s" % [route_id, used])
		assert_gte(used.size.y, PERSON.y + 16, "%s: more than one person tall: %s" % [route_id, used])
	var raft: Rect2i = _image(_frames(&"raft"), StructureArt.RAFT_WHOLE).get_used_rect()
	assert_gte(raft.size.x, 84, "the balsa, five people across")


func test_every_deck_says_where_it_meets_the_sea() -> void:
	var deck := Rect2(DECK * -0.5, DECK)
	for route_id: StringName in ROUTES:
		var frames := _frames(route_id)
		var size: Vector2 = frames.get_frame_texture(StructureArt.RAFT_WHOLE, 0).get_size()
		var hull: Rect2 = DeckArt.hull(frames, Rect2())
		assert_true(hull.has_area(), "%s names its hull" % route_id)
		assert_true(Rect2(size * -0.5, size).encloses(hull), "%s: the hull is in the picture" % route_id)
		assert_true(hull.position.x <= deck.position.x and hull.end.x >= deck.end.x, "%s: the hull is as wide as the deck" % route_id)
		var row: int = DeckArt.water_row(frames, -1)
		assert_between(float(row) - size.y / 2.0, deck.end.y, hull.end.y + 4.0, "%s: the sea comes up under the deck's near edge" % route_id)
		# The ripple before the bow is in front of something: the raft's bow is square, a boat's is round.
		var ripple: float = DeckArt.bow_px(frames, hull.size.x)
		var bow := _image(frames, StructureArt.RAFT_WHOLE)
		for side: float in [-1.0, 1.0]:
			var before := Vector2(side * (ripple / 2.0 - 2.0), hull.position.y + 8.0)
			assert_true(_drawn_at(bow, before), "%s: the ripple ends before the hull at %s" % [route_id, before])
	# A sheet that names neither is drawn as before.
	var plain := SpriteFrames.new()
	assert_eq(DeckArt.hull(plain, deck), deck)
	assert_eq(DeckArt.water_row(plain, 27), 27)


## What a rider sees of the state of the vessel, worst case: whole beside worn, worn beside breaking.
func test_the_three_states_cannot_be_mistaken() -> void:
	for route_id: StringName in ROUTES:
		var frames := _frames(route_id)
		for at: int in 2:
			var one := _image(frames, STATES[at])
			var next := _image(frames, STATES[at + 1])
			var drawn: int = 0
			var changed: int = 0
			for y: int in one.get_height():
				for x: int in one.get_width():
					if one.get_pixel(x, y).a8 == 0 and next.get_pixel(x, y).a8 == 0:
						continue
					drawn += 1
					if one.get_pixel(x, y) != next.get_pixel(x, y):
						changed += 1
			assert_gt(float(changed) / float(drawn), 0.06, "%s: %s and %s differ" % [route_id, STATES[at], STATES[at + 1]])


func test_four_riders_stand_on_boards_in_every_state() -> void:
	for route_id: StringName in ROUTES:
		var crossing := CrossingRig.make(self, route_id, 4, 100.0, 60.0)
		assert_eq(crossing.deck_rect().size, DECK, "%s: the deck of the rules is what it was" % route_id)
		var frames := _frames(route_id)
		for peer: int in crossing.peers():
			var feet: Vector2 = crossing.body_of(peer).position - crossing.deck_center()
			for state: StringName in STATES:
				for side: float in [-2.0, 2.0]:
					assert_true(_drawn_at(_image(frames, state), feet + Vector2(side, 3.0)), "%s %s: rider %d stands on it at %s" % [route_id, state, peer, feet])
		crossing.queue_free()


## A swimmer thrown north holds on at the deck's north edge, drawn under it: at least their hair shows.
func test_nothing_covers_a_swimmer_north_of_the_deck() -> void:
	for route_id: StringName in ROUTES:
		for state: StringName in STATES:
			var image := _image(_frames(route_id), state)
			for seat: float in [-12.0, 12.0]:
				var covered: int = 0
				for y: int in range(-38, -30):
					for x: int in range(-6, 6):
						if _drawn_at(image, Vector2(seat + x, y)):
							covered += 1
				assert_eq(covered, 0, "%s %s: the head of a swimmer at %d" % [route_id, state, int(seat)])


func test_solo_the_balsa_sails_at_its_size_and_moves_no_rule() -> void:
	assert_false(NetManager.is_online(), "one player, offline: no host, no port, no second peer")
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	assert_eq(crossing.peers().size(), 1)
	await wait_process_frames(2)
	var deck := crossing.get_node(^"Deck") as Sprite2D
	var drawn: Rect2 = deck.get_transform() * deck.get_rect()
	assert_eq(drawn.size, Vector2(96.0, 64.0))
	assert_eq(drawn.get_center(), crossing.deck_center(), "the 4x2 deck in the middle of the picture")
	assert_eq(crossing.deck_rect().size, DECK)
	for at: int in STATES.size():
		crossing.integrity.value = 100.0 * SHARES[at]
		await wait_process_frames(2)
		assert_eq(deck.texture, StructureArtData.standard().raft.get_frame_texture(STATES[at], 0), String(STATES[at]))
	assert_eq(crossing.body_of(1).position - crossing.deck_center(), Vector2(-12.0, 0.0), "the lone rider's place is what it was")


func test_solo_the_mast_stands_before_the_crew_and_its_cloth_behind() -> void:
	var fitted: Array[StringName] = [&"raft_vela", &"raft_toldo"]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [], fitted)
	var mast := crossing.sail.mast
	var cloth := mast.get_node_or_null(^"Cloth") as Node2D
	assert_not_null(cloth, "the sail's cloth is a piece of its own")
	if cloth == null:
		return
	var deck := crossing.get_node(^"Deck") as Sprite2D
	assert_lt(DrawOrder.absolute_z(cloth), DrawOrder.absolute_z(deck), "the cloth behind the deck and everybody on it")
	assert_gt(DrawOrder.absolute_z(mast), DrawOrder.absolute_z(deck), "the mast on the deck")
	assert_lt(DrawOrder.absolute_z(mast), DrawOrder.absolute_z(crossing.body_of(1)), "and under the rider")


## A lone player with the whole raft built up: whether the sail is set, furled or in rags is read at a glance, so
## the toldo's canvas hangs behind it, over the swell, and the stuffed tube before it.
func test_solo_the_awning_never_hides_the_sail() -> void:
	var fitted: Array[StringName] = [&"raft_vela", &"raft_toldo", &"raft_relleno"]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [], fitted)
	await wait_process_frames(2)
	var look := crossing.get_node_or_null(NodePath(RaftFittingsLook.NODE_NAME)) as RaftFittingsLook
	assert_not_null(look, "the fittings are drawn")
	if look == null:
		return
	var cloth: int = DrawOrder.absolute_z(crossing.sail.mast.get_node(^"Cloth") as Node2D)
	var at: Dictionary[Texture2D, int] = {}
	for piece: Node in look.get_children():
		if piece is Sprite2D:
			at[(piece as Sprite2D).texture] = DrawOrder.absolute_z(piece as Sprite2D)
	var toldo: Texture2D = RaftFittingsLook.ART.get_frame_texture(&"toldo", 0)
	var tube: Texture2D = RaftFittingsLook.ART.get_frame_texture(&"relleno", 0)
	assert_true(at.has(toldo) and at.has(tube), "both hang on the raft")
	if not at.has(toldo) or not at.has(tube):
		return
	assert_lt(at[toldo], cloth, "the awning behind the sail")
	assert_gt(at[toldo], AdriftPoint.FLOAT_Z, "and over the sea")
	assert_gt(at[tube], cloth, "the tube before both")
	assert_lt(at[tube], DrawOrder.absolute_z(crossing.get_node(^"Deck") as Sprite2D), "and under the deck")


func test_a_raft_on_the_beach_lies_under_whoever_walks_by() -> void:
	var data := StructureArtData.standard()
	assert_eq(data.underfoot, [StructureArt.KIND_RAFT, StructureArt.KIND_RAFT_SITE] as Array[StringName])
	var theirs := BalserosRaft.new()
	add_child_autofree(theirs)
	assert_eq(theirs.z_index, StructureLook.UNDERFOOT_Z, "the other balseros' raft too")
	assert_eq(theirs.texture.get_size(), Vector2(96.0, 64.0))


## Same raft, the patrol's cross over it: the marked one is told from the empty one by its orange alone.
func test_the_marked_raft_is_the_empty_one_with_an_orange_cross() -> void:
	var empty := ArtChecks.read_png("res://assets/art/structures/balsa_vacia.png")
	var marked := ArtChecks.read_png("res://assets/art/structures/balsa_marcada.png")
	assert_eq(marked.get_size(), empty.get_size())
	var orange: int = 0
	for y: int in marked.get_height():
		for x: int in marked.get_width():
			if marked.get_pixel(x, y) != empty.get_pixel(x, y) and ArtChecks.hex(marked.get_pixel(x, y)) == "#df7126":
				orange += 1
	assert_gt(orange, 150, "a cross that reads from the sea")


func test_a_rock_and_debris_stand_as_wide_as_their_lane_on_the_line_they_hit() -> void:
	var rock := CrossingBeat.create(6.0, CrossingBeat.Kind.ROCK, 2)
	var debris := CrossingBeat.create(8.0, CrossingBeat.Kind.DEBRIS, -2)
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [rock, debris] as Array[RefCounted])
	CrossingRig.run(crossing, 4.0)
	var hazards := crossing.get_node(^"Hazards") as CrossingHazards
	for pair: Array in [[rock, 32], [debris, 16]]:
		var beat := pair[0] as CrossingBeat
		var look: Dictionary = CrossingArt.hazard_look(crossing, beat)
		var size: Vector2 = (look["texture"] as Texture2D).get_size()
		assert_eq(int(size.x), int(pair[1]), "as wide as its lane")
		var centre: Vector2 = (crossing.beat_center(beat) - hazards.global_position).round()
		var at: Vector2 = look["at"]
		assert_eq(at.x + size.x / 2.0, centre.x, "in its lane")
		assert_eq(at.y + size.y, centre.y + 8.0, "its waterline half a tile south of the beat")
	assert_gte(hazards.rock_texture.get_height(), 24, "a rock as tall as a person")


## A shore that looks north, or a strip of sand between the sea and the rock: the raft, its site and its
## fittings lie on the land beside the site, never out on the water.
func test_solo_a_raft_ashore_lies_on_land_on_every_shore() -> void:
	var terrain := GridTerrain.new()
	var at := Vector2i(20, 20)
	assert_eq(StructureArt.land_drop(terrain, at, -1), 0.0, "sand all round: on its own row")
	for x: int in range(10, 31):
		for y: int in range(10, 20):
			terrain.set_cell(Vector2i(x, y), DataEnums.Terrain.SHALLOWS)
	assert_eq(StructureArt.land_drop(terrain, at, StructureArt.land_side(terrain, at)), 32.0, "a north shore: two rows south")
	for y: int in range(10, 31):
		for x: int in range(10, 19):
			terrain.set_cell(Vector2i(x, y), DataEnums.Terrain.DEEP)
	assert_eq(StructureArt.land_side(terrain, at), 1, "one cell of sand to the west, land to the east: east")
	for y: int in range(20, 31):
		for x: int in range(10, 20):
			terrain.set_cell(Vector2i(x, y), DataEnums.Terrain.SHINGLE)
		for x: int in range(22, 31):
			terrain.set_cell(Vector2i(x, y), DataEnums.Terrain.SCRUB)
	assert_eq(StructureArt.land_side(terrain, at), -1, "pebbles to the west, bushes to the east: west")
	var catalog: ContentCatalog = GameState.content
	for place: Array in [[&"mangrove_maze", 3], [&"rock_colony", 4], [&"lighthouse_caridad", 4], [&"storm_family", 5], [&"wreck_freighter", 5], [&"final_sandbar", 6]]:
		var chain := catalog.get_entry(&"chains", place[0]) as ChainData
		for seed_value: int in range(1, 6):
			var built: IslandLayout = IslandSource.reef_island(chain, place[1], seed_value, catalog).built
			if built.raft_site.x < 0:
				continue
			var side: int = StructureArt.land_side(built.terrain, built.raft_site)
			var drop: int = int(StructureArt.land_drop(built.terrain, built.raft_site, side)) / IslandLayout.TILE
			var dry: int = 0
			for under: Vector2i in StructureArt.raft_cells(built.raft_site, side, drop):
				dry += int(not TerrainQuery.is_water(built.terrain.terrain_at(under)))
			assert_gte(dry * 2, StructureArt.RAFT_COLUMNS * StructureArt.RAFT_ROWS, "%s, seed %d: %d of 18 cells dry" % [place[0], seed_value, dry])
