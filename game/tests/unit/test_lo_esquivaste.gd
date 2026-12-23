extends GutTest
## lo-esquivaste (creatures-ai "A dodge counts on every line"): an animal at full tell waits for the line
## of the friend it is about to bite. The rig is one player offline; `_far` gives them a friend's line.

const LINE_STEPS: int = 12
const LINE_S: float = 0.2
const TICK: float = 1.0 / 60.0
## How long before the end of a shark's circle its quarry swims away.
const FLIGHT_S: float = 3.4

var rig: CreatureRig


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.NIGHT


func after_each() -> void:
	NetManager.leave()


func _far(body: PlayerBody) -> PlayerBody:
	for i: int in 200:
		body.net.line.take(6000 + i - LINE_STEPS, 6000 + i)
	assert_almost_eq(rig.world.line_wait_s(body), LINE_S, 0.001)
	return body


# The rig's own step is a tenth of a second; a line is told in frames.
func _run(seconds: float) -> void:
	for tick: int in roundi(seconds / TICK):
		for node: Node2D in rig.creatures:
			(node as Creature).advance(TICK)


# Seconds from the first tick of the tell at its full until `body` is hurt; -1 when it is not in 9 s.
func _full_for(creature: Creature, body: PlayerBody) -> float:
	var health: float = body.meters.health
	var full_s: float = 0.0
	for tick: int in roundi(9.0 / TICK):
		_run(TICK)
		if body.meters.health < health:
			return full_s
		full_s = full_s + TICK if creature.windup >= 1.0 else 0.0
	return -1.0


func _beside(id: StringName) -> Array:
	var body := rig.player(Vector2i(4, 5))
	return [rig.creature(id, Vector2i(4, 4)), body]


func test_every_biter_waits_at_full_tell_for_a_friends_line() -> void:
	for id: StringName in [&"morena", &"land_crab", &"raid_crab"]:
		var pair := _beside(id)
		var creature: Creature = pair[0]
		var body: PlayerBody = pair[1]
		if creature.brain is NightRaid:
			(creature.brain as NightRaid).release()
		_far(body)
		assert_almost_eq(_full_for(creature, body), LINE_S, 2.5 * TICK, "%s: the line's time at full tell" % id)
		rig.creatures.erase(creature)
		creature.free()
		body.free()


func test_solo_every_biter_bites_as_its_tell_fills() -> void:
	for id: StringName in [&"morena", &"land_crab", &"raid_crab"]:
		var pair := _beside(id)
		var creature: Creature = pair[0]
		var body: PlayerBody = pair[1]
		if creature.brain is NightRaid:
			(creature.brain as NightRaid).release()
		assert_eq(rig.world.line_wait_s(body), 0.0, "nobody to wait for")
		assert_almost_eq(_full_for(creature, body), 0.0, 1.5 * TICK, "%s: at once" % id)
		rig.creatures.erase(creature)
		creature.free()
		body.free()


func test_a_friend_who_steps_back_within_the_line_is_not_bitten() -> void:
	var pair := _beside(&"morena")
	var eel: Creature = pair[0]
	var body: PlayerBody = _far(pair[1])
	_run(eel.data.windup_s + LINE_S * 0.5)
	assert_eq(eel.windup, 1.0, "at full tell, and not a bite yet")
	assert_eq((eel.brain as HiddenAmbush).bites, 0)
	body.global_position = CreatureRig.center(Vector2i(4, 9))
	_run(1.0)
	assert_eq((eel.brain as HiddenAmbush).bites, 0, "it bit the air")


func test_a_friend_who_stays_is_bitten_as_hard() -> void:
	var pair := _beside(&"morena")
	var eel: Creature = pair[0]
	var body: PlayerBody = _far(pair[1])
	var health: float = body.meters.health
	_run(eel.data.windup_s + LINE_S + 0.05)
	assert_almost_eq(body.meters.health, health - eel.data.damage, 0.001)


func test_a_sharks_fin_stays_up_for_a_friends_line() -> void:
	var body := rig.player(Vector2i(16, 22))
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	_far(body)
	var shark := rig.shark(Vector2i(19, 22), 4.0)
	assert_almost_eq(_full_for(shark, body), LINE_S, 2.5 * TICK)
	assert_true(shark.brain.history.has(&"STRIKE"))


func _until(creature: Creature, state: StringName) -> void:
	for tick: int in roundi(9.0 / TICK):
		if creature.state_name() == state:
			return
		_run(TICK)
	fail_test("%s never comes to %s" % [creature.data.id, state])


func test_a_friend_who_gets_ashore_as_the_shark_strikes_is_not_bitten() -> void:
	var body := rig.player(Vector2i(16, 22))
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	_far(body)
	var shark := rig.shark(Vector2i(19, 22), 4.0)
	_until(shark, &"STRIKE")
	assert_eq(shark.windup, 1.0, "still its tell: a hit on the nose turns it")
	assert_lt(shark.position.distance_to(body.global_position), 1.5 * CreatureNav.TILE, "and its jaws are at them")
	var health: float = body.meters.health
	body.global_position = CreatureRig.center(Vector2i(4, 5))
	_run(1.0)
	assert_eq(body.meters.health, health)
	assert_eq((shark.brain as PatrolCircleStrike).strikes, 0)
	assert_eq(shark.windup, 0.0)


# A friend who dropped in its reach, whose place is given up while it rises at them.
func test_an_animal_whose_quarry_is_gone_goes_back_under() -> void:
	var pair := _beside(&"morena")
	var eel: Creature = pair[0]
	_run(eel.data.windup_s * 0.5)
	assert_eq(eel.state_name(), &"RISE")
	(pair[1] as PlayerBody).free()
	_run(eel.data.windup_s + 1.0)
	assert_ne(eel.state_name(), &"RISE")


func test_a_shark_whose_quarry_is_gone_as_it_strikes_lets_go() -> void:
	var body := rig.player(Vector2i(16, 22))
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	_far(body)
	var shark := rig.shark(Vector2i(19, 22), 4.0)
	_until(shark, &"STRIKE")
	body.free()
	_run(1.0)
	assert_ne(shark.state_name(), &"STRIKE")
	assert_eq((shark.brain as PatrolCircleStrike).strikes, 0)


# Alone: whoever swims away from a circling shark is bitten where they were ever bitten, also when its lunge
# takes it past its leash.
func test_solo_a_lunge_past_the_leash_still_bites() -> void:
	var body := rig.player(Vector2i(14, 15))
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	var shark := rig.shark(Vector2i(8, 15), 6.0)
	_until(shark, &"CIRCLE")
	var brain := shark.brain as PatrolCircleStrike
	var health: float = body.meters.health
	var circled_s: float = 0.0
	while shark.state_name() == &"CIRCLE" and circled_s < 9.0:
		_run(TICK)
		circled_s += TICK
		if circled_s > 6.0 - FLIGHT_S:
			body.global_position.x += 3.0 * CreatureNav.TILE * TICK
	assert_gt(shark.position.distance_to(brain.chase_origin), shark.data.leash_tiles * CreatureNav.TILE, "its lunge took it past")
	assert_eq(brain.strikes, 1)
	assert_lt(body.meters.health, health)


func test_a_boats_haul_takes_the_line_longer() -> void:
	var patrol := (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	var held: Array[float] = []
	for line_s: float in [0.0, LINE_S]:
		var chase := BoatChase.from_patrol(patrol, 4.0)
		var at := Vector2(10.0, 10.0)
		var held_s: float = 0.0
		while held_s < 10.0:
			held_s += TICK
			if chase.step(at, at, DataEnums.Terrain.DEEP, false, TICK, func(_cell: Vector2i) -> bool: return true, line_s).outcome == BoatChase.Outcome.HAULED:
				break
		held.append(held_s)
	assert_almost_eq(held[1] - held[0], LINE_S, 1.5 * TICK)
