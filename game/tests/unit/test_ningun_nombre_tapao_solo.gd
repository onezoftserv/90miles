extends GutTest
## ningun-nombre-tapao: a friend's name is read whole or is not drawn. What an arrow at the picture's edge writes keeps
## off the names over the friends' heads; a name the side of the picture would cut goes, since its arrow has it; and a
## name goes under the window of what somebody calls out. With exactly 1 player, offline, there is no name anywhere.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const NEAR: int = 7
const FAR: int = 8

var session: CoopSession
var hud: RunHud
var me: PlayerBody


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


func after_each() -> void:
	hud.free()
	Letra.size = Letra.Size.NORMAL
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()


func test_solo_no_name_is_drawn_at_the_edge_nor_over_a_head() -> void:
	_watch(true)
	me.meters.health = 40.0
	await wait_process_frames(3)
	assert_eq(hud.teammate_pointers.pointers().size(), 0, "no arrow")
	assert_eq(hud.name_rects(true), [] as Array[Rect2])


func test_an_arrow_and_its_name_keep_off_the_name_over_a_friends_head() -> void:
	_watch(false)
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE] as Array[Letra.Size]:
		Letra.size = size
		var near: PlayerBody = await _friend(NEAR, "Balsera")
		var far: PlayerBody = await _friend(FAR, "Balsero")
		await _stand(far, Vector2(900.0, 200.0))
		for down: bool in [false, true] as Array[bool]:
			far.meters.downed = down
			for at: Vector2 in [Vector2(610.0, 225.0), Vector2(590.0, 220.0), Vector2(622.0, 214.0), Vector2(560.0, 212.0)] as Array[Vector2]:
				await _stand(near, at)
				var over_head: Array[Rect2] = hud.name_rects(true)
				assert_eq(over_head.size(), 1, "the near one's name is read")
				var arrow: TeammatePointers.Mark = hud.teammate_pointers.pointer_of(FAR)
				assert_not_null(arrow, "the far one always has an arrow")
				if arrow == null or over_head.is_empty():
					continue
				assert_eq(arrow.downed, down)
				assert_false(arrow.rect.intersects(over_head[0]), "the arrow, with %s at %s" % [near.name, at])
				assert_false(arrow.name_rect.intersects(over_head[0]), "its name, at %s" % at)
				assert_true(arrow.name_rect.has_area(), "and it is read, %s, at %s" % ["down" if down else "standing", at])
			far.meters.downed = false


func test_a_name_the_side_of_the_picture_would_cut_is_not_drawn() -> void:
	_watch(false)
	var friend: PlayerBody = await _friend(NEAR, "Balsera")
	var tag := friend.get_node(^"NameTag") as NameTag
	for x: float in [2.0, 638.0] as Array[float]:
		await _stand(friend, Vector2(x, 200.0))
		assert_true(tag.label.visible, "in the picture, at %s, it steps aside and is whole" % x)
	for x: float in [-6.0, -20.0, 646.0, 660.0] as Array[float]:
		await _stand(friend, Vector2(x, 200.0))
		assert_false(tag.label.visible, "no letter of it is left at the edge, at %s" % x)
		assert_true(tag.strip.visible, "the strip goes out with them")
		assert_not_null(hud.teammate_pointers.pointer_of(NEAR), "and the arrow says where they are")


func test_a_name_goes_under_the_window_of_a_call() -> void:
	_watch(false)
	var friend: PlayerBody = await _friend(NEAR, "Balsera")
	var tag := friend.get_node(^"NameTag") as NameTag
	await _stand(friend, Vector2(400.0, 220.0))
	assert_true(tag.label.visible)
	var name_at: Rect2 = hud.name_rects(true)[0]
	var guard := Node2D.new()
	add_child_autofree(guard)
	guard.global_position = friend.global_position
	hud.call_windows.bodies = func() -> Array[Rect2]: return []
	hud.call_windows.show_call(guard, "¡Tú no pides na', que tú lo armaste!")
	# Its bottom is over the speaker's head: moved until it lies on the name.
	await wait_process_frames(2)
	guard.global_position.y += name_at.get_center().y - hud.call_windows.rect_of(0).get_center().y
	await wait_process_frames(3)
	assert_true(hud.call_windows.rect_of(0).intersects(name_at), "the window is on the name")
	assert_false(tag.label.visible, "half a name under a window is not read")
	assert_false(tag.strip.visible)
	guard.global_position.y -= 90.0
	await wait_process_frames(3)
	assert_true(tag.label.visible, "back as the window goes")
	assert_true(tag.strip.visible)


func _watch(alone: bool) -> void:
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	hud.bind(session, CoopSession.HOST_ID, alone)
	hud.prompt.set_physics_process(false)


# A hurt friend, so their name shows.
func _friend(peer: int, called: String) -> PlayerBody:
	if session.body(peer) == null:
		session._add_player(peer)
	session.roster[peer] = called
	var friend: PlayerBody = session.body(peer)
	friend.player_input.enabled = false
	friend.set_physics_process(false)
	friend.meters.health = 40.0
	(friend.get_node(^"NameTag") as NameTag).player_name = called
	await wait_process_frames(2)
	return friend


# The camera is on this player: where their friend stands on the picture is where they stand on the island.
func _stand(friend: PlayerBody, at: Vector2) -> void:
	friend.global_position = me.global_position + at - (hud.world_to_hud(me.get_global_transform_with_canvas().origin) as Vector2)
	friend.reset_physics_interpolation()
	await wait_process_frames(3)
	assert_almost_eq((hud.world_to_hud(friend.get_global_transform_with_canvas().origin) as Vector2).distance_to(at), 0.0, 3.0)
