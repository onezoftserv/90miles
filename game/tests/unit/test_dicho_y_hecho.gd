extends GutTest
## dicho-y-hecho: what notes, tips and people tell the player to do works when it is done, with exactly
## 1 player, offline. Each test does what a line says on the real creature, item or island data, so a
## rule that changes later leaves its line behind only with a red test.

const SOUTH: Vector2 = Vector2(0.0, 1.0)

var rig: CreatureRig


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)


func after_each() -> void:
	NetManager.leave()


# A body on the rig's own ground, its pockets emptied.
func _body(cell: Vector2i) -> PlayerBody:
	var body := rig.player(cell)
	body.terrain = rig.terrain
	for index: int in body.inventory.slots.size():
		body.inventory.take_stack(index)
	return body


# Real steps of `body` for `seconds`, the creatures stepped after each.
func _go(body: PlayerBody, direction: Vector2, crouch: bool, seconds: float) -> void:
	for i: int in roundi(seconds / CreatureRig.STEP_S):
		body.intent = MoveIntent.create(direction, false, crouch, false)
		body.advance(CreatureRig.STEP_S)
		rig.run(CreatureRig.STEP_S)


# "Pasa agachao": the hole is in the shallows, where a crouch is a dive and, out of breath, a swim with
# crouch still held.
func test_the_moray_lets_a_crouch_in_the_water_by() -> void:
	var eel := rig.creature(&"morena", Vector2i(7, 10))
	var body := _body(Vector2i(6, 8))
	_go(body, SOUTH, true, 0.6)
	assert_eq(body.movement_state, MovementStep.Move.DIVE, "a crouch in the shallows dives")
	_go(body, Vector2.ZERO, true, MovementModel.DIVE_MAX_S + 1.0)
	assert_eq(body.movement_state, MovementStep.Move.SWIM, "out of breath, crouch still held")
	assert_eq(eel.brain.state_name(), &"HIDDEN")
	assert_eq((eel.brain as HiddenAmbush).bites, 0)
	_go(body, Vector2.ZERO, false, 2.0)
	assert_eq((eel.brain as HiddenAmbush).bites, 1, "upright beside the hole, it bites")


# The crocodile's "o agachao", on the bank and in its channel.
func test_the_crocodile_lets_a_crouch_in_the_water_by() -> void:
	var croc := rig.creature(&"cocodrilo", Vector2i(7, 10))
	rig.world.phase = DataEnums.DayPhase.NIGHT
	var body := _body(Vector2i(6, 8))
	_go(body, SOUTH, true, 0.6)
	_go(body, Vector2.ZERO, true, 1.0)
	assert_eq(croc.brain.state_name(), &"HIDDEN")
	_go(body, Vector2.ZERO, false, 0.5)
	assert_ne(croc.brain.state_name(), &"HIDDEN", "upright beside it at night, it rises")


# "Agachao y arrastrando los pies no te pica, pero de ahí no hay quien la mueva."
func test_the_ray_stays_where_it_was() -> void:
	var ray := rig.creature(&"raya", Vector2i(7, 10))
	var at: Vector2 = ray.position
	var body := _body(Vector2i(7, 10))
	_go(body, Vector2.ZERO, true, 1.0)
	assert_eq((ray.brain as StaticHazard).pricks, 0, "shuffled past")
	assert_eq(ray.position, at, "it has not moved")
	_go(body, SOUTH, true, 1.0)
	_go(body, Vector2.UP, false, 1.0)
	assert_eq((ray.brain as StaticHazard).pricks, 1, "back the same way, upright")


# "Da vueltas... Cuando levanta la aleta, ya viene": the circle never tightens, the fin says when.
func test_the_sharks_fin_rises_before_it_strikes() -> void:
	var shark := rig.shark(Vector2i(16, 10), 6.0)
	var body := _body(Vector2i(12, 10))
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	var brain := shark.brain
	var gaps: PackedFloat32Array = []
	var fin_up_first: bool = false
	for i: int in 200:
		body.meters.health = body.meters.health_max
		rig.run(CreatureRig.STEP_S)
		if brain.state_name() == &"CIRCLE":
			gaps.append(shark.position.distance_to(body.global_position) / CreatureNav.TILE)
			fin_up_first = shark.windup > 0.0
		elif not gaps.is_empty():
			break
	assert_gt(gaps.size(), 20, "it circled")
	if gaps.size() <= 20:
		return
	assert_almost_eq(gaps[gaps.size() - 1], gaps[gaps.size() / 2], 0.6, "no closer at the end")
	assert_true(fin_up_first, "the fin was up when it left the circle")


# "El cangrejo o el pescao que se le tire al lao": what the note names is all the crocodile takes.
func test_the_crocodiles_note_names_what_it_eats() -> void:
	var data := GameState.content.get_entry(&"creatures", &"cocodrilo") as CreatureData
	var counter := CreatureBrain.counter_for(data, CreatureCounterData.Trigger.ITEM_DROPPED)
	assert_not_null(counter)
	if counter == null:
		return
	assert_false(counter.item_ids.is_empty())
	for id: StringName in counter.item_ids:
		assert_true(String(id).begins_with("crab") or String(id).begins_with("fish"), "%s: the note says crab or fish" % id)


# "Si te llevas los de hoy, mañana hay más": they come back at night, and taking one costs nothing.
func test_the_crab_mounds_fill_again() -> void:
	var mounds := GameState.content.get_entry(&"pois", &"cangrejal") as PoiData
	assert_eq(mounds.loot.size(), 1)
	for row: SpawnEntryData in mounds.loot:
		assert_eq(row.respawn, DataEnums.RespawnTrigger.NIGHT)
		var crab := GameState.content.get_entry(&"items", row.ref_id) as ItemData
		assert_true(crab.pickup_effects.is_empty(), "no bite")


# "Flojo: si caes, nadas poco": what a fall leaves still swims, and sharks have noticed.
func test_worn_out_a_fall_still_swims_a_little() -> void:
	var tuning := CrossingTuning.standard()
	var left: float = tuning.launch_tired_below - 1.0 - tuning.fall_in_energy
	assert_gt(left, 0.0, "it swims")
	assert_lt(left, tuning.shark_energy_threshold, "and it is prey")
	assert_gte(tuning.launch_tired_below - tuning.fall_in_energy, tuning.shark_energy_threshold, "from the threshold up it is not")


# Ramón's errand in the libreta names no reef: on the mangrove cay the traps lie by the roots.
func test_ramons_errand_fits_both_his_cays() -> void:
	var ramon := GameState.content.get_entry(&"npcs", &"ramon") as NpcData
	var found: int = 0
	for quest: QuestData in ramon.quests:
		if quest.id != &"ramon_las_nasas":
			continue
		found += 1
		var texts: PackedStringArray = [quest.description_es, quest.description_en]
		for step: QuestStepData in quest.steps:
			texts.append_array([step.description_es, step.description_en])
		for text: String in texts:
			assert_false(text.contains("arrecife") or text.contains("reef"), text)
	assert_eq(found, 1)


# Convertible pesos: whoever trades takes them, and gives more for one than for most things.
func test_convertible_pesos_are_worth_keeping() -> void:
	var coin := GameState.content.get_entry(&"items", &"cuc_coin") as ItemData
	assert_gt(coin.trade_value, 0)
