extends GutTest
## la-jauria: the feral dog, the pure rules (creatures-ai "The feral dog", "The den by day", "The
## night hunt", "The pack's bite cap", "Shelter from the pack", "Meat draws the pack", "A song calms a
## creature", "A struck dog backs off", "A broken pack keeps to its den", "The pack keeps to its den
## in the hurricane", "Feral dogs at the resort"). On the creature rig widened to an open field of
## sand, 24 tiles by 50, with two columns of shallows on its east side, and exactly 1 offline player
## (the straggler's case has four): by day a dog lies at its den, growls at a player within 5 tiles
## and drives off one within 2.5 with its pack; at night the pack prowls, circles a player and bites
## one dart at a time, at most 3 bites a dog till dawn; water, a fire's light and a downed player end
## a hunt; meat in hand, handed over or on the ground is taken instead of a bite and eaten with the
## pack lying round; a Músico's song calms them; a blow backs a dog off; two deaths cow the rest; the
## hurricane keeps them at their dens. Then the posts by the resort's shed. The 1-player run through
## the shell (the kill's drop, the feat) is in test_la_jauria_solo.gd, the networked one in
## test_la_jauria_net.gd.

const DOG: StringName = &"perro_jibaro"
const FISH: StringName = &"fish_raw"
const COCONUT: StringName = &"coco"
const TILE: float = 16.0
const STEP_S: float = CreatureRig.STEP_S
const KNIFE: float = 10.0
const T := DataEnums.Terrain
const PHASE := DataEnums.DayPhase
## The field: sand over these columns and rows, two columns of shallows east of it, deep water beyond.
const FIELD := Vector2i(24, 50)
const CHAIN: StringName = &"storm_family"
const HOTEL: StringName = &"hotel"
const SHED: StringName = &"planta_electrica"
const INDEX: int = 5

var rig: CreatureRig
## What the last watches saw: when the player lost health (s since the test began), how much each
## time, and how many steps had two dogs crouching or darting at once.
var _bite_times: Array[float] = []
var _bite_sizes: Array[float] = []
var _overlaps: int = 0
var _clock_s: float = 0.0


func before_each() -> void:
	rig = CreatureRig.make(self)
	rig.terrain.fill_rect(Rect2i(Vector2i.ZERO, FIELD), T.BEACH)
	rig.terrain.fill_rect(Rect2i(FIELD.x, 0, 2, FIELD.y), T.SHALLOWS)
	rig.world.nav = CreatureNav.build(rig.terrain, Vector2i(FIELD.x + 6, FIELD.y))
	rig.world.weather_override = _weather(&"calm")
	rig.world.phase = PHASE.NIGHT
	_bite_times.clear()
	_bite_sizes.clear()
	_overlaps = 0
	_clock_s = 0.0


func after_each() -> void:
	ChainVariants.unpin_all()


static func _data() -> CreatureData:
	return GameState.content.get_entry(&"creatures", DOG) as CreatureData


static func _weather(id: StringName) -> WeatherData:
	return GameState.content.get_entry(&"weather", id) as WeatherData


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


func _dog(cell: Vector2i) -> Creature:
	return rig.creature(DOG, cell)


static func _brain(dog: Creature) -> PackHunt:
	return dog.brain as PackHunt


func _body(cell: Vector2i) -> PlayerBody:
	var body := rig.player(cell)
	body.auto_advance = false
	return body


func _dogs(cells: Array[Vector2i]) -> Array[Creature]:
	var made: Array[Creature] = []
	for cell: Vector2i in cells:
		made.append(_dog(cell))
	return made


# Puts `count` of `id` in `body`'s bag and in their hand.
func _hold(body: PlayerBody, id: StringName, count: int) -> void:
	body.inventory.add(id, count)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index


# One step of 0.1 s for every creature, with the island's stay clock; notes a bite on `body` and two
# dogs of `dogs` crouching or darting at once.
func _step(body: PlayerBody, dogs: Array[Creature]) -> void:
	var before: float = body.meters.health if body != null else 0.0
	rig.world.stay_s += STEP_S
	rig.run(STEP_S)
	_clock_s += STEP_S
	if body != null and body.meters.health < before:
		_bite_times.append(_clock_s)
		_bite_sizes.append(before - body.meters.health)
	var springing: int = 0
	for dog: Creature in dogs:
		if is_instance_valid(dog) and not dog.slain and _brain(dog).springing():
			springing += 1
	if springing > 1:
		_overlaps += 1


func _watch(seconds: float, body: PlayerBody, dogs: Array[Creature]) -> void:
	for i: int in roundi(seconds / STEP_S):
		_step(body, dogs)


# Steps until `done` holds or `seconds` pass; true if it held.
func _until(seconds: float, body: PlayerBody, dogs: Array[Creature], done: Callable) -> bool:
	for i: int in roundi(seconds / STEP_S):
		_step(body, dogs)
		if done.call():
			return true
	return false


static func _hunting(dogs: Array[Creature], body: PlayerBody) -> int:
	var count: int = 0
	for dog: Creature in dogs:
		if is_instance_valid(dog) and not dog.slain and _brain(dog).hunts(body):
			count += 1
	return count


static func _at_den(dog: Creature) -> bool:
	return dog.position.distance_to(dog.nest) <= PackHunt.DEN_TILES * TILE


# --- the numbers ---------------------------------------------------------------------------------

func test_the_numbers_are_data() -> void:
	var data := _data()
	assert_eq(String(CreatureData.Behavior.keys()[data.behavior]), "PACK_HUNT", "the pack's machine, read by name")
	assert_true(CreatureBrain.for_behavior(data.behavior) is PackHunt)
	assert_eq(data.category, CreatureData.Category.LAND)
	assert_eq(data.domains, [CreatureData.Domain.LAND] as Array[CreatureData.Domain])
	assert_eq(data.health, 15, "two knife blows")
	assert_eq(data.damage, 6.0)
	assert_eq(data.attack_range_tiles, 0.8)
	assert_eq(data.speed_tiles_s, 5.0)
	assert_eq(data.sight_radius_tiles, 8.0)
	assert_eq(data.windup_s, 0.6, "the crouch")
	assert_eq(data.attack_cooldown_s, 1.5, "backing off after a bite")
	assert_eq(data.circle_time_s, Vector2(2.0, 3.5), "the pack's pause between darts")
	assert_eq(data.retreat_time_s, 4.0, "backing off after a blow")
	assert_eq(data.leash_tiles, 20.0)
	assert_eq(data.give_up_s, 1.0)
	assert_eq(data.give_up_rest_s, 30.0)
	assert_eq(data.pack_call_tiles, 12.0)
	assert_eq(data.pack_call_max, 4)
	assert_eq(data.flee_after_group_deaths, 2, "two deaths break the pack")
	assert_eq(data.alone_radius_tiles, 5.0)
	assert_eq(data.lair_leave_phases, [PHASE.NIGHT] as Array[DataEnums.DayPhase], "it hunts at night")
	assert_eq(data.den_warn_tiles, 5.0)
	assert_eq(data.den_guard_tiles, 2.5)
	assert_eq(data.prowl_tiles, 16.0)
	assert_eq(data.circle_tiles, 3.5)
	assert_eq(data.bite_cap, 3)
	assert_eq(data.den_weather_ids, [&"huracan"] as Array[StringName], "the hurricane keeps it home")
	assert_true(data.loot.is_empty(), "it drops nothing of its own")
	var meat := CreatureBrain.counter_for(data, CreatureCounterData.Trigger.ITEM_FED)
	assert_not_null(meat, "meat draws it")
	if meat != null:
		assert_eq(meat.response, CreatureCounterData.Response.DECOY)
		assert_eq(meat.item_tags, [DataEnums.ItemTag.MEAT] as Array[DataEnums.ItemTag])
		assert_eq(meat.duration_s, 45.0, "a meal lasts 45 s")
		assert_eq(meat.radius_tiles, 1.5, "handed over within 1.5 tiles")
	var song := CreatureBrain.counter_for(data, CreatureCounterData.Trigger.SONG)
	assert_not_null(song, "a song calms it")
	if song != null:
		assert_eq(song.response, CreatureCounterData.Response.CALM)
		assert_eq(song.duration_s, 30.0, "calm 30 s after the song")
	for line: String in [data.name_es, data.name_en, data.sight_line_es, data.sight_line_en, data.description_es, data.description_en, data.hint_es, data.hint_en]:
		assert_false(line.is_empty())


func test_faster_than_a_walk_slower_than_a_run_and_its_dart_faster_than_both() -> void:
	var data := _data()
	assert_gt(data.speed_tiles_s, MovementModel.WALK_SPEED, "faster than a walk")
	assert_lt(data.speed_tiles_s, MovementModel.RUN_SPEED, "slower than a run")
	assert_gt(data.speed_tiles_s * PackHunt.DART_SHARE, MovementModel.RUN_SPEED, "its dart beats a run")


func test_singer_near_finds_a_musico_whose_song_reaches_and_no_one_else() -> void:
	var body := _body(Vector2i(10, 20))
	var sabor := Sabor.of(body)
	assert_not_null(sabor)
	if sabor == null:
		return
	sabor.auto = false
	var at: Vector2 = body.global_position
	assert_null(rig.world.singer_near(at + Vector2(TILE, 0.0)), "no song plays: no singer")
	body.background_id = &"musico"
	sabor.song_id = sabor.tuning.songs[0].id
	var reach: float = sabor.song().radius_tiles * TILE
	assert_eq(reach, 8.0 * TILE, "a song reaches 8 tiles")
	assert_eq(rig.world.singer_near(at + Vector2(reach - 1.0, 0.0)), body, "within the song's radius")
	assert_null(rig.world.singer_near(at + Vector2(reach + 1.0, 0.0)), "out of it")
	sabor.song_id = &""
	assert_null(rig.world.singer_near(at), "the song over")


func test_it_stands_on_dry_land_out_of_the_light() -> void:
	var dog := _dog(Vector2i(16, 20))
	var brain := _brain(dog)
	assert_true(brain.can_stand(dog, rig.world, CreatureRig.center(Vector2i(17, 20))), "sand")
	assert_false(brain.can_stand(dog, rig.world, CreatureRig.center(Vector2i(FIELD.x, 20))), "never the shallows")
	rig.fire(Vector2i(10, 20))
	# The light reaches 5 tiles: from 6 tiles off it never steps to 4.
	assert_false(brain.can_stand(dog, rig.world, CreatureRig.center(Vector2i(14, 20))), "never into a fire's light")


# --- the den by day ------------------------------------------------------------------------------

func test_solo_by_day_a_player_four_tiles_from_its_den_is_growled_at_not_bitten() -> void:
	rig.world.phase = PHASE.DAY
	var dog := _dog(Vector2i(8, 20))
	var body := _body(Vector2i(12, 20))
	_watch(1.0, body, [dog])
	assert_eq(dog.state_name(), &"GROWL", "it stands and growls")
	assert_gt(dog.facing.dot(Vector2.RIGHT), 0.9, "facing the player")
	assert_true(_at_den(dog), "at its den")
	assert_eq(_bite_times.size(), 0, "no bite")


func test_solo_by_day_pressing_a_den_brings_bites_one_dog_at_a_time_until_the_player_is_off() -> void:
	rig.world.phase = PHASE.DAY
	var dogs := _dogs([Vector2i(4, 30), Vector2i(4, 33), Vector2i(4, 36)])
	var body := _body(Vector2i(6, 30))
	_watch(15.0, body, dogs)
	assert_gt(_bite_times.size(), 0, "a pressed den is defended")
	assert_eq(_overlaps, 0, "never two dogs crouching or darting at once")
	for k: int in range(1, _bite_times.size()):
		assert_gte(_bite_times[k] - _bite_times[k - 1], 0.6, "never two bites within 0.6 s")
	# The player walks off, up and right, until 6 tiles and more from the den.
	var goal: Vector2 = CreatureRig.center(Vector2i(14, 22))
	while body.global_position.distance_to(goal) > 1.0:
		body.global_position = body.global_position.move_toward(goal, MovementModel.WALK_SPEED * TILE * STEP_S)
		_step(body, dogs)
	_watch(10.0, body, dogs)
	for dog: Creature in dogs:
		assert_eq(dog.state_name(), &"DEN", "back and lying down")
		assert_true(_at_den(dog), "at its own den")


func test_solo_by_day_a_player_passing_seven_tiles_off_leaves_it_lying() -> void:
	rig.world.phase = PHASE.DAY
	var dog := _dog(Vector2i(4, 25))
	var body := _body(Vector2i(11, 15))
	var seen: Dictionary[StringName, bool] = {}
	for i: int in 50:
		body.global_position.y += MovementModel.WALK_SPEED * TILE * STEP_S
		_step(body, [dog])
		seen[dog.state_name()] = true
	assert_eq(seen.size(), 1, "one state only")
	assert_true(seen.has(&"DEN"), "it never stirred")


# --- the night hunt ------------------------------------------------------------------------------

func test_solo_at_night_four_dogs_find_circle_and_bite_one_at_a_time() -> void:
	var dogs := _dogs([Vector2i(4, 30), Vector2i(4, 33), Vector2i(6, 31), Vector2i(6, 34)])
	var body := _body(Vector2i(16, 31))
	var most: int = 0
	for i: int in 400:
		_step(body, dogs)
		most = maxi(most, _hunting(dogs, body))
	assert_gte(most, 2, "found and circled by the pack")
	assert_gt(_bite_times.size(), 0, "bitten")
	for size: float in _bite_sizes:
		assert_eq(size, 6.0, "6 health a bite")
	assert_eq(_overlaps, 0, "no two dogs crouching or darting at once")
	for k: int in range(1, _bite_times.size()):
		assert_gte(_bite_times[k] - _bite_times[k - 1], 2.0, "2 s and more between two bites")


func test_solo_at_night_a_walker_is_bitten() -> void:
	var dogs := _dogs([Vector2i(6, 25), Vector2i(18, 25), Vector2i(12, 32)])
	var body := _body(Vector2i(12, 25))
	var heading: float = -1.0
	for i: int in 200:
		var y: float = body.global_position.y + heading * MovementModel.WALK_SPEED * TILE * STEP_S
		if y < 6.0 * TILE or y > 44.0 * TILE:
			heading = -heading
		body.global_position.y += heading * MovementModel.WALK_SPEED * TILE * STEP_S
		_step(body, dogs)
	assert_gt(_bite_times.size(), 0, "a walk does not outpace a dart")


func test_solo_at_night_a_runner_in_a_straight_line_is_never_reached() -> void:
	var dogs := _dogs([Vector2i(10, 46), Vector2i(12, 47), Vector2i(14, 46)])
	var body := _body(Vector2i(12, 40))
	body.movement_state = MovementStep.Move.RUN
	_step(body, dogs)
	assert_gt(_hunting(dogs, body), 0, "the hunt is on")
	for i: int in 60:
		body.global_position.y -= MovementModel.RUN_SPEED * TILE * STEP_S
		_step(body, dogs)
	assert_eq(_bite_times.size(), 0, "a run does outpace a dart")


func test_the_pack_hunts_the_straggler() -> void:
	var trio: Array[PlayerBody] = [_body(Vector2i(4, 20)), _body(Vector2i(5, 21)), _body(Vector2i(4, 22))]
	var fourth := _body(Vector2i(17, 21))
	var dogs := _dogs([Vector2i(11, 21), Vector2i(11, 23), Vector2i(11, 19)])
	_step(null, dogs)
	for dog: Creature in dogs:
		assert_eq(_brain(dog).chase_target, fourth, "the one with no teammate near")
	for body: PlayerBody in trio:
		assert_eq(_hunting(dogs, body), 0)


# --- the bite cap --------------------------------------------------------------------------------

func test_solo_after_its_third_bite_it_lies_at_its_den_till_dawn_growling_not_biting() -> void:
	var dog := _dog(Vector2i(6, 20))
	var body := _body(Vector2i(10, 20))
	_watch(40.0, body, [dog])
	assert_eq(_bite_times.size(), 3, "three bites and no more")
	assert_true(_brain(dog).sated)
	assert_true(_at_den(dog), "home")
	body.global_position = CreatureRig.center(Vector2i(8, 20))
	_watch(10.0, body, [dog])
	assert_eq(_bite_times.size(), 3, "a pressed den, still no bite")
	assert_eq(dog.state_name(), &"GROWL", "it growls")
	rig.world.phase = PHASE.DAWN
	_step(body, [dog])
	assert_eq(_brain(dog).bites, 0, "dawn counts afresh")
	assert_false(_brain(dog).sated)


func test_solo_a_night_among_five_does_not_kill_a_player_who_stands_still() -> void:
	var dogs := _dogs([Vector2i(4, 8), Vector2i(8, 6), Vector2i(12, 5), Vector2i(16, 6), Vector2i(20, 8)])
	var body := _body(Vector2i(12, 22))
	_watch(300.0, body, dogs)
	assert_false(body.meters.dead, "alive at the end of the night")
	assert_lte(_bite_times.size(), 15, "at most 3 bites a dog")
	assert_gte(body.meters.health, SurvivalMeters.MAX_VALUE - 90.0, "at most 90 health")
	assert_eq(_overlaps, 0)
	rig.world.phase = PHASE.DAWN
	_watch(30.0, body, dogs)
	for dog: Creature in dogs:
		assert_true(_at_den(dog), "every dog ends the night at its den")
		assert_eq(dog.state_name(), &"DEN")


# --- shelter -------------------------------------------------------------------------------------

func test_solo_the_shallows_end_the_hunt() -> void:
	var dogs := _dogs([Vector2i(14, 25), Vector2i(14, 22), Vector2i(14, 28)])
	var body := _body(Vector2i(21, 25))
	# Lambdas copy the locals they read: the count lives in an array.
	var wet: Array[int] = [0]
	var checks := func() -> void:
		for dog: Creature in dogs:
			if rig.world.in_water(dog.position):
				wet[0] += 1
	_watch(1.5, body, dogs)
	assert_eq(_hunting(dogs, body), 3, "three hunters")
	var shallows: Vector2 = CreatureRig.center(Vector2i(FIELD.x, 25))
	while not rig.world.in_water(body.global_position):
		body.global_position = body.global_position.move_toward(shallows, MovementModel.WALK_SPEED * TILE * STEP_S)
		_step(body, dogs)
		checks.call()
	var bitten: int = _bite_times.size()
	_watch(2.0, body, dogs)
	for dog: Creature in dogs:
		assert_true([&"GIVE_UP", &"HOME"].has(dog.state_name()), "given up within 2 s: %s" % dog.state_name())
	for i: int in 100:
		_step(body, dogs)
		checks.call()
	assert_eq(_bite_times.size(), bitten, "no bite while they stay")
	assert_eq(wet[0], 0, "no dog in the water")


func test_solo_by_a_fire_no_dog_comes_into_the_light_and_nobody_is_bitten() -> void:
	var dogs := _dogs([Vector2i(18, 25), Vector2i(18, 22), Vector2i(18, 28)])
	var body := _body(Vector2i(10, 25))
	rig.fire(Vector2i(12, 25))
	var lit: int = 0
	for i: int in 600:
		_step(body, dogs)
		for dog: Creature in dogs:
			if rig.world.fire_covering(dog.position) != null:
				lit += 1
	assert_eq(lit, 0, "never in the fire's light")
	assert_eq(_bite_times.size(), 0, "never bitten")


func test_solo_a_downed_player_or_one_in_their_last_stand_is_left_alone() -> void:
	var dogs := _dogs([Vector2i(6, 25), Vector2i(18, 25), Vector2i(12, 32)])
	var body := _body(Vector2i(12, 25))
	_watch(1.5, body, dogs)
	assert_gt(_hunting(dogs, body), 0)
	body.downed = true
	_watch(20.0, body, dogs)
	assert_eq(_bite_times.size(), 0, "a downed player is never bitten")
	assert_eq(_hunting(dogs, body), 0)
	body.downed = false
	body.meters.last_stand = true
	_watch(20.0, body, dogs)
	assert_eq(_bite_times.size(), 0, "nor a solo player in their last stand")


# --- meat ----------------------------------------------------------------------------------------

func test_solo_a_dart_takes_the_fish_in_hand_and_the_pack_lies_round_the_eater() -> void:
	var dogs := _dogs([Vector2i(6, 25), Vector2i(18, 25), Vector2i(12, 32)])
	var body := _body(Vector2i(12, 25))
	_hold(body, FISH, 2)
	var eating := func() -> bool:
		for dog: Creature in dogs:
			if dog.state_name() == &"FEAST":
				return true
		return false
	assert_true(_until(15.0, body, dogs, eating), "a dog took the fish")
	assert_eq(body.inventory.count_id(FISH), 1, "one fish gone from the hand")
	assert_eq(body.meters.health, SurvivalMeters.MAX_VALUE, "and no health")
	var eaters: int = 0
	for dog: Creature in dogs:
		eaters += 1 if dog.carried.get(FISH, 0) > 0 else 0
		assert_true([&"FEAST", &"FETCH"].has(dog.state_name()), "every hunter drops the hunt for the meal")
	assert_eq(eaters, 1, "one dog eats it")
	_watch(44.0, body, dogs)
	assert_eq(_bite_times.size(), 0, "no bite while they eat")
	for dog: Creature in dogs:
		assert_eq(dog.state_name(), &"FEAST", "lying round the eater")


func test_solo_a_stash_in_the_dark_is_fetched_and_eaten_where_it_lies() -> void:
	var dog := _dog(Vector2i(10, 25))
	var stash := rig.pickup(FISH, 2, Vector2i(16, 25))
	_watch(20.0, null, [dog])
	assert_eq(stash.count, 1, "one fish taken")
	assert_eq(dog.state_name(), &"FEAST")
	assert_lte(dog.position.distance_to(stash.position), 1.5 * TILE, "eaten where it lay")


func test_solo_a_coconut_is_not_meat() -> void:
	var dog := _dog(Vector2i(6, 25))
	var body := _body(Vector2i(10, 25))
	_hold(body, COCONUT, 1)
	assert_true(_until(15.0, body, [dog], func() -> bool: return not _bite_times.is_empty()), "it bites")
	assert_eq(body.inventory.count_id(COCONUT), 1, "the coconut stays")


func test_solo_meat_handed_over_feeds_a_dog_even_a_cowed_one() -> void:
	rig.world.phase = PHASE.DAY
	var dog := _dog(Vector2i(6, 25))
	var body := _body(Vector2i(14, 25))
	var handle := dog.interactable as CreatureHandle
	assert_false(handle.usable_by(body), "nothing to give, nothing offered")
	_hold(body, FISH, 3)
	assert_true(handle.usable_by(body), "a fish in hand is offered")
	assert_false(Feeding.feed(dog, body), "too far to hand over")
	body.global_position = dog.position + Vector2(TILE, 0.0)
	assert_true(Feeding.feed(dog, body), "handed over within 1.5 tiles")
	assert_eq(body.inventory.count_id(FISH), 2)
	assert_eq(dog.state_name(), &"FEAST")
	assert_false(Feeding.feed(dog, body), "one meal at a time")
	assert_eq(body.inventory.count_id(FISH), 2)
	# The player steps off (8 tiles), the meal ends, two of its kind die: the pack is broken.
	body.global_position = CreatureRig.center(Vector2i(14, 25))
	_watch(46.0, body, [dog])
	rig.world.record.count_kill(DOG)
	rig.world.record.count_kill(DOG)
	_watch(1.0, body, [dog])
	assert_true(_brain(dog).cowed)
	body.global_position = dog.position + Vector2(TILE, 0.0)
	# The first meal emptied the stack in hand: another is taken up.
	_hold(body, FISH, 0)
	assert_true(Feeding.feed(dog, body), "a cowed dog still takes meat")
	assert_eq(body.inventory.count_id(FISH), 1)
	assert_eq(_bite_times.size(), 0, "and it never bit")


func test_solo_meat_it_cannot_reach_is_passed_over() -> void:
	# A dry cell ringed with shallows: in sight, out of reach.
	rig.terrain.fill_rect(Rect2i(19, 9, 3, 3), T.SHALLOWS)
	rig.terrain.fill_rect(Rect2i(20, 10, 1, 1), T.BEACH)
	rig.world.nav = CreatureNav.build(rig.terrain, Vector2i(FIELD.x + 6, FIELD.y))
	var dog := _dog(Vector2i(14, 10))
	var stash := rig.pickup(FISH, 2, Vector2i(20, 10))
	_watch(1.0, null, [dog])
	assert_eq(dog.state_name(), &"FETCH", "it goes for it")
	_watch(14.0, null, [dog])
	assert_ne(dog.state_name(), &"FETCH", "then gives it up")
	var fetched: int = 0
	for i: int in 100:
		_step(null, [dog])
		fetched += 1 if dog.state_name() == &"FETCH" else 0
	assert_eq(fetched, 0, "for the stay")
	assert_eq(stash.count, 2)


func test_solo_a_dog_killed_holding_a_fish_counts_one_kill() -> void:
	rig.world.phase = PHASE.DAY
	var dog := _dog(Vector2i(6, 25))
	var body := _body(Vector2i(7, 25))
	_hold(body, FISH, 1)
	assert_true(Feeding.feed(dog, body))
	assert_eq(dog.carried.get(FISH, 0), 1, "it holds the fish it took (it falls where it dies)")
	assert_false(dog.struck(KNIFE, body), "a knife blow leaves 5 health")
	assert_true(dog.struck(KNIFE, body), "the second kills it")
	assert_eq(rig.world.record.kill_count(DOG), 1, "the run counts one kill")


func test_solo_a_fire_lit_at_its_den_makes_it_den_out_of_the_light() -> void:
	rig.world.phase = PHASE.DAY
	var dog := _dog(Vector2i(8, 20))
	rig.fire(Vector2i(9, 20))
	_watch(1.0, null, [dog])
	assert_true(_brain(dog).history.has(&"LIGHT_FLEE"), "it runs from the light")
	assert_null(rig.world.fire_covering(dog.position), "out of it")
	_watch(30.0, null, [dog])
	assert_null(rig.world.fire_covering(dog.nest), "its den is out of the light now")
	assert_true(_at_den(dog))
	assert_eq(dog.state_name(), &"DEN")


# --- the song, blows, the broken pack, the hurricane ------------------------------------------

func test_solo_a_musicos_song_calms_the_dogs_in_earshot_till_30_s_after() -> void:
	var dogs := _dogs([Vector2i(6, 25), Vector2i(18, 25), Vector2i(12, 32)])
	var far := _dog(Vector2i(12, 13))
	var all: Array[Creature] = dogs.duplicate()
	all.append(far)
	var body := _body(Vector2i(12, 25))
	var sabor := Sabor.of(body)
	sabor.auto = false
	body.background_id = &"musico"
	_watch(1.5, body, all)
	assert_eq(_hunting(dogs, body), 3)
	sabor.song_id = sabor.tuning.songs[0].id
	_step(body, all)
	for dog: Creature in dogs:
		assert_eq(dog.state_name(), &"CALM", "within the song's 8 tiles")
	assert_ne(far.state_name(), &"CALM", "12 tiles off: out of earshot")
	var restless: int = 0
	for i: int in 450:
		_step(body, all)
		for dog: Creature in dogs:
			restless += 0 if dog.state_name() == &"CALM" else 1
	assert_eq(restless, 0, "calm while the song lasts")
	sabor.song_id = &""
	for i: int in 295:
		_step(body, all)
		for dog: Creature in dogs:
			restless += 0 if dog.state_name() == &"CALM" else 1
	assert_eq(restless, 0, "and 30 s after")
	assert_eq(_bite_times.size(), 0, "no bite")
	_watch(1.0, body, all)
	for dog: Creature in dogs:
		assert_ne(dog.state_name(), &"CALM", "then it gets up")


func test_solo_struck_as_it_crouches_it_backs_off_and_does_not_crouch_for_4_s() -> void:
	var dog := _dog(Vector2i(6, 25))
	var body := _body(Vector2i(10, 25))
	assert_true(_until(10.0, body, [dog], func() -> bool: return dog.state_name() == &"SET"), "it crouches")
	body.global_position = dog.position + (body.global_position - dog.position).normalized() * TILE
	assert_false(dog.struck(KNIFE, body), "it lives")
	assert_eq(dog.state_name(), &"BACK")
	assert_eq(dog.windup, 0.0, "the dart is off")
	var crouched: int = 0
	for i: int in 39:
		_step(body, [dog])
		crouched += 1 if _brain(dog).springing() else 0
	assert_eq(crouched, 0, "no crouch for 4 s")
	assert_eq(_bite_times.size(), 0, "no bite")


func test_solo_two_kills_cow_the_rest_at_their_dens() -> void:
	var dogs := _dogs([Vector2i(6, 22), Vector2i(6, 28), Vector2i(18, 22), Vector2i(18, 28)])
	var body := _body(Vector2i(12, 25))
	_watch(1.5, body, dogs)
	assert_eq(_hunting(dogs, body), 4)
	for dog: Creature in [dogs[0], dogs[1]]:
		dog.struck(KNIFE, body)
		assert_true(dog.struck(KNIFE, body), "killed with two blows")
	var living: Array[Creature] = [dogs[2], dogs[3]]
	body.global_position = CreatureRig.center(Vector2i(12, 45))
	_watch(20.0, body, living)
	for dog: Creature in living:
		assert_true(_brain(dog).cowed)
		assert_true(_at_den(dog), "back at its den")
		assert_eq(dog.state_name(), &"COWED")
	body.global_position = CreatureRig.center(Vector2i(16, 22))
	var bitten: int = _bite_times.size()
	_watch(60.0, body, living)
	assert_eq(_bite_times.size(), bitten, "a broken pack never bites")
	assert_eq(dogs[2].state_name(), &"GROWL", "it only growls at a player by its den")


func test_solo_in_the_hurricane_the_dogs_keep_to_their_dens_at_night() -> void:
	rig.world.weather_override = _weather(&"huracan")
	var dogs := _dogs([Vector2i(4, 20), Vector2i(4, 23), Vector2i(4, 26)])
	var body := _body(Vector2i(14, 23))
	_watch(60.0, body, dogs)
	for dog: Creature in dogs:
		assert_eq(dog.state_name(), &"DEN")
		assert_true(_at_den(dog))
	assert_eq(_bite_times.size(), 0)


# --- the album, the libreta ---------------------------------------------------------------------

func test_its_album_line_its_hint_its_note_and_the_broken_packs_feat() -> void:
	var data := _data()
	assert_lt(data.sight_line_es.length(), 70, "an album line fits")
	assert_lt(data.sight_line_en.length(), 70)
	for counter: String in ["candela", "agua", "balsa", "carne", "agacha", "dos", "Músico"]:
		assert_string_contains(data.hint_es, counter, "the hint names its counters")
	for counter: String in ["fire", "water", "raft", "meat", "crouches", "two", "Músico"]:
		assert_string_contains(data.hint_en, counter)
	var row: Apunte = ApuntesTable.standard().row_for(DOG)
	assert_not_null(row, "a libreta note")
	if row == null:
		return
	assert_eq(row.aware_states, [&"GROWL", &"STALK", &"SET", &"DART", &"BACK", &"LIGHT_FLEE"] as Array[StringName], "growling, circling, crouching, darting or backing off it is on to someone, and it flees from a light")
	assert_eq(row.perk, Apunte.Perk.AWARE_MARK)
	assert_eq(row.mark_states, [&"SET"] as Array[StringName], "the mark shows over the dog that crouches")
	for name: StringName in row.aware_states + row.mark_states:
		assert_true(PackHunt.new().names().has(name), "%s is a state of its brain" % name)
	assert_true(FeatLines.standard().has_feat(&"break_perro_jibaro"), "a broken pack is a feat")


# --- posts ---------------------------------------------------------------------------------------

func test_three_to_five_dogs_stand_by_the_resort_shed_and_none_on_the_family_key() -> void:
	var catalog: ContentCatalog = GameState.content
	var chain := catalog.get_entry(&"chains", CHAIN) as ChainData
	var standard: CreaturePostTable = CreaturePostTable.standard()
	# la-desembocadura re-pin (2026-12-14): the river mouth's bull sharks are appended after the dogs,
	# so their row is no longer the last one (el-hoyo-azul, 2026-12-15: nor are the lionfish's). The
	# table here ends at the dogs' row.
	var at: int = -1
	for k: int in standard.rules.size():
		if standard.rules[k].creature_id == DOG:
			at = k
	var later_ids: Array[StringName] = []
	for later: CreaturePostRule in standard.rules.slice(at + 1):
		later_ids.append(later.creature_id)
	# las-gaviotas re-pin (2026-12-15): the lighthouse garden's gulls are appended after the lionfish.
	# los-ratones re-pin (2026-12-16): the freighter's hull rats are appended after the gulls.
	# los-bobos-de-la-boya re-pin (2026-12-22): then the buoy's boobies.
	assert_eq(later_ids, [&"tiburon_toro", &"pez_leon", &"seagull", &"rata", &"pajaro_bobo"] as Array[StringName], "only the bull sharks' rule (la-desembocadura), the lionfish's (el-hoyo-azul), the garden gulls' (las-gaviotas) and the hull rats' (los-ratones) come after it")
	var table := CreaturePostTable.new()
	table.rules = standard.rules.slice(0, at + 1)
	var rule: CreaturePostRule = table.rules[-1]
	assert_eq(rule.creature_id, DOG, "after every older rule, so no other rule's roll moves")
	var before := CreaturePostTable.new()
	before.rules = table.rules.slice(0, table.rules.size() - 1)
	ChainVariants.pin(CHAIN, HOTEL)
	for seed_value: int in range(1, 41):
		var island: GeneratedIsland = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
		var built: IslandLayout = island.built
		assert_true(built.poi_cells.has(SHED), "seed %d: the resort's shed" % seed_value)
		if not built.poi_cells.has(SHED):
			continue
		var posts: Array[Dictionary] = CreaturePosts.pick(built, table, INDEX, CreaturePosts.stream(seed_value, island.layout.id), [], CHAIN)
		var others: Array[Dictionary] = CreaturePosts.pick(built, before, INDEX, CreaturePosts.stream(seed_value, island.layout.id), [], CHAIN)
		assert_eq(posts.slice(0, others.size()), others, "seed %d: every other post stands where it stood" % seed_value)
		var mine: Array[Dictionary] = posts.slice(others.size())
		assert_between(mine.size(), 3, 5, "seed %d: three to five dogs" % seed_value)
		var shed: Vector2i = built.poi_cells[SHED]
		for k: int in mine.size():
			var cell: Vector2i = mine[k]["cell"]
			assert_eq(mine[k]["id"], DOG)
			assert_lte(_chebyshev(cell, shed), 4, "seed %d: within 4 tiles of the shed" % seed_value)
			assert_true([T.SCRUB, T.DUNE, T.BEACH].has(built.terrain.terrain_at(cell)), "seed %d: on scrub, dune or beach" % seed_value)
			for j: int in k:
				assert_gt(_chebyshev(cell, mine[j]["cell"]), 1, "seed %d: clear of one another" % seed_value)
	ChainVariants.pin(CHAIN, &"")
	for seed_value: int in range(1, 41):
		var island: GeneratedIsland = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
		var posts: Array[Dictionary] = CreaturePosts.pick(island.built, table, INDEX, CreaturePosts.stream(seed_value, island.layout.id), [], CHAIN)
		for post: Dictionary in posts:
			assert_ne(post["id"], DOG, "seed %d: the family's key has no pack" % seed_value)
