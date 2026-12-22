extends GutTest
## la-borda (crossing "The deck's edge") with exactly 1 player, offline: walking to the edge of the raft,
## as anyone does to reach the paddle, no longer steps off it; going on pushing does; and what throws a
## rider in still does at once.

const EDGE_WAIT_S: float = 0.5

var crossing: Crossing
var body: PlayerBody


func before_each() -> void:
	WeatherManager.stop()
	crossing = CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	body = crossing.body_of(1)
	body.global_position = crossing.deck_center()


func after_each() -> void:
	WeatherManager.stop()


func _walk(way: Vector2, seconds: float) -> void:
	body.intent = MoveIntent.create(way)
	CrossingRig.run(crossing, seconds)


func test_solo_a_walk_stops_at_every_edge() -> void:
	for way: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		body.global_position = crossing.deck_center()
		body.intent = MoveIntent.create(way)
		var steps: int = 0
		var rim: Rect2 = crossing.deck_rect().grow(-DeckEdge.INSIDE_PX * 2.0)
		while rim.has_point(body.global_position) and steps < 40:
			CrossingRig.run(crossing, CrossingRig.STEP_S)
			steps += 1
		assert_lt(steps, 40, "%s: reached the edge" % way)
		CrossingRig.run(crossing, EDGE_WAIT_S)
		crossing.advance(0.0)
		assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "%s: still aboard" % way)
		assert_true(crossing.deck_rect().has_point(body.global_position), "%s: on the planks" % way)
		body.intent = MoveIntent.create(Vector2.ZERO)
		CrossingRig.run(crossing, 0.2)
	assert_eq(body.meters.energy, body.meters.energy_cap(), "nobody paid for a fall")


func test_solo_pushing_on_steps_off() -> void:
	_walk(Vector2.LEFT, 0.6 + crossing.tuning.edge_push_s + 0.5)
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER, "it is still a way into the sea")


func test_solo_letting_go_starts_the_push_again() -> void:
	for turn: int in 4:
		_walk(Vector2.LEFT, 1.0 if turn == 0 else EDGE_WAIT_S)
		_walk(Vector2.ZERO, 0.2)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "four short pushes are not one long one")


func test_solo_put_in_the_water_is_in_at_once() -> void:
	body.global_position = crossing.deck_center() + Vector2(crossing.deck_rect().size.x, 0.0)
	CrossingRig.run(crossing, 0.1)
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER)
