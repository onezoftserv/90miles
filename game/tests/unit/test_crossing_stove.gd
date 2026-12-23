extends GutTest
## fogon-a-bordo (crossing "The fogón at sea"): CrossingStove's own rules, with exactly 1 rider,
## offline, past what test_fogon_a_bordo.gd plays: a malformed beach state seeds only its good parts,
## a cold stove is not doused twice, a cooked portion needs no fire, who may eat, what goes to
## clients and what they refuse from the wire, a rejoined eater, the lines' time and what lands.

const FOGON: StringName = &"raft_fogon"
const FISH: StringName = &"fish_raw"

var tuning: RaftBaseTuning
var table: CalderoTable


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = RaftBaseTuning.standard()
	table = CalderoTable.standard()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# A lone rider's raft fitted with the fogón (or not), its stove seeded with `state`, the rider at it.
func _at_sea(state: Dictionary = {}, fitted: bool = true) -> Crossing:
	var fittings: Array[StringName] = []
	if fitted:
		fittings.append(FOGON)
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [] as Array[RefCounted], fittings)
	crossing.stove.seed(crossing, state)
	var body := crossing.body_of(1)
	body.held_slot = ToolVerbs.NO_SLOT
	if crossing.stove.point != null:
		body.global_position = crossing.stove.point.global_position
	return crossing


# A lit stove with a pot of two fish.
func _two_fish() -> Dictionary:
	return {"lit": true, "burn_left_s": 30.0, "mounted": true, "ids": [FISH, FISH] as Array[StringName], "spoiled": false, "fresh": [50.0, 40.0] as Array[float]}


# A well-formed row of the play state's "stove".
func _row() -> Array:
	return [true, true, "fish_raw,fish_raw", false, "", 1, 3.0, 4.0, 1]


func test_seed_skips_a_burn_time_that_is_no_number() -> void:
	for burn: Variant in ["30", null, NAN, INF, -5.0]:
		var stove := _at_sea({"lit": true, "burn_left_s": burn}).stove
		assert_eq(stove.burn_left_s, 0.0, str(burn))
		assert_false(stove.lit, "%s: nothing left to burn, so it is cold" % str(burn))


func test_seed_holds_the_burn_time_to_a_full_load() -> void:
	var stove := _at_sea({"lit": true, "burn_left_s": tuning.stove_burn_s * 10.0}).stove
	assert_eq(stove.burn_left_s, tuning.stove_burn_s)
	assert_true(stove.lit)


func test_seed_takes_a_missing_flag_as_off() -> void:
	var stove := _at_sea({"lit": null, "burn_left_s": 30.0, "mounted": null, "ids": [FISH], "spoiled": true, "fresh": [5.0]}).stove
	assert_false(stove.lit)
	assert_false(stove.mounted)
	assert_eq(stove.ids.size(), 0, "no pot, no stew")
	assert_eq(stove.fresh.size(), 0)
	assert_false(stove.spoiled)


func test_seed_keeps_the_good_parts_of_a_stew() -> void:
	var many: Array = [FISH, 4, "fish_raw"]
	for index: int in table.max_ingredients:
		many.append(FISH)
	var stove := _at_sea({"mounted": true, "ids": many, "fresh": [7, "old", 2.5], "spoiled": null}).stove
	assert_true(stove.mounted)
	# The first max_ingredients entries, the number among them dropped.
	assert_eq(stove.ids.size(), table.max_ingredients - 1)
	for id: StringName in stove.ids:
		assert_eq(id, FISH)
	assert_eq(stove.fresh, [7.0, -1.0, 2.5] as Array[float], "a bad freshness is one that does not spoil")
	assert_false(stove.spoiled)


func test_an_empty_pot_is_not_spoiled() -> void:
	assert_false(_at_sea({"mounted": true, "ids": [], "spoiled": true}).stove.spoiled)
	assert_true(_at_sea({"mounted": true, "ids": [FISH], "spoiled": true}).stove.spoiled)


func test_a_seed_with_no_state_leaves_the_stove_as_it_was() -> void:
	var crossing := _at_sea(_two_fish())
	crossing.stove.seed(crossing, {})
	assert_true(crossing.stove.lit)
	assert_eq(crossing.stove.ids.size(), 2)


func test_without_the_fitting_nothing_is_seeded_sent_or_landed() -> void:
	var crossing := _at_sea(_two_fish(), false)
	var stove := crossing.stove
	assert_false(stove.lit)
	assert_false(stove.mounted)
	stove.read(_row(), crossing)
	assert_false(stove.lit, "a client with no stove takes no row")
	assert_eq(stove.portions, 0)
	assert_eq(stove.to_land(crossing), {})
	assert_eq(stove.line_for(crossing, 1, "es"), "")


func test_dousing_a_cold_stove_says_nothing() -> void:
	var crossing := _at_sea({"mounted": true, "ids": [FISH, FISH]})
	crossing.stove.douse(crossing)
	assert_eq(crossing.stove.doused_at_s, -1.0)
	assert_eq(crossing.stove.line_for(crossing, 1, "es"), "")


func test_the_doused_line_lasts_its_time() -> void:
	var crossing := _at_sea(_two_fish())
	crossing.stove.douse(crossing)
	assert_eq(crossing.stove.line_for(crossing, 1, "es"), CrossingText.pick(tuning.sea_doused, "es"))
	CrossingRig.run(crossing, tuning.sea_line_s + 0.2)
	assert_eq(crossing.stove.line_for(crossing, 1, "es"), "")


func test_the_eaten_line_is_the_eaters_alone_and_lasts_its_time() -> void:
	var crossing := _at_sea(_two_fish())
	assert_true(crossing.stove.eat(crossing, 1))
	assert_eq(crossing.stove.line_for(crossing, 1, "en"), CrossingText.pick(tuning.sea_eaten, "en"))
	assert_eq(crossing.stove.line_for(crossing, 2, "en"), "", "not another viewer")
	CrossingRig.run(crossing, tuning.sea_line_s + 0.2)
	assert_eq(crossing.stove.line_for(crossing, 1, "en"), "")


func test_portions_wait_in_the_pot_on_a_cold_stove_until_the_last() -> void:
	var crossing := _at_sea(_two_fish())
	var stove := crossing.stove
	assert_true(stove.eat(crossing, 1))
	var left: int = stove.portions
	assert_gt(left, 0, "two fish give more than one portion")
	stove.douse(crossing)
	for portion: int in left:
		assert_true(stove.has_portion(), "cold, and still to be eaten")
		assert_true(stove.eat(crossing, 1))
	assert_eq(stove.portions, 0)
	assert_eq(stove.dish, &"", "the pot is empty")
	assert_false(stove.has_portion())
	assert_false(stove.eat(crossing, 1), "nothing left")


# una-lata-un-caldero: the pot holds back the empty can until the can is cooked, at sea as ashore.
func test_the_can_leaves_its_tin_to_whoever_cooks_it_at_sea() -> void:
	var state := _two_fish()
	state["ids"] = [&"canned_food", FISH] as Array[StringName]
	var crossing := _at_sea(state)
	var bag: Inventory = crossing.body_of(1).inventory
	var had: int = bag.count_id(table.pot_item_id)
	assert_true(crossing.stove.eat(crossing, 1))
	assert_eq(bag.count_id(table.pot_item_id), had + 1)
	while crossing.stove.has_portion():
		assert_true(crossing.stove.eat(crossing, 1))
	assert_eq(bag.count_id(table.pot_item_id), had + 1, "one can, one tin")


func test_one_fish_is_no_stew() -> void:
	var crossing := _at_sea({"lit": true, "burn_left_s": 30.0, "mounted": true, "ids": [FISH]})
	assert_false(crossing.stove.has_portion())
	assert_false(crossing.stove.eat(crossing, 1))
	assert_eq(crossing.stove.ids, [FISH] as Array[StringName], "it stays in the pot")


func test_a_bad_mix_feeds_without_the_morale() -> void:
	var state := _two_fish()
	state["spoiled"] = true
	var crossing := _at_sea(state)
	var body := crossing.body_of(1)
	body.meters.set_value(DataEnums.Meter.MORALE, 50.0)
	assert_true(crossing.stove.eat(crossing, 1))
	assert_eq(crossing.stove.dish if crossing.stove.portions > 0 else table.bad_dish_id, table.bad_dish_id)
	assert_lte(body.meters.value(DataEnums.Meter.MORALE), 50.0, "no hot-meal lift")


func test_only_a_standing_free_living_rider_eats() -> void:
	var crossing := _at_sea(_two_fish())
	var stove := crossing.stove
	var body := crossing.body_of(1)
	assert_true(stove.can_eat(crossing, body))
	assert_false(stove.can_eat(crossing, null))
	assert_false(stove.can_eat(crossing, crossing), "not a player")
	body.captive = true
	assert_false(stove.can_eat(crossing, body), "captive")
	body.captive = false
	body.meters.downed = true
	assert_false(stove.can_eat(crossing, body), "downed")
	body.meters.downed = false
	body.meters.dead = true
	assert_false(stove.can_eat(crossing, body), "dead")
	body.meters.dead = false
	crossing.finished = true
	assert_false(stove.can_eat(crossing, body), "the crossing is over")
	assert_false(stove.eat(crossing, 9), "nor a peer with no body")


func test_a_client_holds_what_the_host_sent() -> void:
	var host := _at_sea(_two_fish())
	assert_true(host.stove.eat(host, 1))
	host.stove.douse(host)
	var client := _at_sea()
	client.stove.read(host.stove.to_array(), client)
	assert_eq(client.stove.to_array(), host.stove.to_array())
	assert_eq(client.stove.portions, host.stove.portions)
	assert_eq(client.stove.dish, host.stove.dish)
	assert_eq(client.stove.eater, 1)


func test_a_client_refuses_a_malformed_row() -> void:
	var crossing := _at_sea()
	var held: Array = crossing.stove.to_array()
	var wrong: Dictionary = {0: 1, 1: "true", 2: 3, 3: 0, 4: 5, 5: 1.0, 6: "3", 7: null, 8: 1.0}
	for index: int in wrong:
		var row := _row()
		row[index] = wrong[index]
		crossing.stove.read(row, crossing)
		assert_eq(crossing.stove.to_array(), held, "field %d of the wrong type" % index)
	for index: int in [6, 7]:
		for time: float in [NAN, INF]:
			var row := _row()
			row[index] = time
			crossing.stove.read(row, crossing)
			assert_eq(crossing.stove.to_array(), held, "field %d at %s" % [index, time])
	for long: Array in [[2, "a".repeat(513)], [4, "a".repeat(129)]]:
		var row := _row()
		row[long[0]] = long[1]
		crossing.stove.read(row, crossing)
		assert_eq(crossing.stove.to_array(), held, "field %d too long" % long[0])
	for data: Variant in [null, "stove", [], _row().slice(0, 8), _row() + [0]]:
		crossing.stove.read(data, crossing)
		assert_eq(crossing.stove.to_array(), held, str(data))


func test_a_client_bounds_what_a_well_formed_row_holds() -> void:
	var crossing := _at_sea()
	var row := _row()
	var parts := PackedStringArray()
	for index: int in table.max_ingredients + 3:
		parts.append(String(FISH))
	row[2] = ",".join(parts)
	row[5] = table.max_ingredients + 3
	row[8] = 9
	crossing.stove.read(row, crossing)
	assert_eq(crossing.stove.ids.size(), table.max_ingredients)
	assert_eq(crossing.stove.portions, table.max_ingredients)
	assert_eq(crossing.stove.eater, 0, "an eater who is not a rider")
	row[5] = -2
	crossing.stove.read(row, crossing)
	assert_eq(crossing.stove.portions, 0)


func test_the_last_eater_follows_a_rejoined_rider() -> void:
	var crossing := _at_sea(_two_fish())
	assert_true(crossing.stove.eat(crossing, 1))
	crossing.stove.rebind(5, 6)
	assert_eq(crossing.stove.eater, 1, "someone else's rejoin")
	crossing.stove.rebind(1, 6)
	assert_eq(crossing.stove.eater, 6)


func test_the_stove_lands_as_it_is() -> void:
	var crossing := _at_sea(_two_fish())
	var stove := crossing.stove
	var raw: Dictionary = stove.to_land(crossing)
	assert_eq(raw, {"lit": true, "burn_left_s": 30.0, "mounted": true, "ids": [FISH, FISH] as Array[StringName], "spoiled": false, "fresh": [50.0, 40.0] as Array[float], "dish": &"", "portions": 0})
	(raw["ids"] as Array).clear()
	(raw["fresh"] as Array).clear()
	assert_eq(stove.ids.size(), 2, "what lands is a copy")
	assert_eq(stove.fresh.size(), 2)
	assert_true(stove.eat(crossing, 1))
	var cooked: Dictionary = stove.to_land(crossing)
	assert_eq(cooked["portions"], stove.portions)
	assert_eq(cooked["dish"], stove.dish)
	assert_eq((cooked["ids"] as Array).size(), 0)
