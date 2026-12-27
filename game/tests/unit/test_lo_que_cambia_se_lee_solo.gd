extends GutTest
## lo-que-cambia-se-lee with exactly 1 player, offline: what changed for them ("-5 Energía") is written neither under a
## call's window nor on the arrow to the raft; a call that comes over it later finds it going, and what nobody can have
## read yet is written again beside the call.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const FRAME: float = 1.0 / 60.0
const LOST: String = "-5 Energía"
const CALL: String = "¡En el patio no hay olas, animal!"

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
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	hud.set_process(false)
	hud.prompt.set_physics_process(false)
	hud.call_windows.set_process(false)
	floats = hud.floats
	floats.set_process(false)
	floats.step(FRAME)


func after_each() -> void:
	hud.free()
	Letra.size = Letra.Size.NORMAL
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()


func test_solo_what_changes_is_not_written_under_a_call() -> void:
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE] as Array[Letra.Size]:
		Letra.size = size
		# Whoever calls stands at every height by the player, so the window is over them, on them and under them.
		for off: float in [-70.0, -45.0, -20.0, 0.0, 30.0] as Array[float]:
			var caller: Node2D = await _somebody(Vector2(-20.0, off))
			hud.call_windows.show_call(caller, CALL)
			floats.float_over(me, LOST, Color.WHITE)
			var read: int = 0
			for _step: int in 40:
				hud.call_windows.tick(FRAME)
				floats.step(FRAME)
				var row: Rect2 = floats.rect_of(me, LOST)
				read += 1 if row.has_area() else 0
				assert_false(row.intersects(hud.call_windows.rect_of(0)), "from %s: %s under %s" % [off, row, hud.call_windows.rect_of(0)])
			assert_eq(read, 40, "and it is there to be read")
			caller.free()
			hud.call_windows.tick(FRAME)
			for _step: int in 120:
				floats.step(FRAME)


func test_solo_a_call_that_comes_later_finds_it_going() -> void:
	floats.float_over(me, LOST, Color.WHITE)
	for _step: int in roundi((ChangeFloats.UNREAD_S + 0.1) / FRAME):
		floats.step(FRAME)
	await _call_over(floats.rect_of(me, LOST))
	for _step: int in ceili(ChangeFloats.GO_STEP_S * ChangeFloats.GO_STEPS / FRAME) + 2:
		floats.step(FRAME)
	assert_eq(floats.texts_over(me), PackedStringArray(), "gone in three steps")


func test_solo_what_nobody_can_have_read_yet_is_written_again_beside_the_call() -> void:
	floats.float_over(me, LOST, Color.WHITE)
	for _step: int in 3:
		floats.step(FRAME)
	await _call_over(floats.rect_of(me, LOST))
	for step: int in 30:
		floats.step(FRAME)
		var row: Rect2 = floats.rect_of(me, LOST)
		assert_true(row.has_area())
		assert_false(row.intersects(hud.call_windows.rect_of(0)), "at step %d" % step)


func test_solo_what_changes_is_not_written_on_the_arrow_to_the_raft() -> void:
	var site := Node2D.new()
	site.name = &"RaftSite"
	session.add_child(site)
	# At the edge of an island the picture stops, and whoever stands at its foot has the arrow to the raft over their head.
	for at: Vector2 in [Vector2(320.0, 300.0), Vector2(320.0, 312.0), Vector2(320.0, 324.0), Vector2(320.0, 336.0)] as Array[Vector2]:
		me.global_position += at - _on_hud(me)
		site.global_position = me.global_position + Vector2(0.0, 900.0)
		assert_almost_eq(_on_hud(me), at, Vector2.ONE)
		hud.site_arrow.tick()
		assert_true(hud.site_arrow.shown() and hud.site_arrow.picture_rect().has_area())
		floats.float_over(me, LOST, Color.WHITE)
		for _step: int in 40:
			floats.step(FRAME)
			var row: Rect2 = floats.rect_of(me, LOST)
			assert_true(row.has_area())
			assert_false(row.intersects(hud.site_arrow.arrow_rect(false)), "%s on the arrow" % row)
			assert_false(row.intersects(hud.site_arrow.picture_rect()), "%s on its picture" % row)
		for _step: int in 120:
			floats.step(FRAME)


func _on_hud(thing: Node2D) -> Vector2:
	return hud.world_to_hud(thing.get_global_transform_with_canvas().origin)


# Somebody of the island's at `off` from the player.
func _somebody(off: Vector2) -> Node2D:
	var one := Node2D.new()
	session.add_child(one)
	one.global_position = me.global_position + off
	await wait_process_frames(1)
	return one


# A call whose window comes over `row`.
func _call_over(row: Rect2) -> void:
	var caller: Node2D = await _somebody(Vector2.ZERO)
	hud.call_windows.avoid = func() -> Array[Rect2]: return []
	hud.call_windows.bodies = func() -> Array[Rect2]: return []
	hud.call_windows.to_hud = func(_at: Vector2) -> Vector2: return Vector2(row.get_center().x, row.end.y + CallWindows.TAIL_PX + 4.0)
	hud.call_windows.show_call(caller, CALL)
	assert_true(hud.call_windows.rect_of(0).intersects(row), "it comes over it")
