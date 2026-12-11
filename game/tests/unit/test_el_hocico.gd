extends GutTest
## el-hocico (creatures-ai "Struck", the reef shark's WEAPON_HIT counter), with exactly 1 player,
## offline: a spear hit on a circling shark while its fin is up (its tell) sends it away for the
## counter's seconds and it leaves the striker alone that long; a hit with anything else, or before
## the tell, only turns it on you.

var rig: CreatureRig


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)


func after_each() -> void:
	NetManager.leave()


func _bleeding_swimmer(cell: Vector2i, item_id: StringName) -> PlayerBody:
	var body := rig.player(cell)
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	if not item_id.is_empty():
		body.inventory.add(item_id, 1)
		for index: int in body.inventory.slots.size():
			if body.inventory.slots[index].item_id == item_id:
				body.held_slot = index
	return body


# Runs until the shark's fin is up (its tell), or gives up after `seconds`.
func _until_tell(shark: Creature, seconds: float = 8.0) -> bool:
	var left: float = seconds
	while left > 0.0:
		rig.run(CreatureRig.STEP_S)
		left -= CreatureRig.STEP_S
		if shark.windup > 0.0:
			return true
	return false


func test_the_nose_hit_is_data_on_the_reef_shark() -> void:
	var data := GameState.content.get_entry(&"creatures", &"reef_shark") as CreatureData
	var found: bool = false
	for counter: CreatureCounterData in data.counters:
		if counter.trigger == CreatureCounterData.Trigger.WEAPON_HIT:
			found = true
			assert_eq(counter.response, CreatureCounterData.Response.FLEE)
			assert_true(counter.item_ids.has(&"spear"))
			assert_gt(counter.duration_s, 0.0)
	assert_true(found)


func test_a_spear_in_the_tell_sends_it_away() -> void:
	var body := _bleeding_swimmer(Vector2i(16, 15), &"spear")
	var shark := rig.shark(Vector2i(20, 15), 4.0)
	assert_true(_until_tell(shark), "its fin rises")
	var health: float = body.meters.health
	assert_false(shark.struck(1.0, body), "a hit that does not kill")
	var brain := shark.brain as PatrolCircleStrike
	assert_eq(brain.flees, 1)
	assert_eq(shark.state_name(), &"LEAVE")
	assert_eq(shark.windup, 0.0, "the fin goes down")
	rig.run(10.0)
	assert_eq(body.meters.health, health, "no strike while it is away")


func test_a_knife_in_the_tell_only_turns_it_on_you() -> void:
	var body := _bleeding_swimmer(Vector2i(16, 15), &"knife")
	var shark := rig.shark(Vector2i(20, 15), 4.0)
	assert_true(_until_tell(shark))
	shark.struck(1.0, body)
	assert_eq((shark.brain as PatrolCircleStrike).flees, 0)
	assert_ne(shark.state_name(), &"LEAVE")


func test_a_spear_before_the_tell_does_not_send_it_away() -> void:
	var body := _bleeding_swimmer(Vector2i(16, 15), &"spear")
	var shark := rig.shark(Vector2i(20, 15), 8.0)
	rig.run(1.0)
	assert_eq(shark.windup, 0.0)
	shark.struck(1.0, body)
	assert_eq((shark.brain as PatrolCircleStrike).flees, 0)
