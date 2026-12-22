extends GutTest
## creatures-ai "Land crab night theft", with exactly 1 player in every test.
## tuning-pass-1 (2026-12-10): a land crab pinches at most ThreatTuning.thief_bites (3) times and
## then keeps away from players, and it never pinches a player a squad holds.
## cada-cual-en-su-cubierta (2026-12-22): it never climbs a ship's plates.

var rig: CreatureRig


func before_each() -> void:
	rig = CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.NIGHT


func test_solo_crab_steals_one_food_at_60_s() -> void:
	var stash := rig.pickup(&"coco", 3, Vector2i(4, 15))
	var crab := rig.creature(&"land_crab", Vector2i(4, 14))
	rig.run(59.0)
	assert_eq(stash.count, 3)
	rig.run(1.1)
	assert_eq(stash.count, 2)
	assert_eq(crab.carried.get(&"coco", 0), 1)
	assert_eq(crab.state_name(), &"FLEE")


func test_crab_leaves_non_food_alone() -> void:
	var stash := rig.pickup(&"driftwood", 3, Vector2i(4, 15))
	rig.creature(&"land_crab", Vector2i(4, 14))
	rig.run(120.0)
	assert_eq(stash.count, 3)


func test_stash_by_a_lit_fire_is_safe_and_the_crab_keeps_out_of_the_light() -> void:
	var stash := rig.pickup(&"coco", 3, Vector2i(4, 15))
	var lit := rig.fire(Vector2i(4, 18))
	var crab := rig.creature(&"land_crab", Vector2i(4, 26))
	for step: int in 1200:
		rig.run(CreatureRig.STEP_S)
		assert_gte(crab.position.distance_to(lit.position), 5.0 * 16.0 - 0.5, "outside the light")
	assert_eq(stash.count, 3)


func test_crab_inside_the_light_leaves_it_at_once() -> void:
	var lit := rig.fire(Vector2i(3, 18))
	var crab := rig.creature(&"land_crab", Vector2i(3, 16))
	rig.run(1.5)
	assert_gte(crab.position.distance_to(lit.position), 5.0 * 16.0 - 0.5)


func test_solo_player_next_to_a_crab_is_pinched_for_5_a_second() -> void:
	var body := rig.player(Vector2i(4, 15))
	rig.creature(&"land_crab", Vector2i(4, 14))
	rig.run(1.1)
	assert_eq(body.meters.health, 95.0)
	rig.run(2.0)
	assert_eq(body.meters.health, 85.0)


func test_a_crab_going_for_a_stash_recomputes_its_path_at_most_twice_a_second() -> void:
	rig.pickup(&"coco", 3, Vector2i(4, 2))
	var crab := rig.creature(&"land_crab", Vector2i(4, 25))
	rig.run(1.0)
	assert_lte(crab.brain.path_computes, 2)
	assert_gt(crab.brain.path_computes, 0)


func test_a_crab_without_the_hosts_world_does_nothing() -> void:
	var stash := rig.pickup(&"coco", 3, Vector2i(4, 15))
	var crab := rig.creature(&"land_crab", Vector2i(4, 14))
	crab.world = null
	var start := crab.position
	rig.run(70.0)
	assert_eq(stash.count, 3)
	assert_eq(crab.position, start)


func test_solo_a_player_who_never_moves_is_pinched_three_times_and_left_alone() -> void:
	var body := rig.player(Vector2i(4, 15))
	var crab := rig.creature(&"land_crab", Vector2i(4, 14))
	rig.run(120.0)
	assert_eq(rig.world.threat.thief_bites, 3)
	assert_eq(body.meters.health, 85.0, "3 pinches of 5, then no more (it was 5 a second until dead, about 20 s)")
	assert_true(crab.brain.history.has(&"FLEE"), "it ran off after the last pinch")
	assert_ne(crab.state_name(), &"PINCH")


func test_solo_a_beach_of_six_crabs_cannot_kill_a_full_health_player_who_stands_still() -> void:
	var body := rig.player(Vector2i(3, 15))
	for cell: Vector2i in [Vector2i(2, 14), Vector2i(3, 14), Vector2i(4, 14), Vector2i(2, 16), Vector2i(3, 16), Vector2i(4, 16)]:
		rig.creature(&"land_crab", cell)
	rig.run(300.0)
	assert_false(body.meters.dead)
	assert_gte(body.meters.health, 10.0, "6 crabs × 3 pinches × 5 health is 90 at most")


func test_solo_a_captive_is_never_pinched() -> void:
	var body := rig.player(Vector2i(4, 15))
	body.set_captive(true)
	var crab := rig.creature(&"land_crab", Vector2i(4, 14))
	rig.run(30.0)
	assert_eq(body.meters.health, 100.0, "a player the squad holds cannot walk away: the crab leaves them alone")
	assert_false(crab.brain.history.has(&"PINCH"))


# cada-cual-en-su-cubierta: a ship's deck across the beach, rows 10 to 13, sound and rotten.
func _deck() -> void:
	rig.terrain.fill_rect(Rect2i(0, 10, 6, 2), DataEnums.Terrain.WRECK_INTERIOR)
	rig.terrain.fill_rect(Rect2i(0, 12, 6, 2), DataEnums.Terrain.ROTTEN_DECK)
	rig.world.nav = CreatureNav.build(rig.terrain, CreatureRig.SIZE)


func test_solo_food_on_a_ships_deck_draws_no_crab() -> void:
	_deck()
	var aboard := rig.pickup(&"coco", 3, Vector2i(3, 11))
	var ashore := rig.pickup(&"coco", 3, Vector2i(3, 24))
	var crab := rig.creature(&"land_crab", Vector2i(3, 15))
	for step: int in 1300:
		rig.run(CreatureRig.STEP_S)
		assert_false(CreatureNav.cell_of(crab.position).y in range(10, 14), "never on the plates")
	assert_eq(aboard.count, 3, "four tiles off and left alone")
	assert_lt(ashore.count, 3, "the food on the sand is what it goes for")


func test_solo_a_crab_gives_up_whoever_climbs_aboard() -> void:
	_deck()
	var body := rig.player(Vector2i(3, 15))
	var crab := rig.creature(&"land_crab", Vector2i(3, 16))
	rig.run(1.1)
	assert_eq(body.meters.health, 95.0)
	assert_eq(crab.state_name(), &"PINCH")
	body.global_position = CreatureRig.center(Vector2i(3, 12))
	rig.run(20.0)
	assert_eq(body.meters.health, 95.0, "on the plates they are out of its reach")
	assert_true(crab.brain.history.has(&"GIVE_UP"), "and it gives them up with its tell")
