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
	assert_eq(hud.rumbo_words.held_line(&"coast_cay", "es"), "Ya saliste pa'l cayo de la costa. El rumbo no se cambia.")
	assert_eq(hud.rumbo_words.held_line(&"coast_cay", "en"), "You've already set off for the coast cay. The heading can't change now.")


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
