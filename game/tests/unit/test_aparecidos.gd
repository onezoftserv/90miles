extends GutTest
## animo-tiers, ui-shell "Los aparecidos": the schedule is a pure function of the run seed, the
## player's peer id and the time, so it is the same every time it is asked and never needs sending.

const SLOTS: int = 400

var tuning: AnimoTuning


func before_each() -> void:
	tuning = AnimoTuning.load_default()


func _shape(phantom: Aparecidos.Phantom) -> Array:
	if phantom == null:
		return []
	return [phantom.kind, phantom.slot, phantom.start_s, phantom.end_s, phantom.offset, phantom.octant, phantom.band]


func _kinds(run_seed: int, key: int, count: int) -> Array[int]:
	var kinds: Array[int] = []
	for slot: int in count:
		var phantom := Aparecidos.in_slot(run_seed, key, slot, tuning)
		kinds.append(phantom.kind if phantom != null else -1)
	return kinds


func test_the_same_seed_player_and_slot_give_the_same_phantom() -> void:
	for slot: int in 60:
		assert_eq(_shape(Aparecidos.in_slot(1234, 1, slot, tuning)), _shape(Aparecidos.in_slot(1234, 1, slot, tuning)))


func test_another_player_or_another_run_sees_something_else() -> void:
	assert_ne(_kinds(1234, 1, 60), _kinds(1234, 2, 60), "per player")
	assert_ne(_kinds(1234, 1, 60), _kinds(1235, 1, 60), "per run")


func test_every_phantom_stays_inside_its_slot_and_at_the_views_edge() -> void:
	var shown: int = 0
	var seen: Dictionary[int, bool] = {}
	for slot: int in SLOTS:
		var phantom := Aparecidos.in_slot(7, 1, slot, tuning)
		if phantom == null:
			continue
		shown += 1
		seen[phantom.kind] = true
		assert_gte(phantom.start_s, float(slot) * tuning.slot_s)
		assert_lte(phantom.end_s, float(slot + 1) * tuning.slot_s + 0.0001)
		var span: Vector2 = tuning.world_s if phantom.kind == Aparecidos.Kind.WORLD else tuning.flicker_s
		assert_between(phantom.end_s - phantom.start_s, span.x - 0.0001, span.y + 0.0001)
		var on_edge: float = pow(phantom.offset.x / tuning.edge_half_px.x, 2.0) + pow(phantom.offset.y / tuning.edge_half_px.y, 2.0)
		assert_almost_eq(on_edge, 1.0, 0.02, "on the view's edge, far from the player")
		assert_gt(phantom.offset.length(), tuning.dispel_px, "never born already dispelled")
		assert_between(phantom.octant, 0, 7)
		assert_between(phantom.band, 0.0, 1.0)
	assert_between(float(shown) / float(SLOTS), tuning.appear_chance - 0.1, tuning.appear_chance + 0.1, "about 6 slots in 10")
	assert_eq(seen.size(), 3, "all three kinds turn up")


func test_at_is_the_slots_phantom_only_while_it_lasts() -> void:
	var found: Aparecidos.Phantom = null
	for slot: int in 40:
		found = Aparecidos.in_slot(99, 1, slot, tuning)
		if found != null:
			break
	assert_not_null(found)
	if found == null:
		return
	var middle: float = (found.start_s + found.end_s) / 2.0
	assert_eq(_shape(Aparecidos.at(99, 1, middle, tuning)), _shape(found))
	assert_null(Aparecidos.at(99, 1, found.end_s + 0.001, tuning))
	if found.start_s > float(found.slot) * tuning.slot_s + 0.01:
		assert_null(Aparecidos.at(99, 1, found.start_s - 0.005, tuning))
	assert_null(Aparecidos.at(99, 1, -1.0, tuning))


func test_the_blink_is_on_then_off() -> void:
	assert_true(Aparecidos.blink_on(10.0, 10.0, tuning))
	assert_true(Aparecidos.blink_on(10.29, 10.0, tuning))
	assert_false(Aparecidos.blink_on(10.31, 10.0, tuning))
	assert_true(Aparecidos.blink_on(10.51, 10.0, tuning))


# Pinned: run seed 1, the solo player (peer 1), the first 12 slots. A change to the dice order or
# the tuning's shares moves it, which is the point.
func test_run_seed_1_is_pinned() -> void:
	assert_eq(_kinds(1, 1, 12), PINNED)


const PINNED: Array[int] = [-1, 0, 2, -1, 0, -1, 0, 0, -1, 0, 0, -1]
