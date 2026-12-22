extends GutTest
## art-destilador (art-pass "The solar still is drawn from frames"): the still has a sheet with one
## 30x22 frame per look (empty, empty_drip, one, one_drip, two); every look it picks from its cups
## and its drip is a frame of that sheet; its feet stand where the old drawing's stood; and with
## exactly 1 player, offline, a still in the sun draws from its frames and drawing changes nothing.

const STILL_SCENE: PackedScene = preload("res://scenes/structures/destilador.tscn")
const LOOKS: Array[StringName] = [&"empty", &"empty_drip", &"one", &"one_drip", &"two"]
const CELL: Vector2 = Vector2(30, 22)


func after_each() -> void:
	NetManager.leave()


func _still() -> SolarStill:
	var still := STILL_SCENE.instantiate() as SolarStill
	still.climate = ClimateState.new()
	still.climate.phase = DataEnums.DayPhase.DAY
	still.terrain = GridTerrain.new()
	still.position = IslandLayout.cell_center(Vector2i.ZERO)
	add_child_autofree(still)
	still.set_physics_process(false)
	return still


func test_the_still_has_one_frame_per_look_on_its_own_sheet() -> void:
	var frames: SpriteFrames = SolarStill.ART
	assert_not_null(frames)
	assert_eq(frames.get_animation_names().size(), LOOKS.size(), "no frames beyond its looks")
	for look: StringName in LOOKS:
		var texture: Texture2D = PropLook.frame_of(frames, look)
		assert_not_null(texture, "it draws %s" % look)
		if texture != null:
			assert_eq(texture.get_size(), CELL, "%s is one cell" % look)
		assert_false(frames.get_animation_loop(look), "%s is a still look" % look)


func test_the_look_follows_the_cups_and_the_drip() -> void:
	var still := SolarStill.new()
	autofree(still)
	assert_eq(still.look(), &"empty")
	still.dripping = true
	assert_eq(still.look(), &"empty_drip")
	still.cups = 1
	assert_eq(still.look(), &"one_drip")
	still.dripping = false
	assert_eq(still.look(), &"one")
	still.cups = 2
	assert_eq(still.look(), &"two")
	still.dripping = true
	assert_eq(still.look(), &"two", "a full still has no drip frame")
	still.cups = 5
	assert_eq(still.look(), &"two", "more cups than looks show the last")


func test_the_frame_stands_where_the_old_drawing_stood() -> void:
	# The old drawing's feet were 1 px below the still's position, centred on it; the wider one's too.
	assert_eq(PropLook.top_left(CELL, SolarStill.ART_FOOT_PX), Vector2(-15, -21))


func test_solo_offline_a_still_in_the_sun_draws_from_its_frames_and_keeps_its_state() -> void:
	NetManager.start_solo()
	assert_false(NetManager.is_online(), "one player, offline: no host, no port, no second peer")
	assert_eq(multiplayer.get_peers().size(), 0)
	var still := _still()
	for i: int in 160:
		still.advance(1.0)
	assert_eq(still.cups, 1, "160 s of sun give one cup")
	assert_true(still.dripping, "it still counts toward the next")
	var sun_before: float = still.sun_s
	still.queue_redraw()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(still.cups, 1, "drawing changes nothing")
	assert_eq(still.sun_s, sun_before)
	assert_eq(still.look(), &"one_drip")
	assert_not_null(PropLook.frame_of(SolarStill.ART, still.look()))
