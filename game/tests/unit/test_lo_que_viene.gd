extends GutTest
## lo-que-viene (ui-shell "What is coming is drawn"), with exactly 1 player, offline: the crossing's strip
## carries the two shores and what the viewer rides, the tide's post shows every height, the patrol boat
## stands in a window of its own clear of the others, and the squall comes as a bank of clouds.

const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")

var _theme: Theme = preload("res://scenes/ui/theme/game_theme.tres")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(200.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _strip(route_id: StringName) -> CrossingHud:
	var hud := CrossingRig.make(self, route_id, 1, 100.0, 60.0).get_node("Hud") as CrossingHud
	hud.local_peer = 1
	return hud


func _sheet(icon: StringName) -> Texture2D:
	return _theme.get_icon(icon, PatrolHorizon.ICON_TYPE)


func test_every_vessel_has_its_picture() -> void:
	var sheet: Texture2D = _sheet(CrossingHud.MARKS)
	assert_eq(sheet.get_size(), Vector2(CrossingHud.MARK_SIZE.x * (CrossingHud.Mark.RIDES + DataEnums.Vessel.size()), CrossingHud.MARK_SIZE.y))


func test_solo_the_strip_shows_what_you_ride_and_the_swimmer_you_become() -> void:
	var hud: CrossingHud = _strip(&"raft")
	var crossing := hud.get_parent() as Crossing
	assert_eq(hud.ride_cell(), CrossingHud.Mark.RIDES + DataEnums.Vessel.RAFT)
	crossing.integrity.broken = true
	assert_eq(hud.ride_cell(), CrossingHud.Mark.RIDES + DataEnums.Vessel.SWIMMERS, "with no raft under them")
	assert_eq(_strip(&"turtle").ride_cell(), CrossingHud.Mark.RIDES + DataEnums.Vessel.TURTLE)


# The dolphins carry whoever swims, with no wood to lose: the strip drew the swimmer alone.
func test_solo_every_way_off_shows_its_own_vessel() -> void:
	for id: StringName in GameState.content.list_ids(&"routes"):
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		var hud: CrossingHud = _strip(id)
		assert_eq(hud.ride_cell(), CrossingHud.Mark.RIDES + int(route.vessel), id)
		hud.get_parent().free()


func test_the_ride_sails_from_one_shore_to_the_other_inside_the_strip() -> void:
	var hud: CrossingHud = _strip(&"raft")
	var crossing := hud.get_parent() as Crossing
	await wait_process_frames(2)
	var inside := Rect2(Vector2.ZERO, CrossingHud.STRIP_RECT.size).grow(-CrossingHud.FOOT_PX)
	var before: float = -1.0
	for share: float in [0.0, 0.25, 0.5, 1.0]:
		crossing.elapsed_s = 60.0 * share
		assert_almost_eq(hud.progress(), share, 0.001)
		var ride: Rect2 = hud.ride_rect()
		assert_true(inside.encloses(ride), "%s at %.2f inside %s" % [ride, share, inside])
		assert_gt(ride.position.x, before, "always on")
		before = ride.position.x


func test_over_the_strait_the_far_shore_is_florida() -> void:
	var hud: CrossingHud = _strip(&"raft")
	assert_eq(hud.shore_cell(), CrossingHud.Mark.AHEAD)
	(hud.get_parent() as Crossing).in_strait = true
	assert_eq(hud.shore_cell(), CrossingHud.Mark.COAST)


func test_the_tides_post_shows_every_step_of_the_last_tide() -> void:
	assert_eq(_sheet(TideMark.SHEET).get_size(), Vector2(TideMark.CELL.x * TideMark.CELLS, TideMark.CELL.y))
	var mark := autofree(TideMark.new()) as TideMark
	for steps: int in range(1, TideMark.CELLS):
		var seen: Array[int] = []
		for step: int in steps + 1:
			mark.show_flood(step, steps, false)
			assert_false(seen.has(mark.cell()), "step %d of %d has a height of its own" % [step, steps])
			seen.append(mark.cell())
		assert_eq(seen[0], 0)
		assert_eq(seen[-1], TideMark.CELLS - 1, "at the last step no sand is left")
	mark.show_tide(true, 0.5, false)
	assert_eq(mark.cell(), 0, "low")
	mark.show_tide(false, 0.5, false)
	assert_eq(mark.cell(), TideMark.HIGH_CELL, "high")


func test_solo_the_tide_is_no_news_at_sea() -> void:
	var session: CoopSession = CrossingRig.make_session(self, 1)
	var built := IslandLayout.build(SANDBAR)
	session.terrain = built.terrain
	session.body(1).terrain = built.terrain
	var keeper := TideKeeper.new()
	keeper.name = TideKeeper.NAME
	session.add_child(keeper)
	keeper.setup(session, built, 7)
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	hud.refresh()
	var mark := hud.get_node(NodePath(TideMark.NAME)) as TideMark
	assert_true(mark.visible, "on the island")
	assert_true(hud.panel_rects().has(mark.get_global_rect()), "and what is drawn over the world keeps clear of it")
	assert_lt(mark.get_index(), hud.sign_note.get_index(), "a page being read lies over it")
	session.body(1).left_island = true
	hud.refresh()
	assert_false(mark.visible, "at sea")


func test_the_patrol_boat_stands_clear_of_the_windows_and_the_view() -> void:
	var windows: Array[Rect2] = [Rect2(4.0, 4.0, 132.0, 66.0), Rect2(173.0, 4.0, 27.0, 24.0), Rect2(206.0, 4.0, 228.0, 26.0)]
	for east: float in [-1000.0, -300.0, -60.0, 0.0, 60.0, 300.0, 1000.0]:
		var left: float = PatrolHorizon.slide(clampf(PatrolHorizon.bearing_x(Vector2(east, -200.0)) - 8.5, PatrolHorizon.edge_px(), 620.0), windows)
		var frame := Rect2(Vector2(left, PatrolHorizon.MARK_TOP_PX), PatrolHorizon.CHIP_SIZE).grow(PatrolHorizon.FRAME_PX)
		assert_true(Rect2(0.0, 0.0, 640.0, 360.0).encloses(frame), "%s whole on the screen" % frame)
		for window: Rect2 in windows:
			assert_false(frame.intersects(window), "%s clear of %s" % [frame, window])


func test_the_clouds_run_the_whole_width() -> void:
	var bank: Texture2D = _sheet(HorizonLine.BANK)
	assert_eq(fmod(HorizonLine.BAND_WIDTH, bank.get_width()), 0.0, "whole pictures side by side")
	assert_eq(float(bank.get_height()), HorizonLine.BAND_HEIGHT)
