extends GutTest
## lo-que-no-cupo: what becomes of a friend's phrase whose bubble finds no room: ashore, on a raft and with a list open.
## On a session of three with nobody on the line (CrossingRig), and alone.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const LINE: String = "Mañana suelto el pellejo como un majá. Sábila, y huirle al sol."
const DANGER: int = 2
const PAPO: int = 2
const DAYANA: int = 3
const MIDDLE: Vector2 = Vector2(420.0, 200.0)
const VIEW: Vector2 = Vector2(640.0, 360.0)

var hud: RunHud = null
var session: CoopSession = null


func after_each() -> void:
	if is_instance_valid(hud):
		hud.free()


func _bind(run: CoopSession, solo: bool = false) -> void:
	session = run
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	hud.bind(run, CoopSession.HOST_ID, solo)
	for peer: int in run.peer_ids():
		run.body(peer).set_physics_process(false)
	await wait_process_frames(2)


# Whoever launches is off the island, as IslandRoutes keeps it.
func _leave_the_island(riders: Array[int]) -> void:
	var routes := IslandRoutes.new()
	routes.name = "Routes"
	session.add_child(routes)
	for peer: int in riders:
		routes.departed[peer] = &"raft"


# The feet of `body` at this point of the picture.
func _stand_at(body: Node2D, at: Vector2) -> void:
	body.global_position += at - hud.world_to_hud(body.get_global_transform_with_canvas().origin)


func _window(at: Rect2) -> void:
	var paper := Panel.new()
	paper.position = at.position
	paper.size = at.size
	paper.add_to_group(RunHud.AVOID_GROUP)
	hud.add_child(paper)


# La captura's scene, as the host starts it: every living player is held, and the bars are in.
func _caught(backdrop: int = CaptureScene.Backdrop.ISLAND) -> void:
	session.capture.begin_scene.rpc(backdrop)
	session.capture.show_line.rpc(1, "la_captura", "captura_puerto", "rodriguez", 0)
	hud.capture_stage.bars_in = 1.0


func _call_out(peer: int) -> SpeechBubble:
	session.show_quick_chat.rpc(peer, DANGER)
	var bubble := session.body(peer).get_node(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	bubble.set_process(false)
	bubble.refresh()
	return bubble


func test_a_call_on_the_raft_that_finds_no_room_is_read_beside_it() -> void:
	var riders: Array[int] = [CoopSession.HOST_ID, PAPO]
	await _bind(CrossingRig.make_session(self, 3))
	CrossingRig.launch_on(session, &"raft", riders, 60.0, 90.0)
	_leave_the_island(riders)
	await wait_process_frames(2)
	var point: Vector2 = hud.world_to_hud(session.body(PAPO).get_global_transform_with_canvas().origin)
	var cover := Rect2(point - Vector2(60.0, 60.0), Vector2(120.0, 120.0))
	_window(cover)
	var bubble: SpeechBubble = _call_out(PAPO)
	assert_true(bubble.tucked, "a window over all of them")
	hud.party_marks.tick()
	var shout: PartyMarks.Shout = hud.party_marks.shout_of(PAPO, false)
	assert_not_null(shout, "a danger is not lost at sea")
	assert_true(shout.plate.has_area())
	assert_false(shout.plate.intersects(cover))
	assert_true(SiteArrow.frame.encloses(shout.plate))
	for peer: int in riders:
		assert_false(shout.plate.intersects(hud.prompt.body_rect(session.body(peer))), "beside the raft's people, not over them")
	assert_true(shout.octant >= 0, "with an arrow toward who calls")
	var toward: Vector2 = Vector2(SiteArrow.DIRECTIONS[shout.octant]).normalized()
	assert_gt(toward.dot((shout.point - shout.plate.get_center()).normalized()), 0.9)
	var elsewhere: Array[String] = []
	hud.party_marks.said_elsewhere.connect(func(line: String) -> void: elsewhere.append(line))
	session.show_quick_chat.rpc(DAYANA, DANGER)
	assert_null(hud.party_marks.shout_of(DAYANA, false), "who stayed ashore is in another place")
	assert_eq(elsewhere.size(), 1, "and is read in the notice row")


func test_who_watches_the_raft_reads_what_is_said_on_it() -> void:
	var riders: Array[int] = [PAPO, DAYANA]
	await _bind(CrossingRig.make_session(self, 3))
	CrossingRig.launch_on(session, &"raft", riders, 60.0, 90.0)
	_leave_the_island(riders)
	await wait_process_frames(2)
	var elsewhere: Array[String] = []
	hud.party_marks.said_elsewhere.connect(func(line: String) -> void: elsewhere.append(line))
	session.show_quick_chat.rpc(DAYANA, DANGER)
	assert_null(hud.party_marks.shout_of(DAYANA, false), "from the shore it is the notice row")
	assert_eq(elsewhere.size(), 1)
	session.watched = session.body(PAPO)
	session.show_quick_chat.rpc(DAYANA, DANGER)
	assert_not_null(hud.party_marks.shout_of(DAYANA, false), "with Papo's eyes it is said beside them")
	assert_eq(elsewhere.size(), 1)
	session.watched = null


func test_two_at_sea_on_two_boats_are_in_two_places() -> void:
	await _bind(CrossingRig.make_session(self, 3))
	CrossingRig.launch_on(session, &"raft", [CoopSession.HOST_ID] as Array[int], 60.0, 90.0)
	CrossingRig.launch_on(session, &"raft", [PAPO] as Array[int], 60.0, 90.0)
	_leave_the_island([CoopSession.HOST_ID, PAPO, DAYANA])
	await wait_process_frames(2)
	var elsewhere: Array[String] = []
	hud.party_marks.said_elsewhere.connect(func(line: String) -> void: elsewhere.append(line))
	assert_not_null(Crossing.ridden_by(session, PAPO))
	session.show_quick_chat.rpc(PAPO, DANGER)
	assert_null(hud.party_marks.shout_of(PAPO, false))
	assert_eq(elsewhere.size(), 1, "from the other boat, in the notice row")
	session.show_quick_chat.rpc(DAYANA, DANGER)
	assert_null(hud.party_marks.shout_of(DAYANA, false))
	assert_eq(elsewhere.size(), 2, "and from the next shore, where nobody rides")


func test_what_was_said_in_one_place_is_not_read_in_the_next() -> void:
	await _bind(CrossingRig.make_session(self, 3))
	_leave_the_island([])
	var routes := session.get_node(^"Routes") as IslandRoutes
	var elsewhere: Array[String] = []
	hud.party_marks.said_elsewhere.connect(func(line: String) -> void: elsewhere.append(line))
	_stand_at(session.body(PAPO), hud.meters.panel_rect().get_center())
	_call_out(PAPO)
	hud.party_marks.tick()
	assert_true(hud.party_marks.shout_of(PAPO, false).plate.has_area())
	for peer: int in session.peer_ids():
		routes.departed[peer] = &"raft"
	hud.party_marks.tick(0.1)
	routes.departed.clear()
	hud.party_marks.tick(0.1)
	assert_null(hud.party_marks.shout_of(PAPO, false), "they left together, and it was about there")
	assert_eq(elsewhere.size(), 0)
	_call_out(PAPO)
	routes.departed[CoopSession.HOST_ID] = &"raft"
	hud.party_marks.tick(0.5)
	assert_eq(elsewhere, ["%s: ¡Cuidao!" % session.player_name(PAPO)] as Array[String], "one who goes without them still reads it")
	hud.party_marks.tick(0.5)
	assert_eq(elsewhere.size(), 1, "once")


func test_a_cry_from_the_beach_does_not_sail_with_everybody() -> void:
	await _bind(CrossingRig.make_session(self, 2))
	_leave_the_island([])
	var elsewhere: Array[String] = []
	hud.party_marks.said_elsewhere.connect(func(line: String) -> void: elsewhere.append(line))
	_stand_at(session.body(PAPO), hud.meters.panel_rect().get_center())
	_call_out(PAPO)
	hud.party_marks.tick()
	assert_true(hud.party_marks.shout_of(PAPO, false).plate.has_area())
	# As IslandRoutes does it: off the island and aboard in one call, with no frame between.
	var routes := session.get_node(^"Routes") as IslandRoutes
	for peer: int in session.peer_ids():
		routes.departed[peer] = &"raft"
	CrossingRig.launch_on(session, &"raft", [CoopSession.HOST_ID, PAPO] as Array[int], 60.0, 90.0)
	assert_not_null(Crossing.ridden_by(session, PAPO))
	hud.party_marks.tick(0.1)
	assert_null(hud.party_marks.shout_of(PAPO, false), "it was about the beach")
	assert_eq(elsewhere.size(), 0)
	_stand_at(session.body(PAPO), Vector2(320.0, 900.0))
	_call_out(PAPO)
	hud.party_marks.tick(0.1)
	assert_not_null(hud.party_marks.shout_of(PAPO, false), "one said aboard is read aboard")


func test_a_spot_stays_when_who_pointed_has_gone() -> void:
	await _bind(CrossingRig.make_session(self, 3))
	_leave_the_island([])
	var routes := session.get_node(^"Routes") as IslandRoutes
	_stand_at(session.body(DAYANA), MIDDLE)
	hud.party_marks._on_pointed(PAPO, session.to_local(session.body(DAYANA).global_position))
	routes.departed[PAPO] = &"raft"
	hud.party_marks.tick(1.0)
	assert_true(hud.party_marks.shout_of(PAPO, true).plate.has_area(), "the coconut is still here")
	routes.departed[CoopSession.HOST_ID] = &"raft"
	hud.party_marks.tick(1.0)
	assert_null(hud.party_marks.shout_of(PAPO, true), "and this player is not")


func test_the_plates_seconds_are_the_readers() -> void:
	await _bind(CrossingRig.make_session(self, 3))
	_stand_at(session.body(PAPO), hud.meters.panel_rect().get_center())
	_call_out(PAPO)
	# Six times as fast: the host's world while the others play dominoes.
	Engine.time_scale = 6.0
	hud.party_marks.tick(6.0)
	var left: float = hud.party_marks.shout_of(PAPO, false).left_s
	Engine.time_scale = 1.0
	assert_almost_eq(left, PartyMarks.SHOUT_S - 1.0, 0.001)


func test_a_bubble_that_can_be_read_is_enough_with_the_feet_out_of_the_picture() -> void:
	await _bind(CrossingRig.make_session(self, 3))
	_stand_at(session.body(PAPO), Vector2(60.0, VIEW.y + 4.0))
	var bubble: SpeechBubble = _call_out(PAPO)
	assert_false(bubble.tucked, "their head and their words are in it")
	hud.party_marks.tick()
	assert_false(hud.party_marks.shout_of(PAPO, false).plate.has_area(), "not twice")
	_stand_at(session.body(PAPO), Vector2(60.0, VIEW.y + 90.0))
	bubble.refresh()
	hud.party_marks.tick()
	assert_true(hud.party_marks.shout_of(PAPO, false).plate.has_area())


func test_a_dead_player_is_where_their_crab_is() -> void:
	await _bind(CrossingRig.make_session(self, 3))
	CrossingRig.launch_on(session, &"raft", [PAPO] as Array[int], 60.0, 90.0)
	_leave_the_island([PAPO])
	await wait_process_frames(2)
	var elsewhere: Array[String] = []
	hud.party_marks.said_elsewhere.connect(func(line: String) -> void: elsewhere.append(line))
	var keeper: Cangrejos = Cangrejos.of(session)
	var crab := CangrejoLook.make(keeper.tuning, "Yuni", session.body(DAYANA).position)
	crab.player = session.body(CoopSession.HOST_ID)
	keeper.add_child(crab)
	keeper.looks[CoopSession.HOST_ID] = crab
	session.watched = session.body(PAPO)
	assert_true(hud.party_marks._together(DAYANA), "beside Dayana, whoever was being watched")
	assert_false(hud.party_marks._together(PAPO))
	session.show_quick_chat.rpc(PAPO, DANGER)
	assert_eq(elsewhere.size(), 1, "from the sea it is the notice row")
	session.watched = null
	var over: Rect2 = crab.get_global_transform_with_canvas() * crab.drawn_rect()
	over = Rect2(hud.world_to_hud(over.position), hud.world_to_hud(over.end) - hud.world_to_hud(over.position))
	assert_gt(over.size.y, 12.0, "the crab and the name over it")
	assert_true(hud.shout_spare_rects().any(func(rect: Rect2) -> bool: return rect.encloses(over)), "no plate over it while there is another place")


func test_the_plate_lasts_its_four_seconds_after_the_bubble_nobody_saw() -> void:
	await _bind(CrossingRig.make_session(self, 3))
	_stand_at(session.body(PAPO), hud.meters.panel_rect().get_center())
	var bubble: SpeechBubble = _call_out(PAPO)
	assert_true(bubble.tucked)
	hud.party_marks.tick()
	var shout: PartyMarks.Shout = hud.party_marks.shout_of(PAPO, false)
	var there: Rect2 = shout.plate
	assert_true(there.has_area())
	bubble.free()
	hud.party_marks.tick(PartyMarks.SHOUT_S - 0.5)
	assert_eq(shout.plate, there, "still being read, in the same place")
	hud.party_marks.tick(0.6)
	assert_null(hud.party_marks.shout_of(PAPO, false))


func test_a_phrase_read_over_its_speaker_gets_no_plate_later() -> void:
	await _bind(CrossingRig.make_session(self, 3))
	_stand_at(session.body(PAPO), MIDDLE)
	var bubble: SpeechBubble = _call_out(PAPO)
	assert_false(bubble.tucked)
	hud.party_marks.tick()
	bubble.free()
	var next: SpeechBubble = session.show_bubble(session.body(PAPO), LINE)
	next.set_process(false)
	next.tucked = true
	hud.party_marks.tick(0.1)
	assert_false(hud.party_marks.shout_of(PAPO, false).plate.has_area())


func test_a_phrase_is_told_with_a_list_open_and_a_spot_is_not() -> void:
	await _bind(CrossingRig.make_session(self, 3))
	_stand_at(session.body(PAPO), hud.meters.panel_rect().get_center())
	_call_out(PAPO)
	hud.party_marks._on_pointed(PAPO, session.to_local(session.body(DAYANA).global_position))
	hud.party_marks.held = true
	hud.party_marks.tick()
	assert_true(hud.party_marks.shout_of(PAPO, false).plate.has_area())
	assert_false(hud.party_marks.shout_of(PAPO, true).plate.has_area())
	hud.party_marks.screen_shown = true
	hud.party_marks.tick()
	assert_false(hud.party_marks.shout_of(PAPO, false).plate.has_area(), "nothing over a whole screen")


func test_a_call_keeps_its_place_against_a_thought() -> void:
	await _bind(CrossingRig.make_session(self, 3))
	var me: PlayerBody = session.body(CoopSession.HOST_ID)
	_stand_at(session.body(PAPO), hud.world_to_hud(me.get_global_transform_with_canvas().origin))
	var theirs: SpeechBubble = _call_out(PAPO)
	var usual: Rect2 = theirs._hud_rect(hud.prompt).grow(2.0)
	for around: Rect2 in [Rect2(0.0, 0.0, VIEW.x, usual.position.y), Rect2(0.0, usual.end.y, VIEW.x, VIEW.y - usual.end.y), Rect2(0.0, 0.0, usual.position.x, VIEW.y), Rect2(usual.end.x, 0.0, VIEW.x - usual.end.x, VIEW.y)]:
		_window(around)
	theirs.refresh()
	assert_false(theirs.tucked, "it stays where it fits")
	var mine: SpeechBubble = session.show_bubble(me, "¡Ay!")
	mine.set_process(false)
	mine.refresh()
	theirs.refresh()
	assert_true(mine.is_visible_in_tree(), "one's own words are always drawn")
	assert_false(theirs.tucked, "and the shark comes first")


func test_a_friends_crab_speaks_for_the_friend() -> void:
	await _bind(CrossingRig.make_session(self, 3))
	var tuning: CangrejoTuning = CangrejoTuning.standard()
	var crab := CangrejoLook.make(tuning, "Papo", Vector2.ZERO)
	crab.player = session.body(PAPO)
	session.add_child(crab)
	crab.set_process(false)
	_stand_at(crab, hud.meters.panel_rect().get_center())
	var joke: SpeechBubble = session.show_bubble(crab, LINE)
	joke.set_process(false)
	joke.refresh()
	assert_true(joke.tucked, "half a joke is not drawn either")
	crab.player = session.body(CoopSession.HOST_ID)
	joke.refresh()
	assert_true(joke.is_visible_in_tree(), "one's own crab is oneself")


func test_what_la_captura_puts_away_is_in_nobodys_way() -> void:
	await _bind(CrossingRig.make_session(self, 2))
	var window: Rect2 = hud.meters.panel_rect()
	assert_true(hud.panel_rects().any(func(rect: Rect2) -> bool: return rect.intersects(window)))
	hud.set_staged(true)
	assert_false(hud.panel_rects().any(func(rect: Rect2) -> bool: return rect.intersects(window)))
	hud.set_staged(false)
	assert_true(hud.panel_rects().any(func(rect: Rect2) -> bool: return rect.intersects(window)))


func test_in_la_captura_words_keep_off_the_bars_and_a_cry_is_read() -> void:
	await _bind(CrossingRig.make_session(self, 3))
	_leave_the_island([])
	var elsewhere: Array[String] = []
	hud.party_marks.said_elsewhere.connect(func(line: String) -> void: elsewhere.append(line))
	_stand_at(session.body(DAYANA), hud.meters.panel_rect().get_center())
	_call_out(DAYANA)
	hud.party_marks.tick()
	assert_true(hud.party_marks.shout_of(DAYANA, false).plate.has_area())
	_caught()
	hud.party_marks.tick()
	assert_null(hud.party_marks.shout_of(DAYANA, false), "what was said in the chase is not about the scene")
	assert_true(session.body(PAPO).left_island, "everybody is held out of play there")
	await wait_process_frames(2)
	assert_true(hud.scene_panel.is_visible_in_tree())
	var plates: Array[Rect2] = []
	for peer: int in [PAPO, DAYANA, CoopSession.HOST_ID]:
		_call_out(peer)
		hud.party_marks.tick()
		var shout: PartyMarks.Shout = hud.party_marks.shout_of(peer, false)
		assert_not_null(shout, "whoever says it")
		if shout == null:
			continue
		assert_true(shout.plate.has_area())
		assert_eq(shout.octant, -1, "nobody is seen there for an arrow to point at")
		plates.append(shout.plate)
	assert_eq(hud.party_marks.shout_of(CoopSession.HOST_ID, false).text, "¡Cuidao!", "one's own, which no bubble shows here")
	assert_eq(elsewhere.size(), 0, "the notice row is put away")
	var taken: Array[Rect2] = hud.capture_stage.bar_rects()
	taken.append(hud.scene_panel._card.get_global_rect())
	for nth: int in plates.size():
		for rect: Rect2 in taken + plates.slice(0, nth):
			assert_false(plates[nth].intersects(rect), "%d: %s over %s" % [nth, plates[nth], rect])
	assert_false(hud.is_staged_hidden(hud.party_marks), "the wheel works there, so what it says is read")
	session.capture.end_scene.rpc()
	hud.party_marks.tick()
	assert_eq(hud.party_marks.shouts.size(), 0, "and it ends with the scene")


func test_at_sea_the_scenes_backdrop_does_not_cover_the_words() -> void:
	await _bind(CrossingRig.make_session(self, 2))
	_caught(CaptureScene.Backdrop.CUBAN_CUTTER)
	await wait_process_frames(2)
	_call_out(PAPO)
	hud.party_marks.tick()
	assert_true(hud.party_marks.shout_of(PAPO, false).plate.has_area())
	var sea: CaptureSea = hud.capture_stage._sea
	assert_true(sea.is_visible_in_tree())
	assert_lt(sea.z_index, hud.party_marks.z_index, "the stage comes after the plates, and its open sea is as big as the picture")


func test_solo_there_is_no_wheel_and_no_plate() -> void:
	await _bind(CrossingRig.make_session(self, 1), true)
	assert_null(hud.wheel)
	assert_null(hud.party_marks)
	_caught()
	assert_true(session.body(CoopSession.HOST_ID).left_island, "whoever is caught is out of play")
	# The guard is, and what he shouts where the clock was is read clear of the black bar.
	var guard := Node2D.new()
	session.entities.add_child(guard)
	_stand_at(guard, Vector2(300.0, 56.0))
	var bubble: SpeechBubble = session.show_bubble(guard, "¡Alto ahí!")
	bubble.set_process(false)
	bubble.refresh()
	assert_true(bubble.is_visible_in_tree())
	assert_false(bubble._hud_rect(hud.prompt).intersects(hud.capture_stage.bar_rects()[0]))


func test_with_a_call_under_them_too_ones_own_words_go_on_below_it() -> void:
	await _bind(CrossingRig.make_session(self, 3))
	var me: PlayerBody = session.body(CoopSession.HOST_ID)
	_stand_at(me, MIDDLE)
	for peer: int in [PAPO, DAYANA]:
		session.body(peer).global_position = me.global_position
	var mine: SpeechBubble = session.show_bubble(me, LINE)
	var room: Rect2 = mine._hud_rect(hud.prompt)
	mine.free()
	_window(Rect2(0.0, 0.0, VIEW.x, room.position.y - 2.0))
	var over: SpeechBubble = _call_out(PAPO)
	_stand_at(session.body(DAYANA), MIDDLE - Vector2(0.0, 1.0))
	var under: SpeechBubble = _call_out(DAYANA)
	under._under = true
	under._age_s = 1.0
	under.refresh()
	assert_true(under._hud_rect(hud.prompt).position.y > MIDDLE.y, "the second one hangs under them")
	mine = session.show_bubble(me, LINE)
	mine.set_process(false)
	mine.refresh()
	assert_true(mine._is_whole(), "clear of the window over the raft")
	for call: SpeechBubble in [over, under]:
		assert_false(call.tucked)
		assert_false(call._hud_rect(hud.prompt).intersects(mine._hud_rect(hud.prompt)), "and all three can be read")


# A thought, then a call, then one's own line, with two places in all: each used to give way to another of the three,
# and they chased each other round.
func test_a_thought_a_call_and_ones_own_line_settle() -> void:
	await _bind(CrossingRig.make_session(self, 3))
	var me: PlayerBody = session.body(CoopSession.HOST_ID)
	_stand_at(me, MIDDLE)
	for peer: int in [PAPO, DAYANA]:
		session.body(peer).global_position = me.global_position
	var mine: SpeechBubble = session.show_bubble(me, LINE)
	var room: Rect2 = mine._hud_rect(hud.prompt)
	mine.free()
	_window(Rect2(0.0, 0.0, VIEW.x, room.position.y - 2.0))
	_window(Rect2(0.0, MIDDLE.y + room.size.y + 24.0, VIEW.x, 40.0))
	var thought: SpeechBubble = session.show_bubble(session.body(DAYANA), LINE)
	thought.set_process(false)
	var call: SpeechBubble = _call_out(PAPO)
	mine = session.show_bubble(me, LINE)
	mine.set_process(false)
	var all: Array[SpeechBubble] = [thought, call, mine]
	for _frame: int in 6:
		for bubble: SpeechBubble in all:
			bubble.refresh()
	var stood: Array[Rect2] = []
	for bubble: SpeechBubble in all:
		stood.append(bubble._hud_rect(hud.prompt))
	for _frame: int in 3:
		for nth: int in all.size():
			all[nth].refresh()
			assert_eq(all[nth]._hud_rect(hud.prompt), stood[nth], "at rest")
	assert_true(mine.is_visible_in_tree() and mine._is_whole())
	assert_true(call.is_visible_in_tree())
	assert_false(stood[1].intersects(stood[2]), "the call and one's own words are both read")
	assert_true(thought.tucked, "and the thought waits")


func test_words_under_a_rider_go_on_below_the_prompt() -> void:
	await _bind(CrossingRig.make_session(self, 3))
	var me: PlayerBody = session.body(CoopSession.HOST_ID)
	_stand_at(me, MIDDLE)
	for peer: int in [PAPO, DAYANA]:
		_stand_at(session.body(peer), MIDDLE - Vector2(0.0, 20.0))
	_window(Rect2(0.0, 0.0, VIEW.x, MIDDLE.y - 20.0))
	var first: SpeechBubble = _call_out(PAPO)
	var theirs: Rect2 = first._hud_rect(hud.prompt)
	assert_gt(theirs.position.y, MIDDLE.y - 20.0, "it hangs under them")
	# The prompt right under those words.
	hud.prompt.set_process(false)
	hud.prompt.visible = true
	hud.prompt.position = Vector2(theirs.position.x, theirs.end.y + 3.0)
	hud.prompt.size = Vector2(theirs.size.x, 14.0)
	var asked: Rect2 = hud.prompt.prompt_rect()
	assert_true(asked.has_area())
	var second: SpeechBubble = _call_out(DAYANA)
	for _frame: int in 4:
		second._age_s += 1.0
		second.refresh()
		assert_false(second.tucked)
		assert_false(second._hud_rect(hud.prompt).intersects(asked), "nor under the prompt")
		assert_false(second._hud_rect(hud.prompt).intersects(theirs))


# The tide's countdown on the last bar, whose window the friends' covered: "Sube la marea 2:3".
func test_the_tides_time_is_read_beside_the_friends_window() -> void:
	await _bind(CrossingRig.make_session(self, 4))
	hud.refresh()
	assert_true(hud.teammates_panel.visible)
	var keeper := TideKeeper.new()
	keeper.name = TideKeeper.NAME
	keeper.process_mode = Node.PROCESS_MODE_DISABLED
	keeper.tuning = load("res://resources/tide_tuning.tres") as TideTuning
	session.add_child(keeper)
	keeper.bar_floods = true
	keeper.bar_limit_s = 200.0
	var chain := load("res://resources/chains/final_sandbar.tres") as Resource
	var buoys: Array[ChainVariantData] = [null]
	for kind: ChainVariantData in chain.get(&"variants"):
		buoys.append(kind)
	assert_gt(buoys.size(), 1)
	for locale: String in ["es", "en"]:
		session.locale = locale
		for kind: ChainVariantData in buoys:
			keeper.variant = kind
			for step: int in keeper.bar_steps() + 1:
				keeper.bar_step = step
				hud.refresh_weather()
				await wait_process_frames(1)
				var words: String = hud.weather_label.text
				assert_false(words.is_empty(), "%s %d" % [locale, step])
				assert_eq(words.contains("3:20"), step < keeper.bar_steps(), words)
				assert_lt(hud.weather_panel.get_global_rect().end.x, hud.teammates_panel.get_global_rect().position.x, words)
	hud.teammates_panel.visible = false
	keeper.variant = null
	keeper.bar_step = 1
	session.locale = "es"
	hud.refresh_weather()
	assert_eq(hud.weather_label.text, "Sube la marea 3:20", "alone there is room for the step's own words")


func test_the_nearest_free_place_or_none() -> void:
	var taken: Array[Rect2] = []
	for nth: int in 25:
		taken.append(Rect2(nth * 25.0, fmod(nth * 97.0, 300.0), 60.0, 44.0))
	var place: Rect2 = PartyMarks._near(MIDDLE, Vector2(110.0, 12.0), taken, taken)
	assert_true(place.has_area())
	assert_false(PartyMarks._touches(place, taken))
	taken.append(Rect2(Vector2.ZERO, VIEW))
	assert_false(PartyMarks._near(MIDDLE, Vector2(110.0, 12.0), taken, taken).has_area(), "no room is no plate")


func test_a_far_call_whose_edge_is_taken_is_read_a_step_inside() -> void:
	await _bind(CrossingRig.make_session(self, 3))
	_stand_at(session.body(CoopSession.HOST_ID), MIDDLE)
	_stand_at(session.body(PAPO), Vector2(320.0, 900.0))
	var taken := Rect2(0.0, 270.0, VIEW.x, 90.0)
	_window(taken)
	_call_out(PAPO)
	hud.party_marks.tick()
	var shout: PartyMarks.Shout = hud.party_marks.shout_of(PAPO, false)
	assert_true(shout.plate.has_area())
	assert_false(shout.plate.intersects(taken))
	assert_eq(shout.octant, 2, "still pointing down to Papo")


# lo-que-cambia-se-lee: "Papo: ¡Mira! Coco" beside the player used to stand on "-5 Energía" for all of its time.
func test_what_changes_is_not_written_under_a_friends_plate() -> void:
	await _bind(CrossingRig.make_session(self, 2))
	hud.set_process(false)
	hud.floats.set_process(false)
	var me: PlayerBody = session.body(CoopSession.HOST_ID)
	_stand_at(me, MIDDLE)
	for off: float in [-40.0, -20.0, 0.0, 20.0] as Array[float]:
		hud.party_marks.shouts.clear()
		session.party_pointed.emit(PAPO, me.position + Vector2(0.0, off))
		hud.party_marks.tick()
		var plate: Rect2 = hud.party_marks.plate_rects()[0]
		hud.floats.float_over(me, "-5 Energía", Color.WHITE)
		var read: int = 0
		for _step: int in 60:
			hud.party_marks.tick(1.0 / 60.0)
			hud.floats.step(1.0 / 60.0)
			plate = hud.party_marks.plate_rects()[0]
			var row: Rect2 = hud.floats.rect_of(me, "-5 Energía")
			read += 1 if row.has_area() else 0
			assert_false(row.intersects(plate), "%s at %s under %s" % [off, row, plate])
		assert_eq(read, 60, "and it is there to be read")
		for _step: int in 60:
			hud.floats.step(1.0 / 60.0)
