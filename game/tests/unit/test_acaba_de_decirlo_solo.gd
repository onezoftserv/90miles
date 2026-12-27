extends GutTest
## acaba-de-decirlo (ui-shell "The player finishes what they are saying") with exactly 1 player, offline: what
## the sky or the tide make the player say waits until the line over their head has been read; a
## line that cannot wait cuts in, and what it cut is said after it; and nobody says old news.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FIRST: String = "El calor me tumbó. Un techo, agua o un coco, hasta que se me quite."
const SECOND: String = "Con esta lluvia no hay guardafronteras. Si nos vamos, es ahora."
const THIRD: String = "Va a entrar el norte."
const DANGER: String = "¡Un tiburón!"

var session: CoopSession
var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.weather.start_weather(&"calm")
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	body = session.body(1)
	body.player_input.enabled = false


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _bubble() -> SpeechBubble:
	return body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble


func _said() -> String:
	return _bubble().text if _bubble() != null else ""


# The line over the player's head is read for `seconds`.
func _read(seconds: float) -> void:
	for _turn: int in roundi(seconds / 0.1):
		if _bubble() != null:
			_bubble()._process(0.1)


func test_solo_a_line_waits_until_the_one_before_is_read() -> void:
	session.say_in_turn(body, FIRST, 2.5)
	assert_eq(_said(), FIRST, "nothing over the head: at once")
	session.say_in_turn(body, SECOND, 2.5)
	session.say_in_turn(body, THIRD, 2.5)
	assert_eq(_said(), FIRST)
	_read(SpeechBubble.read_s(FIRST) - 0.5)
	assert_eq(_said(), FIRST, "not read yet")
	_read(1.0)
	assert_eq(_said(), SECOND, "the first that was asked goes first")
	_read(SpeechBubble.read_s(SECOND) + 0.5)
	assert_eq(_said(), THIRD)


func test_a_line_that_stays_longer_than_its_reading_gives_way_once_read() -> void:
	session.show_bubble(body, THIRD, null, 30.0)
	session.say_in_turn(body, SECOND, 2.5)
	_read(SpeechBubble.read_s(THIRD) + 0.3)
	assert_eq(_said(), SECOND)


func test_a_danger_cuts_in_and_the_line_it_cut_is_said_after() -> void:
	session.say_in_turn(body, FIRST, 2.5)
	session.say_in_turn(body, SECOND, 2.5)
	_read(0.5)
	session.show_bubble(body, DANGER)
	assert_eq(_said(), DANGER, "at once")
	_read(SpeechBubble.read_s(DANGER) + 0.3)
	assert_eq(_said(), FIRST, "said again: nobody had read it")
	_read(SpeechBubble.read_s(FIRST) + 0.3)
	assert_eq(_said(), SECOND)


func test_a_line_almost_read_is_not_said_again() -> void:
	session.say_in_turn(body, FIRST, 2.5)
	_read(SpeechBubble.read_s(FIRST) * 0.7)
	session.show_bubble(body, DANGER)
	_read(SpeechBubble.read_s(DANGER) - 0.2)
	assert_eq(_said(), DANGER)
	assert_eq(_bubble().after.size(), 0, "it was understood")


func test_a_line_cut_twice_counts_all_the_time_it_was_up() -> void:
	session.say_in_turn(body, FIRST, 2.5)
	for turn: int in 2:
		assert_eq(_said(), FIRST, "said")
		_read(SpeechBubble.read_s(FIRST) * 0.35)
		session.show_bubble(body, DANGER)
		assert_eq(_said(), DANGER)
		assert_eq(_bubble().after.size(), 1 - turn, "the second time it has been up long enough")
		_read(SpeechBubble.read_s(DANGER) + 0.1)


func test_a_phrase_cut_short_does_not_come_back() -> void:
	session.show_bubble(body, FIRST)
	session.show_bubble(body, DANGER)
	_read(SpeechBubble.read_s(DANGER) + 1.0)
	await wait_process_frames(2)
	assert_eq(_said(), "", "only what was asked to wait is said after")


func test_old_news_is_not_told() -> void:
	session.show_bubble(body, FIRST, null, 30.0)
	session.say_in_turn(body, SECOND, 2.5)
	_bubble().after[0].left_s = 0.05
	_read(0.2)
	assert_eq(_bubble().after.size(), 0)
	_read(SpeechBubble.read_s(FIRST) + 1.0)
	assert_eq(_said(), FIRST, "it waited too long")


func test_the_sky_waits_for_what_the_body_says() -> void:
	var watch := WeatherWatch.new()
	add_child_autofree(watch)
	watch.set_process(false)
	watch.bind(session, 1, null)
	session.show_bubble(body, FIRST)
	WeatherManager.sky.weather.start_weather(&"neblina")
	watch.step()
	assert_eq(watch.last_line, "", "un-texto-a-la-vez: its words are chosen once they can be said")
	assert_eq(_said(), FIRST, "the sun's line is still being read")
	_read(SpeechBubble.read_s(FIRST) + 0.1)
	watch.step()
	assert_ne(watch.last_line, "")
	assert_eq(_said(), watch.last_line, "then the fog's")


func test_what_was_said_ashore_stays_ashore_and_what_was_said_at_sea_at_sea() -> void:
	var beach: TerrainQuery = body.terrain
	session.show_bubble(body, FIRST)
	session.say_in_turn(body, SECOND, 2.5)
	var crossing: Crossing = CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, 60.0)
	assert_eq(_said(), "", "aboard, nobody goes on about the beach")
	session.show_bubble(body, DANGER)
	crossing._bind_body(body)
	assert_eq(_said(), DANGER, "what is said at sea is heard there, though the crossing's state comes again")
	session.say_in_turn(body, SECOND, 2.5)
	IslandArrival.land(body, Vector2(64.0, 64.0), beach)
	assert_eq(_said(), "", "nor about the sea on the next beach")
	session.say_in_turn(body, THIRD, 2.5)
	assert_eq(_said(), THIRD, "which has its own first line")


func test_a_wound_goes_over_what_waited_its_turn_and_not_over_what_could_not_wait() -> void:
	var voices := MeterVoices.new()
	voices.set_process(false)
	add_child_autofree(voices)
	voices.bind(session)
	voices.held = false
	voices.tick(voices.tuning.settle_s + 0.1)
	session.say_in_turn(body, SECOND, 2.5)
	assert_eq(_said(), SECOND)
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	voices.tick(0.1)
	assert_ne(_said(), SECOND, "what stops the blood is said now")
	assert_eq(_bubble().after.map(func(waiting: SpeechBubble.Waiting) -> String: return waiting.text), [SECOND], "and the sky after it")
	var cure: String = _said()
	body.meters.set_status(DataEnums.Status.STUNG, true)
	voices.tick(0.1)
	assert_eq(_said(), cure, "one wound's cure is read before the next one's")


func test_solo_what_a_sign_far_off_makes_them_say_comes_back_after_a_danger() -> void:
	var smoke := SmokeSigns.new()
	smoke.set_process(false)
	add_child_autofree(smoke)
	smoke.session = session
	session.show_bubble(body, FIRST)
	assert_false(smoke._say_once(SmokeSigns.LINE_KEY, SECOND, 0.0, 4.5), "not over what they are saying")
	CoopSession.fall_silent(body)
	assert_true(smoke._say_once(SmokeSigns.LINE_KEY, SECOND, 0.0, 4.5))
	var line: String = _said()
	assert_ne(line, "")
	_read(0.5)
	session.show_bubble(body, DANGER)
	_read(SpeechBubble.read_s(DANGER) + 0.5)
	assert_eq(_said(), line, "nobody had read it")
