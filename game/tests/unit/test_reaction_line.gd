extends GutTest
## lo-esquivaste (creatures-ai "A dodge counts on every line"): what the host makes of the steps a
## friend's messages say they have seen.

const NOW: int = 6000


func _heard(late_steps: Array[int]) -> ReactionLine:
	var line := ReactionLine.new()
	for i: int in late_steps.size():
		line.take(NOW + i - late_steps[i], NOW + i)
	return line


func _even(late_steps: int, messages: int = 300) -> Array[int]:
	var late: Array[int] = []
	late.resize(messages)
	late.fill(late_steps)
	return late


func test_nothing_heard_waits_for_nobody() -> void:
	assert_eq(ReactionLine.new().wait_s(), 0.0, "alone, and the host's own player")


func test_an_even_line_is_its_whole_way() -> void:
	assert_almost_eq(_heard(_even(12)).wait_s(), 0.2, 0.001, "twelve steps there and back")


func test_an_uneven_line_gives_a_little_more_than_its_mean() -> void:
	var late: Array[int] = []
	for i: int in 300:
		late.append(6 if i % 2 == 0 else 12)
	var wait_s: float = _heard(late).wait_s()
	assert_gt(wait_s, 0.15, "over its mean")
	assert_lte(wait_s, 0.21, "not over its slowest")


func test_one_late_message_moves_it_little() -> void:
	var late: Array[int] = _even(6)
	late.append(21)
	assert_lt(_heard(late).wait_s(), 0.12)


func test_no_line_and_no_lie_gains_more_than_the_most() -> void:
	assert_almost_eq(_heard(_even(600)).wait_s(), ReactionLine.MAX_S, 0.001, "ten seconds ago")
	var liar := ReactionLine.new()
	liar.take(1, NOW)
	assert_almost_eq(liar.wait_s(), ReactionLine.MAX_S, 0.001)


func test_steps_that_cannot_be_are_not_heard() -> void:
	var line := ReactionLine.new()
	line.take(NOW + 5, NOW)
	line.take(0, NOW)
	line.take(-3, NOW)
	assert_eq(line.wait_s(), 0.0)


func test_a_client_that_comes_back_starts_again() -> void:
	var line := _heard(_even(12))
	line.clear()
	assert_eq(line.wait_s(), 0.0)
