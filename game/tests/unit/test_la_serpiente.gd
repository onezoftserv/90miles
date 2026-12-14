extends GutTest
## la-serpiente (docs/BESTIARY.md "Sea snake"), with exactly 1 player, offline: the sea snake waits
## hidden in the coral of the far reefs (islands 4 and 5) like the moray; its bite is light but its
## venom drains 25 health over a minute and does not bleed; noni clears it, aloe does not; creeping
## past is let be.

var rig: CreatureRig
var data: CreatureData


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)
	data = GameState.content.get_entry(&"creatures", &"serpiente") as CreatureData


func after_each() -> void:
	NetManager.leave()


func _eat(body: PlayerBody, id: StringName) -> void:
	body.inventory.add(id, 1)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			assert_true(ItemUser.use(body, index, 0), "uses the %s" % id)
			return
	fail_test("no %s in the strip" % id)


func test_the_numbers_are_data() -> void:
	assert_not_null(data)
	assert_eq(data.behavior, CreatureData.Behavior.HIDDEN_AMBUSH)
	assert_eq(data.visibility, CreatureData.Visibility.HIDDEN)
	assert_gt(data.windup_s, 0.0, "a tell before the bite")
	assert_eq(data.contact_effects.size(), 1)
	var venom: EffectData = data.contact_effects[0]
	assert_eq(venom.status, DataEnums.Status.POISON)
	assert_almost_eq(venom.amount, -25.0, 0.001, "25 health")
	assert_almost_eq(venom.duration_s, 60.0, 0.001, "over a minute")
	var rule: CreatureSpawnRuleData = data.spawn_rules[0]
	assert_true(rule.chain_families.has(DataEnums.ChainFamily.REEF))
	assert_eq(rule.terrain, [DataEnums.Terrain.CORAL] as Array[DataEnums.Terrain], "in the coral")
	assert_eq(rule.island_indices, [4, 5] as Array[int], "the far reefs only")


func test_solo_its_bite_poisons_and_does_not_bleed() -> void:
	var snake := rig.creature(&"serpiente", Vector2i(10, 10))
	var body := rig.player(Vector2i(11, 10))
	var health: float = body.meters.health
	rig.run(data.windup_s + 0.2)
	assert_eq((snake.brain as HiddenAmbush).bites, 1)
	assert_almost_eq(body.meters.health, health - data.damage, 0.001, "a light bite")
	assert_true(body.meters.has_status(DataEnums.Status.POISON), "the venom")
	assert_false(body.meters.has_status(DataEnums.Status.BLEEDING), "venom, not a cut")
	assert_gt(body.meters.status_drain_per_s(DataEnums.Status.POISON), 0.0, "it drains health")


func test_solo_noni_clears_the_venom_and_aloe_does_not() -> void:
	rig.creature(&"serpiente", Vector2i(10, 10))
	var body := rig.player(Vector2i(11, 10))
	rig.run(data.windup_s + 0.2)
	assert_true(body.meters.has_status(DataEnums.Status.POISON))
	_eat(body, &"aloe")
	assert_true(body.meters.has_status(DataEnums.Status.POISON), "aloe won't do it")
	_eat(body, &"noni")
	assert_false(body.meters.has_status(DataEnums.Status.POISON), "noni clears it")


func test_the_moray_still_bleeds() -> void:
	rig.creature(&"morena", Vector2i(10, 10))
	var body := rig.player(Vector2i(11, 10))
	rig.run(1.0)
	assert_true(body.meters.has_status(DataEnums.Status.BLEEDING))
	assert_false(body.meters.has_status(DataEnums.Status.POISON))
