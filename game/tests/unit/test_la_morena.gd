extends GutTest
## la-morena (creatures-ai "Hidden ambush"), with exactly 1 player, offline: the moray waits hidden
## in its reef hole, rises at a player who walks into its reach, bites once if they are still there,
## sinks for its retreat time and never leaves the hole. A player creeping past is let be; a spear
## jab in the hole is a sneak hit and makes it rise at once; it can be killed for its meat.

var rig: CreatureRig
var data: CreatureData


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)
	data = GameState.content.get_entry(&"creatures", &"morena") as CreatureData


func after_each() -> void:
	NetManager.leave()


func _morena(cell: Vector2i) -> Creature:
	return rig.creature(&"morena", cell)


func _state(creature: Creature) -> StringName:
	return creature.brain.state_name()


func test_the_numbers_are_data() -> void:
	assert_not_null(data)
	assert_eq(data.behavior, CreatureData.Behavior.HIDDEN_AMBUSH)
	assert_eq(data.visibility, CreatureData.Visibility.HIDDEN)
	assert_gt(data.health, 0, "it can be struck")
	assert_gt(data.windup_s, 0.0, "a tell before the bite")
	assert_gt(data.retreat_time_s, 0.0)
	assert_true(data.loot.has(&"fish_raw"))
	assert_false(data.spawn_rules.is_empty())
	assert_true(data.spawn_rules[0].chain_families.has(DataEnums.ChainFamily.REEF), "on the reef islands")
	assert_true(data.spawn_rules[0].terrain.has(DataEnums.Terrain.SHALLOWS), "where players wade")


func test_it_hides_until_someone_walks_into_reach() -> void:
	var eel := _morena(Vector2i(10, 10))
	var body := rig.player(Vector2i(14, 10))
	rig.run(1.0)
	assert_eq(_state(eel), &"HIDDEN", "four tiles off it stays in")
	body.global_position = CreatureRig.center(Vector2i(11, 10))
	rig.run(0.1)
	assert_eq(_state(eel), &"RISE", "next to its hole it rises")
	assert_eq(eel.brain.quarry, body)


func test_it_bites_once_if_you_stay_and_then_sinks() -> void:
	var eel := _morena(Vector2i(10, 10))
	var body := rig.player(Vector2i(11, 10))
	var health: float = body.meters.health
	rig.run(data.windup_s + 0.2)
	assert_eq((eel.brain as HiddenAmbush).bites, 1)
	assert_almost_eq(body.meters.health, health - data.damage, 0.001)
	assert_true(body.meters.has_status(DataEnums.Status.BLEEDING), "the bite bleeds")
	assert_eq(_state(eel), &"SINK")
	rig.run(data.retreat_time_s - 1.0)
	assert_eq((eel.brain as HiddenAmbush).bites, 1, "no second bite while it sinks")
	rig.run(1.2)
	assert_ne(_state(eel), &"SINK", "after its retreat time it can rise again")


func test_stepping_back_during_the_tell_dodges_the_bite() -> void:
	var eel := _morena(Vector2i(10, 10))
	var body := rig.player(Vector2i(11, 10))
	var health: float = body.meters.health
	rig.run(data.windup_s * 0.5)
	assert_gt(eel.windup, 0.0, "the tell is drawn")
	body.global_position = CreatureRig.center(Vector2i(13, 10))
	rig.run(data.windup_s)
	assert_eq((eel.brain as HiddenAmbush).bites, 0)
	assert_almost_eq(body.meters.health, health, 0.001)
	assert_eq(_state(eel), &"SINK", "it bit the air and went back in")


func test_creeping_past_is_let_be() -> void:
	var eel := _morena(Vector2i(10, 10))
	var body := rig.player(Vector2i(11, 10))
	body.movement_state = MovementStep.Move.CROUCH
	rig.run(2.0)
	assert_eq(_state(eel), &"HIDDEN")


func test_it_never_leaves_its_hole() -> void:
	var eel := _morena(Vector2i(10, 10))
	var start: Vector2 = eel.position
	var body := rig.player(Vector2i(11, 10))
	rig.run(3.0)
	body.global_position = CreatureRig.center(Vector2i(20, 10))
	rig.run(25.0)
	assert_eq(eel.position, start)


func test_a_spear_jab_in_the_hole_kills_it_unseen() -> void:
	var eel := _morena(Vector2i(10, 10))
	var body := rig.player(Vector2i(12, 10))
	body.inventory.add(&"spear", 1)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == &"spear":
			body.held_slot = index
	var candidates: Array[Node] = [eel]
	assert_true(Pelea.is_unaware(eel), "hidden, it has not seen you")
	assert_eq(Pelea.new().swing(body, candidates, 0.0), Pelea.Outcome.KILLED, "a sneak jab from two tiles kills it")
	assert_eq(rig.world.record.kill_count(&"morena"), 1)


func test_a_slap_that_does_not_kill_makes_it_rise_at_you() -> void:
	var eel := _morena(Vector2i(10, 10))
	var body := rig.player(Vector2i(11, 10))
	body.movement_state = MovementStep.Move.CROUCH
	var candidates: Array[Node] = [eel]
	assert_eq(Pelea.new().swing(body, candidates, 0.0), Pelea.Outcome.HIT)
	assert_almost_eq(eel.health_left, data.health - PeleaTuning.standard().fist_damage * PeleaTuning.standard().sneak_mult, 0.001)
	assert_eq(_state(eel), &"RISE", "struck, it comes out at you even if you crept up")
	assert_eq(eel.brain.quarry, body)
	rig.run(data.windup_s + 0.2)
	assert_eq((eel.brain as HiddenAmbush).bites, 1, "and you were still there")
