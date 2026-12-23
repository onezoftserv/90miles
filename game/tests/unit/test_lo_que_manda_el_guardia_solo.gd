extends GutTest
## lo-que-manda-el-guardia (ui-shell "What the guard calls out is read whole") with exactly 1 player, offline:
## the arrow to the raft and the other marks at the view's edge keep off a call as they keep off a speech bubble,
## and a call keeps off what anybody on the island is saying, not only off what the player says.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const LINE: String = "Me echan polvo de café en la cabeza y cuela. Un techo, o al agua."
const CALL: String = "Desembarco terminado. Si hay alguien escondido, que diga dónde."

var session: CoopSession
var hud: RunHud


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.body(1).player_input.enabled = false
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)


func after_each() -> void:
	NetManager.leave()


func _somebody(at: Vector2) -> Node2D:
	var node := Node2D.new()
	session.add_child(node)
	node.global_position = session.body(1).global_position + at
	return node


func test_solo_a_call_is_kept_clear_of_by_the_marks_at_the_edge() -> void:
	await wait_process_frames(2)
	assert_eq(hud.said_rects().size(), 0, "nobody speaks")
	hud.call_windows.show_call(_somebody(Vector2(60.0, 0.0)), CALL)
	await wait_process_frames(2)
	var call: Rect2 = hud.call_windows.rect_of(0)
	for rects: Array[Rect2] in [hud.arrow_avoid_rects(), hud.pointer_avoid_rects(), hud.mate_avoid_rects(), hud.shout_avoid_rects()]:
		assert_true(rects.has(call), "it is kept clear")
	hud.call_windows.screen_shown = true
	assert_eq(hud.said_rects().size(), 0, "not drawn, it takes no room")


func test_solo_a_call_does_not_cover_what_somebody_is_saying() -> void:
	await wait_process_frames(2)
	for at: Vector2 in [Vector2(70.0, 8.0), Vector2(70.0, -4.0), Vector2(95.0, 0.0), Vector2(-80.0, 10.0)]:
		var speaker: Node2D = _somebody(at)
		var bubble: SpeechBubble = session.show_bubble(speaker, LINE)
		await wait_process_frames(2)
		var soldier: Node2D = _somebody(at + Vector2(-8.0, 4.0))
		hud.call_windows.show_call(soldier, CALL)
		await wait_process_frames(2)
		var said: Rect2 = hud.bubble_rects()[0]
		assert_false(hud.local_bubble_rect().has_area(), "the player says nothing")
		assert_eq(hud.call_windows.count(), 1)
		assert_false(hud.call_windows.rect_of(0).intersects(said), "%s: the call %s and the line %s" % [at, hud.call_windows.rect_of(0), said])
		bubble.free()
		soldier.free()
		speaker.free()
		await wait_process_frames(2)
