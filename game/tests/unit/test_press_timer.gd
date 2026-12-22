extends GutTest
## PressTimer on its own (inventory-hud "Hold ring"): when a held press is up, how full its ring is,
## and when a lock lets go. test_hold_ring plays it through the HUD. Only the one presser is needed.


func _thing(hold_s: float = 2.0) -> Interactable:
	var thing := Interactable.new()
	thing.hold_time_s = hold_s
	add_child_autofree(thing)
	return thing


func _presser(at: Vector2 = Vector2.ZERO) -> Node2D:
	var by := Node2D.new()
	by.position = at
	add_child_autofree(by)
	return by


func test_a_hold_ends_once_on_the_call_that_reaches_it() -> void:
	var timer := PressTimer.new()
	assert_false(timer.advance(10.0), "nothing runs")
	timer.start(1.0)
	assert_false(timer.advance(0.5))
	assert_almost_eq(timer.progress(), 0.5, 0.0001)
	assert_true(timer.advance(0.5))
	assert_false(timer.running)
	assert_eq(timer.progress(), 1.0)
	assert_false(timer.advance(0.5), "only once")
	assert_true(timer.completed, "done until reset")


func test_a_sum_of_frames_just_short_counts_as_the_hosts_hold_does() -> void:
	var timer := PressTimer.new()
	timer.start(1.0)
	assert_false(timer.advance(1.0 - InteractionHold.TOLERANCE_S * 2.0))
	assert_true(timer.advance(InteractionHold.TOLERANCE_S))


func test_no_or_less_than_no_duration_ends_on_the_first_call() -> void:
	var timer := PressTimer.new()
	timer.start(-3.0)
	assert_eq(timer.duration_s, 0.0)
	assert_eq(timer.progress(), 1.0)
	assert_true(timer.advance(0.0))


func test_reset_empties_it() -> void:
	var timer := PressTimer.new()
	timer.lock(_thing())
	timer.advance(1.0)
	timer.reset()
	assert_eq(timer.progress(), 0.0)
	assert_eq(timer.elapsed_s, 0.0)
	assert_null(timer.target)
	assert_false(timer.running)
	assert_false(timer.completed)


func test_a_lock_runs_for_the_things_hold_time() -> void:
	var timer := PressTimer.new()
	var thing := _thing(3.0)
	timer.lock(thing)
	assert_eq(timer.target, thing)
	assert_eq(timer.duration_s, 3.0)
	assert_true(timer.running)


func test_a_running_lock_holds_within_reach_and_drops_beyond_it() -> void:
	var timer := PressTimer.new()
	timer.lock(_thing())
	assert_true(timer.keeps(_presser(Vector2(20.0, 0.0)), 20.0))
	assert_false(timer.keeps(_presser(Vector2(21.0, 0.0)), 20.0))
	assert_null(timer.target, "the lock is dropped")
	assert_false(timer.running)


func test_a_finished_press_keeps_it_however_far() -> void:
	var timer := PressTimer.new()
	var thing := _thing(1.0)
	timer.lock(thing)
	timer.advance(1.0)
	assert_true(timer.keeps(_presser(Vector2(500.0, 0.0)), 20.0))
	assert_eq(timer.target, thing)


func test_a_disabled_or_freed_target_drops_even_a_finished_press() -> void:
	var timer := PressTimer.new()
	var thing := _thing(1.0)
	timer.lock(thing)
	timer.advance(1.0)
	thing.enabled = false
	assert_false(timer.keeps(_presser(), 20.0), "disabled")
	assert_false(timer.completed)
	var gone := Interactable.new()
	add_child(gone)
	timer.lock(gone)
	gone.free()
	assert_false(timer.keeps(_presser(), 20.0), "freed")
