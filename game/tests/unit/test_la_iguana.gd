extends GutTest
## la-iguana: the iguana, the pure rules (creatures-ai "Shy prey with a blind side, a noon and a
## bite", "The iguana", "Iguanas on the rocky key and the storm key"; crafting-inventory "Raw iguana";
## ui-shell "The iguana in the album and the libreta"). On the creature rig's test beach (6 columns of
## sand, 2 of shallows, then deep water) with exactly 1 offline player: while it rests it sees 5 tiles
## in front and about a third of that behind it, crouchers included; at noon it basks with half its sight,
## its speed and its glances, so only a walker from behind at noon gets within a hand's reach
## unnoticed; it rests facing a side and looks round every 4-8 s (8-16 at noon); cornered it turns at
## bay and bites twice in 3 s, flees again when a way opens and calms when it notices nobody; tired
## at its leash it cowers and does not bite; a blow makes it look; the hutía keeps its ways. Then the
## raw iguana, the posts on both keys and the note's row. The 1-player run through the shell is in
## test_la_iguana_solo.gd, the networked one in test_la_iguana_net.gd.

const IGUANA: StringName = &"iguana"
const RAW: StringName = &"iguana_raw"
const TILE: float = 16.0
## 11:00 and 08:00 on the island's clock.
const NOON_S: float = 150.0
const MORNING_S: float = 60.0
const T := DataEnums.Terrain
const SEEDS: Array[int] = [1, 2, 3, 7, 14, 40]

var rig: CreatureRig
var _saved_time_s: float = 0.0
var _saved_day: int = 1


func before_each() -> void:
	_saved_time_s = WeatherManager.sky.clock.time_of_day_s
	_saved_day = WeatherManager.sky.clock.day
	rig = CreatureRig.make(self)


func after_each() -> void:
	WeatherManager.sky.clock.set_time(_saved_time_s, _saved_day)


func _at(seconds: float) -> void:
	WeatherManager.sky.clock.set_time(seconds, 1)


static func _data(id: StringName = IGUANA) -> CreatureData:
	return GameState.content.get_entry(&"creatures", id) as CreatureData


# An iguana at `cell`, rested one tick (so it faces a side and has drawn its first glance), then
# turned to face `facing`.
func _iguana(cell: Vector2i, facing: Vector2 = Vector2.RIGHT) -> Creature:
	var made := rig.creature(IGUANA, cell)
	rig.run(CreatureRig.STEP_S)
	made.facing = facing
	return made


func _walker(at: Vector2, move: MovementStep.Move = MovementStep.Move.WALK) -> PlayerBody:
	var body := rig.player(Vector2i(3, 25))
	body.global_position = at
	body.movement_state = move
	return body


# Walks `body` toward `iguana` along x from `from_px` to `to_px` away (a pixel a step of 0.1 s);
# returns the gap at which it left its rest, or -1 when it never did.
func _walk_in(iguana: Creature, body: PlayerBody, side: float, from_px: int, to_px: int) -> float:
	var home: Vector2 = iguana.position
	for gap: int in range(from_px, to_px - 1, -1):
		body.global_position = home + Vector2(side * float(gap), 0.0)
		rig.run(CreatureRig.STEP_S)
		if not (iguana.brain as PassiveFlee).is_resting():
			return float(gap)
	return -1.0


# --- the numbers ---------------------------------------------------------------------------------

func test_the_numbers_are_data() -> void:
	var data := _data()
	assert_eq(data.behavior, CreatureData.Behavior.PASSIVE_FLEE, "the hutía's brain")
	assert_eq(data.disposition, CreatureData.Disposition.PASSIVE, "passive: it never starts a fight")
	assert_eq(data.category, CreatureData.Category.LAND)
	assert_eq(data.domains, [CreatureData.Domain.LAND] as Array[CreatureData.Domain])
	assert_eq(data.health, 10, "the bestiary's 10 health")
	assert_eq(data.damage, 8.0, "and 8 damage")
	assert_eq(data.attack_range_tiles, 1.0)
	assert_eq(data.windup_s, 0.5)
	assert_eq(data.attack_cooldown_s, 1.5)
	assert_eq(data.sight_radius_tiles, 5.0)
	assert_eq(data.rear_sight_factor, 0.3175)
	assert_eq(data.midday_factor, 0.5)
	assert_eq(data.look_round_s, Vector2(4.0, 8.0))
	assert_true(data.notices_crouching)
	assert_gt(data.speed_tiles_s, MovementModel.WALK_SPEED, "faster than a walk")
	assert_lt(data.speed_tiles_s, MovementModel.RUN_SPEED, "slower than a run")
	assert_lt(data.speed_tiles_s * data.midday_factor, MovementModel.WALK_SPEED, "at noon slower than a walk")
	assert_eq(data.leash_tiles, 9.0)
	assert_eq(data.retreat_time_s, 3.0)
	assert_eq(data.interact_hold_s, 1.0)
	assert_eq(data.interact_prompt_id, &"catch_creature")
	assert_eq(data.interact_tool_kind, &"catch", "the net and the snare take it at once")
	assert_eq(data.loot.size(), 1)
	assert_eq(data.loot.get(RAW, 0), 1, "one raw iguana")
	assert_not_null(data.sprite_frames)
	for animation: StringName in [&"idle", &"move", &"bask", &"bay", &"cower"]:
		assert_true(data.sprite_frames.has_animation(animation), "drawn %s" % animation)
	# The counter in numbers: a hand reaches 1 tile. Behind it, a walker is noticed beyond that, but
	# at noon only within it; in front at noon, beyond it.
	var sight_px: float = data.sight_radius_tiles * TILE
	assert_gt(sight_px * data.rear_sight_factor, InteractionPicker.REACH_PX, "behind, off noon: noticed before a hand reaches")
	assert_lt(sight_px * data.rear_sight_factor * data.midday_factor, InteractionPicker.REACH_PX, "behind, at noon: a hand reaches first")
	assert_gt(sight_px * data.midday_factor, InteractionPicker.REACH_PX, "in front, at noon: noticed before a hand reaches")
	var hutia := _data(&"hutia")
	assert_eq(hutia.look_round_s, Vector2.ZERO, "the hutía never looks round")
	assert_eq(hutia.rear_sight_factor, 1.0, "sees all round")
	assert_eq(hutia.midday_factor, 1.0, "has no noon")
	assert_false(hutia.notices_crouching, "never notices a croucher")
	assert_eq(hutia.damage, 0.0, "and never bites")


# --- the blind side, the noon, the crouch ---------------------------------------------------------

func test_solo_while_it_rests_it_sees_five_tiles_in_front_and_a_third_of_that_behind() -> void:
	_at(MORNING_S)
	var iguana := _iguana(Vector2i(3, 10))
	var home: Vector2 = iguana.position
	var body := _walker(home + Vector2(-1.7 * TILE, 0.0))
	rig.run(1.0)
	assert_eq(iguana.state_name(), &"IDLE", "1.7 tiles behind: unnoticed")
	assert_eq(iguana.position, home)
	body.global_position = home + Vector2(5.1 * TILE, 0.0)
	rig.run(1.0)
	assert_eq(iguana.state_name(), &"IDLE", "5.1 tiles in front: unnoticed")
	body.global_position = home + Vector2(4.9 * TILE, 0.0)
	rig.run(CreatureRig.STEP_S)
	assert_eq(iguana.state_name(), &"FLEE", "4.9 tiles in front: it bolts")
	assert_lt(iguana.position.x, home.x, "away from them")
	var second := _iguana(Vector2i(3, 20))
	var other := _walker(second.position + Vector2(-1.2 * TILE, 0.0))
	rig.run(CreatureRig.STEP_S)
	assert_eq(second.state_name(), &"FLEE", "1.2 tiles behind: it feels them")
	assert_gt(second.position.x, other.global_position.x)


func test_solo_crouching_does_not_hide_a_player_from_it() -> void:
	_at(MORNING_S)
	var iguana := _iguana(Vector2i(3, 6))
	var hutia := rig.creature(&"hutia", Vector2i(3, 20))
	rig.run(CreatureRig.STEP_S)
	var body := _walker(iguana.position + Vector2(4.0 * TILE, 0.0), MovementStep.Move.CROUCH)
	var other := _walker(hutia.position + Vector2(0.0, 3.0 * TILE), MovementStep.Move.CROUCH)
	rig.run(1.0)
	assert_true(iguana.brain.history.has(&"FLEE"), "the iguana bolts from a croucher in front")
	assert_false(hutia.brain.history.has(&"FLEE"), "the hutía never sees one")
	assert_eq(other.movement_state, MovementStep.Move.CROUCH)
	assert_eq(body.movement_state, MovementStep.Move.CROUCH)


func test_solo_at_noon_it_basks_with_half_its_sight_and_half_its_speed() -> void:
	_at(NOON_S)
	var iguana := _iguana(Vector2i(3, 10))
	assert_eq(iguana.state_name(), &"BASK", "noon: it basks")
	var home: Vector2 = iguana.position
	var body := _walker(home + Vector2(2.6 * TILE, 0.0))
	rig.run(1.0)
	assert_eq(iguana.state_name(), &"BASK", "2.6 tiles in front at noon: unnoticed")
	assert_eq(iguana.position, home)
	body.global_position = home + Vector2(2.4 * TILE, 0.0)
	rig.run(CreatureRig.STEP_S)
	assert_eq(iguana.state_name(), &"FLEE", "2.4 tiles in front: it bolts")
	var from: Vector2 = iguana.position
	for step: int in 5:
		body.global_position = iguana.position + Vector2(2.4 * TILE, 0.0)
		rig.run(CreatureRig.STEP_S)
	assert_almost_eq(from.x - iguana.position.x, 2.5 * TILE * 0.5, 0.01, "at 2.5 tiles a second, slower than a walk")
	_at(MORNING_S)
	var later := _iguana(Vector2i(3, 22))
	assert_eq(later.state_name(), &"IDLE", "off noon it rests in IDLE")
	var walker := _walker(later.position + Vector2(4.0 * TILE, 0.0))
	rig.run(CreatureRig.STEP_S)
	var start: Vector2 = later.position
	rig.run(0.2)
	assert_almost_eq(start.x - later.position.x, 5.0 * TILE * 0.2, 0.01, "5 tiles a second off noon")
	assert_not_null(walker)


func test_solo_from_behind_at_noon_a_walker_reaches_it_and_catches_it_by_hand() -> void:
	_at(NOON_S)
	var iguana := _iguana(Vector2i(3, 10))
	var home: Vector2 = iguana.position
	var body := _walker(home + Vector2(-48.0, 0.0))
	assert_eq(_walk_in(iguana, body, -1.0, 48, 13), -1.0, "walked in from 3 tiles to 0.8 behind it, unnoticed")
	rig.run(1.0)
	assert_eq(iguana.state_name(), &"BASK", "the hold's second: still basking")
	assert_eq(iguana.position, home, "it has not moved")
	assert_lte(body.global_position.distance_to(iguana.position), InteractionPicker.REACH_PX, "within a hand's reach")
	assert_eq(iguana.interactable.hold_time_for(body), 1.0, "by hand the catch is a hold")
	assert_eq((iguana.interactable as CreatureHandle).prompt_id_for(body), &"catch_creature")
	assert_true(iguana.shoo(body), "the catch")
	assert_eq(body.inventory.count_id(RAW), 1, "a raw iguana")
	assert_true(iguana.is_queued_for_deletion(), "off the island")


func test_solo_from_behind_off_noon_or_in_front_at_noon_it_bolts_beyond_reach() -> void:
	_at(MORNING_S)
	var iguana := _iguana(Vector2i(3, 10))
	var body := _walker(iguana.position + Vector2(-48.0, 0.0))
	var gap: float = _walk_in(iguana, body, -1.0, 48, 10)
	assert_gt(gap, 1.2 * TILE, "behind at 08:00 it bolts at a tile and a quarter")
	assert_gt(gap, InteractionPicker.REACH_PX, "beyond a hand's reach")
	_at(NOON_S)
	var front := _iguana(Vector2i(3, 22))
	var other := _walker(front.position + Vector2(48.0, 0.0))
	var front_gap: float = _walk_in(front, other, 1.0, 48, 10)
	assert_gt(front_gap, 2.4 * TILE, "in front at noon it bolts at two and a half tiles")
	var side := _iguana(Vector2i(2, 4))
	var third := _walker(side.position + Vector2(0.0, 48.0))
	for step: int in range(48, 9, -1):
		third.global_position = side.position + Vector2(0.0, float(step))
		rig.run(CreatureRig.STEP_S)
		if not (side.brain as PassiveFlee).is_resting():
			assert_gt(float(step), 2.4 * TILE, "square to its side counts as in front")
			break
	assert_false((side.brain as PassiveFlee).is_resting(), "and it bolted")


func test_solo_a_runner_is_noticed_from_half_as_far_again() -> void:
	_at(MORNING_S)
	var iguana := _iguana(Vector2i(3, 10))
	var body := _walker(iguana.position + Vector2(7.4 * TILE, 0.0), MovementStep.Move.RUN)
	rig.run(CreatureRig.STEP_S)
	assert_eq(iguana.state_name(), &"FLEE", "7.4 tiles in front, running")
	assert_not_null(body)


func test_solo_it_rests_facing_a_side_and_looks_round_every_four_to_eight_seconds() -> void:
	_at(MORNING_S)
	var iguana := rig.creature(IGUANA, Vector2i(3, 10))
	iguana.facing = Vector2.DOWN
	rig.run(CreatureRig.STEP_S)
	assert_true(iguana.facing == Vector2.RIGHT or iguana.facing == Vector2.LEFT, "at rest it faces a side")
	var turns: Array[float] = []
	var facing: Vector2 = iguana.facing
	var since: float = 0.0
	for step: int in 400:
		rig.run(CreatureRig.STEP_S)
		since += CreatureRig.STEP_S
		if iguana.facing != facing:
			assert_eq(iguana.facing, -facing, "to the other side")
			turns.append(since)
			facing = iguana.facing
			since = 0.0
	assert_gte(turns.size(), 4, "it keeps looking round")
	for wait_s: float in turns:
		assert_between(wait_s, 3.95, 8.05, "every 4 to 8 s")
	_at(NOON_S)
	var basking := _iguana(Vector2i(3, 22))
	facing = basking.facing
	since = 0.0
	var first: float = -1.0
	for step: int in 200:
		rig.run(CreatureRig.STEP_S)
		since += CreatureRig.STEP_S
		if basking.facing != facing:
			first = since
			break
	assert_between(first, 7.85, 16.05, "at noon every 8 to 16 s")


# --- cornered -------------------------------------------------------------------------------------

func test_solo_cornered_it_turns_at_bay_and_bites_twice_in_three_seconds() -> void:
	_at(MORNING_S)
	# The beach's south-east corner: the shallows start at column 6 and the grid ends below row 29.
	var iguana := _iguana(Vector2i(5, 29))
	var corner: Vector2 = iguana.position
	var body := _walker(CreatureRig.center(Vector2i(5, 28)))
	var health: float = body.meters.health
	rig.run(3.0)
	var brain := iguana.brain as PassiveFlee
	assert_eq(iguana.state_name(), &"BAY", "nowhere left to step: at bay")
	assert_eq(brain.bites, 2, "two bites in 3 s")
	assert_almost_eq(body.meters.health, health - 16.0, 0.001, "8 health each")
	assert_eq(body.meters._last_harm, IGUANA, "the cause is the iguana")
	assert_false(body.meters.has_status(DataEnums.Status.BLEEDING), "a bite, no bleeding")
	assert_eq(brain.chase_target, body, "after the player it turned on")
	assert_gt(iguana.facing.dot(body.global_position - iguana.position), 0.0, "facing them")
	assert_eq(iguana.position, corner, "still in its corner")
	assert_false(TerrainQuery.is_water(rig.terrain.terrain_at(iguana.cell())), "never in the water")
	assert_false(Pelea.is_unaware(iguana), "at bay a blow is no sneak blow")


func test_solo_at_bay_the_windup_drops_out_of_reach_it_flees_when_a_way_opens_and_calms() -> void:
	_at(MORNING_S)
	var iguana := _iguana(Vector2i(5, 29))
	var body := _walker(CreatureRig.center(Vector2i(5, 28)))
	rig.run(0.5)
	assert_eq(iguana.state_name(), &"BAY")
	assert_gt(iguana.windup, 0.0, "winding up")
	# Stepped back north, out of its reach: the windup drops and it stays at bay (south is the edge).
	var health: float = body.meters.health
	body.global_position = CreatureRig.center(Vector2i(5, 26))
	rig.run(1.0)
	assert_eq(iguana.state_name(), &"BAY", "nowhere to go yet")
	assert_eq(iguana.windup, 0.0, "the windup dropped")
	assert_eq(body.meters.health, health, "no bite out of reach")
	# Wading east of it, a way west opens: it flees again.
	body.global_position = CreatureRig.center(Vector2i(5, 29)) + Vector2(1.5 * TILE, 0.0)
	rig.run(CreatureRig.STEP_S)
	assert_eq(iguana.state_name(), &"FLEE", "a step away opened")
	assert_null(iguana.brain.chase_target, "after nobody")
	# Far away, it calms.
	body.global_position = CreatureRig.center(Vector2i(3, 2))
	rig.run(1.0)
	assert_eq(iguana.state_name(), &"IDLE", "it rests again")
	assert_true(iguana.facing == Vector2.RIGHT or iguana.facing == Vector2.LEFT, "facing a side")


func test_solo_tired_at_its_leash_it_cowers_and_does_not_bite() -> void:
	_at(NOON_S)
	var iguana := _iguana(Vector2i(3, 3))
	var body := _walker(iguana.position - Vector2(0.0, 32.0), MovementStep.Move.RUN)
	var cowered: bool = false
	for step: int in 120:
		body.global_position = iguana.position - Vector2(0.0, 32.0)
		rig.run(CreatureRig.STEP_S)
		if iguana.state_name() == &"COWER":
			cowered = true
			break
	assert_true(cowered, "it tires at its leash")
	var health: float = body.meters.health
	var at: Vector2 = iguana.position
	body.movement_state = MovementStep.Move.WALK
	body.global_position = iguana.position - Vector2(0.0, 12.0)
	rig.run(1.0)
	assert_eq(iguana.state_name(), &"COWER", "still cowering")
	assert_eq(iguana.position, at, "it stays put")
	assert_eq((iguana.brain as PassiveFlee).bites, 0, "a tired one does not bite")
	assert_eq(body.meters.health, health)
	assert_true(iguana.shoo(body), "and a hold catches it")
	assert_eq(body.inventory.count_id(RAW), 1)


func test_solo_a_blow_from_behind_makes_it_look() -> void:
	_at(NOON_S)
	var iguana := _iguana(Vector2i(3, 10))
	var body := _walker(iguana.position + Vector2(-12.8, 0.0))
	rig.run(0.5)
	assert_eq(iguana.state_name(), &"BASK", "0.8 tiles behind at noon: unnoticed")
	assert_true(Pelea.is_unaware(iguana), "a basking one takes a sneak blow")
	assert_false(iguana.struck(9.0, body), "a sneaking fist (3 x 3) leaves it 1 health")
	assert_eq(iguana.health_left, 1.0)
	var at: Vector2 = iguana.position
	rig.run(CreatureRig.STEP_S)
	assert_eq(iguana.state_name(), &"FLEE", "it looked, and bolts")
	assert_gt(iguana.position.x, at.x, "away from the striker")


# --- the hutía is the hutía -----------------------------------------------------------------------

func test_solo_the_hutia_keeps_its_ways() -> void:
	_at(NOON_S)
	var hutia := rig.creature(&"hutia", Vector2i(3, 10))
	hutia.facing = Vector2.RIGHT
	rig.run(CreatureRig.STEP_S)
	assert_eq(hutia.state_name(), &"IDLE", "no basking for the hutía")
	var body := _walker(hutia.position + Vector2(-3.0 * TILE, 0.0), MovementStep.Move.CROUCH)
	rig.run(1.0)
	assert_eq(hutia.state_name(), &"IDLE", "a croucher behind it is never noticed")
	body.movement_state = MovementStep.Move.WALK
	body.global_position = hutia.position + Vector2(-3.9 * TILE, 0.0)
	rig.run(CreatureRig.STEP_S)
	assert_eq(hutia.state_name(), &"FLEE", "behind it, a walker is seen at its full 4 tiles, noon or not")
	var cornered := rig.creature(&"hutia", Vector2i(5, 29))
	var walker := _walker(CreatureRig.center(Vector2i(5, 28)))
	var health: float = walker.meters.health
	rig.run(3.0)
	assert_eq(cornered.state_name(), &"COWER", "cornered, it cowers")
	assert_false(cornered.brain.history.has(&"BAY"), "never at bay")
	assert_false(cornered.brain.history.has(&"BASK"))
	assert_eq(walker.meters.health, health, "it never harms anyone")


# --- food, posts, notes -----------------------------------------------------------------------------

func test_the_raw_iguana_feeds_poisons_sometimes_and_cooks_into_the_roast() -> void:
	var raw := GameState.content.get_entry(&"items", RAW) as ItemData
	var hutia_raw := GameState.content.get_entry(&"items", &"hutia_raw") as ItemData
	assert_not_null(raw)
	if raw == null:
		return
	assert_eq(raw.cooks_into, &"iguana_cooked", "the catch cooks into the roast that was already in the game")
	assert_eq(raw.cook_time_s, 25.0)
	assert_eq(raw.stack_size, 2)
	assert_eq(raw.weight, 1.0)
	assert_eq(raw.tags, hutia_raw.tags, "food and meat, as raw hutía")
	assert_eq(raw.uses[0].action, ItemUseData.UseAction.EAT)
	assert_eq(raw.uses[0].time_s, 2.0)
	var hunger: float = 0.0
	var poison: EffectData = null
	for effect: EffectData in raw.uses[0].effects:
		if effect.kind == EffectData.Kind.METER_ADD and effect.meter == DataEnums.Meter.HUNGER:
			hunger += effect.amount
		if effect.kind == EffectData.Kind.APPLY_STATUS:
			poison = effect
	assert_eq(hunger, 20.0, "20 hunger raw")
	assert_not_null(poison, "and its risk")
	if poison != null:
		assert_eq(poison.status, DataEnums.Status.POISON)
		assert_eq(poison.chance, 0.3, "the same 30% as raw hutía")
		assert_eq(poison.amount, -20.0)
		assert_eq(poison.duration_s, 30.0)
	var cooked := GameState.content.get_entry(&"items", &"iguana_cooked") as ItemData
	assert_not_null(cooked)
	var pot := load("res://resources/caldero.tres") as Resource
	var found: bool = false
	for ingredient: Resource in pot.get(&"ingredients"):
		if ingredient.get(&"item_id") == RAW:
			found = true
			assert_eq(ingredient.get(&"tags"), [&"carne"] as Array[StringName], "the pot takes it as meat")
	assert_true(found, "the pot takes it")


func test_the_iguanas_stand_on_both_keys_and_move_no_other_post() -> void:
	var catalog: ContentCatalog = GameState.content
	var standard: CreaturePostTable = CreaturePostTable.standard()
	# la-jauria re-pin (2026-12-14): the resort's feral dogs are appended after the iguanas, so their
	# row is no longer the last one. The table here ends at the iguanas' row.
	var at: int = -1
	for k: int in standard.rules.size():
		if standard.rules[k].creature_id == IGUANA:
			at = k
	assert_eq(at, 5, "after every older rule, so no older rule's roll moves")
	var table := CreaturePostTable.new()
	table.rules = standard.rules.slice(0, at + 1)
	var rule: CreaturePostRule = table.rules[-1]
	assert_eq(rule.creature_id, IGUANA)
	assert_eq(rule.chain_ids, [&"rock_colony", &"storm_family"] as Array[StringName])
	var before := CreaturePostTable.new()
	before.rules = table.rules.slice(0, table.rules.size() - 1)
	for pair: Array in [[&"rock_colony", 4], [&"storm_family", 5]]:
		var chain := catalog.get_entry(&"chains", pair[0]) as ChainData
		var index: int = pair[1]
		for seed_value: int in SEEDS:
			var island: GeneratedIsland = IslandSource.reef_island(chain, index, seed_value, catalog)
			var built: IslandLayout = island.built
			var posts: Array[Dictionary] = CreaturePosts.pick(built, table, index, CreaturePosts.stream(seed_value, island.layout.id), [], chain.id)
			var others: Array[Dictionary] = CreaturePosts.pick(built, before, index, CreaturePosts.stream(seed_value, island.layout.id), [], chain.id)
			assert_eq(posts.slice(0, others.size()), others, "%s seed %d: the other rules roll the same" % [chain.id, seed_value])
			var mine: Array[Dictionary] = posts.slice(others.size())
			assert_between(mine.size(), 2, 3, "%s seed %d: two or three iguanas" % [chain.id, seed_value])
			var origin: Vector2i = built.solo_spawn if built.solo_spawn.x >= 0 else built.landing_cells()[0]
			var walked: Dictionary[Vector2i, int] = built.walk_distances_from(origin)
			for k: int in mine.size():
				var cell: Vector2i = mine[k]["cell"]
				assert_eq(mine[k]["id"], IGUANA)
				assert_true([T.ROCK, T.DUNE, T.SCRUB].has(built.terrain.terrain_at(cell)), "%s seed %d: on rock, dune or scrub" % [chain.id, seed_value])
				assert_gte(walked.get(cell, 0), 6, "%s seed %d: 6 tiles walked from the landing" % [chain.id, seed_value])
				for j: int in k:
					var other: Vector2i = mine[j]["cell"]
					assert_gt(maxi(absi(cell.x - other.x), absi(cell.y - other.y)), 3, "%s seed %d: clear of one another" % [chain.id, seed_value])
	for pair: Array in [[&"reef_traps", 3], [&"lighthouse_caridad", 4], [&"mangrove_maze", 3]]:
		var chain := catalog.get_entry(&"chains", pair[0]) as ChainData
		var index: int = pair[1]
		for seed_value: int in [1, 2, 3]:
			var island: GeneratedIsland = IslandSource.reef_island(chain, index, seed_value, catalog)
			var all: Array[Dictionary] = CreaturePosts.pick(island.built, table, index, CreaturePosts.stream(seed_value, island.layout.id), [], chain.id)
			var older: Array[Dictionary] = CreaturePosts.pick(island.built, before, index, CreaturePosts.stream(seed_value, island.layout.id), [], chain.id)
			assert_eq(all, older, "%s seed %d: no iguana, the same posts" % [chain.id, seed_value])


func test_its_album_line_and_its_note() -> void:
	var data := _data()
	for line: String in [data.sight_line_es, data.sight_line_en, data.description_es, data.description_en, data.hint_es, data.hint_en]:
		assert_false(line.is_empty())
	assert_lt(data.sight_line_es.length(), 70, "an album line fits")
	assert_lt(data.sight_line_en.length(), 70)
	assert_string_contains(data.sight_line_es, "balsas", "it has seen more rafts than you")
	var notes := load("res://resources/apuntes.tres") as Resource
	var row: Apunte = null
	for found: Apunte in notes.get(&"rows"):
		if found.creature_id == IGUANA:
			row = found
	assert_not_null(row, "a libreta note")
	if row == null:
		return
	assert_eq(row.aware_states, [&"FLEE", &"COWER", &"BAY"] as Array[StringName], "fleeing, cowering or at bay it is on to someone")
	assert_eq(row.perk, Apunte.Perk.AWARE_MARK)
	assert_eq(row.mark_states, [&"BASK"] as Array[StringName], "the mark shows while it basks")
	for name: StringName in row.aware_states + row.mark_states:
		assert_true(PassiveFlee.new().names().has(name), "%s is a state of its brain" % name)
