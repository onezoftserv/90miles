extends GutTest
## los-cangrejos-hacen-cola with exactly 1 player, offline (creatures-ai "Land crab night theft"). The
## land crabs came out six a beach and the rules counted on one beach: "a full-health player who never
## moves is not killed by land crabs alone". The coast cay has three to six beaches, the twin bars two or
## more, and every crab goes for the nearest food: a dozen of them took 95 health in two and a half
## seconds beside the raft on the first night (run seed 5302). Now a pack's worth of them pinch a player
## at a time, and all of them together take no more than one beach of them would.

const FULL: float = 100.0
const PINCH: float = 5.0
## What a beach's six crabs may take from one player in a night: 6 × 3 pinches × 5.
const A_BEACH: float = 90.0

var rig: CreatureRig


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	rig = CreatureRig.make(self)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# `count` crabs in rings round `cell`, on the beach strip.
func _crabs_round(cell: Vector2i, count: int) -> Array[Creature]:
	var made: Array[Creature] = []
	var ring: int = 1
	while made.size() < count:
		for y: int in range(-ring, ring + 1):
			for x: int in range(-ring, ring + 1):
				var at := cell + Vector2i(x, y)
				if maxi(absi(x), absi(y)) != ring or at.x < 0 or at.x >= CreatureRig.BEACH_COLUMNS or made.size() >= count:
					continue
				made.append(rig.creature(&"land_crab", at))
		ring += 1
	return made


func _pinching(crabs: Array[Creature]) -> int:
	var found: int = 0
	for crab: Creature in crabs:
		found += int(crab.state_name() == &"PINCH")
	return found


func test_solo_two_beaches_of_crabs_do_not_kill_whoever_stands_still() -> void:
	var body := rig.player(Vector2i(3, 15))
	_crabs_round(Vector2i(3, 15), 12)
	rig.run(300.0)
	assert_false(body.meters.dead, "land crabs alone never kill a player at full health")
	assert_eq(body.meters.health, FULL - A_BEACH, "twelve crabs take what six would")


func test_solo_six_beaches_of_crabs_neither() -> void:
	var body := rig.player(Vector2i(3, 15))
	_crabs_round(Vector2i(3, 15), 36)
	rig.run(300.0)
	assert_eq(body.meters.health, FULL - A_BEACH)


func test_solo_they_pinch_by_turns() -> void:
	var body := rig.player(Vector2i(3, 15))
	var crabs := _crabs_round(Vector2i(3, 15), 12)
	var turns: int = crabs[0].data.pack_call_max + 1
	assert_eq(turns, 3, "the pack one pinch calls, and the one that pinched")
	var most: int = 0
	for step: int in 25:
		rig.run(CreatureRig.STEP_S)
		most = maxi(most, _pinching(crabs))
	assert_eq(most, turns, "never more than a pack at one player, however many stand round")
	assert_gte(body.meters.health, FULL - 2.0 * turns * PINCH, "two and a half seconds cost 30 at most: it was 95")


func test_solo_whoever_waits_goes_for_the_food() -> void:
	rig.player(Vector2i(3, 5))
	rig.pickup(&"coco", 6, Vector2i(3, 12))
	var crabs := _crabs_round(Vector2i(3, 5), 12)
	rig.run(0.5)
	var after_food: int = 0
	for crab: Creature in crabs:
		after_food += int(crab.state_name() == &"SEEK")
	assert_eq(_pinching(crabs), 3)
	assert_eq(after_food, 9, "a crab with no turn does not stand in line for nothing: there is food seven tiles off")


func test_solo_the_two_of_a_boat_are_counted_apart() -> void:
	var one := rig.player(Vector2i(1, 5))
	var other := rig.player(Vector2i(3, 20))
	_crabs_round(Vector2i(1, 5), 12)
	_crabs_round(Vector2i(3, 20), 12)
	rig.run(300.0)
	assert_gte(one.meters.health, FULL - A_BEACH)
	assert_gte(other.meters.health, FULL - A_BEACH)
	assert_lt(one.meters.health, FULL, "each is pinched for their own")
	assert_lt(other.meters.health, FULL)


func test_solo_one_that_leaves_gives_its_turn() -> void:
	rig.player(Vector2i(3, 15))
	var crabs := _crabs_round(Vector2i(3, 15), 3)
	rig.run(0.2)
	crabs.append(rig.creature(&"land_crab", Vector2i(3, 16)))
	rig.run(0.2)
	assert_eq(_pinching(crabs), 3)
	assert_ne(crabs[3].state_name(), &"PINCH", "the fourth finds no place")
	var gone: Creature = crabs.pop_front()
	rig.creatures.erase(gone)
	gone.free()
	rig.run(0.2)
	assert_eq(_pinching(crabs), 3, "and takes the one that is left")


func test_solo_one_that_dies_gives_no_pinches_back() -> void:
	# The count was kept on the crabs alive: killing one that had pinched gave its pinches to the others, and with
	# 10 health left two of those are death.
	var body := rig.player(Vector2i(3, 15))
	var crabs := _crabs_round(Vector2i(3, 15), 12)
	rig.run(60.0)
	assert_eq(body.meters.health, FULL - A_BEACH, "they have had their fill")
	for crab: Creature in crabs.duplicate():
		if (crab.brain as NightThief).bites > 0:
			rig.creatures.erase(crab)
			crab.free()
	rig.run(60.0)
	assert_eq(body.meters.health, FULL - A_BEACH, "whoever is left has had it too")


func test_solo_at_dawn_the_count_starts_again() -> void:
	var body := rig.player(Vector2i(3, 15))
	rig.world.count_pinch(&"land_crab", body)
	rig.world.count_pinch(&"rat", body)
	assert_eq(rig.world.pinches_of(&"land_crab", body), 1)
	var crab := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	assert_true(crab.despawn_phases.has(DataEnums.DayPhase.DAWN), "land crabs leave at dawn, and their count with them")


func test_solo_one_caught_in_a_net_holds_no_place() -> void:
	rig.player(Vector2i(3, 15))
	var crabs := _crabs_round(Vector2i(3, 15), 3)
	rig.run(0.2)
	crabs[0].brain.drop_hold(crabs[0])
	assert_null((crabs[0].brain as NightThief).place_at)


func test_solo_the_island_the_coast_cay_is() -> void:
	# The rule by the real island: its beaches, its crabs, the tuning the game ships.
	var layout := IslandSource.resolve(&"coast_cay", 2, 5302).get("layout") as IslandLayoutData
	var built := IslandLayout.build(layout)
	var beaches: int = CreatureNav.build(built.terrain, built.size).beach_groups().size()
	assert_gt(beaches, 1, "more than one beach: six crabs each, all after the same food")
	var threat := rig.world.threat
	var crab := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	assert_lt(threat.thief_bites_per_player * crab.damage, FULL, "what they may take together leaves somebody alive")
	assert_eq(threat.thief_bites_per_player * crab.damage, A_BEACH)
