extends GutTest
## el-tigre (creatures-ai "The reef boss"), with exactly 1 player, offline: the tiger shark circles
## any swimmer in the deep and strikes hard; a hit landed in its tell drives it out to sea for a
## while; any other hit only hurts it; under half its health its circles are shorter; it is the
## reef chain's boss and comes only to island 5.

var rig: CreatureRig
var data: CreatureData


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)
	data = GameState.content.get_entry(&"creatures", &"el_tigre") as CreatureData


func after_each() -> void:
	NetManager.leave()


func _tiger(cell: Vector2i, circle_s: float = 6.0) -> Creature:
	var made := data.duplicate() as CreatureData
	made.circle_time_s = Vector2(circle_s, circle_s)
	return rig.creature(&"el_tigre", cell, made)


func _spear(body: PlayerBody) -> void:
	body.inventory.add(&"spear", 1)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == &"spear":
			body.held_slot = index


func _swimmer(cell: Vector2i) -> PlayerBody:
	var body := rig.player(cell)
	body.movement_state = MovementStep.Move.SWIM
	return body


func test_it_is_the_reef_boss_and_comes_to_island_5() -> void:
	assert_not_null(data)
	assert_eq(data.boss_kind, CreatureData.BossKind.CREATURE)
	assert_eq(data.behavior, CreatureData.Behavior.TIGER_HUNT)
	assert_true(data.strike_conditions.is_empty(), "it needs no blood")
	assert_gt(data.vessel_damage, 0.0, "it rams rafts")
	assert_eq(data.spawn_rules[0].island_indices, [5] as Array[int])
	var chain := load("res://resources/chains/reef_traps.tres") as ChainData
	assert_eq(chain.boss_id, &"el_tigre")


func test_it_circles_a_swimmer_in_the_deep_and_strikes() -> void:
	var tiger := _tiger(Vector2i(20, 10), 3.0)
	var body := _swimmer(Vector2i(16, 10))
	var health: float = body.meters.health
	rig.run(6.0)
	assert_true(tiger.brain.history.has(&"CIRCLE"))
	assert_true(tiger.brain.history.has(&"STRIKE"), "no blood needed")
	assert_almost_eq(body.meters.health, health - data.damage, 0.001)


func test_a_hit_in_its_tell_drives_it_off_for_a_while() -> void:
	var tiger := _tiger(Vector2i(20, 10), 4.0)
	var body := _swimmer(Vector2i(16, 10))
	_spear(body)
	var brain := tiger.brain as TigerHunt
	var waited: float = 0.0
	while tiger.windup <= 0.0 and waited < 10.0:
		rig.run(0.1)
		waited += 0.1
	assert_gt(tiger.windup, 0.0, "the fin is up")
	body.global_position = tiger.global_position + Vector2(CreatureNav.TILE * 1.5, 0)
	var candidates: Array[Node] = [tiger]
	assert_eq(Pelea.new().swing(body, candidates, 0.0), Pelea.Outcome.HIT)
	assert_eq(brain.state_name(), &"DRIVEN_OFF")
	assert_false(brain.hunting(tiger))
	assert_eq(brain.drive_offs, 1)
	var health: float = body.meters.health
	rig.run(data.retreat_time_s * TigerHunt.DRIVE_OFF_MULT - 1.0)
	assert_almost_eq(body.meters.health, health, 0.001, "gone, it strikes nobody")
	rig.run(1.5)
	assert_true(brain.hunting(tiger), "and then it comes back")


func test_a_hit_outside_its_tell_only_hurts_it() -> void:
	var tiger := _tiger(Vector2i(20, 10), 6.0)
	var body := _swimmer(Vector2i(19, 10))
	var brain := tiger.brain as TigerHunt
	tiger.brain.chase_target = body
	var candidates: Array[Node] = [tiger]
	assert_eq(Pelea.new().swing(body, candidates, 0.0), Pelea.Outcome.HIT)
	assert_ne(brain.state_name(), &"DRIVEN_OFF")
	assert_almost_eq(tiger.health_left, data.health - PeleaTuning.standard().fist_damage, 0.001)


func test_under_half_its_health_it_circles_half_as_long() -> void:
	var tiger := _tiger(Vector2i(20, 10), 6.0)
	tiger.health_left = data.health * 0.4
	assert_true(TigerHunt.enraged(tiger))
	var body := _swimmer(Vector2i(16, 10))
	var health: float = body.meters.health
	rig.run(4.5)
	assert_lt(body.meters.health, health, "a 3 s circle: it struck already")


func test_a_swimmer_in_the_shallows_is_out_of_its_reach() -> void:
	var tiger := _tiger(Vector2i(20, 10), 3.0)
	var body := _swimmer(Vector2i(6, 10))
	var health: float = body.meters.health
	rig.run(10.0)
	assert_almost_eq(body.meters.health, health, 0.001)
	assert_false(tiger.brain.history.has(&"STRIKE"))
