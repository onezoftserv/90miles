extends GutTest
## art-objetos ("World objects are drawn from frames"): the fifteen world objects that drew
## themselves from rectangles (the fish trap, the drying rack, the bundle, the pot, the Ánimo set
## pieces, the chest, the domino box, the comité's porch, the bottle's wreck, the buried cache, the
## manual's stand and pages, the cave's crevice, the rite's flowers and the promise candle) each have
## a sheet with one frame per look; every look an object picks from its state is a frame of its own
## sheet; the frame stands on the object's feet the way the old drawing did; and with exactly 1
## player, offline, the objects draw from their frames and drawing changes none of their state.

const CELL_16: Vector2 = Vector2(16, 16)


# Each object's sheet (its class's own ART), every look it can draw, and its cell size.
func _sheets() -> Array[Dictionary]:
	return [
		{"name": "nasa", "art": Nasa.ART, "looks": [&"empty", &"baited", &"full", &"full_2", &"robbed"], "cell": Vector2(34, 24)},
		{"name": "tendedero", "art": Tendedero.ART, "looks": [&"rack", &"raw", &"dried"], "cell": Vector2(44, 30)},
		{"name": "jaba_abierta", "art": JabaAbierta.ART, "looks": [&"open", &"load"], "cell": Vector2(28, 20)},
		{"name": "caldero", "art": Caldero.ART, "looks": [&"empty", &"broth_1", &"broth_2", &"broth_3"], "cell": Vector2(18, 14)},
		{"name": "animo_places", "art": AnimoPlace.ART, "looks": [&"shrine", &"wreck", &"stones", &"flower"], "cell": Vector2(48, 44)},
		{"name": "chest", "art": Chest.ART, "looks": [&"closed", &"open"], "cell": Vector2(24, 24)},
		{"name": "domino_box", "art": DominoBox.ART, "looks": [&"locked", &"open"], "cell": Vector2(26, 24)},
		{"name": "comite_post", "art": ComitePost.ART, "looks": [&"dark", &"lit"], "cell": Vector2(48, 56)},
		{"name": "bottle_wreck", "art": BottleWreckLook.ART, "looks": [&"marker"], "cell": Vector2(44, 40)},
		{"name": "buried_cache", "art": BuriedCache.ART, "looks": [&"buried", &"dug"], "cell": Vector2(28, 18)},
		{"name": "manual_stand", "art": ManualStand.ART, "looks": [&"found_0", &"found_1", &"found_2", &"found_3", &"done"], "cell": Vector2(30, 22)},
		{"name": "manual_page", "art": ManualPage.ART, "looks": [&"page"], "cell": Vector2(18, 16)},
		{"name": "cave_cache", "art": CaveCache.ART, "looks": [&"closed", &"opened"], "cell": Vector2(24, 16)},
		{"name": "rite_flowers", "art": RitePoint.ART, "looks": [&"wild", &"laid"], "cell": Vector2(28, 21)},
		{"name": "promise_candle", "art": PromisePoint.ART, "looks": [&"unlit", &"lit"], "cell": Vector2(24, 22)},
	]


func after_each() -> void:
	NetManager.leave()


func test_every_object_has_one_frame_per_look_on_its_own_sheet() -> void:
	for sheet: Dictionary in _sheets():
		var frames := sheet["art"] as SpriteFrames
		assert_not_null(frames, "%s has its frames" % sheet["name"])
		var names := frames.get_animation_names()
		assert_eq(names.size(), (sheet["looks"] as Array).size(), "%s: no frames beyond its looks" % sheet["name"])
		for look: StringName in sheet["looks"]:
			var texture: Texture2D = PropLook.frame_of(frames, look)
			assert_not_null(texture, "%s draws %s" % [sheet["name"], look])
			if texture != null:
				assert_eq(texture.get_size(), sheet["cell"], "%s %s is one cell" % [sheet["name"], look])
			assert_false(frames.get_animation_loop(look), "%s %s is a still look" % [sheet["name"], look])


func test_a_missing_look_draws_nothing() -> void:
	assert_null(PropLook.frame_of(Nasa.ART, &"no_such_look"))
	assert_null(PropLook.frame_of(null, &"empty"))
	var canvas := Node2D.new()
	add_child_autofree(canvas)
	assert_false(PropLook.draw(canvas, Nasa.ART, &"no_such_look", 0.0))


func test_a_frame_stands_on_the_objects_feet() -> void:
	# A 16x16 frame whose ground row is 4 px below the position: centred, its bottom at y 4.
	assert_eq(PropLook.top_left(CELL_16, 4.0), Vector2(-8, -12))
	# An odd width rounds down to whole pixels, and an offset moves it with the object's own part.
	assert_eq(PropLook.top_left(Vector2(15, 10), 0.0), Vector2(-8, -10))
	assert_eq(PropLook.top_left(Vector2(24, 32), 0.0, Vector2(16, -8)), Vector2(4, -40))


func test_the_fish_trap_shows_its_state() -> void:
	var trap := Nasa.new()
	autofree(trap)
	assert_eq(trap.look(), &"empty")
	trap.state = Nasa.State.BAITED
	assert_eq(trap.look(), &"baited")
	trap.state = Nasa.State.FULL
	trap.catch_count = 1
	assert_eq(trap.look(), &"full")
	trap.catch_count = 3
	assert_eq(trap.look(), &"full_2", "two catches or more show two")
	trap.state = Nasa.State.ROBBED
	assert_eq(trap.look(), &"robbed")


func test_the_pot_shows_how_much_is_in_it() -> void:
	var pot := Caldero.new()
	autofree(pot)
	assert_eq(pot.look(), &"empty")
	var expected: Array[StringName] = [&"broth_1", &"broth_2", &"broth_3", &"broth_3"]
	var stew: PackedStringArray = []
	for index: int in expected.size():
		stew.append("pescado")
		pot.stew = Caldero.SEPARATOR.join(stew)
		assert_eq(pot.look(), expected[index], "%d in the pot" % (index + 1))


func test_the_rack_and_the_bundle_draw_one_piece_per_item_up_to_four() -> void:
	assert_eq(Tendedero.hung_drawn(0, 4), 0)
	assert_eq(Tendedero.hung_drawn(2, 4), 2)
	assert_eq(Tendedero.hung_drawn(6, 4), 4, "the rack's slots cap it")
	assert_eq(Tendedero.hung_drawn(6, 8), 4, "the frame has room for four")
	assert_eq(Tendedero.hung_drawn(3, 2), 2)
	# The fourth piece still lies inside the 44 px frame.
	var frame: Texture2D = PropLook.frame_of(Tendedero.ART, &"raw")
	var used: Rect2i = frame.get_image().get_used_rect()
	assert_true(used.end.x + 3 * Tendedero.ART_SLOT_PX <= frame.get_size().x, "four hung pieces fit the rack")
	var lump: Texture2D = PropLook.frame_of(JabaAbierta.ART, &"load")
	var lump_used: Rect2i = lump.get_image().get_used_rect()
	assert_true(lump_used.end.x + 3 * JabaAbierta.ART_SLOT_PX <= lump.get_size().x, "four lumps fit the cloth")


func test_the_set_pieces_and_the_small_finds_show_their_state() -> void:
	var shrine := AnimoPlace.new()
	autofree(shrine)
	shrine.piece_id = AnimoPlace.SHAPE_SHRINE
	assert_eq(shrine.piece_look(), &"shrine")
	shrine.piece_id = AnimoPlace.SHAPE_WRECK
	assert_eq(shrine.piece_look(), &"wreck")
	shrine.piece_id = &"anything_else"
	assert_eq(shrine.piece_look(), &"stones")
	var box := DominoBox.new()
	autofree(box)
	assert_eq(box.look(), &"locked")
	box.set_opened(true)
	assert_eq(box.look(), &"open")
	var cache := BuriedCache.new()
	autofree(cache)
	assert_eq(cache.look(), &"buried")
	cache.dug = true
	assert_eq(cache.look(), &"dug")
	var stand := ManualStand.new()
	autofree(stand)
	for found: int in [0, 1, 2, 3, 5]:
		stand.found = found
		assert_eq(stand.look(), StringName("found_%d" % mini(found, 3)))
	stand.done = true
	assert_eq(stand.look(), &"done")
	var crevice := CaveCache.new()
	autofree(crevice)
	assert_eq(crevice.look(), &"closed")
	crevice.opened = true
	assert_eq(crevice.look(), &"opened")
	var candle := PromisePoint.new()
	autofree(candle)
	assert_eq(candle.look(), &"unlit")
	candle.lit = true
	assert_eq(candle.look(), &"lit")


func test_the_rite_draws_wild_flowers_on_the_shore_only_and_a_laid_one_after_a_rite() -> void:
	var shore := RitePoint.new()
	autofree(shore)
	assert_eq(shore.looks(), [&"wild"] as Array[StringName])
	shore.flowers = 2
	assert_eq(shore.looks(), [&"wild", &"laid"] as Array[StringName])
	var beside := RitePoint.new()
	autofree(beside)
	var memorial := AnimoPlace.new()
	autofree(memorial)
	beside.memorial = memorial
	assert_eq(beside.looks(), [] as Array[StringName], "beside a memorial the place itself is the mark")
	beside.flowers = 1
	assert_eq(beside.looks(), [&"laid"] as Array[StringName])


func test_solo_offline_the_objects_draw_from_their_frames_and_keep_their_state() -> void:
	NetManager.start_solo()
	assert_false(NetManager.is_online(), "one player, offline: no host, no port, no second peer")
	assert_eq(multiplayer.get_peers().size(), 0)
	var yard := Node2D.new()
	add_child_autofree(yard)
	var trap := Nasa.new()
	yard.add_child(trap)
	trap.state = Nasa.State.FULL
	trap.catch_count = 2
	var rack := Tendedero.new()
	rack.position = Vector2(32, 0)
	yard.add_child(rack)
	rack.item_id = &"pescado"
	rack.count = 3
	var box := DominoBox.new()
	box.position = Vector2(64, 0)
	yard.add_child(box)
	var cache := BuriedCache.new()
	cache.position = Vector2(96, 0)
	yard.add_child(cache)
	var page := ManualPage.new()
	page.position = Vector2(128, 0)
	yard.add_child(page)
	var mark := BottleWreckLook.new()
	mark.position = Vector2(160, 0)
	yard.add_child(mark)
	for node: CanvasItem in [trap, rack, box, cache, page, mark]:
		node.queue_redraw()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(trap.state, Nasa.State.FULL, "drawing changes nothing")
	assert_eq(trap.catch_count, 2)
	assert_eq(rack.count, 3)
	assert_false(rack.dried)
	assert_false(box.opened)
	assert_false(cache.dug)
	assert_false(page.found)
	assert_not_null(PropLook.frame_of(Nasa.ART, trap.look()))
	assert_not_null(PropLook.frame_of(DominoBox.ART, box.look()))
	assert_not_null(PropLook.frame_of(BuriedCache.ART, cache.look()))
	assert_not_null(PropLook.frame_of(ManualPage.ART, ManualPage.LOOK))
	assert_not_null(PropLook.frame_of(BottleWreckLook.ART, BottleWreckLook.LOOK))
