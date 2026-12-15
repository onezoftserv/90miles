extends GutTest
## faena-ajena (coop-networking "A teammate's work is shown", inventory-hud "A teammate's hold ring") with
## exactly 1 player, offline (no hosting, no port, no second peer): the row the host would send follows the
## lone player's timed hold and empties on release and when the hold is done; no ring is drawn over the
## lone player (their ring is the prompt's); a client's copy runs the seconds on by its own clock and takes
## only valid rows; and reading the row and drawing the marks change nothing of the run. The body is
## stepped by hand, so the times are exact.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const STEP_S: float = 0.05
const CATCHER_AT: Vector2 = Vector2(200, 200)

var session: CoopSession
var me: PlayerBody
var marks: BodyMarks


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	me.set_physics_process(false)
	marks = BodyMarks.new()
	add_child_autofree(marks)
	marks.set_process(false)
	marks.bind(session, CoopSession.HOST_ID)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _catcher() -> RainCatcher:
	var made := session.spawn_structure(GameState.content.get_entry(&"recipes", &"rain_catcher") as RecipeData, CATCHER_AT) as RainCatcher
	made.set_physics_process(false)
	me.position = CATCHER_AT + Vector2(-8, 0)
	return made


func _hold(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		me.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		me.advance(STEP_S)
		marks.tick()


func _let_go() -> void:
	me.intent = MoveIntent.create()
	me.advance(STEP_S)
	marks.tick()


func test_the_row_follows_the_lone_players_take_down() -> void:
	_catcher()
	_let_go()
	assert_eq(WorkShown.to_net(me.interaction_hold, me), [], "nothing held, nothing sent")
	assert_eq(me.work_fraction(), -1.0)
	_hold(1.5)
	var target: Interactable = me.interaction_hold.target
	assert_not_null(target, "the press is on the take-down point")
	var row: Array = WorkShown.to_net(me.interaction_hold, me)
	assert_eq(row.size(), WorkShown.ROW_SIZE)
	assert_eq(row[0], &"dismantle", "the take-down's prompt id")
	assert_eq(row[1], target.global_position, "where the point stands")
	assert_almost_eq(float(row[2]), 1.5, 0.001, "1.5 s held")
	assert_almost_eq(float(row[3]), 3.0, 0.001, "of the catcher's 3 s")
	assert_almost_eq(me.work_fraction(), 0.5, 0.001, "half way")
	assert_true(WorkShown.valid(row), "a row a client takes")
	me.net._write_shadow()
	assert_eq(me.net.net_work, row, "the state the host sends carries it")
	_let_go()
	assert_eq(WorkShown.to_net(me.interaction_hold, me), [], "let go: nothing sent")
	assert_eq(me.work_fraction(), -1.0)
	me.net._write_shadow()
	assert_eq(me.net.net_work, [])
	assert_eq(multiplayer.get_peers(), PackedInt32Array(), "no second peer")
	assert_true(session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer, "offline")


func test_a_finished_hold_sends_nothing() -> void:
	_catcher()
	_let_go()
	_hold(3.1)
	assert_true(me.interaction_hold.completed or me.interaction_hold.target == null, "the take-down is done")
	assert_eq(WorkShown.to_net(me.interaction_hold, me), [], "a done hold is not shown")
	assert_eq(me.work_fraction(), -1.0)


func test_no_ring_is_drawn_over_the_lone_player() -> void:
	_catcher()
	_let_go()
	_hold(1.0)
	assert_gt(me.work_fraction(), 0.0, "the hold runs")
	assert_false(marks.has_ring(me), "their ring is the prompt's, never one over their head")
	assert_false(marks.has_marker(me))
	assert_eq(marks.ring_fill(me), 0.0)


func test_a_copy_runs_the_seconds_on_by_its_own_clock() -> void:
	var now: Array[float] = [10.0]
	var shown := WorkShown.new()
	shown.clock = func() -> float: return now[0]
	assert_false(shown.active())
	assert_eq(shown.fraction(), -1.0)
	shown.take([&"climb_palm", Vector2(40, 40), 0.5, 2.0])
	assert_true(shown.active())
	assert_eq(shown.prompt_id, &"climb_palm")
	assert_eq(shown.at, Vector2(40, 40))
	assert_almost_eq(shown.fraction(), 0.25, 0.0001, "as sent")
	now[0] = 10.5
	assert_almost_eq(shown.fraction(), 0.5, 0.0001, "half a second on")
	now[0] = 14.0
	assert_eq(shown.fraction(), 1.0, "never past full")
	shown.take([])
	assert_false(shown.active(), "an empty row shows nothing")
	assert_eq(shown.fraction(), -1.0)


func test_only_valid_rows_are_taken() -> void:
	assert_true(WorkShown.valid([]))
	assert_true(WorkShown.valid([&"pick_up", Vector2.ONE, 0.0, 1.0]))
	assert_true(WorkShown.valid(["pick_up", Vector2.ONE, 0, 1]), "a String id and whole seconds")
	var bad: Array = [
		null,
		{},
		[&"pick_up", Vector2.ONE, 0.0],
		[&"pick_up", Vector2.ONE, 0.0, 1.0, 5],
		[&"", Vector2.ONE, 0.0, 1.0],
		[&"x".repeat(WorkShown.MAX_PROMPT_LENGTH + 1), Vector2.ONE, 0.0, 1.0],
		[3, Vector2.ONE, 0.0, 1.0],
		[&"pick_up", Vector2(INF, 0), 0.0, 1.0],
		[&"pick_up", Vector2(1e9, 0), 0.0, 1.0],
		[&"pick_up", Vector2.ONE, NAN, 1.0],
		[&"pick_up", Vector2.ONE, 0.0, 500.0],
		[&"pick_up", Vector2.ONE, 0.0, 0.0],
		[&"pick_up", Vector2.ONE, 2.0, 1.0],
		[&"pick_up", Vector2.ONE, -0.5, 1.0],
		[&"pick_up", "here", 0.0, 1.0],
	]
	for row: Variant in bad:
		assert_false(WorkShown.valid(row), "refused: %s" % [row])
		var shown := WorkShown.new()
		shown.take([&"pick_up", Vector2.ONE, 0.0, 1.0])
		shown.take(row)
		assert_false(shown.active(), "a bad row shows nothing: %s" % [row])


# Two identical runs of the same hold, one reading the row and drawing the marks every frame and one not:
# the body, its hold, its inventory and the catcher are the same on every frame.
func test_reading_the_row_changes_nothing_of_the_run() -> void:
	var with_reads: Array = _run(true)
	var without: Array = _run(false)
	assert_eq(with_reads.size(), without.size())
	assert_eq(with_reads, without, "the same run, frame by frame")


func _run(read: bool) -> Array:
	var run := SESSION_SCENE.instantiate() as CoopSession
	add_child(run)
	run.start()
	var body := run.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	var catcher := run.spawn_structure(GameState.content.get_entry(&"recipes", &"rain_catcher") as RecipeData, CATCHER_AT) as RainCatcher
	catcher.set_physics_process(false)
	body.position = CATCHER_AT + Vector2(-8, 0)
	var view := BodyMarks.new()
	add_child(view)
	view.set_process(false)
	view.bind(run, CoopSession.HOST_ID)
	var frames: Array = []
	for i: int in 80:
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, i < 70)
		body.advance(STEP_S)
		if read:
			body.work_fraction()
			body.net._write_shadow()
			body.work_shown.take(body.net.net_work)
			view.tick()
		frames.append([body.position, body.interaction_hold.progress_s, body.interaction_hold.completed,
			body.inventory.to_net(), is_instance_valid(catcher) and not catcher.is_queued_for_deletion()])
	view.free()
	run.free()
	return frames
