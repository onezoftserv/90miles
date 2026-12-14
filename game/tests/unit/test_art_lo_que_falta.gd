extends GutTest
## art-lo-que-falta ("The last drawn shapes have frames"): the tracks, the tide's cave chamber and
## mark, a burning flare and a carried flame, the secret cay's glint and the broken compass each draw
## from frames of their own; every look they pick is a frame; and with exactly 1 player, offline,
## drawing them changes none of their state.


func _sheets() -> Array[Dictionary]:
	var tracks: Array[StringName] = []
	for kind: String in ["catch", "ambush", "cache"]:
		for way: StringName in TrailMark.FACINGS:
			tracks.append(StringName("%s_%s" % [kind, way]))
	var compass: Array[StringName] = [&"dial"]
	for i: int in CompassNeedle.NEEDLE_FRAMES:
		compass.append(StringName("needle_%d" % i))
	return [
		{"name": "trail_marks", "art": TrailMark.ART, "looks": tracks, "cell": Vector2(16, 16)},
		{"name": "cave_chamber", "art": TideKeeper.CHAMBER_ART, "looks": [&"low", &"high"], "cell": Vector2(16, 16)},
		{"name": "tide_post", "art": TideKeeper.POST_ART, "looks": [&"dry", &"wet"], "cell": Vector2(16, 16)},
		{"name": "tide_ticks", "art": TideKeeper.TICK_ART, "looks": [&"warn_1", &"warn_2", &"warn_3"], "cell": Vector2(3, 12)},
		{"name": "flare_burn", "art": LightSpot.FLARE_ART, "looks": [&"burn_a", &"burn_b"], "cell": Vector2(12, 12)},
		{"name": "hand_flame", "art": LightSpot.FLAME_ART, "looks": [&"flame_a", &"flame_b"], "cell": Vector2(5, 7)},
		{"name": "secret_glint", "art": WorldItemLook.GLINT_ART, "looks": [&"small", &"full"], "cell": Vector2(9, 9)},
		{"name": "compass", "art": CompassNeedle.ART, "looks": compass, "cell": CompassNeedle.SIZE},
	]


func after_each() -> void:
	NetManager.leave()


func test_every_look_is_one_still_frame_of_its_own_sheet() -> void:
	for sheet: Dictionary in _sheets():
		var frames := sheet["art"] as SpriteFrames
		assert_not_null(frames, "%s has its frames" % sheet["name"])
		var looks: Array = sheet["looks"]
		assert_eq(frames.get_animation_names().size(), looks.size(), "%s: no frames beyond its looks" % sheet["name"])
		for look: StringName in looks:
			var texture: Texture2D = PropLook.frame_of(frames, look)
			assert_not_null(texture, "%s draws %s" % [sheet["name"], look])
			if texture != null:
				assert_eq(texture.get_size(), sheet["cell"], "%s %s is one cell" % [sheet["name"], look])
				assert_false(texture.get_image().is_invisible(), "%s %s is drawn" % [sheet["name"], look])
			assert_false(frames.get_animation_loop(look), "%s %s is a still look" % [sheet["name"], look])


func test_a_track_faces_the_nearest_of_eight_ways() -> void:
	assert_eq(TrailMark.facing(Vector2.RIGHT), &"e")
	assert_eq(TrailMark.facing(Vector2.DOWN), &"s", "y grows down the screen")
	assert_eq(TrailMark.facing(Vector2(-1.0, -1.0)), &"nw")
	assert_eq(TrailMark.facing(Vector2(1.0, -0.3)), &"e", "a shallow way rounds to the nearest")
	assert_eq(TrailMark.facing(Vector2.ZERO), &"e", "no way at all faces east")
	var mark := TrailMark.new()
	autofree(mark)
	mark.kind = TrailKeeper.End.AMBUSH
	mark.toward = Vector2.UP
	assert_eq(mark.look(), &"ambush_n")
	mark.kind = TrailKeeper.End.CACHE
	mark.toward = Vector2(-1.0, 1.0)
	assert_eq(mark.look(), &"cache_sw")
	mark.kind = TrailKeeper.End.CATCH
	assert_eq(mark.look(), &"catch_sw")


func test_the_needle_shows_the_frame_nearest_its_angle() -> void:
	assert_eq(CompassNeedle.needle_frame(0.0), 0)
	assert_eq(CompassNeedle.needle_frame(PI / 2.0), 4, "south, clockwise on screen")
	assert_eq(CompassNeedle.needle_frame(-PI / 2.0), 12, "north")
	assert_eq(CompassNeedle.needle_frame(PI), 8)
	assert_eq(CompassNeedle.needle_frame(deg_to_rad(10.0)), 0, "10 degrees rounds to east")
	assert_eq(CompassNeedle.needle_frame(deg_to_rad(12.0)), 1, "12 degrees rounds to the next frame")
	assert_eq(CompassNeedle.needle_frame(TAU), 0, "a full turn comes back round")


func test_the_glint_opens_small_then_full() -> void:
	var look := WorldItemLook.new()
	autofree(look)
	assert_eq(look.glint_look(), &"small")
	look.set("_glint_s", WorldItemLook.GLINT_SMALL_S + 0.01)
	assert_eq(look.glint_look(), &"full")
	look.shimmer = true
	assert_eq(look.glint_look(), &"small", "each new shimmer opens small again")


# A solo player's island: the tracks, the chamber, the mark, a flare and a lamp in hand are drawn on
# one peer with no network, and drawing changes none of what they show.
func test_a_solo_player_sees_them_drawn_and_nothing_changes() -> void:
	assert_eq(multiplayer.get_peers().size(), 0, "offline: no other peer")
	var canvas := Node2D.new()
	add_child_autofree(canvas)
	var mark := TrailMark.new()
	mark.kind = TrailKeeper.End.CATCH
	mark.toward = Vector2.LEFT
	mark.visible = true
	canvas.add_child(mark)
	var flare := LightSpot.new()
	flare.source = LightSpot.Source.FLARE
	flare.light_radius_tiles = 3.0
	canvas.add_child(flare)
	var lamp := LightSpot.new()
	lamp.source = LightSpot.Source.CARRIED
	lamp.glow = Color(1.0, 0.82, 0.5)
	canvas.add_child(lamp)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(mark.look(), &"catch_w")
	assert_eq(mark.kind, TrailKeeper.End.CATCH, "drawing leaves the mark as it was")
	assert_eq(flare.source, LightSpot.Source.FLARE)
	assert_eq(flare.light_radius_tiles, 3.0, "drawing leaves the flare's reach alone")
	assert_eq(lamp.glow, Color(1.0, 0.82, 0.5), "the flame is tinted by the glow, not the other way")
