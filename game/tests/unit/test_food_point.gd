extends GutTest
## FoodPoint: what a food structure's interact point offers is its owner's answer. A stand-in owner
## answers; test_a_la_brasa and the rest play the real structures. One presser is all it takes.


class Stand:
	extends Node2D
	var offers: StringName = &""

	func point_prompt(_by: Node) -> StringName:
		return offers

	func point_hold(_by: Node) -> float:
		return 1.5

	func prompt_target(_by: Node, locale: String) -> String:
		return "thing " + locale


func _point(stand: Node2D) -> FoodPoint:
	add_child_autofree(stand)
	var point := FoodPoint.new()
	stand.add_child(point)
	return point


func test_it_offers_what_its_owner_offers() -> void:
	var stand := Stand.new()
	var point := _point(stand)
	var by := Node.new()
	add_child_autofree(by)
	assert_false(point.usable_by(by), "nothing for this player")
	stand.offers = &"put_fish"
	assert_true(point.usable_by(by))
	assert_eq(point.prompt_id_for(by), &"put_fish")
	assert_eq(point.hold_time_for(by), 1.5)
	assert_eq(point.prompt_target(by, "es"), "thing es")


func test_with_an_owner_that_answers_nothing_it_offers_nothing() -> void:
	var point := _point(Node2D.new())
	assert_false(point.usable_by(null))
	assert_eq(point.prompt_id_for(null), &"")
	assert_eq(point.hold_time_for(null), 0.0, "instant")


func test_it_has_the_name_its_owners_look_for() -> void:
	assert_eq(_point(Node2D.new()).name, FoodPoint.NODE_NAME)
