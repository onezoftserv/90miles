extends GutTest
## el-golpe-dibujado (art-pass "The big swell's crest"): the swell is a breaking wave down the whole sea,
## its face the way it goes, over the sea and under the deck; once landed it rolls on under the vessel,
## thinner, until it is out of the picture (por-donde-viene-la-ola). The machete's trail (art-pass "The cut trail"): one path of mud and not a row of squares.
## Exactly 1 player, offline.

const WEST: int = CrossingBeat.Side.WEST
const EAST: int = CrossingBeat.Side.EAST


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _crossing(side: int) -> Crossing:
	return CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(20.0, CrossingBeat.Kind.SWELL, 0, side)] as Array[RefCounted])


static func _look(crossing: Crossing) -> CrossingSwellLook:
	for child: Node in crossing.get_children():
		if child is CrossingSwellLook:
			return child
	return null


func test_the_sheet_holds_its_frames_and_the_lip_is_foam() -> void:
	var sheet: Image = _look(_crossing(WEST)).texture.get_image()
	assert_eq(Vector2(sheet.get_size()), Vector2(CrossingSwellLook.FRAME_SIZE.x * CrossingSwellLook.FRAMES, CrossingSwellLook.FRAME_SIZE.y))
	for frame: int in CrossingSwellLook.FRAMES:
		var foam: int = 0
		for y: int in sheet.get_height():
			if sheet.get_pixel(int(frame * CrossingSwellLook.FRAME_SIZE.x + CrossingSwellLook.LIP_PX), y).a > 0.0:
				foam += 1
		assert_eq(foam, sheet.get_height(), "frame %d: no gap in the crest where it breaks" % frame)


func test_solo_it_comes_from_its_side_and_reaches_the_deck_as_it_lands() -> void:
	for side: int in [WEST, EAST]:
		var crossing := _crossing(side)
		var look := _look(crossing)
		var way: float = 1.0 if side == WEST else -1.0
		assert_eq(look.crests(), [] as Array[Dictionary], "nothing before it is called")
		CrossingRig.run(crossing, 20.0 - crossing.swell.tuning.lead_s + 0.1)
		var first: Dictionary = look.crests()[0]
		assert_eq(first["way"], way, "its face the way it goes")
		assert_false(first["landed"])
		assert_eq(first["x"], look.crest_x())
		CrossingRig.run(crossing, 5.8)
		var deck: Rect2 = crossing.deck_rect()
		var near: float = deck.position.x if side == WEST else deck.end.x
		assert_lt(absf(float(look.crests()[0]["x"]) - near), Crossing.TILE_PX, "at the deck's near side")


func test_solo_it_rolls_on_under_the_raft_and_out_of_the_picture() -> void:
	var crossing := _crossing(WEST)
	var look := _look(crossing)
	CrossingRig.run(crossing, 20.2)
	var landed: Dictionary = look.crests()[0]
	assert_true(landed["landed"])
	assert_eq(landed["alpha"], 1.0)
	assert_true(is_nan(look.crest_x()), "no crest is coming any more")
	CrossingRig.run(crossing, 3.0)
	var later: Dictionary = look.crests()[0]
	assert_gt(float(later["x"]), float(landed["x"]))
	assert_lt(float(later["alpha"]), 1.0, "thinner")
	assert_gt(float(later["alpha"]), 0.0, "and still seen")
	CrossingRig.run(crossing, 6.0)
	assert_eq(look.crests(), [] as Array[Dictionary], "and gone")
	var deck := crossing.get_node(^"Deck") as Node2D
	assert_lt(look.z_index, deck.z_index, "it passes under the deck")


func test_the_foam_moves() -> void:
	var seen: Dictionary[int, bool] = {}
	for step: int in 20:
		seen[CrossingSwellLook.frame_at(step * 0.05)] = true
	assert_eq(seen.size(), CrossingSwellLook.FRAMES)


func test_the_cut_trail_joins_itself_and_is_whole() -> void:
	var keeper := TrochaKeeper.new()
	autofree(keeper)
	keeper.tuning = TrochaTuning.standard()
	var art: Texture2D = keeper.tuning.trail_art
	assert_eq(art.get_size(), Vector2(16, 3) * TrochaKeeper.TILE, "a column for each way of going on, two rows of marks, and the knot's row")
	for cell: Vector2i in [Vector2i(3, 3), Vector2i(4, 3), Vector2i(4, 4)]:
		keeper._add(cell)
	assert_eq(keeper.sides(Vector2i(3, 3)), 2, "on to the east")
	assert_eq(keeper.sides(Vector2i(4, 3)), 4 + 8, "a corner: south and west")
	assert_eq(keeper.sides(Vector2i(4, 4)), 1, "back to the north")
	assert_eq(keeper.tile_of(Vector2i(4, 4)), Rect2(16, 0, 16, 16))
	assert_eq(keeper.tile_of(Vector2i(4, 3)), Rect2(12 * 16, 16, 16, 16), "its neighbour has other marks")
	assert_eq(keeper.knots(), [] as Array[Vector2i], "three cells of a corner leave nothing uncut between them")
	keeper._add(Vector2i(3, 4))
	assert_eq(keeper.knots(), [Vector2i(4, 4)] as Array[Vector2i], "the middle of a patch of four is mud too")
	var image: Image = art.get_image()
	assert_eq(image.get_pixelv(Vector2i(TrochaKeeper.KNOT.get_center())).a, 1.0, "the knot covers the middle")
	for shape: int in 16:
		for row: int in 2:
			var at := Vector2i(shape, row) * 16
			assert_eq(image.get_pixelv(at + Vector2i(8, 8)).a, 1.0, "mud in the middle of %d" % shape)
			# A chopped stalk may stand on a closed side, a pixel wide; the trail itself goes out six wide.
			var edges: Array[Vector2i] = [Vector2i(5, 0), Vector2i(15, 5), Vector2i(5, 15), Vector2i(0, 5)]
			for side: int in 4:
				var along: Vector2i = Vector2i(1, 0) if side % 2 == 0 else Vector2i(0, 1)
				var mud: bool = range(6).all(func(step: int) -> bool: return image.get_pixelv(at + edges[side] + along * step).a > 0.0)
				assert_eq(mud, (shape & (1 << side)) != 0, "shape %d reaches side %d only where the trail goes on" % [shape, side])
