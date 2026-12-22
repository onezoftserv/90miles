extends GutTest
## el-paso-parejo: the HUD keeps the list of its windows instead of walking its whole tree for each
## piece that asks, and asks nothing for a band with no boat on it. A lone offline player's HUD.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")

var hud: RunHud
var session: CoopSession


func before_each() -> void:
	session = (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	session.climate = ClimateState.new()
	add_child_autofree(session)
	session.start()
	session.body(CoopSession.HOST_ID).player_input.enabled = false
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)


# The windows found by walking the whole HUD, as `panel_rects` did before it kept a list.
func _walked(node: Node, into: Array[PanelContainer]) -> Array[PanelContainer]:
	for child: Node in node.get_children():
		if child == hud.prompt or child == hud.craft_list or child == hud.sign_note:
			continue
		if child is PanelContainer:
			into.append(child as PanelContainer)
		_walked(child, into)
	return into


func _check(why: String) -> void:
	assert_eq(hud.panel_boxes(), _walked(hud, []), why)


func _window() -> PanelContainer:
	var box := PanelContainer.new()
	box.theme_type_variation = RunHud.HUD_PANELS[0]
	box.size = Vector2(20.0, 10.0)
	return box


func test_the_kept_windows_are_the_huds_own_as_they_come_and_go() -> void:
	_check("as bound")
	assert_gt(hud.panel_boxes().size(), 3, "the HUD has windows")
	var holder := Control.new()
	var box := _window()
	holder.add_child(box)
	hud.add_child(holder)
	_check("a window came inside another piece")
	assert_has(hud.panel_boxes(), box)
	assert_has(hud.panel_rects(), box.get_global_rect())
	holder.visible = false
	assert_does_not_have(hud.panel_rects(), box.get_global_rect(), "a hidden window covers nothing")
	holder.visible = true
	assert_has(hud.panel_rects(), box.get_global_rect())
	hud.remove_child(holder)
	_check("the piece that held it left")
	assert_does_not_have(hud.panel_boxes(), box)
	hud.add_child(holder)
	box.queue_free()
	await wait_process_frames(2)
	_check("the window was freed")
	hud.panel_rects()
	holder.queue_free()


func test_a_window_that_leaves_for_another_parent_is_let_go() -> void:
	var box := _window()
	hud.add_child(box)
	assert_has(hud.panel_boxes(), box)
	box.reparent(self)
	_check("moved out of the HUD")
	assert_does_not_have(hud.panel_boxes(), box)
	box.reparent(hud)
	assert_has(hud.panel_boxes(), box)
	box.free()
	_check("freed at once")


func test_a_window_asked_for_as_it_leaves_is_not_kept() -> void:
	var box := _window()
	hud.add_child(box)
	box.tree_exited.connect(func() -> void: hud.panel_rects())
	box.free()
	_check("nothing freed is left in the list")
	hud.panel_rects()


func test_the_windows_are_right_after_the_hud_itself_left_and_came_back() -> void:
	hud.panel_boxes()
	remove_child(hud)
	var box := _window()
	hud.add_child(box)
	add_child(hud)
	_check("a window added while the HUD was away")
	assert_has(hud.panel_boxes(), box)


func test_a_band_with_no_boat_asks_for_no_windows() -> void:
	var asked: Array[int] = [0]
	hud.patrol_horizon.avoid = func() -> Array[Rect2]:
		asked[0] += 1
		return []
	hud.patrol_horizon.tick()
	assert_eq(hud.patrol_horizon.mark_count(), 0)
	assert_eq(asked[0], 0)
