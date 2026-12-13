extends GutTest
## enredado (crafting-inventory "The net in hand"; creatures-ai "Tangled"), with exactly 1 player,
## offline, on a reef with no bench: with the net in hand a lone player casts it in the shallows by
## a timed hold and brings up fish; thrown over crabs, it holds the pack still for the tuning's
## seconds, tears, and is a tangled net until the player untangles it.

const T := DataEnums.Terrain
const NET: StringName = &"net"
const TANGLED: StringName = &"net_tangled"

var settings_path: String = UserTmp.path("test_enredado_settings.cfg")
var tuning: FoodTuning = FoodTuning.standard()
var reef: FoodReef


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()


func after_each() -> void:
	HandWork.roll = Callable()
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _net_item() -> ItemData:
	return GameState.content.get_entry(&"items", NET) as ItemData


func _crab(at: Vector2) -> Creature:
	var data := GameState.content.get_entry(&"creatures", &"raid_crab") as CreatureData
	var crab := reef.session.spawn_creature(data, at)
	crab.set_physics_process(false)
	return crab


func test_the_numbers_are_data() -> void:
	assert_almost_eq(tuning.tangle_s, 8.0, 0.001, "about 8 s, as the study asks")
	assert_gt(tuning.cast_hold_s, 0.0)
	assert_true(GameState.content.has_entry(&"items", tuning.tangled_id))
	assert_true(GameState.content.has_entry(&"items", tuning.untangled_id))
	assert_true(GameState.content.has_entry(&"items", tuning.cast_item_id))
	assert_lte(tuning.cast_weights.size() - 1, _net_item().catch_per_use)
	var tangled := GameState.content.get_entry(&"items", tuning.tangled_id) as ItemData
	assert_eq(tangled.durability, _net_item().durability, "the same net, so its uses carry over")
	assert_false(tangled.capabilities.has(DataEnums.Capability.NET_FISH), "tangled, it does not fish")


func test_one_player_casts_in_the_shallows_by_a_timed_hold() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var work: HandWork = body.crafter.hand_work
	var slot: int = reef.in_hand(NET)
	reef.stand_on(reef.built().landing_cells()[0])
	# el-lazo (2026-12-13): on the sand the net is set for the night as a trap; it is cast only in the
	# shallows. It was "on dry sand the net does nothing".
	assert_eq(work.verb_for(body), HandWork.Verb.SET, "on dry sand the net is set as a trap, not cast")
	var shallows: Vector2i = reef.cell_of([T.SHALLOWS])
	assert_gte(shallows.x, 0)
	reef.stand_on(shallows)
	assert_eq(work.verb_for(body), HandWork.Verb.CAST)
	assert_eq(reef.pick(), work, "nothing else there: the cast is what a press reaches")
	assert_eq(work.prompt_id_for(body), &"net_cast")
	# Re-pinned 2026-12-11 (la-practica): the reef's player is the install's default Pescador, whose
	# Pesca 1 shortens the cast by the practice tuning's share (5 s / 1.08); it was the bare 5 s.
	var hold_s: float = tuning.cast_hold_s / PracticaTuning.standard().factor(DataEnums.Skill.FISHING, 1)
	assert_eq(Practica.of(body).level(DataEnums.Skill.FISHING), 1)
	assert_almost_eq(work.hold_time_for(body), hold_s, 0.001)
	HandWork.roll = func() -> float: return 0.99
	var energy: float = body.meters.energy
	reef.hold(hold_s - 0.3)
	assert_eq(body.inventory.count_id(tuning.cast_item_id), 0, "a hold cut short brings nothing")
	reef.let_go()
	reef.hold(hold_s + 0.2)
	reef.let_go()
	assert_eq(body.inventory.count_id(tuning.cast_item_id), tuning.cast_weights.size() - 1, "the best of the dice")
	assert_eq(body.inventory.slots[slot].uses_left, _net_item().durability - 1, "one use a cast")
	assert_lt(body.meters.energy, energy, "a cast costs energy")
	# The worst of the dice: an empty net, and the use is spent all the same.
	HandWork.roll = func() -> float: return 0.0
	var before: int = body.inventory.count_id(tuning.cast_item_id)
	reef.hold(hold_s + 0.2)
	reef.let_go()
	assert_eq(body.inventory.count_id(tuning.cast_item_id), before)
	assert_eq(body.inventory.slots[slot].uses_left, _net_item().durability - 2)
	# With another item in hand the water offers nothing.
	body.held_slot = -1
	assert_eq(work.verb_for(body), HandWork.Verb.NONE)


func test_thrown_over_a_pack_it_tangles_them_and_must_be_untangled() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var work: HandWork = body.crafter.hand_work
	var slot: int = reef.in_hand(NET)
	reef.stand_on(reef.built().landing_cells()[0])
	var here: Vector2 = body.position
	var near := _crab(here + Vector2(2.0 * 16.0, 0))
	var beside := _crab(here + Vector2(3.0 * 16.0, 8.0))
	var far := _crab(here + Vector2(12.0 * 16.0, 0))
	reef.let_go()
	assert_eq(work.verb_for(body), HandWork.Verb.THROW, "crabs in range: the net is thrown")
	assert_eq(work.nearest_thief(body), near)
	assert_eq(reef.pick(), work, "the throw goes before anything else in reach")
	reef.hold(tuning.throw_hold_s + 0.2)
	reef.let_go()
	assert_almost_eq(near.tangled_s, tuning.tangle_s, 0.001)
	assert_almost_eq(beside.tangled_s, tuning.tangle_s, 0.001, "the one beside it too")
	assert_eq(far.tangled_s, 0.0, "not the one across the beach")
	assert_true(near.tangled, "every peer is told")
	var held := body.inventory.slots[slot]
	assert_eq(held.item_id, TANGLED)
	assert_eq(held.uses_left, _net_item().durability - tuning.throw_wear, "the throw tears it")
	# Tangled crabs do not move, and come out of it when the time is up.
	var spot: Vector2 = near.position
	for i: int in roundi((tuning.tangle_s - 0.5) / 0.1):
		near.advance(0.1)
	assert_eq(near.position, spot)
	assert_gt(near.tangled_s, 0.0)
	for i: int in 10:
		near.advance(0.1)
	assert_eq(near.tangled_s, 0.0)
	assert_false(near.tangled)
	# Untangling: no throw and no cast until it is done.
	near.queue_free()
	beside.queue_free()
	far.queue_free()
	await wait_process_frames(2)
	reef.let_go()
	assert_eq(work.verb_for(body), HandWork.Verb.UNTANGLE)
	assert_false(body.crafter.ground_point.usable_by(body), "the net in hand has the button")
	reef.hold(tuning.untangle_hold_s - 1.0)
	assert_eq(held.item_id, TANGLED)
	reef.let_go()
	reef.hold(tuning.untangle_hold_s + 0.2)
	reef.let_go()
	assert_eq(held.item_id, NET)
	assert_eq(held.uses_left, _net_item().durability - tuning.throw_wear, "untangling mends nothing")
	assert_eq(work.verb_for(body), HandWork.Verb.SET, "a net again: on dry sand it is set as a trap (el-lazo)")


func test_a_net_torn_through_is_gone() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var slot: int = reef.in_hand(NET)
	body.inventory.slots[slot].uses_left = tuning.throw_wear
	reef.stand_on(reef.built().landing_cells()[0])
	var crab := _crab(body.position + Vector2(24.0, 0))
	reef.let_go()
	reef.hold(tuning.throw_hold_s + 0.2)
	reef.let_go()
	assert_gt(crab.tangled_s, 0.0, "the last throw still lands")
	assert_true(body.inventory.slots[slot].is_empty(), "and the net is no more")
	crab.queue_free()
