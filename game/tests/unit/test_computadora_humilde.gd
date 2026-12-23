extends GutTest
## computadora-humilde (art-pass "A picture off the screen looks for nobody", crossing "Who is at sea is
## asked of the crossings"): less work for a slow computer, with the same picture and the same answers.
## Every case is one player's, offline.

const FAR := Vector2(-5000.0, -5000.0)


func _house(at: Vector2) -> Sprite2D:
	var house := Sprite2D.new()
	house.texture = load("res://assets/art/structures/faro.png") as Texture2D
	house.centered = false
	house.offset = Vector2(-house.texture.get_width() / 2.0, -house.texture.get_height())
	house.position = at
	add_child_autofree(house)
	SeeThrough.over(house)
	return house


func _seen(house: Sprite2D) -> int:
	var points: Variant = (house.material as ShaderMaterial).get_shader_parameter(&"seen")
	var count: int = 0
	if points != null:
		for point: Vector3 in points as PackedVector3Array:
			count += 1 if point.z > 0.0 else 0
	return count


func _behind(house: Sprite2D) -> Node2D:
	var body := Node2D.new()
	body.add_to_group(PlayerBody.GROUP)
	body.position = house.position + Vector2(0.0, -30.0)
	add_child_autofree(body)
	return body


func _crossing(session: Node, peers: Array[int]) -> Crossing:
	var crossing := Crossing.new()
	crossing.plan = CrossingPlan.new()
	crossing._peers = peers
	crossing.process_mode = Node.PROCESS_MODE_DISABLED
	session.add_child(crossing)
	return crossing


# --- a picture off the screen ---------------------------------------------------------------------

func test_a_house_off_the_screen_looks_for_nobody_and_opens_as_it_comes_into_view() -> void:
	var house := _house(FAR)
	var body := _behind(house)
	var through := house.get_node(NodePath(SeeThrough.NODE)) as SeeThrough
	assert_eq(through.points_behind().size(), 1, "the player stands behind it")
	through._process(0.0)
	assert_eq(_seen(house), 0, "nobody can see it: it does nothing")
	var middle: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * (get_viewport().get_visible_rect().size / 2.0)
	house.global_position = middle + Vector2(0.0, 40.0)
	body.global_position = house.global_position + Vector2(0.0, -30.0)
	through._process(0.0)
	assert_eq(_seen(house), 1, "in view it opens at once")


# --- who is at sea --------------------------------------------------------------------------------

func test_the_only_player_at_sea_is_found_on_their_own_crossing() -> void:
	var session := CoopSession.new()
	var other := CoopSession.new()
	autofree(session)
	autofree(other)
	assert_null(Crossing.ridden_by(session, 1), "nobody is at sea yet")
	var crossing := _crossing(session, [1])
	assert_eq(Crossing.ridden_by(session, 1), crossing)
	assert_null(Crossing.ridden_by(session, 2), "nobody else rides it")
	assert_null(Crossing.ridden_by(other, 1), "nor does anybody of another session")
	assert_eq(Crossing.under_way(other).size(), 0)
	crossing.finished = true
	assert_null(Crossing.ridden_by(session, 1), "it is over")
	crossing.free()
	assert_null(Crossing.ridden_by(session, 1), "and gone")
	assert_eq(Crossing.under_way(session).size(), 0)


func test_the_crossings_under_way_come_oldest_first() -> void:
	var session := CoopSession.new()
	autofree(session)
	var first := _crossing(session, [1])
	var second := _crossing(session, [2])
	assert_eq(Crossing.under_way(session), [first, second] as Array[Crossing])
	first.free()
	var third := _crossing(session, [1])
	assert_eq(Crossing.under_way(session), [second, third] as Array[Crossing])
	third.plan = null
	assert_eq(Crossing.under_way(session), [second] as Array[Crossing], "without a plan it has not left")
