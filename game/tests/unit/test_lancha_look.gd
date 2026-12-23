extends GutTest
## los-lancheros (art-pass "The smugglers' boat beached beside them"): the smugglers' go-fast boat
## art, and the side of the crew it lies on, as pure functions. The solo case (one offline player
## sees it beside them by night, not by day, and it goes with them) is in test_los_lancheros_solo.gd.


func test_the_boat_has_its_frames() -> void:
	var art := LanchaArt.standard()
	assert_not_null(art, LanchaArt.STANDARD_PATH)
	assert_not_null(art.frames)
	assert_true(art.frames.has_animation(LanchaArt.BEACHED), "one loop: beached")
	assert_eq(art.frames.get_frame_count(LanchaArt.BEACHED), 2, "its tarp stirs in two frames")
	for frame: int in 2:
		var texture := art.frames.get_frame_texture(LanchaArt.BEACHED, frame)
		assert_eq(texture.get_size(), Vector2(96, 48), "a 96x48 frame")
	assert_eq(art.frame_width(), 96.0)


func test_its_bow_keeps_off_the_crew_either_side() -> void:
	var art := LanchaArt.standard()
	var east := art.offset_for(1)
	var west := art.offset_for(-1)
	assert_eq(east.x, art.gap_px, "lying east, the frame starts just past their feet")
	assert_eq(west.x + art.frame_width(), -art.gap_px, "lying west, it ends just short of them")
	assert_eq(east.y, west.y, "on the same sand either way")
	assert_lt(east.y, 0.0, "drawn up from their feet")


func test_it_lies_toward_the_nearer_water() -> void:
	var built := IslandLayout.new()
	var terrain := GridTerrain.new()
	terrain.default_terrain = DataEnums.Terrain.BEACH
	built.terrain = terrain
	var crew := Vector2i(10, 10)
	assert_eq(LanchaLook.water_side(built, crew, 6), 1, "no water in reach: east")
	terrain.set_cell(Vector2i(6, 10), DataEnums.Terrain.SHALLOWS)
	assert_eq(LanchaLook.water_side(built, crew, 6), -1, "shallows 4 tiles west")
	terrain.set_cell(Vector2i(13, 10), DataEnums.Terrain.DEEP)
	assert_eq(LanchaLook.water_side(built, crew, 6), 1, "deep water 3 tiles east is nearer")
	terrain.set_cell(Vector2i(7, 10), DataEnums.Terrain.SHALLOWS)
	assert_eq(LanchaLook.water_side(built, crew, 6), 1, "3 tiles each way: east first")
	terrain.set_cell(Vector2i(9, 10), DataEnums.Terrain.SHALLOWS)
	assert_eq(LanchaLook.water_side(built, crew, 6), -1, "the next cell west")
	terrain.set_cell(Vector2i(10, 9), DataEnums.Terrain.DEEP)
	terrain.set_cell(Vector2i(10, 11), DataEnums.Terrain.DEEP)
	assert_eq(LanchaLook.water_side(built, crew, 6), -1, "only the crew's own row counts")
	assert_eq(LanchaLook.water_side(null, crew, 6), 1, "no island: east")


func test_it_is_drawn_behind_the_crew_and_only_once() -> void:
	var npc := GameState.content.get_entry(&"npcs", &"lancheros") as NpcData
	var body := (load("res://scenes/npc/npc.tscn") as PackedScene).instantiate() as NpcBody
	body.setup(npc, null)
	add_child_autofree(body)
	var look := LanchaLook.beside(body, null)
	assert_not_null(look)
	assert_eq(look.get_parent(), body, "a child of their figure, so it shows and goes with them")
	assert_eq(look.get_index(), 0, "drawn before their shadow and figure")
	assert_true(look.is_in_group(&"art_view"), "drawing only")
	assert_same(LanchaLook.beside(body, null), look, "one boat a crew")
	assert_eq(look.side, 1)
	assert_true(look.sprite.flip_h, "lying east, its bow points back west at them")
	assert_eq(look.sprite.offset, LanchaArt.standard().offset_for(1))
	assert_true(look.sprite.is_playing())
	assert_null(LanchaLook.beside(null, null))
