extends GutTest
## HeavyHandle (player-movement "Heavy loads"): it only reports the press and the release, and the
## keeper decides. A stand-in keeper records what it is asked; test_lo_pesao plays the real one.


class Keeper:
	extends Node
	var allows: bool = true
	var carried: bool = false
	var asked: Array[StringName] = []

	func can_carry(_load: Node, _by: Node) -> bool:
		return allows

	func take(_load: Node, _by: Node) -> void:
		asked.append(&"take")

	func let_go(_load: Node, _by: Node) -> void:
		asked.append(&"let_go")

	func carries(_load: Node, _by: Node) -> bool:
		return carried


var keeper: Keeper
var handle: HeavyHandle
var by: Node


func before_each() -> void:
	keeper = Keeper.new()
	add_child_autofree(keeper)
	handle = HeavyHandle.new()
	handle.keeper = keeper
	add_child_autofree(handle)
	by = Node.new()
	add_child_autofree(by)


func test_it_is_taken_at_once_and_walked_with() -> void:
	assert_eq(handle.hold_time_for(by), 0.0)
	assert_eq(handle.prompt_id_for(by), &"carry_heavy")
	assert_true(handle.walks_while_held())


func test_it_is_offered_only_when_the_keeper_says_so() -> void:
	assert_true(handle.usable_by(by))
	keeper.allows = false
	assert_false(handle.usable_by(by))
	handle.keeper = null
	assert_false(handle.usable_by(by), "no keeper")


func test_a_press_and_its_release_are_passed_on() -> void:
	watch_signals(handle)
	handle.use(by)
	handle.release(by)
	assert_eq(keeper.asked, [&"take", &"let_go"] as Array[StringName])
	assert_signal_emit_count(handle, "interacted", 1)


func test_a_disabled_handle_takes_nothing() -> void:
	watch_signals(handle)
	handle.enabled = false
	handle.use(by)
	assert_eq(keeper.asked.size(), 0)
	assert_signal_not_emitted(handle, "interacted")


func test_the_carry_waits_for_the_hosts_answer_then_lasts_while_carried() -> void:
	assert_true(handle.lasts_while_held(by, 0.0), "no answer yet")
	assert_true(handle.lasts_while_held(by, HeavyHandle.ANSWER_S - 0.01))
	assert_false(handle.lasts_while_held(by, HeavyHandle.ANSWER_S), "never taken up")
	keeper.carried = true
	assert_true(handle.lasts_while_held(by, 30.0))
