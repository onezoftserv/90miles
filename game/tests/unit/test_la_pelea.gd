extends GutTest
## la-pelea (creatures-ai "Struck", player-movement "The attack button"), with exactly 1 player,
## offline: the attack button swings what is in hand at the nearest creature that can be struck;
## a sneak hit does more, a landed hit wears the weapon, a struck creature turns on its attacker
## and calls its kind, and one with no health left dies, drops its loot and is counted.

const KNIFE: StringName = &"knife"
const SPEAR: StringName = &"spear"
const MACHETE: StringName = &"machete"

var rig: CreatureRig
var pelea: Pelea
var tuning: PeleaTuning = PeleaTuning.standard()


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)
	pelea = Pelea.new()


func after_each() -> void:
	NetManager.leave()


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


func _in_hand(body: PlayerBody, id: StringName) -> int:
	body.inventory.add(id, 1)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
			return index
	return -1


func _candidates() -> Array[Node]:
	var found: Array[Node] = []
	for node: Node2D in rig.creatures:
		if is_instance_valid(node):
			found.append(node)
	return found


func test_the_numbers_are_data() -> void:
	assert_not_null(tuning)
	assert_gt(tuning.fist_damage, 0.0)
	assert_lt(tuning.period_for(ItemData.WeaponClass.BLADE), tuning.period_for(ItemData.WeaponClass.SPEAR), "a blade is quicker than a spear")
	assert_gt(tuning.sneak_mult, 1.0)
	assert_gt(tuning.quick_blade_sneak_mult, tuning.sneak_mult)
	for id: StringName in tuning.quick_blade_ids:
		assert_true(GameState.content.has_entry(&"items", id), String(id))
	var crab := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	assert_gt(crab.health, 0, "a crab can be struck")
	assert_true(crab.loot.has(&"crab_raw"), "and it is food")


func test_a_bare_hand_reaches_one_tile_and_a_spear_two() -> void:
	var body := rig.player(Vector2i(2, 10))
	var crab := rig.creature(&"land_crab", Vector2i(4, 10))
	assert_null(pelea.target_for(body, null, _candidates()), "two tiles is out of a hand's reach")
	assert_eq(pelea.target_for(body, _item(SPEAR), _candidates()), crab, "a spear reaches it")
	crab.position = CreatureRig.center(Vector2i(3, 10))
	assert_eq(pelea.target_for(body, null, _candidates()), crab, "next to you a hand reaches")


func test_the_nearest_is_struck() -> void:
	var body := rig.player(Vector2i(3, 10))
	rig.creature(&"land_crab", Vector2i(3, 12))
	var near := rig.creature(&"land_crab", Vector2i(4, 10))
	assert_eq(pelea.target_for(body, _item(SPEAR), _candidates()), near)


func test_people_and_dogs_are_never_struck() -> void:
	var body := rig.player(Vector2i(3, 10))
	rig.creature(&"shore_soldier", Vector2i(4, 10))
	rig.creature(&"stray_dog", Vector2i(3, 11))
	assert_null(pelea.target_for(body, _item(MACHETE), _candidates()), "no soldier, no dog")


func test_a_sneak_hit_does_more_and_a_short_blade_most() -> void:
	var body := rig.player(Vector2i(3, 10))
	var crab := rig.creature(&"land_crab", Vector2i(4, 10))
	assert_true(Pelea.is_unaware(crab), "a crab after nobody has not seen you")
	var machete := _item(MACHETE)
	var knife := _item(KNIFE)
	assert_almost_eq(pelea.damage_for(body, machete, crab), machete.weapon_damage * tuning.sneak_mult, 0.001)
	assert_almost_eq(pelea.damage_for(body, knife, crab), knife.weapon_damage * tuning.quick_blade_sneak_mult, 0.001)
	crab.brain.chase_target = body
	assert_false(Pelea.is_unaware(crab))
	assert_almost_eq(pelea.damage_for(body, machete, crab), machete.weapon_damage, 0.001, "face to face, the plain damage")
	assert_almost_eq(pelea.damage_for(body, null, crab), tuning.fist_damage, 0.001)


func test_the_ex_militar_hits_harder() -> void:
	var body := rig.player(Vector2i(3, 10))
	var crab := rig.creature(&"land_crab", Vector2i(4, 10))
	crab.brain.chase_target = body
	var plain: float = pelea.damage_for(body, _item(MACHETE), crab)
	body.background_id = &"ex_militar"
	assert_gt(pelea.damage_for(body, _item(MACHETE), crab), plain)
	assert_almost_eq(Pelea.melee_factor(body), 1.5, 0.001)


func test_a_swing_waits_for_the_last_one() -> void:
	var body := rig.player(Vector2i(3, 10))
	rig.creature(&"reef_shark", Vector2i(12, 10))
	_in_hand(body, SPEAR)
	assert_eq(pelea.swing(body, _candidates(), 10.0), Pelea.Outcome.MISSED, "nothing in reach: the air")
	assert_eq(pelea.swing(body, _candidates(), 10.3), Pelea.Outcome.REFUSED, "too soon")
	assert_eq(pelea.swing(body, _candidates(), 10.0 + tuning.period_for(ItemData.WeaponClass.SPEAR)), Pelea.Outcome.MISSED)


func test_a_swing_costs_energy_and_only_a_hit_wears_the_weapon() -> void:
	var body := rig.player(Vector2i(3, 10))
	var slot: int = _in_hand(body, MACHETE)
	var uses: int = body.inventory.slots[slot].uses_left
	var energy: float = body.meters.energy
	pelea.swing(body, _candidates(), 0.0)
	assert_lt(body.meters.energy, energy, "a swing costs energy")
	assert_eq(body.inventory.slots[slot].uses_left, uses, "a miss wears nothing")
	var shark := rig.creature(&"reef_shark", Vector2i(4, 10))
	shark.brain.chase_target = body
	assert_eq(pelea.swing(body, _candidates(), 5.0), Pelea.Outcome.HIT)
	assert_eq(body.inventory.slots[slot].uses_left, uses - tuning.wear_per_hit, "a hit wears it")
	assert_almost_eq(shark.health_left, float(shark.data.health) - _item(MACHETE).weapon_damage, 0.001)
	assert_eq(shark.hit_serial, 1, "every peer flashes it")


func test_a_struck_crab_turns_on_you_and_calls_its_kind() -> void:
	var body := rig.player(Vector2i(3, 10))
	var crab := rig.creature(&"land_crab", Vector2i(4, 10))
	var mate := rig.creature(&"land_crab", Vector2i(4, 12))
	crab.health_left = 100.0
	assert_eq(pelea.swing(body, _candidates(), 0.0), Pelea.Outcome.HIT)
	assert_eq(crab.brain.chase_target, body, "it turns on whoever hit it")
	assert_eq(mate.brain.chase_target, body, "and a crab nearby joins")


func test_a_sleeping_creature_wakes_when_struck() -> void:
	var body := rig.player(Vector2i(3, 10))
	var shark := rig.creature(&"reef_shark", Vector2i(4, 10))
	shark.sleep_for(30.0)
	pelea.swing(body, _candidates(), 0.0)
	assert_false(shark.asleep)
	assert_almost_eq(shark.health_left, float(shark.data.health) - tuning.fist_damage * tuning.sneak_mult, 0.001, "asleep, a sneak hit")


func test_a_struck_gull_flies_off() -> void:
	var body := rig.player(Vector2i(3, 10))
	var gull := rig.creature(&"seagull", Vector2i(4, 10))
	gull.health_left = 100.0
	pelea.swing(body, _candidates(), 0.0)
	assert_eq(gull.brain.state_name(), &"FLEE")


func test_a_kill_is_counted_and_the_creature_goes() -> void:
	var body := rig.player(Vector2i(3, 10))
	var crab := rig.creature(&"land_crab", Vector2i(4, 10))
	_in_hand(body, MACHETE)
	assert_eq(pelea.swing(body, _candidates(), 0.0), Pelea.Outcome.KILLED, "a sneak machete kills a crab")
	assert_true(crab.slain)
	assert_true(crab.is_queued_for_deletion())
	assert_eq(rig.world.record.kill_count(&"land_crab"), 1)
	assert_false(Pelea.can_strike(crab), "a dead crab is not struck twice")
	assert_false(crab.struck(10.0, body), "nor killed twice")
	assert_eq(rig.world.record.kill_count(&"land_crab"), 1)
