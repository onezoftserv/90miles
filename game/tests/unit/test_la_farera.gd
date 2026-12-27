extends GutTest
## la-farera, the content and the pure rules (no shell): Caridad stands at the keeper's house of the
## lighthouse key (and Alfredo with her, outside the companion lot); her talk greets, offers El
## queroseno, asks La carta in turn once the lamp is lit and never on a first meeting before it; the
## drums are laid on the shallows beside deep water at the ask; El queroseno takes both drums and pays
## the lamp and, with a standing Maestro, the medal; the letter is an item no loot table rolls; her
## lines fit and her own speak a teacher's standard Spanish (everyone else's in her file speaks
## Cuban); the beam halves the Strait's push, adds its page to the opening, is drawn on a lit Strait
## and glints at night; her lines in the five endings. One offline player through the shell is in
## test_la_farera_solo.gd, the choices in test_la_farera_choices.gd, a host and a client in
## test_la_farera_net.gd.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const CARIDAD: StringName = &"caridad"
const ALFREDO: StringName = &"alfredo"
const CHAIN: StringName = &"lighthouse_caridad"
const HOUSE: StringName = &"keepers_house"
const QUEROSENO: StringName = &"caridad_el_queroseno"
const CARTA: StringName = &"caridad_la_carta"
const LETTER: StringName = &"carta_de_caridad"
const DRUM: StringName = &"bidon"
const LAMP: StringName = &"caridad_lamp"
const GREET: Array[StringName] = [&"caridad_greet_1", &"caridad_greet_2"]
const OFFER: Array[StringName] = [&"caridad_el_queroseno_offer_1", &"caridad_el_queroseno_offer_2", &"caridad_el_queroseno_offer_3"]
const DONE: Array[StringName] = [&"caridad_el_queroseno_done_1", &"caridad_el_queroseno_done_2", &"caridad_el_queroseno_done_3"]
const CARTA_OFFER: Array[StringName] = [&"caridad_la_carta_offer_1", &"caridad_la_carta_offer_2", &"caridad_la_carta_offer_3"]
const SHALLOWS: DataEnums.Terrain = DataEnums.Terrain.SHALLOWS
const DEEP: DataEnums.Terrain = DataEnums.Terrain.DEEP
## Her own lines may say these: she is a teacher and corrects them (design D1). Everyone else's in her
## file speaks Cuban.
const TEXTBOOK: Array[String] = [" para ", " nada ", " todo ", " todos ", " está ", " estoy "]
const K := CrossingBeat.Kind


func _npc(id: StringName = CARIDAD) -> NpcData:
	return GameState.content.get_entry(&"npcs", id) as NpcData


func _quest(id: StringName) -> QuestData:
	for quest: QuestData in _npc().quests:
		if quest.id == id:
			return quest
	return null


func _talk() -> NpcTalk:
	return NpcTalk.create(_npc(), GameState.content, 5)


func _dialogue(id: StringName) -> DialogueData:
	return GameState.content.get_entry(&"dialogue", id) as DialogueData


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


# A map of `size` cells, all deep water but for the rects of `paint` ([Rect2i, Terrain] pairs, in order).
func _map(size: Vector2i, paint: Array) -> IslandLayout:
	var built := IslandLayout.new()
	built.size = size
	built.terrain.fill_rect(Rect2i(Vector2i.ZERO, size), DEEP)
	for pair: Array in paint:
		built.terrain.fill_rect(pair[0] as Rect2i, pair[1] as DataEnums.Terrain)
	return built


func _pages(ending: int, flags: Array[StringName] = [], fates: Dictionary[StringName, int] = {}) -> Array[String]:
	var raised: Dictionary[StringName, bool] = {}
	for flag: StringName in flags:
		raised[flag] = true
	var texts: Array[String] = []
	for page: Dictionary in EndingScene.pages(ending, GameState.content, "es", fates, DataEnums.Vessel.RAFT, 0, raised):
		texts.append(String(page["text"]))
	return texts


func _line_es(id: StringName) -> String:
	return Habla.said(_talk().line(id).text_es)


# A raft's crossing on a session whose run flags hold `flags`, made the run's last.
func _strait(flags: Array[StringName], length_s: float = 60.0) -> Crossing:
	var session := CrossingRig.make_session(self, 1)
	for flag: StringName in flags:
		session.run_record.set_flag(flag)
	var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, length_s)
	crossing.fe.set_final(true)
	crossing.enter_strait()
	return crossing


# --- where she stands -------------------------------------------------------------------------------

func test_caridad_stands_at_the_keepers_house_of_the_lighthouse_key() -> void:
	var npc := _npc()
	assert_not_null(npc, "resources/npcs/caridad.tres")
	if npc == null:
		return
	assert_eq(npc.category, NpcData.Category.IMPORTANT)
	assert_eq(npc.dialogue_id, &"caridad_talk")
	assert_eq(npc.age, 78)
	assert_eq(npc.max_per_run, 1, "the key comes once a run, and so does she")
	assert_eq(npc.spawn_rules.size(), 1)
	var rule: NpcSpawnRuleData = npc.spawn_rules[0]
	assert_eq(rule.chain_ids, [CHAIN] as Array[StringName], "only the lighthouse key")
	assert_eq(rule.poi_id, HOUSE, "at the keeper's house")
	for index: int in [2, 4, 5]:
		assert_eq(NpcPlacement.rule_for(npc, CHAIN, index), rule, "on the lighthouse key, whichever its island")
	assert_null(NpcPlacement.rule_for(npc, &"reef_traps", 4), "never on a reef")
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_alfredo_argues_with_her_at_the_house_and_keeps_his_lot() -> void:
	var alfredo := _npc(ALFREDO)
	var lot: NpcSpawnRuleData = CompanionLot.lot_rule(alfredo)
	assert_eq(lot, alfredo.spawn_rules[0], "his lot is still his rocks on a late reef")
	assert_eq(lot.chain_ids, [&"reef_traps"] as Array[StringName])
	var house: NpcSpawnRuleData = NpcPlacement.rule_for(alfredo, CHAIN, 4)
	assert_not_null(house, "the design's doctor is found on the lighthouse key")
	if house == null:
		return
	assert_ne(house, lot, "by a rule outside the lot")
	assert_eq(house.poi_id, HOUSE, "with Caridad, at her house")
	assert_eq(alfredo.max_per_run, 1, "and on one island a run: met there, the reef never stands him")


# --- her talk ---------------------------------------------------------------------------------------

func test_her_talk_offers_the_kerosene_then_asks_the_letter_in_turn() -> void:
	var talk := _talk()
	assert_eq(talk.quest.id, QUEROSENO, "the kerosene first")
	assert_eq(talk.favours.size(), 2)
	assert_eq(talk.favours[1].id, CARTA)
	assert_null(talk.asked_in_turn(), "nothing asked in turn before the lamp")
	var first: Dictionary = talk.talk(1, false)
	assert_eq(first["lines"], GREET + OFFER, "the greeting, then the drums")
	assert_true(first["first"])
	var again: Dictionary = talk.talk(1, false)
	assert_eq(again["lines"].size(), 2, "a line of chat, then the drums again")
	assert_true(String(again["lines"][0]).begins_with("caridad_chat_"))
	assert_true(String(again["lines"][1]).begins_with("caridad_el_queroseno_active_"))
	var paid: Dictionary = talk.talk(1, true)
	assert_true(paid["paid"])
	assert_eq(paid["quest"], QUEROSENO)
	assert_eq(paid["lines"], DONE + CARTA_OFFER, "her thanks, and the letter asked right after")
	assert_eq(paid["asked"], CARTA)
	assert_eq(talk.asked_in_turn().id, CARTA, "the letter is asked in turn")
	var later: Dictionary = talk.talk(1, false)
	assert_eq(later["lines"].size(), 2, "chat, then the letter waits")
	assert_eq(later["lines"][1], &"caridad_la_carta_active_1")
	# Another player who never heard her ask hears it on their next talk.
	talk.talk(2, false)
	assert_eq(talk.talk(2, false)["lines"], CARTA_OFFER, "the ask, once to each player")


func test_the_prompts_name_the_drums_and_the_letter() -> void:
	var talk := _talk()
	assert_eq(talk.prompt_text("es"), "Hablar con Caridad")
	assert_eq(talk.prompt_text("es", true), "Darle los bidones a Caridad")
	assert_eq(talk.prompt_text("en", true), "Give the drums to Caridad")
	assert_eq(talk.prompt_text("es", true, _quest(CARTA)), "Llevar la carta de Caridad")
	assert_eq(talk.prompt_text("en", true, _quest(CARTA)), "Carry Caridad's letter")


func test_the_drums_pay_the_lamp_and_the_medal_wants_a_maestro() -> void:
	var quest := _quest(QUEROSENO)
	assert_not_null(quest)
	if quest == null:
		return
	assert_eq(quest.steps.size(), 1)
	var step: QuestStepData = quest.steps[0]
	assert_eq(step.conditions.size(), 1)
	assert_eq(step.conditions[0].kind, ConditionData.Kind.HAS_ITEM)
	assert_eq(step.conditions[0].ref_id, DRUM)
	assert_eq(step.conditions[0].amount, 2.0, "both drums")
	assert_eq(step.conditions[0].scope, ConditionData.Scope.ACTOR, "in the hands of the one who brings them")
	assert_eq(step.on_complete[0].kind, EffectData.Kind.TAKE_ITEM)
	assert_eq(step.on_complete[0].count, 2)
	var rewards: Array[EffectData] = quest.rewards
	assert_eq(rewards.size(), 2)
	assert_eq([rewards[0].kind, rewards[0].ref_id], [EffectData.Kind.SET_FLAG, LAMP], "the lamp")
	assert_true(rewards[0].conditions.is_empty(), "for anyone")
	assert_eq([rewards[1].kind, rewards[1].ref_id], [EffectData.Kind.UNLOCK_KEEPSAKE, &"medalla_caridad"], "the medal")
	assert_eq(rewards[1].conditions.size(), 1, "only with a Maestro")
	var maestro: ConditionData = rewards[1].conditions[0]
	assert_eq([maestro.kind, maestro.ref_id, maestro.scope], [ConditionData.Kind.BACKGROUND_PRESENT, &"maestro", ConditionData.Scope.ANY_PLAYER], "a standing Maestro anywhere in the party")
	var medal := GameState.content.get_entry(&"items", &"medalla_caridad") as ItemData
	assert_not_null(medal, "the medal")
	if medal != null:
		assert_eq(medal.category, ItemData.Category.KEEPSAKE, "a keepsake")
	# Her thanks name the medal only to a party with a Maestro (the same condition).
	var states: Array[DialogueStateData] = []
	for state: DialogueStateData in _dialogue(&"caridad_talk").states:
		if state.state == &"caridad_el_queroseno_done":
			states.append(state)
	assert_eq(states.size(), 2, "her thanks and the Maestro's")
	assert_eq(states[1].priority, 1)
	assert_eq(states[1].conditions[0].kind, maestro.kind)
	assert_eq(states[1].conditions[0].scope, maestro.scope, "the thanks and the medal agree on who counts")


func test_the_letter_is_asked_only_once_the_lamp_burns() -> void:
	var quest := _quest(CARTA)
	assert_eq(quest.steps.size(), 1)
	var asks: ConditionData = quest.steps[0].conditions[0]
	assert_eq([asks.kind, asks.ref_id], [ConditionData.Kind.FLAG_SET, LAMP], "her letter waits for her lamp")
	assert_eq([quest.rewards[0].kind, quest.rewards[0].ref_id], [EffectData.Kind.GIVE_ITEM, LETTER])
	assert_eq([quest.rewards[1].kind, quest.rewards[1].ref_id], [EffectData.Kind.SET_FLAG, &"caridad_carta"])
	assert_false(CompanionLot.joins_by_favour(_npc()), "she never joins")
	assert_null(_npc().companion)
	for flag: StringName in [LAMP, &"caridad_carta", &"caridad_verdad", &"caridad_callado", &"keepsake_medalla_caridad"]:
		assert_true(_npc().ending_flags.has(flag), "%s reaches the ending" % flag)


func test_the_letter_is_an_item_with_its_own_icon_no_loot_table_rolls() -> void:
	var item := GameState.content.get_entry(&"items", LETTER) as ItemData
	assert_not_null(item, "resources/items/carta_de_caridad.tres")
	if item == null:
		return
	assert_eq(item.category, ItemData.Category.ODDITY)
	assert_eq(item.spawn_weight, 0.0, "no loot table rolls it: she hands it over")
	assert_true(item.kept_overboard, "a rider who falls into the sea keeps it")
	assert_lt(item.trade_value, 0, "worth nothing to anyone else")
	assert_true(item.uses.is_empty(), "it is only carried")
	assert_almost_eq(item.weight, 0.05, 0.0001)
	assert_not_null(item.sprite, "its own icon")
	assert_eq([item.get_display_name("es"), item.get_display_name("en")], ["Carta de Caridad", "Caridad's letter"])
	assert_false(item.description_es.is_empty() or item.description_en.is_empty())


# --- the drums --------------------------------------------------------------------------------------

func test_the_drums_go_down_at_the_ask_on_the_shallows_beside_deep_water() -> void:
	var rule: NpcSpawnRuleData = _npc().spawn_rules[0]
	assert_eq(rule.lays_for, QUEROSENO, "laid when the kerosene is asked")
	assert_eq(rule.lays.size(), 1)
	var entry: SpawnEntryData = rule.lays[0]
	assert_eq(entry.ref_id, DRUM)
	assert_eq(entry.count, Vector2i(2, 2), "two drums")
	assert_eq(entry.on_terrain, [SHALLOWS] as Array[DataEnums.Terrain])
	assert_eq(entry.beside_terrain, [DEEP] as Array[DataEnums.Terrain])
	var tuning := load("res://resources/crafting_tuning.tres") as CraftingTuning
	assert_eq(tuning.harvest_hold(&"bidones_caridad", DRUM), 3.0, "a drum is pulled out in three seconds")
	# A shore: beach above row 12, shallows on rows 12 to 15, deep below.
	var built := _map(Vector2i(60, 30), [[Rect2i(0, 0, 60, 12), DataEnums.Terrain.BEACH], [Rect2i(0, 12, 60, 4), SHALLOWS]])
	var anchor := Vector2i(30, 8)
	var cells: Array[Vector2i] = FavourLays.pick_cells(built, entry, anchor, [] as Array[Vector2i], 2, _rng(3))
	assert_eq(cells.size(), 2)
	for cell: Vector2i in cells:
		assert_eq(built.terrain.cells[cell], SHALLOWS, "%s in the shallows" % cell)
		assert_eq(cell.y, 15, "%s beside the deep water" % cell)
		assert_lte(_chebyshev(cell, anchor), entry.within_tiles, "within reach of her house")
	assert_gte(Vector2(cells[0] - cells[1]).length(), float(entry.apart_tiles), "apart")


# --- her lines --------------------------------------------------------------------------------------

func test_her_lines_fit_and_she_speaks_like_a_teacher() -> void:
	var digits := RegEx.create_from_string("[0-9]")
	var count: int = 0
	for id: StringName in [&"caridad_talk", &"caridad_libreta"]:
		var dialogue := _dialogue(id)
		assert_not_null(dialogue, "resources/dialogue/%s.tres" % id)
		if dialogue == null:
			continue
		assert_eq(dialogue.npc_id, CARIDAD)
		var seen: Dictionary[StringName, DialogueLineData] = {}
		for state: DialogueStateData in dialogue.states:
			for line: DialogueLineData in state.lines:
				# lo-nunca-leido: what she says of her lamp closes a talk after either favour (the same line, not a copy).
				if seen.get(line.id) == line:
					continue
				count += 1
				assert_false(seen.has(line.id), "%s is one line" % line.id)
				seen[line.id] = line
				assert_false(line.text_es.strip_edges().is_empty() or line.text_en.strip_edges().is_empty(), "%s in both languages" % line.id)
				for text: String in [line.text_es, line.text_en]:
					assert_null(digits.search(text), "%s says no number in digits: %s" % [line.id, text])
					if not String(state.state).ends_with("prompt"):
						assert_lte(ScenePanel.wrap_count(text), NpcTalkPanel.MAX_LINES, "%s fits the talk panel: %s" % [line.id, text])
				if line.speaker_id == CARIDAD:
					continue
				var spoken: String = " %s " % line.text_es.to_lower()
				for word: String in TEXTBOOK:
					assert_false(spoken.contains(word), "%s (%s) speaks Cuban: '%s'" % [line.id, line.speaker_id, word.strip_edges()])
	assert_gt(count, 50)
	var talk := _talk()
	for state: StringName in [&"chat", &"caridad_el_queroseno_active", &"caridad_el_queroseno_after", &"caridad_el_queroseno_met_after", &"caridad_la_carta_active", &"caridad_la_carta_after", &"caridad_la_carta_told", &"caridad_la_carta_kept"]:
		assert_false(talk.state_lines(state, 1).is_empty(), String(state))
	# Martí in his own words, and her love for a brute.
	var said: String = ""
	for state: DialogueStateData in _dialogue(&"caridad_talk").states:
		for line: DialogueLineData in state.lines:
			said += line.text_es + "\n"
	assert_true(said.contains("«Con todos, y para el bien de todos»"))
	assert_true(said.contains("«Honrar, honra»"))
	assert_true(said.contains("¡Mira que tú eres {bruto|bruta}!"))
	assert_true(talk.line(&"caridad_chat_2").text_en.contains("¡Mira que tú eres {bruto|bruta}!"), "kept in the English")
	# Alfredo's whisper is his.
	assert_eq(talk.line(&"caridad_la_carta_done_alfredo_2").speaker_id, ALFREDO)


func test_the_choice_rows_fit_the_panel() -> void:
	var found: int = 0
	for state: DialogueStateData in _dialogue(&"caridad_talk").states:
		for choice: ChoiceData in state.choices:
			found += 1
			for locale: String in ["es", "en"]:
				assert_lte(Letra.width_px(ChoicePanel.label_of(choice, locale)), HudHoldPanel.row_width(), "%s fits a row" % choice.id)
			assert_false(choice.next_state.is_empty(), "%s answers" % choice.id)
			assert_false(_talk().state_lines(choice.next_state, 1).is_empty(), "%s's answer is written" % choice.id)
	assert_eq(found, 4, "two choices, at the letter and asked again")
	var text := HudText.load_default()
	for locale: String in ["es", "en"]:
		assert_lte(Letra.width_px(text.line(&"choice_head", locale) % _npc().get_display_name(locale)), HudHoldPanel.row_width())
		assert_lte(Letra.width_px(text.line(&"choice_foot", locale) % ["↑", "↓", "E", "Esc"]), HudHoldPanel.row_width())


func test_her_look_is_a_grey_bun() -> void:
	var look := NpcLookData.of(CARIDAD)
	assert_not_null(look, "scenes/npc/looks/caridad.tres")
	if look == null:
		return
	assert_eq(look.look.body_id, &"body_woman")
	assert_eq(look.look.hair_id, &"hair_caridad")
	assert_eq(look.clothing.size(), 4)
	assert_not_null(NpcLookData.frame_of(CARIDAD), "she is drawn")
	assert_false(Pinta.HAIRS.has(&"hair_caridad"), "her head stays hers")


# --- the beam ---------------------------------------------------------------------------------------

func test_the_beam_halves_the_straits_push() -> void:
	var tuning := EstrechoTuning.standard()
	assert_eq(tuning.beam_flag, LAMP)
	assert_almost_eq(tuning.beam_current_factor, 0.5, 0.0001)
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	assert_almost_eq(EstrechoPass.strait_route(raft, tuning, false).current_tiles_per_s, tuning.current_tiles_per_s, 0.0001, "the Stream")
	assert_almost_eq(EstrechoPass.strait_route(raft, tuning, true).current_tiles_per_s, tuning.current_tiles_per_s * 0.5, 0.0001, "half of it under the beam")
	assert_eq(raft.current_tiles_per_s, 0.0, "the route itself is left alone")
	var own := raft.duplicate() as RouteData
	own.current_tiles_per_s = 0.7
	# lo-que-dice-la-mar: her light eases a vessel's own current too.
	assert_almost_eq(EstrechoPass.strait_route(own, tuning, true).current_tiles_per_s, tuning.current_tiles_per_s * 0.5, 0.0001, "less of its own: the Strait's, eased")
	own.current_tiles_per_s = 2.0
	assert_same(EstrechoPass.strait_route(own, tuning, false), own, "more of its own: it keeps it")
	assert_almost_eq(EstrechoPass.strait_route(own, tuning, true).current_tiles_per_s, 1.0, 0.0001, "and by her light half of it")
	assert_eq(own.current_tiles_per_s, 2.0, "the route itself is left alone")
	own.current_tiles_per_s = 0.7
	assert_almost_eq(EstrechoPass.strait_route(own, tuning, false).current_tiles_per_s, tuning.current_tiles_per_s, 0.0001)
	var swim := raft.duplicate() as RouteData
	swim.riders_swim = true
	assert_eq(EstrechoPass.strait_route(swim, tuning, true), swim, "swimmers keep theirs")
	var record := RunRecord.new()
	assert_false(tuning.lit_by(record))
	record.set_flag(LAMP)
	assert_true(tuning.lit_by(record))
	assert_false(tuning.lit_by(null))


func test_the_opening_gets_the_beams_page_after_the_others() -> void:
	var tuning := EstrechoTuning.standard()
	assert_eq(tuning.opening_pages(), 2)
	assert_eq(tuning.opening_pages(true), 3, "one more page under the beam")
	var page_s: float = tuning.line_s / 2.0
	assert_eq(tuning.opening_line(0.1, "es", true), tuning.opening[0], "the others first")
	assert_eq(tuning.opening_line(page_s + 0.1, "es", true), tuning.opening[2])
	assert_eq(tuning.opening_line(page_s * 2.5, "es", true), tuning.beam_opening[0], "then the beam's")
	assert_eq(tuning.opening_line(page_s * 2.5, "en", true), tuning.beam_opening[1])
	assert_eq(tuning.opening_line(page_s * 3.0 + 0.1, "es", true), "", "lasting as long as each")
	assert_eq(tuning.opening_line(page_s * 2.5, "es", false), "", "no beam, no page")
	assert_eq(tuning.opening_line(page_s + 0.1, "es", false), tuning.opening[2], "and the rest as before")


func test_a_lit_strait_drifts_half_and_draws_the_beam() -> void:
	var dark := _strait([])
	var lit := _strait([LAMP])
	assert_true(dark.in_strait and lit.in_strait)
	assert_false(dark.lamp_lit, "no lamp")
	assert_true(lit.lamp_lit, "the lamp, from the run's flags")
	assert_almost_eq(lit.route.current_tiles_per_s, dark.route.current_tiles_per_s * 0.5, 0.0001)
	assert_null(dark.get_node_or_null(NodePath(String(FaroBeamView.NODE_NAME))), "no beam without the lamp")
	var view := lit.get_node_or_null(NodePath(String(FaroBeamView.NODE_NAME))) as FaroBeamView
	assert_not_null(view, "the beam on a lit Strait")
	CrossingRig.run(dark, 10.0)
	CrossingRig.run(lit, 10.0)
	assert_gt(dark.drift.offset_tiles, 0.0, "the Stream pushes the raft")
	assert_almost_eq(lit.drift.offset_tiles, dark.drift.offset_tiles * 0.5, 0.001, "half the drift in 10 s")
	# The opening's beam page through the crossing's HUD.
	var hud := lit.get_node(^"Hud") as CrossingHud
	hud.local_peer = 1
	var tuning := EstrechoTuning.standard()
	assert_eq(hud.current_line("es"), tuning.beam_opening[0], "the beam's page at two and a half pages")
	var dark_hud := dark.get_node(^"Hud") as CrossingHud
	dark_hud.local_peer = 1
	assert_ne(dark_hud.current_line("es"), tuning.beam_opening[0])
	if view == null:
		return
	# The wedge stands south of the sea on the course line and swings about the north.
	var sea: Rect2 = lit.sea_rect()
	var lamp: Vector2 = view.lamp_point(lit)
	assert_gt(lamp.y, sea.end.y, "its lamp beyond the south edge")
	assert_almost_eq(lamp.x, lit.deck_center().x - lit.steer.position * Crossing.TILE_PX, 0.01)
	var sweep: float = deg_to_rad(tuning.beam_sweep_deg)
	for t: float in [0.0, 1.3, 2.25, 5.0, 6.75]:
		view.clock_s = t
		assert_lte(absf(view.angle()), sweep + 0.0001, "within its sweep at %.2f s" % t)
	view.clock_s = tuning.beam_period_s * 0.25
	assert_almost_eq(view.angle(), sweep, 0.0001, "at its east end a quarter in")
	var wedge := view.wedge(lit)
	assert_eq(wedge.size(), 3)
	assert_almost_eq(wedge[1].y, sea.position.y, 0.01, "reaching the north edge")
	assert_gt(wedge[1].x, wedge[2].x, "east edge first")


func test_the_beam_glints_through_the_night_up_its_middle() -> void:
	var lit := _strait([LAMP])
	var view := lit.get_node_or_null(NodePath(String(FaroBeamView.NODE_NAME))) as FaroBeamView
	assert_not_null(view)
	if view == null:
		return
	view.clock_s = 0.0
	var glints: Array[Vector3] = view.glints(2.5)
	assert_gt(glints.size(), 4, "a glint every few tiles up the sea")
	var to_world: Transform2D = (lit.get_parent() as Node2D).global_transform if lit.get_parent() is Node2D else Transform2D.IDENTITY
	var sea: Rect2 = to_world * lit.sea_rect()
	for glint: Vector3 in glints:
		assert_true(sea.grow(0.5).has_point(Vector2(glint.x, glint.y)), "%s over the sea" % glint)
		assert_gte(glint.z, FaroBeamView.MIN_GLINT_TILES * Crossing.TILE_PX - 0.001)
	var found: Array[Vector3] = NightDarkness.sea_glints(lit, LightTuning.standard())
	for glint: Vector3 in view.glints(LightTuning.standard().beam_glint_step_tiles):
		assert_true(found.has(glint), "the night shows the beam")
	var dark := _strait([])
	for child: Node in dark.get_children():
		assert_false(child is FaroBeamView)


func test_only_the_last_crossing_is_lit() -> void:
	var session := CrossingRig.make_session(self, 1)
	session.run_record.set_flag(LAMP)
	var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, 60.0)
	crossing.fe.set_final(false)
	crossing.enter_strait()
	assert_false(crossing.in_strait)
	assert_false(crossing.lamp_lit, "a crossing that is not the run's last")
	assert_eq(crossing.route.current_tiles_per_s, 0.0, "its route's own current")
	assert_null(crossing.get_node_or_null(NodePath(String(FaroBeamView.NODE_NAME))), "and no beam")


# --- the endings ------------------------------------------------------------------------------------

func test_her_line_is_in_every_ending_once_the_lamp_burns() -> void:
	var credits: Dictionary[int, StringName] = {
		DataEnums.Ending.TODOS: &"caridad_ending_credits_todos",
		DataEnums.Ending.LOS_QUE_LLEGAMOS: &"caridad_ending_credits_los_que_llegamos",
		DataEnums.Ending.SOLO: &"caridad_ending_credits_solo",
		DataEnums.Ending.DEVUELTO: &"caridad_ending_credits_devuelto",
		DataEnums.Ending.EL_NINO: &"caridad_ending_credits_el_nino",
	}
	for ending: int in credits:
		var line: String = _line_es(credits[ending])
		assert_false(_pages(ending).has(line), "no lamp, no Caridad in %d" % ending)
		var lit: Array[String] = _pages(ending, [LAMP])
		assert_eq(lit.count(line), 1, "her line in ending %d" % ending)
		for other: int in credits:
			if other != ending:
				assert_false(lit.has(_line_es(credits[other])), "only that ending's line in %d" % ending)


func test_her_line_comes_before_el_chinos_in_todos() -> void:
	var fates: Dictionary[StringName, int] = {&"el_chino": EndingRoleData.NpcEndState.ARRIVED}
	var texts: Array[String] = _pages(DataEnums.Ending.TODOS, [LAMP], fates)
	var hers: int = texts.find(_line_es(&"caridad_ending_credits_todos"))
	var chino := GameState.content.get_entry(&"dialogue", (_npc(&"el_chino").dialogue_id)) as DialogueData
	var his: String = ""
	for state: DialogueStateData in chino.states:
		if state.state == &"ending_credits" and his.is_empty():
			his = Habla.said(state.lines[0].text_es)
	assert_gte(hers, 0)
	assert_gt(texts.find(his), hers, "Caridad first, then El Chino's last word")


func test_the_letter_ends_told_kept_or_back_in_cuba() -> void:
	var told: String = _line_es(&"caridad_ending_letter_told")
	var kept: String = _line_es(&"caridad_ending_letter_kept")
	var back: String = _line_es(&"caridad_ending_letter_devuelto")
	for ending: int in [DataEnums.Ending.TODOS, DataEnums.Ending.LOS_QUE_LLEGAMOS, DataEnums.Ending.SOLO, DataEnums.Ending.EL_NINO]:
		var no_letter: Array[String] = _pages(ending, [LAMP])
		assert_false(no_letter.has(told) or no_letter.has(kept) or no_letter.has(back), "no letter, no letter's line in %d" % ending)
		var carried: Array[String] = _pages(ending, [LAMP, &"caridad_carta"])
		assert_true(carried.has(kept), "carried without the truth: a neighbour keeps it (%d)" % ending)
		assert_false(carried.has(told) or carried.has(back))
		var truth: Array[String] = _pages(ending, [LAMP, &"caridad_carta", &"caridad_verdad"])
		assert_true(truth.has(told), "told: read aloud at his grave (%d)" % ending)
		assert_false(truth.has(kept) or truth.has(back))
	for raw: Array in [[LAMP, &"caridad_carta"], [LAMP, &"caridad_carta", &"caridad_verdad"]]:
		var flags: Array[StringName] = []
		flags.assign(raw)
		var returned: Array[String] = _pages(DataEnums.Ending.DEVUELTO, flags)
		assert_true(returned.has(back), "returned, the letter comes back dry")
		assert_false(returned.has(told) or returned.has(kept))
