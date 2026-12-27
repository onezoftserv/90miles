extends GutTest
## cada-letrero-en-su-sitio, with exactly 1 player, offline: at sea a note about the island left behind has
## its own room over the crossing's strip; a number floated over the raft is not written on the crossing's
## line; the arrow to the raft is not drawn over what the player says; and a line that goes on after a
## pause has no last row of one word.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const K := CrossingBeat.Kind
const FRAME: float = 1.0 / 60.0
const NOTE_ES: String = "La guardia viene a registrar la candela. Mientras buscan allá, nadie te ve zarpar."
const LONG_NOTE_ES: String = "La guardia viene a registrar la candela. Mientras buscan allá, nadie te ve zarpar. Y si alguien pregunta, aquí nadie ha visto candela, ni humo, ni balsa, ni na' que flote."

var crossing: Crossing
var hud: RunHud


# A lone rider at sea with the run's HUD over them, the crossing's line calling the squall.
func _at_sea() -> PlayerBody:
	crossing = CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingRig.beat(70.0, K.SQUALL)])
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(crossing.session(), 1, true)
	var strip := _strip()
	strip.local_peer = 1
	CrossingRig.run(crossing, 60.0)
	await wait_process_frames(2)
	assert_eq(strip.current_line(), "¡Amárrate, que ahí viene!")
	return crossing.body_of(1)


func _strip() -> CrossingHud:
	return crossing.get_node(^"Hud") as CrossingHud


func _window(path: NodePath) -> Rect2:
	return (_strip().get_node(path) as Control).get_global_rect()


func test_solo_a_note_from_ashore_covers_nothing_of_the_crossing() -> void:
	await _at_sea()
	assert_eq(_window(^"Strip").position, CrossingHud.STRIP_RECT.position, "in its place with no note")
	for words: String in [NOTE_ES, LONG_NOTE_ES]:
		hud.note_label.show_text(words)
		await wait_process_frames(2)
		var note: Rect2 = hud.note_label.get_global_rect()
		assert_gt(note.end.y, CrossingHud.STRIP_RECT.position.y, "it reaches where the strip was")
		for piece: NodePath in [^"Strip", ^"Track", ^"LinePanel", ^"Line"] as Array[NodePath]:
			assert_false(note.intersects(_window(piece)), "%s is clear of the note" % piece)
		assert_eq(_window(^"Track").position, _window(^"Strip").position, "the bar goes with its window")
		assert_false(_window(^"Strip").intersects(_window(^"LinePanel")), "and the line stays under them")
	hud.note_label.step(100.0)
	await wait_process_frames(2)
	assert_eq(_window(^"Strip").position, CrossingHud.STRIP_RECT.position, "and back when the note goes")
	assert_eq(_window(^"LinePanel").position.y, CrossingHud.LINE_RECT.position.y)


func test_solo_a_number_over_the_raft_is_not_written_on_the_crossings_line() -> void:
	var body: PlayerBody = await _at_sea()
	hud.floats.set_process(false)
	var canvas: Transform2D = body.get_global_transform_with_canvas()
	# The rider in the middle of the picture, as the camera keeps them.
	var shift: Vector2 = Vector2(320.0, 172.0) - hud.world_to_hud(canvas.origin)
	hud.floats.to_hud = func(at: Vector2) -> Vector2: return hud.world_to_hud(at) + shift
	var line := _window(^"LinePanel")
	# What they say takes the room over the head, up to the line.
	var said := Rect2(250.0, line.end.y + 4.0, 140.0, 40.0)
	hud.floats.avoid = func() -> Array[Rect2]: return hud.panel_rects() + ([said] as Array[Rect2])
	hud.floats.float_over(body, "+5 Ánimo", Color.WHITE)
	for look: int in 5:
		for frame: int in 11:
			hud.floats.step(FRAME)
		var drawn: Rect2 = hud.floats.rect_of(body, "+5 Ánimo")
		assert_true(drawn.has_area())
		for window: Rect2 in hud.panel_rects():
			assert_false(window.intersects(drawn), "%s is clear of %s" % [drawn, window])
		assert_false(said.intersects(drawn), "and of what is said")
		assert_between(drawn.get_center().x, 318.0, 322.0, "with the body all the same")


func test_solo_the_arrow_to_the_raft_leaves_what_the_player_says_clear() -> void:
	NetManager.start_solo()
	var session := (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var me := session.body(1)
	me.player_input.enabled = false
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	assert_eq(hud.arrow_avoid_rects().size(), hud.panel_rects().size())
	session.show_bubble(me, "Un nailon sobre un pomo, al sol del día: el agua suda dulce.")
	await wait_process_frames(2)
	assert_true(hud.arrow_avoid_rects().has(hud.local_bubble_rect()), "where it would touch the line, it waits")
	var site := Node2D.new()
	site.name = "RaftSite"
	session.add_child(site)
	var arrow: SiteArrow = hud.site_arrow
	arrow.to_hud = func(_at: Vector2) -> Vector2: return Vector2(320.0, -400.0)
	arrow.avoid = func() -> Array[Rect2]: return []
	arrow.tick()
	assert_true(arrow.shown())
	var there: Rect2 = arrow.arrow_rect()
	arrow.avoid = func() -> Array[Rect2]: return [Rect2(there.position - Vector2(40.0, 2.0), Vector2(90.0, 40.0))] as Array[Rect2]
	arrow.tick()
	assert_false(arrow.shown())


func test_a_line_that_goes_on_after_a_pause_is_counted_as_the_label_breaks_it() -> void:
	var gull := GameState.content.get_entry(&"creatures", &"galleguito") as CreatureData
	assert_not_null(gull)
	for text: String in ["¡Me cagó el galleguito! ...Bueno, dicen que es buena suerte.", "The gull crapped on me! ...Well, they say it's good luck.", "uno dos tres ,cuatro cinco seis siete", "uno dos ?tres cuatro cinco seis siete ocho", "uno dos (tres cuatro) cinco seis siete ocho"]:
		var label := Label.new()
		add_child_autofree(label)
		Letra.dress(label)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var width: float = Letra.label_px(text, 130.0)
		label.size.x = width
		label.text = text
		await wait_process_frames(1)
		assert_eq(label.get_line_count(), Letra.balance(text, 130.0).size(), text)
