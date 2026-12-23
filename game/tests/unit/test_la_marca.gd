extends GutTest
## la-marca, solo (art only, no peer): the tide has art of its own in the structures' art data, the
## mark's staff (20x32, a notched stone until los-trastos-de-la-playa) and the cave chamber's floor, dry and
## flooded (a row of 16 tiles each, by the sides on which the chamber goes on: el-farallon), in master
## palette colours; the tide keeper reads them from there.


func test_the_tide_art_is_in_the_structures_art() -> void:
	var art := StructureArtData.standard()
	assert_not_null(art.tide_mark)
	assert_not_null(art.tide_chamber)
	assert_eq(art.tide_mark.get_size(), Vector2(20, 32), "a staff taller than a person")
	assert_eq(art.tide_chamber.get_size(), Vector2(256, 32), "a row of 16 tiles dry, one flooded")


func test_the_frames_differ_dry_and_flooded() -> void:
	var image: Image = StructureArtData.standard().tide_chamber.get_image()
	for sides: int in 16:
		var dry: Image = image.get_region(Rect2i(sides * 16, 0, 16, 16))
		var wet: Image = image.get_region(Rect2i(sides * 16, 16, 16, 16))
		assert_ne(dry.get_pixel(8, 9), wet.get_pixel(8, 9), "sides %d: the rock floor is under water" % sides)
		for at: Vector2i in [Vector2i(0, 0), Vector2i(8, 8), Vector2i(15, 8), Vector2i(8, 15)] as Array[Vector2i]:
			assert_eq(dry.get_pixelv(at).a, wet.get_pixelv(at).a, "sides %d: the water fills the hollow, no more" % sides)
