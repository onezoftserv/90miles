extends GutTest
## tu-sed-es-tuya: what changed for a friend who stands under a window of this player's HUD is not written on it, where
## "+9 Sed" over one's own meters reads as one's own thirst. With exactly 1 player, offline, what changed for them is
## always written; and a friend is never missed for it where there is room. Whoever is dead and watches a friend has that
## friend's meters in the window, and reads what changes for them.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const FRAME: float = 1.0 / 60.0
const FRIEND: int = 7

var session: CoopSession
var hud: RunHud
var me: PlayerBody
var floats: ChangeFloats


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.spawn_points = [Vector2(320.0, 180.0)] as Array[Vector2]
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	_show_hud(true)


func after_each() -> void:
	hud.free()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()


func test_solo_what_changed_is_written_even_with_no_room_for_it() -> void:
	await wait_process_frames(2)
	floats.step(FRAME)
	floats.avoid = func() -> Array[Rect2]: return [ChangeFloats.VIEW]
	floats.float_over(me, "+9 Sed", Color.WHITE)
	floats.step(FRAME)
	assert_eq(floats.texts_over(me), PackedStringArray(["+9 Sed"]), "it is their own, and they are drawn there")
	assert_true(floats.rect_of(me, "+9 Sed").has_area())


func test_what_changed_for_a_friend_under_the_meters_is_not_written_on_them() -> void:
	var friend: PlayerBody = await _friend()
	var meters: Rect2 = _meters()
	assert_true(meters.has_area())
	await _stand(friend, meters.get_center())
	for text: String in ["+9 Sed", "+10 Energía", "-1 Cuchillo"] as Array[String]:
		floats.float_over(friend, text, Color.WHITE)
	for _step: int in 90:
		floats.step(FRAME)
		assert_eq(floats.texts_over(friend), PackedStringArray(), "nothing of theirs over one's own meters")


func test_a_friend_with_room_beside_a_window_is_told_there() -> void:
	var friend: PlayerBody = await _friend()
	var meters: Rect2 = _meters()
	await _stand(friend, Vector2(meters.end.x + 60.0, meters.end.y + 40.0))
	floats.float_over(friend, "+9 Sed", Color.WHITE)
	for _step: int in 40:
		floats.step(FRAME)
		var row: Rect2 = floats.rect_of(friend, "+9 Sed")
		assert_true(row.has_area())
		assert_false(row.intersects(_meters()))


func test_whoever_watches_a_friend_reads_what_changes_for_them() -> void:
	hud.free()
	_show_hud(false)
	var watched: PlayerBody = await _friend()
	session._add_player(FRIEND + 1)
	var other: PlayerBody = session.body(FRIEND + 1)
	other.player_input.enabled = false
	me.meters.health = 0.0
	me.meters.dead = true
	hud.spectate.update()
	hud.spectate._watched = watched
	assert_eq(hud.spectate.watched(), watched)
	await wait_process_frames(2)
	floats.step(FRAME)
	floats.avoid = func() -> Array[Rect2]: return [ChangeFloats.VIEW]
	for body: PlayerBody in [watched, other] as Array[PlayerBody]:
		body.global_position = me.global_position
		floats.float_over(body, "+9 Sed", Color.WHITE)
	floats.step(FRAME)
	assert_eq(floats.texts_over(watched), PackedStringArray(["+9 Sed"]), "their meters are the ones on show")
	assert_eq(floats.texts_over(other), PackedStringArray(), "and nobody else's")


func _show_hud(alone: bool) -> void:
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	hud.bind(session, CoopSession.HOST_ID, alone)
	hud.prompt.set_physics_process(false)
	floats = hud.floats
	floats.set_process(false)


# The window of this player's own meters.
func _meters() -> Rect2:
	for window: Rect2 in hud.panel_rects():
		if window.has_point(Vector2(30.0, 30.0)):
			return window
	return Rect2()


func _friend() -> PlayerBody:
	session._add_player(FRIEND)
	var friend: PlayerBody = session.body(FRIEND)
	friend.player_input.enabled = false
	await wait_process_frames(2)
	return friend


# The camera is on this player: where their friend stands on the picture is where they stand on the island.
func _stand(friend: PlayerBody, at: Vector2) -> void:
	var mine: Vector2 = floats.to_hud.call(me.get_global_transform_with_canvas().origin)
	friend.global_position = me.global_position + at - mine
	friend.reset_physics_interpolation()
	await wait_process_frames(2)
	assert_almost_eq((floats.to_hud.call(friend.get_global_transform_with_canvas().origin) as Vector2).distance_to(at), 0.0, 3.0)
