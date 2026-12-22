extends GutTest
## el-cocodrilo (docs/BESTIARY.md "Sea crocodile"; creatures-ai "The crocodile", "Grab and rescue",
## "Crocodile death roll"), with exactly 1 player, offline, unless a teammate is named: by night it
## lunges from the channel's edge at whoever stands within 2 tiles (40), drags them a tile a second
## toward deep water, and a mash frees them on a 50% roll a second, a failed one costing 10. A drag that
## runs its course ends in the death roll (20 and bleeding). Three blows from a partner free them. It
## leaves alone whoever creeps past, whoever is in a fire's light, everyone by day, and it takes thrown
## food first. Whatever ends a creature that holds a player frees the player.

const NIGHT: DataEnums.DayPhase = DataEnums.DayPhase.NIGHT
const BANK: Vector2i = Vector2i(5, 10)
const WATER: Vector2i = Vector2i(6, 10)

var rig: CreatureRig
var data: CreatureData


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)
	rig.world.phase = NIGHT
	data = GameState.content.get_entry(&"creatures", &"cocodrilo") as CreatureData


func after_each() -> void:
	NetManager.leave()


func _croc() -> Creature:
	return rig.creature(&"cocodrilo", WATER)


# The player on the bank, just grabbed; the dice answer `rolls`, then always fail.
func _grabbed(body: PlayerBody, rolls: Array[float] = []) -> Creature:
	var croc := _croc()
	var brain := croc.brain as HiddenAmbush
	brain.roll = func() -> float: return rolls.pop_front() if not rolls.is_empty() else 0.9
	for i: int in 30:
		if brain.held() == body:
			break
		rig.run(0.1)
	assert_eq(brain.held(), body, "it grabbed them")
	return croc


func _mash(body: PlayerBody, seconds: float) -> void:
	var down: bool = false
	for i: int in roundi(seconds / 0.1):
		down = not down
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, down)
		rig.run(0.1)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, false)


func test_solo_the_tell_gives_time_to_step_back() -> void:
	var body := rig.player(BANK)
	var croc := _croc()
	rig.run(0.5)
	assert_eq(croc.brain.state_name(), &"RISE", "the head comes up")
	assert_gt(croc.windup, 0.0)
	body.global_position = CreatureRig.center(Vector2i(2, 10))
	rig.run(1.0)
	assert_eq((croc.brain as HiddenAmbush).bites, 0, "it bites the air")
	assert_almost_eq(body.meters.health, 100.0, 0.01)
	assert_eq(croc.brain.state_name(), &"SINK")


func test_solo_held_still_is_dragged_to_deep_water_and_rolled() -> void:
	var body := rig.player(BANK)
	var croc := _grabbed(body)
	assert_almost_eq(body.meters.health, 60.0, 0.01, "the lunge")
	assert_true(body.gripped)
	var from: Vector2 = body.global_position
	rig.run(1.0)
	assert_almost_eq(from.distance_to(body.global_position), 16.0, 0.5, "a tile a second")
	assert_almost_eq(body.meters.health, 60.0, 0.01, "a second without a mash costs nothing")
	rig.run(2.0)
	assert_eq(rig.terrain.terrain_at(CreatureNav.cell_of(body.global_position)), DataEnums.Terrain.DEEP, "out in deep water")
	assert_almost_eq(body.meters.health, 40.0, 0.01, "the death roll")
	assert_true(body.meters.has_status(DataEnums.Status.BLEEDING))
	assert_false(body.gripped, "then it lets go")
	assert_false(body.pinned)
	assert_eq((croc.brain as HiddenAmbush).rolls, 1)
	rig.run(5.0)
	assert_almost_eq(croc.position.distance_to(croc.nest), 0.0, 0.01, "it swam back to its spot")


func test_solo_mash_rolls_before_the_cost() -> void:
	var body := rig.player(BANK)
	var croc := _grabbed(body, [0.9, 0.2] as Array[float])
	_mash(body, 1.0)
	assert_almost_eq(body.meters.health, 50.0, 0.01, "the failed roll costs its second")
	assert_true(body.gripped)
	_mash(body, 1.0)
	assert_false(body.gripped, "the second frees them")
	assert_almost_eq(body.meters.health, 50.0, 0.01)
	assert_eq((croc.brain as HiddenAmbush).mashed_free, 1)
	assert_false(body.meters.has_status(DataEnums.Status.BLEEDING), "no death roll")


func test_solo_in_a_closed_pond_the_drag_ends_after_six_seconds() -> void:
	rig.terrain.default_terrain = DataEnums.Terrain.BEACH
	rig.terrain.fill_rect(Rect2i(8, 0, 22, 30), DataEnums.Terrain.BEACH)
	rig.world.nav = CreatureNav.build(rig.terrain, CreatureRig.SIZE)
	var body := rig.player(BANK)
	var croc := _grabbed(body)
	rig.run(5.5)
	assert_true(body.gripped, "still going")
	rig.run(0.7)
	assert_false(body.gripped)
	assert_eq((croc.brain as HiddenAmbush).rolls, 1, "the roll at the end of its time")
	assert_true(TerrainQuery.is_water(rig.terrain.terrain_at(CreatureNav.cell_of(body.global_position))), "never up on land")


func test_solo_weak_player_is_let_go_and_not_finished_off() -> void:
	var body := rig.player(BANK)
	body.meters.health = 70.0
	var croc := _grabbed(body)
	rig.run(4.0)
	assert_almost_eq(body.meters.health, 30.0, 0.01, "the lunge alone: a roll would leave 10")
	assert_false(body.gripped)
	assert_eq((croc.brain as HiddenAmbush).spared, 1)


func test_three_blows_from_a_partner_free_them() -> void:
	var body := rig.player(BANK)
	var croc := _grabbed(body)
	var partner := rig.player(Vector2i(1, 10))
	croc.struck(5.0, partner)
	croc.struck(5.0, partner)
	assert_true(body.gripped)
	croc.struck(5.0, partner)
	assert_false(body.gripped, "the third")


func test_killing_a_creature_frees_whoever_it_holds() -> void:
	for id: StringName in [&"cocodrilo", &"boa"]:
		var body := rig.player(BANK)
		var holder := rig.creature(id, WATER)
		rig.run(1.2)
		assert_true(body.gripped, "%s holds them" % id)
		holder.struck(500.0, body)
		assert_false(body.gripped, "%s is dead" % id)
		assert_false(body.pinned)
		body.global_position = CreatureRig.center(Vector2i(0, 25))
		await wait_physics_frames(1)
		rig.creatures.clear()


func test_a_net_over_it_frees_whoever_it_holds() -> void:
	var body := rig.player(BANK)
	var croc := _grabbed(body)
	croc.tangled_s = 5.0
	rig.run(0.1)
	assert_false(body.gripped)


func test_solo_day_creeping_and_firelight_are_safe() -> void:
	var body := rig.player(BANK)
	var croc := _croc()
	var brain := croc.brain as HiddenAmbush
	rig.world.phase = DataEnums.DayPhase.DAY
	rig.run(3.0)
	assert_eq(brain.state_name(), &"HIDDEN", "by day it bothers nobody")
	rig.world.phase = NIGHT
	body.movement_state = MovementStep.Move.CROUCH
	rig.run(3.0)
	assert_eq(brain.state_name(), &"HIDDEN", "nor whoever creeps past")
	body.movement_state = MovementStep.Move.WALK
	var fire := rig.fire(Vector2i(4, 10))
	rig.run(3.0)
	assert_eq(brain.state_name(), &"HIDDEN", "nor whoever is in a fire's light")
	fire.put_out()
	rig.run(0.5)
	assert_eq(brain.state_name(), &"RISE", "the fire out, it rises")


func test_solo_in_fog_it_rises_by_day_too() -> void:
	rig.player(BANK)
	var croc := _croc()
	var brain := croc.brain as HiddenAmbush
	rig.world.phase = DataEnums.DayPhase.DAY
	rig.world.weather_override = GameState.content.get_entry(&"weather", &"neblina") as WeatherData
	assert_not_null(rig.world.weather_override, "the fog is a weather")
	rig.run(0.5)
	assert_eq(brain.state_name(), &"RISE", "in fog it hunts by day")


func test_solo_thrown_crab_is_eaten_first_and_buys_the_way_past() -> void:
	var body := rig.player(BANK)
	var croc := _croc()
	var crab := rig.pickup(&"crab_raw", 2, Vector2i(6, 11))
	rig.run(2.0)
	var brain := croc.brain as HiddenAmbush
	assert_eq(brain.baits, 1, "it took the crab")
	assert_eq(crab.count, 1, "one of them")
	assert_eq(brain.bites, 0)
	assert_almost_eq(body.meters.health, 100.0, 0.01)
	rig.run(25.0)
	assert_eq(brain.state_name(), &"SINK", "and stays down half a minute")


func test_two_never_share_one_player() -> void:
	var body := rig.player(BANK)
	var first := _croc()
	var second := rig.creature(&"cocodrilo", Vector2i(6, 11))
	rig.run(1.5)
	assert_eq((first.brain as HiddenAmbush).bites + (second.brain as HiddenAmbush).bites, 1)
	assert_almost_eq(body.meters.health, 60.0, 0.01, "one lunge, not two")


func test_a_held_client_predicts_no_step_and_a_captive_still_reads_as_one() -> void:
	var held := rig.player(BANK)
	held.set_gripped(true)
	assert_eq(held.capture_code(), 4)
	var copy := rig.player(BANK)
	copy.apply_capture_code(4)
	assert_true(copy.gripped)
	assert_false(copy.captive)
	assert_false(copy.taken)
	var from: Vector2 = copy.global_position
	copy.intent = MoveIntent.create(Vector2.LEFT, false, false, false)
	copy.advance(0.5, false)
	assert_almost_eq(copy.global_position.distance_to(from), 0.0, 0.01)
	copy.apply_capture_code(0)
	assert_false(copy.gripped)
