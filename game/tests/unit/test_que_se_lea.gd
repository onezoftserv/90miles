extends GutTest
## que-se-lea (art-pass "Speech bubbles keep clear of the HUD's windows", journey "The fork is told
## ashore"), with exactly 1 player offline: what a player says near the map's edge is not drawn under
## the meters, and an island's name takes no capital inside a sentence.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const LINE: String = "Me 'toy cocinando. Un techo o un chapuzón."

var session: CoopSession
var hud: RunHud


func before_each() -> void:
	NetManager.start_solo()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.body(1).player_input.enabled = false
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)


# The lone player stands with their feet at this point of the HUD, and says the line.
func _say_at(at: Vector2) -> SpeechBubble:
	var body: PlayerBody = session.body(1)
	body.set_physics_process(false)
	# The camera stands still, as it does at the map's edge.
	var camera: Camera2D = body.get_viewport().get_camera_2d()
	if camera != null:
		camera.enabled = false
		await wait_process_frames(1)
	body.global_position += (at - hud.world_to_hud(body.get_global_transform_with_canvas().origin))
	var bubble: SpeechBubble = session.show_bubble(body, LINE)
	bubble.set_process(false)
	return bubble


func test_solo_a_line_said_beside_the_meters_is_not_under_them() -> void:
	await wait_process_frames(2)
	var meters: Rect2 = hud.meters.panel_rect()
	var bubble: SpeechBubble = await _say_at(Vector2(meters.end.x + 30.0, meters.get_center().y + 72.0))
	await wait_process_frames(2)
	bubble.refresh()
	var drawn: Rect2 = hud.local_bubble_rect()
	assert_lt(meters.end.x + 30.0 - drawn.size.x / 2.0, meters.end.x, "in its usual place it would be under them")
	for window: Rect2 in hud.panel_rects():
		assert_false(window.intersects(drawn), "%s is clear of %s" % [drawn, window])
	assert_between(meters.end.x + 30.0, drawn.position.x, drawn.end.x, "still over the speaker")


func test_solo_a_line_with_room_stays_over_the_middle() -> void:
	await wait_process_frames(2)
	var bubble: SpeechBubble = await _say_at(Vector2(320.0, 200.0))
	await wait_process_frames(2)
	bubble.refresh()
	assert_eq(bubble.label.position.x, -roundf(bubble.label.size.x / 2.0))


func test_solo_a_line_with_no_room_over_the_speaker_hangs_under_them() -> void:
	await wait_process_frames(2)
	# As at sea, where the crossing's bar and its line lie right over the raft.
	var bar := Panel.new()
	bar.position = Vector2(160.0, 70.0)
	bar.size = Vector2(320.0, 36.0)
	bar.add_to_group(RunHud.AVOID_GROUP)
	hud.add_child(bar)
	var bubble: SpeechBubble = await _say_at(Vector2(320.0, 150.0))
	await wait_process_frames(2)
	bubble.refresh()
	assert_gt(hud.local_bubble_rect().position.y, 150.0, "under their feet")
	assert_eq(bubble.label.position.x, -roundf(bubble.label.size.x / 2.0), "in the middle")
	bubble._age_s = 1.0
	bar.hide()
	bubble.refresh()
	assert_gt(hud.local_bubble_rect().position.y, 150.0, "it does not jump back when the bar goes")


# camina-parejo: a friend is drawn a few pixels off their body, and their words go with what is drawn.
func test_solo_a_line_under_the_speaker_hangs_from_the_figure() -> void:
	await wait_process_frames(2)
	var bar := Panel.new()
	bar.position = Vector2(160.0, 70.0)
	bar.size = Vector2(320.0, 36.0)
	bar.add_to_group(RunHud.AVOID_GROUP)
	hud.add_child(bar)
	var bubble: SpeechBubble = await _say_at(Vector2(320.0, 150.0))
	await wait_process_frames(2)
	bubble.refresh()
	assert_gt(hud.local_bubble_rect().position.y, 150.0, "under their feet")
	var at: Vector2 = bubble.position
	session.body(1).drawn_off = Vector2(3.0, -6.0)
	bubble.refresh()
	assert_almost_eq(bubble.position, at + Vector2(3.0, -6.0), Vector2(0.01, 0.01))


func test_what_is_said_is_not_darkened_by_the_night() -> void:
	var bubble: SpeechBubble = session.show_bubble(session.body(1), LINE)
	assert_eq((bubble.material as CanvasItemMaterial).light_mode, CanvasItemMaterial.LIGHT_MODE_UNSHADED)
	assert_true(bubble.label.use_parent_material)


func test_solo_a_line_at_the_pictures_edge_is_whole() -> void:
	await wait_process_frames(2)
	var bubble: SpeechBubble = await _say_at(Vector2(610.0, 230.0))
	await wait_process_frames(2)
	bubble.refresh()
	assert_lte(hud.local_bubble_rect().end.x, 640.5)


func test_an_islands_name_takes_no_capital_inside_a_sentence() -> void:
	assert_eq(RumboWords.mid_sentence("El cayo del faro"), "el cayo del faro")
	assert_eq(RumboWords.mid_sentence("La cantera"), "la cantera")
	assert_eq(RumboWords.mid_sentence("The reef cay"), "the reef cay")
	assert_eq(RumboWords.mid_sentence("Lajas"), "Lajas", "only an article gives up its capital")
	assert_eq(RumboWords.mid_sentence(""), "")
	assert_eq(hud.rumbo_words.held_line(&"coast_cay", "es"), "Ya hay quien salió pa'l cayo de la costa. El rumbo no se cambia.")
	assert_eq(hud.rumbo_words.held_line(&"coast_cay", "en"), "Somebody already set off for the coast cay. The heading can't change now.")


func test_solo_the_night_leaves_what_is_said_clear() -> void:
	var bubble: SpeechBubble = session.show_bubble(session.body(1), LINE)
	var dark := NightDarkness.make(session)
	add_child_autofree(dark)
	var plates: PackedVector4Array = dark.said_plates()
	assert_eq(plates.size(), 1)
	var drawn: Rect2 = bubble.plate_rect()
	assert_eq(plates[0], Vector4(drawn.position.x, drawn.position.y, drawn.end.x, drawn.end.y))
	# por-encima-de-lo-dicho: the ground beside the tail was as bright as by day, a strip under every line.
	var whole: Rect2 = bubble.screen_rect()
	assert_lt(drawn.end.y, whole.end.y, "the tail's rows are not the plate's")
	var tails: PackedVector3Array = dark.said_tails()
	assert_eq(tails.size(), 1)
	assert_almost_eq(tails[0].y, drawn.end.y, 0.01, "the tail starts where the plate ends")
	assert_almost_eq(tails[0].y + tails[0].z, whole.end.y, 0.01, "and ends with the bubble")
	assert_almost_eq(tails[0].x, (bubble.get_global_transform_with_canvas() * Vector2(0.5, 0.0)).x, 0.01, "over the speaker")
	bubble.hide()
	assert_eq(dark.said_plates().size(), 0)


# la-noche-no-parpadea: every line said at night ended in a window of daylight a quarter of a second long.
func test_solo_the_night_closes_as_the_line_fades() -> void:
	var bubble: SpeechBubble = session.show_bubble(session.body(1), LINE)
	var dark := NightDarkness.make(session)
	add_child_autofree(dark)
	assert_gt(dark.process_priority, bubble.process_priority, "it looks at the lines once they are in their places")
	assert_eq(dark.said_seen(), PackedFloat32Array([1.0]))
	bubble._process(bubble._left_s - SpeechBubble.FADE_S / 2.0)
	assert_almost_eq(bubble.modulate.a, 0.5, 0.01, "half gone")
	assert_between(dark.said_seen()[0], 0.05, 0.5, "and the night is closing behind it")
	bubble._process(SpeechBubble.FADE_S)
	assert_almost_eq(dark.said_seen()[0], 0.0, 0.001, "nothing is left lit when the line goes")


# dos-a-la-vez: as at sea, the crossing's bar and its line over the raft, a friend at the lone player's side,
# and the interact prompt under the rider. The friend speaks first.
func _two_at_sea(prompt_row: Rect2) -> Array[SpeechBubble]:
	var bar := Panel.new()
	bar.position = Vector2(160.0, 70.0)
	bar.size = Vector2(320.0, 70.0)
	bar.add_to_group(RunHud.AVOID_GROUP)
	hud.add_child(bar)
	var friend := Node2D.new()
	session.add_child(friend)
	var body: PlayerBody = session.body(1)
	friend.global_position = body.global_position + Vector2(12.0, 0.0)
	var first: SpeechBubble = session.show_bubble(friend, LINE)
	first.set_process(false)
	var second: SpeechBubble = await _say_at(Vector2(320.0, 190.0))
	friend.global_position = body.global_position + Vector2(12.0, 0.0)
	hud.prompt.set_process(false)
	hud.prompt.set_physics_process(false)
	hud.prompt.visible = prompt_row.has_area()
	hud.prompt.position = prompt_row.position
	hud.prompt.size = prompt_row.size
	await wait_process_frames(2)
	first.refresh()
	second.refresh()
	return [first, second]


func _drawn(bubble: SpeechBubble) -> Rect2:
	return bubble._hud_rect(hud.prompt)


func test_solo_two_lines_at_once_under_the_crossings_bar_are_both_whole() -> void:
	await wait_process_frames(2)
	var said: Array[SpeechBubble] = await _two_at_sea(Rect2())
	for bubble: SpeechBubble in said:
		for window: Rect2 in hud.panel_rects():
			assert_false(window.intersects(_drawn(bubble)), "%s is clear of %s" % [_drawn(bubble), window])
	assert_lt(_drawn(said[0]).end.y, 190.0, "the first one keeps its place over its speaker")
	assert_gt(_drawn(said[1]).position.y, 190.0, "and the second hangs under the lone player")
	var stood: Rect2 = _drawn(said[1])
	said[1]._age_s = 1.0
	said[1].refresh()
	assert_eq(_drawn(said[1]), stood, "and stays there")
	said[0].hide()
	said[1].refresh()
	assert_eq(_drawn(said[1]), stood, "also when the first line ends")


func test_solo_a_line_under_the_speaker_goes_below_the_prompt() -> void:
	await wait_process_frames(2)
	var row := Rect2(220.0, 204.0, 200.0, 14.0)
	var said: Array[SpeechBubble] = await _two_at_sea(row)
	assert_gt(_drawn(said[1]).position.y, row.end.y, "what a key does is drawn over what is said, so the line goes on below it")
	assert_lt(_drawn(said[1]).position.y, row.end.y + 8.0, "and right below it")


# lo-que-hace-el-de-al-lado: a hold ring as it is over a friend `beside` the lone player, on their line.
func _line_beside_a_ring(beside: Vector2) -> Array[Rect2]:
	hud.marks.set_process(false)
	var bubble: SpeechBubble = await _say_at(Vector2(320.0, 200.0))
	bubble.refresh()
	var usual: Rect2 = _drawn(bubble)
	var ring := Rect2(Vector2(roundf(usual.get_center().x), usual.end.y - 14.0) + beside, BodyMarks.RING_SIZE)
	hud.marks._ring_rects.append(ring)
	hud.marks._ring_fills.append(0.5)
	bubble.refresh()
	return [usual, ring, _drawn(bubble)]


func test_solo_what_a_friend_beside_is_doing_is_not_drawn_on_the_words() -> void:
	await wait_process_frames(2)
	var seen: Array[Rect2] = await _line_beside_a_ring(Vector2(10.0, 0.0))
	assert_true(seen[0].intersects(seen[1]), "in its usual place the ring would be on the words")
	assert_false(seen[2].intersects(seen[1]), "%s is clear of %s" % [seen[2], seen[1]])
	assert_between(seen[0].end.y - seen[2].end.y, 1.0, SpeechBubble.MARK_LIFT_PX, "and still over its speaker")


func test_solo_a_mark_farther_up_the_picture_does_not_take_the_line_from_its_speaker() -> void:
	await wait_process_frames(2)
	var seen: Array[Rect2] = await _line_beside_a_ring(Vector2(10.0, -16.0))
	assert_true(seen[0].intersects(seen[1]))
	assert_eq(seen[2], seen[0])


# dos-lineas: the prompt of a palm stood right over what a friend was saying, and the player's own line, lifted
# clear of the friend's, ended under it.
func test_solo_a_line_lifted_over_another_goes_on_over_a_prompt_there() -> void:
	await wait_process_frames(2)
	var body: PlayerBody = session.body(1)
	var friend := Node2D.new()
	session.add_child(friend)
	var first: SpeechBubble = session.show_bubble(friend, LINE)
	first.set_process(false)
	var second: SpeechBubble = await _say_at(Vector2(320.0, 250.0))
	friend.global_position = body.global_position + Vector2(66.0, -16.0)
	hud.prompt.set_process(false)
	hud.prompt.set_physics_process(false)
	hud.prompt.visible = false
	await wait_process_frames(2)
	first.refresh()
	second.refresh()
	assert_lt(_drawn(second).end.y, _drawn(first).position.y, "lifted over the friend's line")
	hud.prompt.size = Vector2(180.0, 14.0)
	hud.prompt.position = Vector2(320.0, _drawn(first).position.y - 16.0)
	hud.prompt.visible = true
	second.refresh()
	var row: Rect2 = hud.prompt.prompt_rect()
	assert_false(_drawn(second).intersects(row), "%s is clear of the prompt %s" % [_drawn(second), row])
	assert_false(_drawn(second).intersects(_drawn(first)), "and of the friend's line")
	assert_gt(_drawn(second).end.y, row.position.y - 8.0, "right over it")


func test_solo_with_no_room_on_either_side_the_newer_line_stays_over_the_older() -> void:
	await wait_process_frames(2)
	var card := Panel.new()
	card.position = Vector2(100.0, 200.0)
	card.size = Vector2(440.0, 160.0)
	card.add_to_group(RunHud.AVOID_GROUP)
	hud.add_child(card)
	var said: Array[SpeechBubble] = await _two_at_sea(Rect2())
	assert_lt(_drawn(said[1]).end.y, _drawn(said[0]).position.y, "up, clear of the first one")


func test_solo_a_long_line_with_little_room_takes_wider_rows() -> void:
	await wait_process_frames(2)
	var long: String = "Lo último antes de Cayo Hueso: un banco de arena, y la marea ya viene subiendo. Dale a la balsa, que esto se lo traga el mar."
	var strip := Panel.new()
	strip.position = Vector2(160.0, 60.0)
	strip.size = Vector2(320.0, 64.0)
	var card := Panel.new()
	card.position = Vector2(200.0, 230.0)
	card.size = Vector2(240.0, 60.0)
	for window: Panel in [strip, card] as Array[Panel]:
		window.add_to_group(RunHud.AVOID_GROUP)
		window.hide()
		hud.add_child(window)
	var body: PlayerBody = session.body(1)
	await _say_at(Vector2(320.0, 190.0))
	var bubble: SpeechBubble = session.show_bubble(body, long)
	bubble.set_process(false)
	bubble.refresh()
	var narrow: Vector2 = _drawn(bubble).size
	strip.show()
	card.show()
	bubble.refresh()
	var wide: Rect2 = _drawn(bubble)
	assert_gt(wide.size.x, narrow.x)
	assert_lt(wide.size.y, narrow.y)
	for window: Rect2 in hud.panel_rects():
		assert_false(window.intersects(wide), "%s is clear of %s" % [wide, window])
	strip.hide()
	bubble.refresh()
	assert_eq(_drawn(bubble).size, wide.size, "its rows do not change again")


func test_a_line_cut_by_the_top_of_the_picture_hangs_under_its_speaker() -> void:
	await wait_process_frames(2)
	for window: Rect2 in hud.panel_rects():
		if window.has_point(Vector2(320.0, 10.0)):
			pass_test("a window stands there")
			return
	var bubble: SpeechBubble = await _say_at(Vector2(320.0, 40.0))
	await wait_process_frames(2)
	bubble.refresh()
	assert_gte(_drawn(bubble).position.y, 0.0)


# The pencil's line over a watched animal, and the marks of the notes, go under what is said.
func test_the_notes_marks_are_under_what_is_said() -> void:
	var bubble: SpeechBubble = session.show_bubble(session.body(1), LINE)
	assert_lt(ApuntesKeeper.DRAW_Z, bubble.z_index)
	assert_gt(ApuntesKeeper.DRAW_Z, 10, "and over the fog, the rain and the gale")
