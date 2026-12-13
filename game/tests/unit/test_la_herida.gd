extends GutTest
## la-herida (creatures-ai "A cut bleeds"), with exactly 1 player, offline: a landed hit with the
## broken bottle cuts a creature that lives; the cut bleeds 1 health a second for 10 s with no flash
## and no new turn on anyone, keeps the longer time when cut again, runs under a net and in its sleep,
## and kills like a blow; a knife leaves no cut, a killing blow none either, and an effect that is a
## player's does nothing to a creature; a boss bleeds too; the drip is drawn from the synced bit.

const BOTTLE: StringName = &"broken_bottle"
const KNIFE: StringName = &"knife"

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


# A moray beside `body` that is after them (so no blow is a sneak hit).
func _moray(body: PlayerBody) -> Creature:
	var moray := rig.creature(&"morena", Vector2i(4, 10))
	moray.brain.chase_target = body
	return moray


func _bleed(creature: Creature, seconds: float) -> void:
	var left: float = seconds
	while left > 0.0001:
		var step: float = minf(left, 0.5)
		creature.bleed(step)
		left -= step


func test_the_numbers_are_data() -> void:
	var bottle := _item(BOTTLE)
	assert_eq(bottle.hit_effects.size(), 1, "the bottle's one hit effect")
	var cut: EffectData = bottle.hit_effects[0]
	assert_eq(cut.kind, EffectData.Kind.APPLY_STATUS)
	assert_eq(cut.status, DataEnums.Status.BLEEDING)
	assert_almost_eq(cut.duration_s, 10.0, 0.0001, "10 s of bleeding")
	assert_almost_eq(float(tuning.creature_drain_per_s.get(DataEnums.Status.BLEEDING, 0.0)), 1.0, 0.0001, "1 health a second")
	# Every status a weapon gives on a hit bleeds a creature: none is left as data the fight ignores.
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := _item(id)
		if item == null or item.weapon_damage <= 0.0:
			continue
		for effect: EffectData in item.hit_effects:
			if effect != null and effect.kind == EffectData.Kind.APPLY_STATUS:
				assert_true(tuning.creature_drain_per_s.has(effect.status), "%s's hit status %d has a creature rate" % [id, effect.status])


func test_the_bottle_cuts_and_the_cut_bleeds() -> void:
	var body := rig.player(Vector2i(3, 10))
	var moray := _moray(body)
	_in_hand(body, BOTTLE)
	assert_eq(pelea.swing(body, _candidates(), 0.0), Pelea.Outcome.HIT)
	assert_almost_eq(moray.health_left, 12.0, 0.0001, "8 from the blow")
	assert_true(moray.bleeding, "it bleeds")
	assert_almost_eq(moray.bleed_left_s, 10.0, 0.0001)
	var flashes: int = moray.hit_serial
	moray.brain.chase_target = null
	_bleed(moray, 5.0)
	assert_almost_eq(moray.health_left, 7.0, 0.0001, "5 s later, 1 a second")
	assert_eq(moray.hit_serial, flashes, "a drip is no blow: no flash")
	assert_null(moray.brain.chase_target, "and it turns on nobody for it")
	_bleed(moray, 5.0)
	assert_almost_eq(moray.health_left, 2.0, 0.0001)
	assert_false(moray.bleeding, "10 s and it stops")
	_bleed(moray, 3.0)
	assert_almost_eq(moray.health_left, 2.0, 0.0001, "nothing after the cut's time")


func test_a_new_cut_keeps_the_longer_time() -> void:
	var body := rig.player(Vector2i(3, 10))
	var moray := _moray(body)
	moray.health_left = 100.0
	_in_hand(body, BOTTLE)
	assert_eq(pelea.swing(body, _candidates(), 0.0), Pelea.Outcome.HIT)
	_bleed(moray, 6.0)
	assert_almost_eq(moray.bleed_left_s, 4.0, 0.0001)
	assert_eq(pelea.swing(body, _candidates(), 10.0), Pelea.Outcome.HIT)
	assert_almost_eq(moray.bleed_left_s, 10.0, 0.0001, "10 s more, not 14")
	assert_almost_eq(moray.bleed_per_s, 1.0, 0.0001, "and 1 a second, not 2")
	moray.cut(3.0, 0.5)
	assert_almost_eq(moray.bleed_left_s, 10.0, 0.0001, "a shorter, weaker cut changes nothing")
	assert_almost_eq(moray.bleed_per_s, 1.0, 0.0001)


func test_bleeding_runs_under_a_net_and_in_its_sleep() -> void:
	var body := rig.player(Vector2i(3, 10))
	var moray := _moray(body)
	moray.cut(10.0, 1.0)
	moray.tangled_s = 5.0
	moray.advance(1.0)
	assert_almost_eq(moray.health_left, 19.0, 0.0001, "in a net")
	moray.tangled_s = 0.0
	moray.asleep = true
	moray.sleep_left_s = 30.0
	moray.advance(1.0)
	assert_almost_eq(moray.health_left, 18.0, 0.0001, "asleep")


func test_bleeding_kills_like_a_blow() -> void:
	var body := rig.player(Vector2i(3, 10))
	var moray := _moray(body)
	moray.cut(10.0, 1.0)
	moray.health_left = 3.0
	assert_false(moray.bleed(2.0), "not yet")
	assert_true(moray.bleed(1.5), "it dies of it")
	assert_true(moray.slain)
	assert_true(moray.is_queued_for_deletion())
	assert_eq(rig.world.record.kill_count(&"morena"), 1, "counted as a kill")
	assert_false(moray.bleeding, "the dead do not drip")
	assert_false(moray.bleed(5.0), "nor die twice")
	assert_eq(rig.world.record.kill_count(&"morena"), 1)


func test_a_knife_and_a_killing_blow_leave_no_cut() -> void:
	var body := rig.player(Vector2i(3, 10))
	var moray := _moray(body)
	_in_hand(body, KNIFE)
	assert_eq(pelea.swing(body, _candidates(), 0.0), Pelea.Outcome.HIT)
	assert_almost_eq(moray.health_left, 10.0, 0.0001)
	assert_false(moray.bleeding, "a knife leaves no cut")
	var crab := rig.creature(&"land_crab", Vector2i(3, 11))
	crab.brain.chase_target = body
	moray.health_left = 0.0
	moray.slain = true
	body.held_slot = _in_hand(body, BOTTLE)
	assert_eq(pelea.swing(body, [crab] as Array[Node], 10.0), Pelea.Outcome.KILLED, "8 kills a crab of 6")
	assert_almost_eq(crab.bleed_left_s, 0.0, 0.0001, "a killing blow leaves no cut")


func test_an_effect_that_is_a_players_does_nothing_to_a_creature() -> void:
	var body := rig.player(Vector2i(3, 10))
	var moray := _moray(body)
	var weapon := _item(BOTTLE).duplicate() as ItemData
	var meter := EffectData.new()
	meter.kind = EffectData.Kind.METER_ADD
	var burn := EffectData.new()
	burn.kind = EffectData.Kind.APPLY_STATUS
	burn.status = DataEnums.Status.SUNBURN
	burn.duration_s = 10.0
	weapon.hit_effects = [meter, burn] as Array[EffectData]
	pelea.wound(weapon, moray)
	assert_false(moray.bleeding, "a meter and a burn are a player's")
	assert_almost_eq(moray.health_left, 20.0, 0.0001)


func test_a_boss_bleeds() -> void:
	var tiger := rig.creature(&"el_tigre", Vector2i(6, 10))
	tiger.cut(10.0, 1.0)
	_bleed(tiger, 4.0)
	assert_almost_eq(tiger.health_left, 296.0, 0.0001, "its bar goes down with it")


func test_the_drip_is_drawn_from_the_synced_bit() -> void:
	var body := rig.player(Vector2i(3, 10))
	var moray := _moray(body)
	var drops := moray.get_node_or_null(NodePath(BleedDrops.NODE_NAME)) as BleedDrops
	assert_not_null(drops, "every creature has its drops")
	if drops == null:
		return
	drops._process(0.1)
	assert_false(drops.dripping(), "nothing while it does not bleed")
	moray.bleeding = true
	drops._process(0.1)
	assert_true(drops.dripping(), "a client's synced bit is enough")
	moray.bleeding = false
	drops._process(0.1)
	assert_false(drops.dripping())
