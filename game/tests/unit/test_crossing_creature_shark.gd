extends GutTest
## creatures-ai "Crossing reef shark": the crossing's shark pass is resolved by a reef shark
## creature, with the crossing's own numbers.

const SHARK := CrossingBeat.Kind.SHARK_PASS
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	NetManager.leave()


# The reef sharks the crossing's session shows (crossing-shark-sync: through the entity spawner,
# so every peer sees them), none left under the crossing itself.
func _sharks(crossing: Crossing) -> Array[Creature]:
	var found: Array[Creature] = []
	for child: Node in (crossing.get_parent() as CoopSession).entities.get_children():
		var creature := child as Creature
		if creature != null and creature.data.id == &"reef_shark" and not creature.is_queued_for_deletion():
			found.append(creature)
	for child: Node in crossing.get_children():
		assert_false(child is Creature, "no creature outside the session's spawner")
	return found


func test_the_default_threats_are_the_creature_backed_ones() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	assert_true(crossing.threats is CreatureThreats)


func test_solo_pass_bites_the_tired_swimmer_and_a_reef_shark_circles_then_leaves() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingRig.beat(1.0, SHARK)])
	var body := crossing.body_of(1)
	crossing.throw_in(1)
	body.meters.energy = 15.0
	CrossingRig.run(crossing, 1.1)
	assert_eq(body.meters.health, 75.0)
	assert_true(body.meters.has_status(DataEnums.Status.BLEEDING))
	assert_eq(crossing.integrity.value, 100.0)
	var sharks := _sharks(crossing)
	assert_eq(sharks.size(), 1)
	if sharks.is_empty():
		return
	assert_true(sharks[0].is_passing(), "a passing creature: it leaves by itself")
	assert_lt(sharks[0].position.distance_to(body.global_position), 32.0, "beside the bitten swimmer")
	sharks[0].advance(6.1)
	assert_true(sharks[0].is_queued_for_deletion(), "gone after its circle time")


func test_the_island_spawner_does_not_count_the_crossing_shark() -> void:
	var session := CrossingRig.make_session(self, 1)
	var spawner := CreatureSpawner.new()
	session.add_child(spawner)
	spawner.setup(session, SANDBAR)
	spawner.spawn_permanent()
	var island_sharks := spawner.creatures(&"reef_shark").size()
	var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, 90.0, [CrossingRig.beat(1.0, SHARK)])
	crossing.throw_in(1)
	crossing.body_of(1).meters.energy = 15.0
	CrossingRig.run(crossing, 1.1)
	assert_eq(_sharks(crossing).size(), island_sharks + 1, "the crossing's shark is out")
	assert_eq(spawner.creatures(&"reef_shark").size(), island_sharks, "but it is not one of the island's")


func test_a_fit_swimmer_is_left_alone_and_the_raft_takes_the_hit() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingRig.beat(1.0, SHARK)])
	crossing.throw_in(1)
	crossing.body_of(1).meters.energy = 80.0
	CrossingRig.run(crossing, 1.1)
	assert_eq(crossing.body_of(1).meters.health, 100.0)
	assert_eq(crossing.integrity.value, 80.0)


# la-aleta-se-fue: every step after it was cut short by a script error.
func test_solo_a_warned_shark_that_dies_brings_no_pass() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingRig.beat(5.0, SHARK)])
	var threats := crossing.threats as CreatureThreats
	var event: CrossingBeat = crossing.plan.events[0]
	threats.warn(event, crossing, Vector2(40.0, 40.0))
	var sharks := _sharks(crossing)
	assert_eq(sharks.size(), 1)
	if sharks.is_empty():
		return
	sharks[0].free()
	CrossingRig.run(crossing, 5.1)
	assert_eq(crossing.integrity.value, 100.0, "nothing left to bite")
	assert_eq(_sharks(crossing).size(), 0)
	assert_engine_error_count(0)


# Feeds the fin of a pass at 10 s a sleepy bait from peer 1's hand, 2 s before it strikes.
func _fed(count: int) -> Crossing:
	var crossing := CrossingRig.make(self, &"raft", count, 100.0, 90.0, [CrossingRig.beat(10.0, SHARK)])
	for peer: int in crossing.peers():
		crossing.throw_in(peer)
	CrossingRig.run(crossing, 8.0)
	for peer: int in crossing.peers():
		crossing.body_of(peer).meters.health = 100.0
		crossing.body_of(peer).meters.energy = 18.0
	var body := crossing.body_of(1)
	body.inventory.add(&"carnada_dormida", 1)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == &"carnada_dormida":
			body.held_slot = index
	var sharks := _sharks(crossing)
	assert_eq(sharks.size(), 1)
	body.global_position = sharks[0].global_position + Vector2(8.0, 0.0)
	assert_true(Feeding.feed(sharks[0], body), "it takes the bait")
	return crossing


func test_solo_a_shark_asleep_before_its_pass_bites_nobody() -> void:
	var crossing := _fed(1)
	var body := crossing.body_of(1)
	CrossingRig.run(crossing, 0.2)
	assert_eq(body.inventory.count_id(&"carnada_dormida"), 0, "the bait is spent")
	# a-bordo-no: spent in the water, they read about their own strength.
	assert_false((crossing.get_node(^"Hud") as CrossingHud).danger_line("es").contains("leta"), "nobody calls a fin that sleeps")
	assert_eq(_sharks(crossing).size(), 1, "it floats asleep")
	CrossingRig.run(crossing, 3.0)
	assert_false(body.meters.has_status(DataEnums.Status.BLEEDING), "nobody is bitten")
	assert_gt(body.meters.health, 90.0)
	assert_eq(crossing.integrity.value, 100.0, "nor is the raft")
	_sharks(crossing)[0].advance(20.0)


func test_a_shark_asleep_spares_a_friend_too() -> void:
	var crossing := _fed(2)
	CrossingRig.run(crossing, 3.0)
	for peer: int in crossing.peers():
		assert_false(crossing.body_of(peer).meters.has_status(DataEnums.Status.BLEEDING), "peer %d" % peer)
