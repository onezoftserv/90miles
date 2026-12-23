extends GutTest
## donde-ibas, coop-networking "Intent delivery": how movement intents are written in a message and read
## back, and that what another player's game may send instead is nothing.

const DT: float = 1.0 / 60.0


func _walk(first_seq: int, count: int, direction: Vector2 = Vector2.RIGHT, interact: bool = false, presses: int = 0) -> Array[PendingIntent]:
	var intents: Array[PendingIntent] = []
	for i: int in count:
		intents.append(PendingIntent.create(first_seq + i, MoveIntent.create(direction, true, false, interact), DT, presses))
	return intents


func _same(a: Array[PendingIntent], b: Array[PendingIntent]) -> bool:
	if a.size() != b.size():
		return false
	for i: int in a.size():
		if a[i].seq != b[i].seq or a[i].delta != b[i].delta or a[i].presses != b[i].presses \
				or a[i].intent.direction != b[i].intent.direction or a[i].intent.run != b[i].intent.run \
				or a[i].intent.crouch != b[i].intent.crouch or a[i].intent.interact_held != b[i].intent.interact_held:
			return false
	return true


func test_what_is_written_is_read_the_same() -> void:
	var walked := _walk(41, 30, Vector2.from_angle(0.7))
	walked.append_array(_walk(71, 4, Vector2(0.123, -0.456), true, 31))
	walked.append_array(_walk(75, 1, Vector2.ZERO))
	walked[0].intent.crouch = true
	assert_true(_same(IntentRuns.unpack(IntentRuns.pack(walked)), walked))


func test_what_the_host_has_already_is_not_made_again() -> void:
	var walked := _walk(41, 30)
	walked.append_array(_walk(71, 5, Vector2.UP))
	var message: PackedByteArray = IntentRuns.pack(walked)
	assert_true(_same(IntentRuns.unpack(message, 60), walked.slice(20)))
	assert_true(_same(IntentRuns.unpack(message, 72), walked.slice(32)))
	assert_eq(IntentRuns.unpack(message, 75).size(), 0)
	assert_eq(IntentRuns.unpack(message, 900).size(), 0)


func test_a_message_says_the_newest_step_its_sender_has_seen() -> void:
	assert_eq(IntentRuns.seen_step(IntentRuns.pack(_walk(1, 3), 4321)), 4321)
	assert_eq(IntentRuns.seen_step(IntentRuns.pack(_walk(1, 3))), 0, "it has seen none")
	assert_eq(IntentRuns.seen_step(PackedByteArray([1, 2, 3])), 0, "not a message")


func test_two_seconds_straight_take_the_room_of_one_intent() -> void:
	var walked := _walk(1, 120)
	assert_eq(IntentRuns.count(walked), 1)
	assert_eq(IntentRuns.pack(walked).size(), IntentRuns.HEAD_BYTES + IntentRuns.RUN_BYTES)
	assert_eq(IntentRuns.unpack(IntentRuns.pack(walked)).size(), 120)


func test_a_message_with_everything_fits_in_one_packet() -> void:
	var walked: Array[PendingIntent] = []
	for i: int in PredictionBuffer.MAX_PENDING:
		walked.append(PendingIntent.create(i + 1, MoveIntent.create(Vector2.from_angle(i * 0.01)), DT))
	assert_lt(IntentRuns.pack(walked).size(), 1600, "a stick that turned all the time: two packets at most")
	assert_true(_same(IntentRuns.unpack(IntentRuns.pack(walked)), walked))


func test_the_newest_runs_are_whole_runs() -> void:
	var walked := _walk(1, 10)
	walked.append_array(_walk(11, 10, Vector2.UP))
	walked.append_array(_walk(21, 10, Vector2.LEFT))
	assert_eq(IntentRuns.newest(walked, 2)[0].seq, 11)
	assert_eq(IntentRuns.newest(walked, 9).size(), 30)
	assert_eq(IntentRuns.newest([], 9).size(), 0)


func test_a_change_of_time_step_ends_a_message() -> void:
	var walked := _walk(1, 10)
	walked[3].delta = 0.05
	assert_eq(IntentRuns.newest(walked, 9)[0].seq, 5)


func test_a_message_that_is_not_ours_is_nothing() -> void:
	var good: PackedByteArray = IntentRuns.pack(_walk(1, 3))
	assert_eq(IntentRuns.unpack(PackedByteArray()).size(), 0)
	assert_eq(IntentRuns.unpack(good.slice(0, IntentRuns.HEAD_BYTES)).size(), 0, "no runs")
	assert_eq(IntentRuns.unpack(good.slice(0, good.size() - 1)).size(), 0, "a run cut short")
	var none_alike: PackedByteArray = good.duplicate()
	none_alike[IntentRuns.HEAD_BYTES] = 0
	assert_eq(IntentRuns.unpack(none_alike).size(), 0, "a run of none")
	var too_many: PackedByteArray = good.duplicate()
	too_many[IntentRuns.HEAD_BYTES] = IntentRuns.MAX_INTENTS + 1
	assert_eq(IntentRuns.unpack(too_many).size(), 0, "more than a client keeps")
	var from_zero: PackedByteArray = good.duplicate()
	from_zero.encode_u32(0, 0)
	assert_eq(IntentRuns.unpack(from_zero).size(), 0)
