extends GutTest
## el-chino: the pure rules of the third companion. His stealth (a PATROL_SPOT_TIME the spot
## meter's Stealth seam reads), his fear of a lit fire at night (his aura, his badge, the state
## contract's `afraid`), the companion lot with two companions in it (1 to 3 a run, seeded), where
## he stands (island 2, in the scrub), and his narration at the end of *Todos*.

const CHINO: StringName = &"el_chino"
const TILE: float = 16.0

var npc: NpcData
var block: CompanionData


func before_each() -> void:
	npc = GameState.content.get_entry(&"npcs", CHINO) as NpcData
	block = npc.companion


func test_he_is_content() -> void:
	assert_not_null(npc, "el_chino.tres loads")
	assert_eq(npc.category, NpcData.Category.COMPANION)
	assert_eq(npc.age, 34)
	var rule: NpcSpawnRuleData = npc.spawn_rules[0]
	assert_eq([rule.min_island, rule.max_island], [2, 2], "the coast cay, island 2")
	assert_eq(rule.stand_terrains, [DataEnums.Terrain.SCRUB] as Array[DataEnums.Terrain], "hiding in the scrub")
	assert_eq(CompanionVitals.stat_add(block, ModifierData.Stat.PATROL_SPOT_TIME), 1.5)
	assert_gt(block.fire_fear_tiles, 0.0)
	assert_not_null(NpcLookData.frame_of(CHINO), "his figure, composed from the people parts")
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.contains("chino") or line.contains("companion") or line.contains("candela"), line)


func test_a_fire_at_night_frightens_him() -> void:
	var fires: Array[Vector2] = [Vector2(3.0 * TILE, 0.0)]
	assert_true(CompanionVitals.frightened(block, Vector2.ZERO, true, fires), "a fire three tiles off at night")
	assert_false(CompanionVitals.frightened(block, Vector2.ZERO, false, fires), "by day he does not mind")
	assert_false(CompanionVitals.frightened(block, Vector2(20.0 * TILE, 0.0), true, fires), "far off, no fear")
	assert_false(CompanionVitals.frightened(block, Vector2.ZERO, true, [] as Array[Vector2]), "no fire, no fear")
	for other: StringName in [&"papo", &"dayana"]:
		var them := GameState.content.get_entry(&"npcs", other) as NpcData
		assert_false(CompanionVitals.frightened(them.companion, Vector2.ZERO, true, fires), "%s fears no fire" % other)


func test_his_fear_sinks_animo_and_shows_on_the_badge() -> void:
	var state := CompanionState.starting(npc)
	assert_eq(CompanionVitals.aura_of(state, block), &"company")
	state.afraid = true
	assert_eq(CompanionVitals.aura_of(state, block), &"candela_de_noche")
	var aura: AnimoAura = AnimoAuraTable.standard().aura(&"candela_de_noche")
	assert_lt(aura.morale_per_s, 0.0, "the party's Ánimo sinks near him")
	assert_false(aura.keeps_company)
	var tuning := load("res://resources/companion_badge_tuning.tres") as CompanionBadgeTuning
	assert_eq(CompanionNeed.of(state, block, tuning), CompanionNeed.Kind.FIRE)
	assert_eq(CompanionNeed.line(state, block, tuning, "es"), "Apaga esa candela")
	assert_eq(CompanionNeed.line(state, block, tuning, "en"), "Put that fire out")
	assert_true(tuning.problems().is_empty())
	state.thirst = 10.0
	assert_eq(CompanionNeed.of(state, block, tuning), CompanionNeed.Kind.WATER, "thirst comes first")


func test_afraid_in_the_state_contract() -> void:
	var state := CompanionState.starting(npc)
	state.afraid = true
	assert_true(CompanionState.from_variant(state.to_dict()).afraid)
	var raw := state.to_dict()
	raw.erase("afraid")
	assert_false(CompanionState.from_variant(raw).afraid, "an older answer is not afraid")
	raw["afraid"] = 1
	assert_null(CompanionState.from_variant(raw), "not a bool: no companion")


func test_his_stealth_slows_the_spot() -> void:
	var stealth: ModifierData = block.modifiers[0]
	assert_almost_eq(SpotMeter.stealth_bonus_s(0, [stealth] as Array[ModifierData]), 1.5, 0.0001)
	var meter := SpotMeter.new()
	assert_false(meter.step(true, false, 2.0, 1.5), "two seconds lit is not enough beside him")
	assert_true(meter.step(true, false, 1.5, 1.5), "three and a half is")
	var alone := SpotMeter.new()
	assert_true(alone.step(true, false, 2.0, 0.0), "alone, two seconds spot you")


func test_the_lot_with_two_companions() -> void:
	assert_not_null(CompanionLot.lot_rule(npc), "he is in the lot")
	var chino: int = 0
	var dayana: int = 0
	var both: int = 0
	for run_seed: int in range(1, 401):
		var plan: Dictionary[StringName, int] = CompanionLot.plan_for(run_seed, GameState.content)
		# yusnavy (2026-12-12): Yusnavy joined the lot, so it may hold three; the session caps the run
		# at three with Papo's wreck counted (NpcKeeper).
		assert_between(plan.size(), 1, CompanionLot.MAX_PER_RUN, "one to three of the lot")
		if plan.has(CHINO):
			chino += 1
			assert_eq(plan[CHINO], 2, "always the coast cay")
		if plan.has(&"dayana"):
			dayana += 1
		if plan.has(CHINO) and plan.has(&"dayana"):
			both += 1
	# tania (2026-12-12): their chance went from 0.6 to 0.5 with four in the lot; seeds 1 to 400 give
	# him 204, her 193, both 86.
	# marisol (2026-12-12): five in the lot, 0.45 each: him 180, her 177, both 67.
	# alfredo (2026-12-12): six in the lot, 0.4 each: him 158, her 157, both 48 (bounds re-pinned).
	# tomas (2026-12-12): seven in the lot, 0.35 each: him 141, her 136, both 37.
	assert_between(chino, 120, 250, "nearly half the runs, and more with the floor")
	assert_between(dayana, 120, 250)
	assert_between(both, 25, 120, "both in about a tenth of runs")


func test_he_narrates_the_end_of_todos() -> void:
	var fates: Dictionary[StringName, int] = {CHINO: EndingRoleData.NpcEndState.ARRIVED}
	var texts := _texts(EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", fates))
	assert_eq(texts[-2], "Y el Chino, que no se calla ni en tierra firme, lo cuenta to' de un tirón: «Noventa millas, socio. Sin tarjeta, sin wifi, sin permiso. Conectados de verdad».")
	assert_eq(texts[-1], "Esta travesía fue posible gracias a... nadie, socio. A nadie. Bueno, a ustedes. Fin de la transmisión.", "the last words are his")
	var all: Dictionary[StringName, int] = {CHINO: EndingRoleData.NpcEndState.ARRIVED, &"dayana": EndingRoleData.NpcEndState.ARRIVED, &"papo": EndingRoleData.NpcEndState.ARRIVED}
	var full := _texts(EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", all))
	# los-finales (2026-12-13): 8 -> 9, the piling line ("Pisamos arena...") comes right before his narration.
	assert_eq(full.size(), 9, "the title, the scene, and each companion's lines")
	assert_true(full[2].begins_with("Papo vira pa'trás"), "Papo on the beach")
	assert_true(full[4].begins_with("En el muelle, Dayana"), "Dayana on the phone")
	assert_eq(full[6], "Pisamos arena. Ahora faltan los papeles, que nadan más despacio que nosotros.")
	assert_true(full[7].begins_with("Y el Chino"), "el Chino has the last word")
	var lost := _texts(EndingScene.pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, GameState.content, "es", {CHINO: EndingRoleData.NpcEndState.LEFT_BEHIND} as Dictionary[StringName, int]))
	assert_eq(lost[4], "En la silla vacía hay una tarjeta de internet, raspada y sin usar. El Chino siempre guardaba una pa' cuando llegara. Nadie la coge: seguro que la cobra.")


func test_he_speaks_spanish_first_and_english_too() -> void:
	for id: StringName in [&"el_chino_talk", &"el_chino_libreta", &"ending_todos"]:
		var dialogue := GameState.content.get_entry(&"dialogue", id) as DialogueData
		assert_not_null(dialogue, String(id))
		if dialogue == null:
			continue
		for state: DialogueStateData in dialogue.states:
			for line: DialogueLineData in state.lines:
				if line.slot.is_empty():
					assert_false(line.text_es.is_empty() or line.text_en.is_empty(), "%s in both languages" % line.id)


func _texts(pages: Array[Dictionary]) -> Array[String]:
	var found: Array[String] = []
	for page: Dictionary in pages:
		found.append(page["text"])
	return found
