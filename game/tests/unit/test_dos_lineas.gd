extends GutTest
## dos-lineas, with exactly 1 player, offline: with large letters the line under the objective never covers
## what the hand's button does, and what the player says stays clear of a prompt that goes under them.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const WAIT: String = "Pa' esperar la noche, [R] a la sombra"
const SAID: String = "Pica y no se ve: ¡jejenes! Sal de la arena o arrímate a la candela."
# As big as the raft's prompt by day, with large letters: six rows.
const RAFT_BOX: Vector2 = Vector2(190.0, 98.0)

var hud: RunHud = null
var session: CoopSession = null
var keeper: RestKeeper = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.climate = ClimateState.new()
	add_child_autofree(session)
	session.start()
	session.body(CoopSession.HOST_ID).player_input.enabled = false
	keeper = RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.setup(session, [])
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	hud.bind(session, CoopSession.HOST_ID, true)


func after_each() -> void:
	Letra.size = Letra.Size.NORMAL
	if is_instance_valid(hud):
		hud.free()
	hud = null
	WeatherManager.stop()
	NetManager.leave()


func test_solo_the_rafts_prompt_goes_under_the_line_about_waiting() -> void:
	Letra.size = Letra.Size.LARGE
	var anchor := Vector2(320.0, 160.0)
	var alone: Rect2 = InteractPrompt.place(anchor, RAFT_BOX, InteractPrompt.RISE_PX, hud.prompt.avoid.call())
	keeper.overlay.hint(WAIT)
	keeper.overlay._process(0.0)
	var line: Rect2 = keeper.overlay.line_rect()
	assert_true(alone.intersects(line), "where it stands with no line, the line would be on it")
	var rect: Rect2 = InteractPrompt.place(anchor, RAFT_BOX, InteractPrompt.RISE_PX, hud.prompt.avoid.call())
	assert_false(rect.intersects(line), "%s is clear of %s" % [rect, line])
	assert_lt(rect.position.y - alone.position.y, 2.0 * Letra.row_px(), "and has moved no more than it had to")


func test_solo_without_a_line_nothing_moves() -> void:
	keeper.overlay.hint("")
	keeper.overlay._process(0.0)
	assert_eq(hud.prompt.avoid.call(), hud.panel_rects())
	keeper.overlay.hint(WAIT)
	keeper.overlay._process(0.0)
	assert_false(hud.panel_rects().has(keeper.overlay.line_rect()), "the line does not keep clear of itself")


## lo-que-dice-el-sueno: "+60 Energía" rose through the line that said why nobody sleeps yet, a call from far lay on it,
## and the arrows at the picture's edge.
func test_solo_nothing_that_is_drawn_over_the_world_is_written_on_the_line() -> void:
	var askers: Dictionary[String, Callable] = {
		"the changes that float": hud.floats.avoid,
		"a call from far": hud.call_windows.avoid,
		"the raft's arrow": hud.site_arrow.avoid,
		"the arrows at friends": hud.teammate_pointers.avoid,
	}
	keeper.overlay.hint("")
	keeper.overlay._process(0.0)
	var line := Rect2(keeper.overlay.line_rect())
	for who: String in askers:
		assert_false((askers[who].call() as Array[Rect2]).has(line), "%s: no line, nothing to keep off" % who)
	keeper.overlay.hint(WAIT)
	keeper.overlay._process(0.0)
	line = keeper.overlay.line_rect()
	for who: String in askers:
		assert_true((askers[who].call() as Array[Rect2]).has(line), "%s keeps off it" % who)
	assert_eq(session.peer_ids(), [CoopSession.HOST_ID] as Array[int], "one player, offline")


func test_solo_a_change_floats_clear_of_the_line() -> void:
	var body: PlayerBody = session.body(CoopSession.HOST_ID)
	body.set_physics_process(false)
	var camera: Camera2D = body.get_viewport().get_camera_2d()
	if camera != null:
		camera.enabled = false
	await wait_process_frames(1)
	# The head right under the line.
	body.global_position += Vector2(320.0, 100.0) - hud.world_to_hud(body.get_global_transform_with_canvas().origin)
	hud.floats.set_process(false)
	hud.prompt.set_physics_process(false)
	hud.prompt.visible = false
	for shown: bool in [false, true]:
		keeper.overlay.hint(WAIT if shown else "")
		keeper.overlay._process(0.0)
		hud.floats.float_over(body, "+60 Energía", HudStyle.CREAM)
		var met: bool = false
		var strip := Rect2(RestOverlay.LINE_RECT.position.x, RestOverlay.line_top(), RestOverlay.LINE_RECT.size.x, Letra.row_px() + 2.0)
		while hud.floats.texts_over(body).size() > 0:
			hud.floats.step(0.05)
			met = met or hud.floats.rect_of(body, "+60 Energía").intersection(strip).size.y > ChangeFloats.TOUCH_PX
		assert_eq(met, not shown, "over the head with no line there, elsewhere with one")


## lo-que-dice-el-sueno: whoever asks to sleep with a sign's paper open read the answer across its words.
func test_solo_the_answer_stands_under_a_paper_being_read() -> void:
	var board := IslandSign.new()
	board.line_es = "En la proa, un nombre tachado y otro encima: \"SEGUNDO INTENTO - Puerto Escondido\". Del primero, ni una palabra."
	board.line_en = board.line_es
	add_child_autofree(board)
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = size
		hud.sign_note.close()
		keeper.overlay.note(WAIT, 30.0)
		keeper.overlay._process(0.0)
		assert_eq(keeper.overlay.line_rect().position.y, RestOverlay.line_top(), "in its strip with no paper")
		session.body(CoopSession.HOST_ID).global_position = board.global_position
		hud.sign_note.open(board)
		keeper.overlay._process(0.0)
		var paper: Rect2 = hud.sign_note.card_rect()
		assert_true(paper.intersects(Rect2(RestOverlay.LINE_RECT.position, Vector2(300.0, 12.0))), "the paper lies over the strip")
		assert_eq(keeper.overlay.line_shown(), WAIT, "the answer is read all the same")
		assert_false(keeper.overlay.line_rect().intersects(paper), "%s clear of %s" % [keeper.overlay.line_rect(), paper])
		assert_lt(keeper.overlay.line_rect().end.y, 250.0, "and not far from it")


func test_solo_what_is_said_under_the_player_stays_clear_of_a_prompt_there() -> void:
	Letra.size = Letra.Size.LARGE
	var body: PlayerBody = session.body(CoopSession.HOST_ID)
	body.set_physics_process(false)
	var camera: Camera2D = body.get_viewport().get_camera_2d()
	if camera != null:
		camera.enabled = false
	await wait_process_frames(1)
	body.global_position += Vector2(320.0, 120.0) - hud.world_to_hud(body.get_global_transform_with_canvas().origin)
	hud.prompt.set_physics_process(false)
	hud.prompt.visible = false
	var bubble: SpeechBubble = session.show_bubble(body, SAID)
	bubble.set_process(false)
	await wait_process_frames(2)
	bubble.refresh()
	bubble._under = true
	bubble._age_s = 1.0
	bubble._clear_windows()
	var under: Rect2 = hud.local_bubble_rect()
	assert_gt(under.position.y, 120.0, "under the player, as it was")
	hud.prompt.position = Vector2(300.0, 128.0)
	hud.prompt.size = Vector2(150.0, Letra.row_px())
	hud.prompt.visible = true
	assert_true(under.intersects(hud.prompt.prompt_rect()))
	bubble.refresh()
	assert_false(hud.local_bubble_rect().intersects(hud.prompt.prompt_rect()), "%s is clear of %s" % [hud.local_bubble_rect(), hud.prompt.prompt_rect()])
