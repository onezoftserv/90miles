extends GutTest
## la-marca, solo (art only, no peer): the tide has art of its own in the structures' art data, the
## mark's notched stone (16x16) and the cave chamber's floor, dry and flooded (two 16x16 frames), in
## master palette colours; the tide keeper reads them from there.


func test_the_tide_art_is_in_the_structures_art() -> void:
	var art := StructureArtData.standard()
	assert_not_null(art.tide_mark)
	assert_not_null(art.tide_chamber)
	assert_eq(art.tide_mark.get_size(), Vector2(16, 16), "one tile")
	assert_eq(art.tide_chamber.get_size(), Vector2(32, 16), "two tiles: dry, flooded")


func test_the_frames_differ_dry_and_flooded() -> void:
	var image: Image = StructureArtData.standard().tide_chamber.get_image()
	var dry: Image = image.get_region(Rect2i(0, 0, 16, 16))
	var wet: Image = image.get_region(Rect2i(16, 0, 16, 16))
	assert_ne(dry.get_pixel(3, 3), wet.get_pixel(3, 3), "the rock floor is under water")
	assert_eq(wet.get_pixel(0, 0).a, 1.0, "the chamber fills its tile")
