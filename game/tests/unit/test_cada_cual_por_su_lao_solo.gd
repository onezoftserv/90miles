extends GutTest
## cada-cual-por-su-lao (ui-shell "Spoken meter lines"): friends who are hot, tired or thirsty at
## the same time say it each in their own way, also when it is the second time for one of them and the first for
## another. With exactly 1 player, offline, the lines come one after another in the order they are written.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")

var session: CoopSession
var voices: MeterVoices


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.body(1).player_input.enabled = false
	voices = MeterVoices.new()
	voices.set_process(false)
	add_child_autofree(voices)
	voices.bind(session)


func after_each() -> void:
	NetManager.leave()


# The place in a set of `count` lines of what slot `slot` says the `nth` time.
func _place(slot: int, nth: int, count: int) -> int:
	return (VoiceTurns.apart(slot, count) + nth) % count


func test_solo_the_lines_come_in_the_order_they_are_written() -> void:
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	for key: StringName in [&"heat_50", &"thirst_50", &"sunstroke"] as Array[StringName]:
		var from: int = voices.first_of(voices.lines, key, session.body(1))
		session.body(1).look_slot = 0
		assert_eq(voices.first_of(voices.lines, key, session.body(1)), from, "the first slot begins where the set does")


func test_two_friends_never_meet_while_one_has_spoken_a_few_times_more() -> void:
	for count: int in range(4, 15):
		for ahead: int in count / 2:
			assert_ne(_place(0, ahead, count), _place(1, 0, count), "%d lines, %d ahead" % [count, ahead])


func test_four_friends_begin_on_four_lines() -> void:
	for count: int in range(4, 15):
		var places: Dictionary[int, bool] = {}
		for slot: int in NetPeers.MAX_PLAYERS:
			places[_place(slot, 0, count)] = true
		assert_eq(places.size(), NetPeers.MAX_PLAYERS, "%d lines" % count)


func test_the_second_sunstroke_of_one_is_not_the_first_of_another() -> void:
	for key: StringName in [&"heat_50", &"sunstroke", &"burnt"] as Array[StringName]:
		var count: int = voices.lines.count(key)
		assert_gte(count, 8, "a set with room for four: %s" % key)
		for one: int in NetPeers.MAX_PLAYERS:
			for other: int in NetPeers.MAX_PLAYERS:
				if one != other:
					assert_ne(_place(one, 1, count), _place(other, 0, count), "%s, slots %d and %d" % [key, one, other])


func test_a_short_set_still_gives_each_the_next_line() -> void:
	for slot: int in NetPeers.MAX_PLAYERS:
		assert_eq(VoiceTurns.apart(slot, 3), slot)
