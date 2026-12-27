extends GutTest
## seguir-sin with exactly 1 player, offline: nobody waits, so there is nothing to ask, no call and no window. And who
## counts as being at the keys.

const ME: int = 1


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	NetManager.leave()


func _session() -> CoopSession:
	var session := (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.body(ME).player_input.enabled = false
	return session


func test_alone_there_is_nobody_to_go_on_without() -> void:
	var session := _session()
	var keeper: SeguirSin = SeguirSin.of(session)
	session.body(ME).net.net_idle = true
	assert_eq(keeper.absent(), [] as Array[int], "away from the keyboard, alone: the game waits")
	keeper.ask()
	assert_eq(keeper.calling, [] as Array[int])
	keeper.here()
	assert_false(session.body(ME).left_island)
	var hud := (load("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, ME, true)
	assert_null(hud.get_node_or_null(NodePath(LunaCall.NODE_NAME)))


func test_what_counts_as_somebody() -> void:
	var stick := InputEventJoypadMotion.new()
	stick.axis_value = 0.1
	assert_false(LunaCall.is_somebody(stick), "a stick that drifts")
	stick.axis_value = -0.9
	assert_true(LunaCall.is_somebody(stick))
	assert_true(LunaCall.is_somebody(InputEventKey.new()))
	assert_true(LunaCall.is_somebody(InputEventScreenTouch.new()))


func test_a_slow_mouse_is_somebody_and_a_shaken_table_is_not() -> void:
	var moon: LunaCall = autofree(LunaCall.new())
	var moved := InputEventMouseMotion.new()
	moved.screen_relative = Vector2(2.0, 0.0)
	moon._heard(moved)
	assert_lt(moon._mouse_px, LunaCall.MOUSE_PX)
	moon._process(LunaCall.MOUSE_S)
	assert_eq(moon._mouse_px, 0.0, "a nudge now and then never adds up")
	for step: int in 6:
		moon._heard(moved)
	assert_gte(moon._mouse_px, LunaCall.MOUSE_PX, "two pixels a frame do")
