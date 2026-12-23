extends GutTest
## ni-lo-del-otro (ui-shell "Marks at the view's edge keep clear of what is said") with exactly 1 player,
## offline: what somebody else on the island says is read whole: the arrow to the raft, the teammates'
## arrows and the smoke inland all keep off it, as they keep off what the player says.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const LINE: String = "Me echan polvo de café en la cabeza y cuela. Un techo, o al agua."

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


func test_solo_what_somebody_else_says_is_not_covered_either() -> void:
	await wait_process_frames(2)
	assert_eq(hud.arrow_avoid_rects().size(), hud.panel_rects().size(), "nobody speaks")
	var other := Node2D.new()
	session.add_child(other)
	other.global_position = session.body(1).global_position + Vector2(40.0, 0.0)
	var bubble: SpeechBubble = session.show_bubble(other, LINE)
	await wait_process_frames(2)
	var said: Array[Rect2] = hud.said_rects()
	assert_eq(said.size(), 1)
	assert_false(hud.local_bubble_rect().has_area(), "the player says nothing")
	for rects: Array[Rect2] in [hud.arrow_avoid_rects(), hud.pointer_avoid_rects(), hud.mate_avoid_rects()]:
		assert_true(rects.has(said[0]), "it is kept clear")
	assert_eq(hud.smoke.avoid, Callable(hud.pointer_avoid_rects), "by the smoke too")
	session.show_bubble(session.body(1), LINE)
	await wait_process_frames(2)
	assert_eq(hud.said_rects().size(), 2, "and what the player says with it")
	bubble.hide()
	assert_eq(hud.said_rects(), [hud.local_bubble_rect()] as Array[Rect2], "gone, it takes no room")
