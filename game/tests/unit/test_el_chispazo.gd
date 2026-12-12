extends GutTest
## el-chispazo (Don't Starve Together's hit sparks), with exactly 1 player, offline (CreatureRig, no
## session): each new blow on a creature shows a small star over its body, big then small, on
## alternate sides, gone within LIFE_S; the count a peer first reads makes none.

const FRAME: float = 1.0 / 60.0


# The sparks beside `creature` (they are made in its parent, clear of its flash).
func _sparks(creature: Node) -> Array[HitSpark]:
	var found: Array[HitSpark] = []
	for child: Node in creature.get_parent().get_children():
		if child is HitSpark and not child.is_queued_for_deletion():
			found.append(child as HitSpark)
	return found


func test_a_blow_sparks_once_and_the_spark_goes() -> void:
	var rig := CreatureRig.make(self)
	var crab := rig.creature(&"land_crab", Vector2i(3, 10))
	var flash := crab.get_node(^"HitFlash") as HitFlash
	flash._process(FRAME)
	assert_eq(_sparks(crab).size(), 0, "no blow, no spark")
	crab.hit_serial += 1
	flash._process(FRAME)
	var sparks := _sparks(crab)
	assert_eq(sparks.size(), 1, "one spark for the blow")
	if sparks.is_empty():
		return
	var spark := sparks[0]
	assert_lt(spark.position.y, crab.position.y, "over the body, not at the feet")
	assert_eq(spark.ray_px(), HitSpark.RAY_BIG_PX, "big at first")
	spark.step(HitSpark.LIFE_S * 0.6)
	assert_eq(spark.ray_px(), HitSpark.RAY_SMALL_PX, "then small")
	crab.hit_serial += 1
	flash._process(FRAME)
	var second: HitSpark = null
	for other: HitSpark in _sparks(crab):
		if other != spark:
			second = other
	assert_not_null(second, "a second blow, a second spark")
	if second != null:
		assert_eq(second.position.x - crab.position.x, -(spark.position.x - crab.position.x), "on the other side")
	spark.step(HitSpark.LIFE_S)
	assert_true(spark.is_queued_for_deletion(), "gone within its life")


func test_the_count_first_read_makes_no_spark() -> void:
	var rig := CreatureRig.make(self)
	var crab := rig.creature(&"land_crab", Vector2i(3, 10))
	var flash := HitFlash.new()
	crab.get_node(^"HitFlash").free()
	crab.hit_serial = 4
	crab.add_child(flash)
	flash._process(FRAME)
	assert_eq(_sparks(crab).size(), 0, "a joiner reading 4 blows sees no spark")
