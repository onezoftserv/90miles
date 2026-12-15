extends GutTest
## los-gemelos (creatures-ai "Hazards in the shallows"), with exactly 1 player, offline: the shallows
## are swum (MovementModel), but the feet reach the bottom there, so a swimmer on a shallows cell
## wades onto a hazard (the urchins prick, the stingray stings) while a swimmer in deeper water passes
## over one. In the water a crouch is a dive, and a dive, or a swim with crouch still held once the
## dive ran out, is the stingray's shuffle; the urchins care for no shuffle. Every step here is a real
## one through the movement model, not a movement state set by hand.

const EAST: Vector2 = Vector2(1.0, 0.0)

var rig: CreatureRig


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)


func after_each() -> void:
	NetManager.leave()


# A body on the rig's own ground (beach, two columns of shallows, then deep water; a bare body's own
# terrain is a featureless beach), its pockets emptied.
func _body(cell: Vector2i) -> PlayerBody:
	var body := rig.player(cell)
	body.terrain = rig.terrain
	for index: int in body.inventory.slots.size():
		body.inventory.take_stack(index)
	return body


# Real steps of `body` for `seconds` (moving along `direction`, crouch held or not), the creatures
# stepped after each.
func _go(body: PlayerBody, direction: Vector2, crouch: bool, seconds: float) -> void:
	for i: int in roundi(seconds / CreatureRig.STEP_S):
		body.intent = MoveIntent.create(direction, false, crouch, false)
		body.advance(CreatureRig.STEP_S)
		rig.run(CreatureRig.STEP_S)


# Steps `body` along `direction` until it stands within `reach_px` of `at` (at most `max_s`).
func _until_near(body: PlayerBody, at: Vector2, direction: Vector2, crouch: bool, reach_px: float, max_s: float = 4.0) -> void:
	var left: float = max_s
	while left > 0.0 and body.global_position.distance_to(at) > reach_px:
		_go(body, direction, crouch, CreatureRig.STEP_S)
		left -= CreatureRig.STEP_S


func test_the_rig_has_shallows_by_the_beach_and_deep_water_past_them() -> void:
	assert_eq(rig.terrain.terrain_at(Vector2i(4, 10)), DataEnums.Terrain.BEACH)
	assert_eq(rig.terrain.terrain_at(Vector2i(6, 10)), DataEnums.Terrain.SHALLOWS)
	assert_eq(rig.terrain.terrain_at(Vector2i(7, 10)), DataEnums.Terrain.SHALLOWS)
	assert_eq(rig.terrain.terrain_at(Vector2i(12, 10)), DataEnums.Terrain.DEEP)


func test_a_swimmer_in_the_shallows_wades_onto_the_urchins() -> void:
	var field := rig.creature(&"erizos", Vector2i(7, 10))
	var body := _body(Vector2i(7, 10))
	var health: float = body.meters.health
	_go(body, Vector2.ZERO, false, 0.2)
	assert_eq(body.movement_state, MovementStep.Move.SWIM, "the movement model swims the shallows")
	assert_true(StaticHazard.wades(body, rig.world), "but the feet reach the bottom")
	assert_eq((field.brain as StaticHazard).pricks, 1, "pricked")
	assert_lt(body.meters.health, health)
	assert_true(body.meters.has_status(DataEnums.Status.BLEEDING), "the spines stay in")


func test_a_swimmer_in_deep_water_passes_over_a_hazard() -> void:
	var field := rig.creature(&"erizos", Vector2i(12, 10))
	var body := _body(Vector2i(12, 10))
	_go(body, Vector2.ZERO, false, 0.5)
	assert_eq(body.movement_state, MovementStep.Move.SWIM)
	assert_false(StaticHazard.wades(body, rig.world), "no bottom under deep water")
	assert_eq((field.brain as StaticHazard).pricks, 0, "swimming over it")


func test_a_plain_walk_into_the_shallows_is_stung_by_the_ray() -> void:
	var ray := rig.creature(&"raya", Vector2i(7, 10))
	var body := _body(Vector2i(4, 10))
	var health: float = body.meters.health
	_until_near(body, ray.position, EAST, false, 4.0)
	_go(body, Vector2.ZERO, false, 0.2)
	var brain := ray.brain as StaticHazard
	assert_eq(body.movement_state, MovementStep.Move.SWIM, "wading in")
	assert_eq(brain.pricks, 1, "the tail whips a plain step")
	assert_eq(brain.negated, 0)
	assert_lt(body.meters.health, health)
	assert_true(body.meters.has_status(DataEnums.Status.BLEEDING), "the tail cuts")


func test_crouch_held_through_the_shallows_shuffles_past_the_ray() -> void:
	var ray := rig.creature(&"raya", Vector2i(7, 10))
	var body := _body(Vector2i(4, 10))
	var health: float = body.meters.health
	_go(body, EAST, true, 0.2)
	assert_eq(body.movement_state, MovementStep.Move.CROUCH, "crouching on the beach")
	_until_near(body, ray.position, EAST, true, 4.0)
	assert_eq(body.movement_state, MovementStep.Move.DIVE, "in the water a crouch is a dive")
	_go(body, Vector2.ZERO, true, 0.5)
	var brain := ray.brain as StaticHazard
	assert_eq(brain.pricks, 0, "the shuffle scares it off")
	assert_eq(brain.negated, 1)
	assert_eq(body.meters.health, health)


func test_a_swim_with_crouch_still_held_after_the_dive_ran_out_still_shuffles() -> void:
	var ray := rig.creature(&"raya", Vector2i(7, 10))
	var body := _body(Vector2i(6, 10))
	_go(body, Vector2.ZERO, true, MovementModel.DIVE_MAX_S + 1.0)
	assert_eq(body.movement_state, MovementStep.Move.SWIM, "the dive ran out, crouch still held")
	assert_true(body.intent.crouch)
	assert_true(StaticHazard.keeps_low(body), "still keeping low")
	_until_near(body, ray.position, EAST, true, 4.0)
	_go(body, Vector2.ZERO, true, 0.3)
	var brain := ray.brain as StaticHazard
	assert_eq(brain.pricks, 0)
	assert_eq(brain.negated, 1)


func test_the_urchins_care_for_no_shuffle_a_diver_is_pricked() -> void:
	var field := rig.creature(&"erizos", Vector2i(7, 10))
	var body := _body(Vector2i(6, 10))
	_until_near(body, field.position, EAST, true, 4.0)
	_go(body, Vector2.ZERO, true, 0.2)
	assert_eq(body.movement_state, MovementStep.Move.DIVE)
	assert_eq((field.brain as StaticHazard).pricks, 1, "the spines reach a diver in the shallows")


func test_worn_sandals_still_keep_a_wader_safe() -> void:
	var data := GameState.content.get_entry(&"creatures", &"raya") as CreatureData
	var ray := rig.creature(&"raya", Vector2i(7, 10))
	var body := _body(Vector2i(4, 10))
	body.inventory.add(&"sandals", 1)
	var slot: int = -1
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == &"sandals":
			slot = index
	assert_true(Equipo.toggle(body.inventory, slot), "on the feet")
	assert_true(CreatureWorld.wears_negator(data, body))
	_until_near(body, ray.position, EAST, false, 4.0)
	_go(body, Vector2.ZERO, false, 0.3)
	var brain := ray.brain as StaticHazard
	assert_eq(body.movement_state, MovementStep.Move.SWIM)
	assert_eq(brain.pricks, 0, "the tail can't get through a tire")
	assert_eq(brain.negated, 1)
