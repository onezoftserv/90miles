extends GutTest
## la-carta-entera with exactly 1 player, offline: a call that finds no height free between a found letter and what is
## being said stands beside them, and covers neither. And what changed for the player, written with no room for it, is
## written in rows of its own, never one line on the other.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const FRAME: float = 1.0 / 60.0
const LETTER: String = "A letter from the time capsule: \"In 2000 everybody will have a flying car.\" Almost, kid: it doesn't fly, but it floats."
const CALL: String = "You're not requesting anything, you built it!"
const THANKS: String = "Thanks, asere!"
const SIGHT: String = "From the water you could see a blue hole, off to the southeast, with something shining at the bottom. And not one cave for shade."

var session: CoopSession
var hud: RunHud
var me: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Letra.size = Letra.Size.LARGE
	session = SESSION_SCENE.instantiate() as CoopSession
	session.spawn_points = [Vector2(320.0, 180.0)] as Array[Vector2]
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	hud.prompt.set_physics_process(false)
	hud.floats.set_process(false)
	hud.call_windows.set_process(false)


func after_each() -> void:
	hud.free()
	Letra.size = Letra.Size.NORMAL
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()


func test_solo_a_call_between_a_letter_and_what_is_said_covers_neither() -> void:
	var company: Array[Node2D] = []
	for side: Vector2 in [Vector2(-12.0, 0.0), Vector2(12.0, -14.0)] as Array[Vector2]:
		var one := Node2D.new()
		session.add_child(one)
		one.global_position = me.global_position + side
		company.append(one)
	hud.note_label.show_text(LETTER)
	session.show_bubble(company[1], THANKS, null, 9.0)
	session.show_bubble(me, SIGHT, null, 9.0)
	await wait_process_frames(20)
	hud.call_windows.show_call(company[0], CALL)
	var window: Rect2 = hud.call_windows.rect_of(0)
	assert_false(_has_free_height(window, hud.call_avoid_rects()), "nowhere over or under them is free")
	for _step: int in 90:
		hud.call_windows.tick(FRAME)
		window = hud.call_windows.rect_of(0)
		for kept: Rect2 in hud.call_avoid_rects():
			assert_false(window.intersects(kept), "%s on %s" % [window, kept])
		await wait_process_frames(1)
	assert_true(Rect2(Vector2.ZERO, CallWindows.VIEW).encloses(window))


# Whether a window of this width, over the middle of the picture, has a clear height.
func _has_free_height(window: Rect2, kept: Array[Rect2]) -> bool:
	for y: int in int(CallWindows.BOTTOM_Y - window.size.y):
		var there := Rect2(roundf((CallWindows.VIEW.x - window.size.x) / 2.0) - 12.0, y, window.size.x, window.size.y)
		if not kept.any(func(rect: Rect2) -> bool: return rect.intersects(there)):
			return true
	return false


func test_a_place_beside_is_only_for_a_call_with_no_height_free() -> void:
	var size := Vector2(139.0, 33.0)
	var letter := Rect2(194.0, 50.0, 251.0, 52.0)
	var anchor := Vector2(320.0, 175.0)
	var none: Array[Rect2] = []
	var free: Array[Rect2] = [letter]
	var usual: Rect2 = CallWindows.place(anchor, size, free, none)
	assert_eq(CallWindows.place_off(anchor, size, usual, free, none), usual, "with room over them it is over them")
	var crowd: Array[Rect2] = [Rect2(100.0, 2.0, 310.0, 46.0), letter, Rect2(269.0, 131.0, 101.0, 22.0), Rect2(246.0, 150.0, 147.0, 148.0), Rect2(150.0, 310.0, 340.0, 50.0)]
	usual = CallWindows.place(anchor, size, crowd, none)
	var beside: Rect2 = CallWindows.place_off(anchor, size, usual, crowd, none)
	for kept: Rect2 in crowd:
		assert_false(beside.intersects(kept), "%s on %s" % [beside, kept])
	var everywhere: Array[Rect2] = [Rect2(Vector2.ZERO, CallWindows.VIEW)]
	usual = CallWindows.place(anchor, size, everywhere, none)
	assert_eq(CallWindows.place_off(anchor, size, usual, everywhere, none), usual, "with no place at all it is still said")


func test_solo_what_changed_with_no_room_is_not_written_line_on_line() -> void:
	await wait_process_frames(2)
	var floats: ChangeFloats = hud.floats
	floats.step(FRAME)
	floats.avoid = func() -> Array[Rect2]: return [ChangeFloats.VIEW]
	var texts: Array[String] = ["-1 Cuchillo", "+10 Energía", "+9 Hambre"]
	for text: String in texts:
		floats.float_over(me, text, Color.WHITE)
		for _step: int in 10:
			floats.step(FRAME)
			_rows_stand_apart(floats)
	assert_eq(floats.texts_over(me), PackedStringArray(texts), "all three are up")


func test_solo_under_the_meters_the_lines_go_down_and_stay_in_the_picture() -> void:
	var floats: ChangeFloats = hud.floats
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE] as Array[Letra.Size]:
		Letra.size = size
		hud.refresh()
		await wait_process_frames(3)
		# In the corner of the island the picture stops, and whoever stands there is under their own meters.
		me.global_position += Vector2(60.0, 40.0) - hud.world_to_hud(me.get_global_transform_with_canvas().origin)
		me.reset_physics_interpolation()
		var texts: Array[String] = ["-1 Cuchillo", "+10 Energía", "+9 Hambre"]
		for text: String in texts:
			floats.float_over(me, text, Color.WHITE)
			for _step: int in 10:
				floats.step(FRAME)
				_rows_stand_apart(floats)
				for up: String in floats.texts_over(me):
					assert_true(ChangeFloats.VIEW.encloses(floats.rect_of(me, up)), "%s at %s" % [up, floats.rect_of(me, up)])
		assert_eq(floats.texts_over(me), PackedStringArray(texts), "all three are up")
		for _step: int in 120:
			floats.step(FRAME)


func test_solo_a_call_from_off_the_picture_with_the_middle_full_stands_beside() -> void:
	# As a run of four in large letters had it: the hours, the goal, two bubbles one under the other, and what the hand holds.
	var crowd: Array[Rect2] = [Rect2(4.0, 4.0, 132.0, 142.0), Rect2(232.0, 4.0, 176.0, 24.0), Rect2(238.0, 30.0, 162.0, 20.0), Rect2(522.0, 5.0, 113.0, 98.0), Rect2(200.0, 70.0, 98.0, 65.0), Rect2(259.0, 150.0, 108.0, 133.0), Rect2(231.0, 313.0, 176.0, 14.0), Rect2(152.0, 330.0, 336.0, 26.0), Rect2(491.0, 322.0, 80.0, 33.0)]
	var size := Vector2(249.0, 36.0)
	var far: Rect2 = CallWindows.place_far(size, crowd)
	var sea: Rect2 = CallWindows.place_under(Vector2(320.0, 285.0), size, crowd, true)
	for window: Rect2 in [far, sea] as Array[Rect2]:
		assert_true(Rect2(Vector2.ZERO, CallWindows.VIEW).encloses(window))
		for kept: Rect2 in crowd:
			assert_false(window.intersects(kept), "%s on %s" % [window, kept])
	crowd.remove_at(6)
	assert_eq(CallWindows.place_far(size, crowd).position.x, 196.0, "with room under them it is in the middle")


# Each line that is up has a row to itself.
func _rows_stand_apart(floats: ChangeFloats) -> void:
	var up: PackedStringArray = floats.texts_over(me)
	for i: int in up.size():
		for k: int in i:
			var one: Rect2 = floats.rect_of(me, up[i])
			var other: Rect2 = floats.rect_of(me, up[k])
			assert_gte(absf(one.position.y - other.position.y), floats._stack_px() - 1.0, "%s and %s" % [up[i], up[k]])
