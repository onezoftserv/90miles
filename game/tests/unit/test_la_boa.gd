extends GutTest
## la-boa (docs/BESTIARY.md "Boa"), with exactly 1 player, offline unless said: the majá hides in the
## old garden's scrub on the lighthouse cay, grabs whoever walks upright into reach and squeezes 10
## health a second for up to 5 s, the player pinned; mashing interact rolls a 50% escape each second
## before the squeeze (solo too); two blows from someone else free them; then it sinks like the moray.
## The moray is unchanged.

var rig: CreatureRig
var data: CreatureData


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)
	data = GameState.content.get_entry(&"creatures", &"boa") as CreatureData


func after_each() -> void:
	NetManager.leave()


func _grabbed(body: PlayerBody) -> Creature:
	var boa := rig.creature(&"boa", Vector2i(3, 10))
	rig.run(data.windup_s + 0.25)
	assert_eq((boa.brain as HiddenAmbush).held(), body, "it grabbed them")
	return boa


func _mash(body: PlayerBody, seconds: float) -> void:
	var left: float = seconds
	var down: bool = false
	while left > 0.0001:
		down = not down
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, down)
		rig.run(0.1)
		left -= 0.1
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, false)


func test_the_numbers_are_data() -> void:
	assert_not_null(data)
	assert_eq(data.behavior, CreatureData.Behavior.HIDDEN_AMBUSH)
	assert_not_null(data.grab)
	assert_almost_eq(data.grab.damage_per_s, 10.0, 0.001)
	assert_almost_eq(data.grab.max_duration_s, 5.0, 0.001)
	assert_eq(data.grab.release_hits, 2)
	assert_almost_eq(data.grab.solo_escape_chance_per_s, 0.5, 0.001)
	var rule: CreatureSpawnRuleData = data.spawn_rules[0]
	assert_eq(rule.chain_ids, [&"lighthouse_caridad"] as Array[StringName], "the lighthouse cay")
	assert_eq(rule.poi_ids, [&"old_garden"] as Array[StringName], "by the old garden")


func test_solo_held_without_mashing_it_squeezes_five_seconds_then_lets_go() -> void:
	var body := rig.player(Vector2i(4, 10))
	var health: float = body.meters.health
	var boa := _grabbed(body)
	var brain := boa.brain as HiddenAmbush
	assert_true(body.pinned, "pinned where they stand")
	assert_eq(brain.state_name(), &"HOLD")
	assert_false(body.meters.has_status(DataEnums.Status.BLEEDING), "a squeeze, not a cut")
	rig.run(5.2)
	assert_almost_eq(body.meters.health, health - 50.0, 0.01, "10 a second for 5 s")
	assert_false(body.pinned, "let go")
	assert_eq(brain.state_name(), &"SINK")


func test_solo_mashing_rolls_the_escape_before_the_squeeze() -> void:
	var body := rig.player(Vector2i(4, 10))
	var health: float = body.meters.health
	var boa := _grabbed(body)
	var brain := boa.brain as HiddenAmbush
	var rolls: Array[float] = [0.9, 0.2]
	brain.roll = func() -> float: return rolls.pop_front() if not rolls.is_empty() else 0.9
	_mash(body, 1.0)
	assert_almost_eq(body.meters.health, health - 10.0, 0.01, "the first roll failed: one squeeze")
	assert_true(body.pinned)
	_mash(body, 1.0)
	assert_false(body.pinned, "the second roll freed them before the squeeze")
	assert_almost_eq(body.meters.health, health - 10.0, 0.01)
	assert_eq(brain.mashed_free, 1)


func test_solo_without_a_press_the_roll_never_frees() -> void:
	var body := rig.player(Vector2i(4, 10))
	var boa := _grabbed(body)
	var brain := boa.brain as HiddenAmbush
	brain.roll = func() -> float: return 0.0
	rig.run(2.0)
	assert_true(body.pinned, "holding still is no escape")
	assert_eq(brain.mashed_free, 0)


func test_two_blows_from_a_partner_free_them() -> void:
	var body := rig.player(Vector2i(4, 10))
	var boa := _grabbed(body)
	var partner := rig.player(Vector2i(2, 10))
	assert_false(boa.struck(5.0, partner), "the first blow")
	assert_true(body.pinned)
	boa.struck(5.0, partner)
	assert_false(body.pinned, "the second frees them")
	assert_eq((boa.brain as HiddenAmbush).struck_free, 1)


func test_creeping_past_is_let_be() -> void:
	var boa := rig.creature(&"boa", Vector2i(3, 10))
	var body := rig.player(Vector2i(4, 10))
	body.movement_state = MovementStep.Move.CROUCH
	rig.run(2.0)
	assert_eq((boa.brain as HiddenAmbush).bites, 0)
	assert_false(body.pinned)


func test_the_moray_never_holds() -> void:
	var eel := rig.creature(&"morena", Vector2i(10, 10))
	var body := rig.player(Vector2i(11, 10))
	rig.run(1.0)
	assert_null((eel.brain as HiddenAmbush).held())
	assert_false(body.pinned)
