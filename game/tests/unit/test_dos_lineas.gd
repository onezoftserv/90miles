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
