extends GutTest
## first-voices, the content and the pure rules (no session): Ramón is data (an NpcData with one
## spawn rule and one favour, lines in ramon_talk and ramon_libreta), every Spanish line has its
## English and fits the talk panel, the libreta lines fit the libreta card, the spawn rule lets him
## stand on island 3 of the journey and nowhere else, his cell is beside the lobster traps on every
## sampled reef, and NpcTalk gives the lines in the order the spec says. The run with exactly 1
## player is in test_first_voices_solo.gd, a host and a client in test_first_voices_net.gd.
## la-foto: he also waits on the last island with a second favour (test_la_foto*.gd).

const RAMON: StringName = &"ramon"
const REEF: StringName = &"reef_traps"
const TRAPS: StringName = &"lobster_traps"
const QUEST: StringName = &"ramon_la_nasa"
const SEEDS: Array[int] = [1, 2, 3, 7, 11, 42, 90, 1994]
## The libreta's own caps (test_libreta.gd): an island's line.
const LIBRETA_CHARS: int = 125
const LIBRETA_WRAP: int = 5
## Words Ramón never says (LORE rules, the brief): the year his son left is told in years, never
## as a date; a homograph is never contracted, so these whole words stay out of his contractions.
const TEXTBOOK: Array[String] = [" para ", " nada ", " todo ", " todos ", " está ", " estoy ", " estás "]


func _npc() -> NpcData:
	return GameState.content.get_entry(&"npcs", RAMON) as NpcData


func _talk() -> NpcTalk:
	return NpcTalk.create(_npc(), GameState.content, 5)


func _dialogue(id: StringName) -> DialogueData:
	return GameState.content.get_entry(&"dialogue", id) as DialogueData


func _texts(ids: Array[StringName], talk: NpcTalk) -> Array[String]:
	var texts: Array[String] = []
	for id: StringName in ids:
		texts.append(talk.line(id).text_es)
	return texts


func test_ramon_is_data() -> void:
	var npc := _npc()
	assert_not_null(npc, "resources/npcs/ramon.tres")
	assert_eq(npc.get_display_name("es"), "Ramón")
	assert_eq(npc.age, 61)
	assert_eq(npc.dialogue_mode, NpcData.DialogueMode.HANDWRITTEN, "v1 is handwritten only")
	assert_eq(npc.presence, NpcData.Presence.STANDING)
	# Re-pinned 2026-12-12 (la-caleta): a second rule stands him by La Esperanza II in the coast cay's
	# cove, so he may stand on two islands of a run (the cove, then his traps on the first reef).
	# Re-pinned 2026-12-13 (la-foto): a third rule waits for him on the last island, so he may stand
	# on three islands of a run, and a second favour (his son's photo) follows the first.
	# Re-pinned 2026-12-13 (ramon-manglar): a fourth rule stands him on the mangrove when island 3 is
	# the mangrove key instead of the reef; island 3 is one or the other, so still three islands a run.
	# Re-pinned 2026-12-15 (el-reparto): a fifth rule stands him on the rocky key when island 3 is the
	# rocky key; island 3 is one of three, so still three islands a run.
	assert_eq(npc.max_per_run, 3)
	assert_eq(npc.spawn_rules.size(), 5)
	assert_eq(npc.spawn_rules[0].poi_id, TRAPS)
	assert_eq(npc.spawn_rules[1].route_id, &"esperanza_ii", "the cove's rule stands him by his boat")
	assert_true(npc.spawn_rules[2].last_island, "the last island's rule")
	assert_eq(npc.spawn_rules[3].chain_ids, [&"mangrove_maze"] as Array[StringName], "the mangrove's island 3")
	assert_eq(npc.spawn_rules[4].chain_ids, [&"rock_colony"] as Array[StringName], "the rocky key's island 3")
	# Re-pinned 2026-12-13 (las-nasas): his four traps come between the nasa and the photo.
	assert_eq(npc.quests.size(), 3, "the nasa, the traps, then the photo")
	assert_eq(npc.quests[0].id, QUEST)
	assert_false(npc.quests[0].repeatable, "once a run")
	assert_not_null(NpcLookData.of(RAMON), "his look file")
	assert_true(ContentValidator.validate(GameState.content).is_empty(), "the content still validates")


func test_the_favour_asks_for_two_driftwood_and_pays_a_lobster_and_two_rope() -> void:
	var quest: QuestData = _npc().quests[0]
	var asks: ConditionData = quest.steps[0].conditions[0]
	assert_eq(asks.kind, ConditionData.Kind.HAS_ITEM)
	assert_eq(asks.ref_id, &"driftwood")
	assert_eq(roundi(asks.amount), 2)
	assert_eq(asks.scope, ConditionData.Scope.ACTOR, "one player holds it: one player can do it alone")
	var takes: EffectData = quest.steps[0].on_complete[0]
	assert_eq([takes.kind, takes.ref_id, takes.count], [EffectData.Kind.TAKE_ITEM, &"driftwood", 2])
	var paid: Dictionary[StringName, int] = {}
	# Re-pinned 2026-12-10 (recetas-de-oficio): beside the two items he teaches the party one recipe.
	var taught: Array[StringName] = []
	for effect: EffectData in quest.rewards:
		if effect.kind == EffectData.Kind.TEACH_RECIPE:
			taught.append(effect.ref_id)
			continue
		assert_eq(effect.kind, EffectData.Kind.GIVE_ITEM)
		paid[effect.ref_id] = effect.count
	assert_eq(paid, {&"lobster": 1, &"rope": 2} as Dictionary[StringName, int])
	assert_eq(taught, [&"pescado_salao"] as Array[StringName])
	# A reef holds what he asks for: the chain's own driftwood.
	var chain := GameState.content.get_entry(&"chains", REEF) as ChainData
	var wood: int = 0
	for entry: SpawnEntryData in chain.ambient_resources:
		if entry.ref_id == &"driftwood":
			wood += entry.count.x
	assert_gte(wood, 2, "the reef's beach has the wood")


func test_every_line_has_its_english_and_fits_the_talk_panel() -> void:
	var talk := _dialogue(&"ramon_talk")
	assert_not_null(talk)
	assert_eq(talk.npc_id, RAMON)
	var seen: Dictionary[StringName, DialogueLineData] = {}
	var count: int = 0
	for state: DialogueStateData in talk.states:
		for line: DialogueLineData in state.lines:
			# la-esperanza: a state's variant may say some of the same lines (the same line, not a copy).
			if seen.get(line.id) == line:
				continue
			count += 1
			assert_false(seen.has(line.id), "%s is one line" % line.id)
			seen[line.id] = line
			assert_false(line.text_es.strip_edges().is_empty(), "%s has Spanish" % line.id)
			assert_false(line.text_en.strip_edges().is_empty(), "%s has English beside it" % line.id)
			assert_eq(line.text_es_soft.is_empty(), line.text_en_soft.is_empty(), "%s: a soft line has both languages" % line.id)
			for text: String in [line.text_es, line.text_en, line.text_es_soft, line.text_en_soft]:
				assert_lte(ScenePanel.wrap_count(text), NpcTalkPanel.MAX_LINES, "%s fits the panel: %s" % [line.id, text])
			var spoken: String = " %s " % line.text_es.to_lower()
			for word: String in TEXTBOOK:
				assert_false(spoken.contains(word), "%s speaks Cuban, not textbook: '%s'" % [line.id, word.strip_edges()])
			assert_false(spoken.contains("2021") or spoken.contains("1994"), "%s tells no date in digits" % line.id)
	assert_gte(count, 20)
	assert_lte(NpcTalkPanel.MAX_LINES, ScenePanel.MAX_LINES, "never more than the capture panel shows")


func test_the_states_hold_what_the_spec_counts() -> void:
	var talk := _talk()
	var sizes: Dictionary[StringName, int] = {}
	for state: DialogueStateData in talk.dialogue.states:
		# The plain entry of each state; a variant (la-esperanza: Ramón remembers the boat) is its own test.
		if state.conditions.is_empty():
			sizes[state.state] = state.lines.size()
	var intro: int = sizes[&"greet"] + sizes[&"ramon_la_nasa_offer"]
	assert_between(intro, 5, 7, "the first meeting is 5 to 7 lines")
	assert_gte(sizes[&"chat"], 6, "later talks rotate 6 or more")
	assert_gte(sizes[&"ramon_la_nasa_active"], 1)
	assert_gte(sizes[&"ramon_la_nasa_after"], 1)
	assert_eq(talk.line(&"ramon_la_nasa_active_1").text_es, "Sin los dos palos no arreglo ni una jaula de grillos.")
	assert_eq(talk.prompt_text("es"), "Hablar con Ramón")
	assert_eq(talk.prompt_text("en"), "Talk to Ramón")
	assert_eq(talk.prompt_text("es", true), "Darle la madera a Ramón")


func test_the_libreta_lines_fit_the_libreta_card() -> void:
	var lines := DeathLines.from_catalog(GameState.content, &"ramon_libreta")
	assert_eq(lines.count(NpcKeeper.LIBRETA_STATE), 3, "a pool of 3")
	for nth: int in 3:
		var line := lines.line_for(NpcKeeper.LIBRETA_STATE, nth, 0)
		for text: String in [line.text_es, line.text_en]:
			assert_false(text.is_empty())
			assert_lte(text.length(), LIBRETA_CHARS, "%s: %d characters" % [line.id, text.length()])
			assert_lte(SignNote.wrap_count(text), LIBRETA_WRAP, "%s wraps to fit" % line.id)


func test_the_rules_let_him_stand_on_the_first_reef_and_the_last_island() -> void:
	var npc := _npc()
	var stands: Array[int] = []
	for index: int in range(1, Journey.island_count() + 1):
		if NpcPlacement.rule_for(npc, Journey.island_id(index), index) != null:
			stands.append(index)
	# Re-pinned 2026-12-13 (la-foto): he also waits on the journey's last island.
	assert_eq(stands, [3, Journey.island_count()] as Array[int], "island 3: the first reef of the journey, and the last island")
	assert_eq(Journey.island_id(3), REEF)
	assert_null(NpcPlacement.rule_for(npc, &"coast_cay", 3), "never on another chain")
	# la-caleta: on the coast cay only when the island rolled his boat, and only as island 2.
	var cove: Array[StringName] = [&"raft", &"esperanza_ii"]
	assert_eq(NpcPlacement.rule_for(npc, &"coast_cay", 2, cove), npc.spawn_rules[1], "by La Esperanza II in the cove")
	assert_null(NpcPlacement.rule_for(npc, &"coast_cay", 2, [&"raft"] as Array[StringName]), "no boat, no Ramón in the cove")
	assert_null(NpcPlacement.rule_for(npc, &"coast_cay", 3, cove), "the cove is island 2's")
	assert_null(NpcPlacement.rule_for(GameState.content.get_entry(&"npcs", &"rodriguez") as NpcData, REEF, 3), "an NPC aboard a vessel never stands")


func test_his_cell_is_beside_the_traps_on_every_sampled_reef() -> void:
	var chain := GameState.content.get_entry(&"chains", REEF) as ChainData
	for seed_value: int in SEEDS:
		var island: GeneratedIsland = IslandSource.generated_island(chain, 3, seed_value, GameState.content)
		var anchor: Vector2i = NpcPlacement.anchor_of(island.pois, TRAPS)
		assert_ne(anchor, NpcPlacement.NO_CELL, "seed %d has the traps" % seed_value)
		var cell: Vector2i = NpcPlacement.cell_for(island.built, anchor)
		assert_ne(cell, NpcPlacement.NO_CELL, "seed %d places him" % seed_value)
		assert_ne(cell, anchor, "beside the traps, not on them")
		assert_lte(Vector2(cell - anchor).length(), 6.0, "seed %d: within a few cells of the traps (%s, %s)" % [seed_value, cell, anchor])
		assert_true(NpcPlacement.DRY.has(island.built.terrain.terrain_at(cell)), "on dry ground")
		assert_true(island.built.reachable_from(island.built.landing_cells()[0]).has(cell), "a player can walk to him")
		for pickup: Dictionary in island.built.pickups:
			assert_ne(pickup["cell"], cell, "never on a pick-up")
		assert_eq(NpcPlacement.cell_for(island.built, anchor), cell, "the same cell when asked again")
		# With no traps on the island he stands by the landing instead.
		var fallback: Vector2i = NpcPlacement.cell_for(island.built)
		assert_ne(fallback, NpcPlacement.NO_CELL)
		assert_gte(Vector2(fallback - island.built.landing_cells()[0]).length(), float(NpcPlacement.LANDING_GAP))
		assert_lte(Vector2(fallback - island.built.landing_cells()[0]).length(), 8.0, "beside the landing")


func test_the_first_talk_introduces_him_then_the_lines_rotate() -> void:
	var talk := _talk()
	var first: Dictionary = talk.talk(1, false)
	assert_true(first["first"])
	assert_false(first["paid"])
	var ids: Array[StringName] = first["lines"]
	assert_eq(ids.slice(0, 5), [&"ramon_greet_1", &"ramon_greet_2", &"ramon_greet_3", &"ramon_greet_4", &"ramon_greet_5"] as Array[StringName])
	assert_eq(ids.slice(5), [&"ramon_la_nasa_offer_1", &"ramon_la_nasa_offer_2"] as Array[StringName], "then he asks for the hand")
	assert_true(talk.has_met(1))
	var chats: Array[StringName] = []
	var closings: Array[StringName] = []
	for visit: int in 8:
		var later: Dictionary = talk.talk(1, false)
		assert_false(later["first"])
		assert_eq((later["lines"] as Array).size(), 2, "one line of talk, then his closing line")
		chats.append(later["lines"][0])
		closings.append(later["lines"][1])
	assert_eq(chats.slice(0, 7), [&"ramon_chat_1", &"ramon_chat_2", &"ramon_chat_3", &"ramon_chat_4", &"ramon_chat_5", &"ramon_chat_6", &"ramon_chat_7"] as Array[StringName], "each line once before any repeats")
	assert_eq(chats[7], &"ramon_chat_1", "then round again")
	assert_eq(closings[0], &"ramon_la_nasa_active_1", "without the wood: the cricket cage")
	assert_eq(closings[6], &"ramon_la_nasa_active_1", "six ways to say it before the first comes back")


func test_the_favour_is_done_once_and_changes_his_farewell() -> void:
	var talk := _talk()
	talk.talk(1, false)
	var paid: Dictionary = talk.talk(1, true)
	assert_true(paid["paid"])
	assert_true(talk.quest_done)
	# Re-pinned 2026-12-10 (recetas-de-oficio): Ramón also teaches salting the catch, in one more line.
	# Re-pinned 2026-12-13 (las-nasas): his traps are asked in turn right after the thanks, and his
	# farewell talks of them while they are still out.
	assert_eq(paid["lines"], [&"ramon_la_nasa_done_1", &"ramon_la_nasa_done_2", &"ramon_la_nasa_done_teach", &"ramon_la_nasa_done_3", &"ramon_las_nasas_offer_1", &"ramon_las_nasas_offer_2"] as Array[StringName])
	var again: Dictionary = talk.talk(1, true)
	assert_false(again["paid"], "never twice")
	assert_eq(again["lines"], [&"ramon_chat_1", &"ramon_las_nasas_active_1"] as Array[StringName], "his farewell is another line now")
	# A teammate who meets him after the party's favour is not asked for it.
	var teammate: Dictionary = talk.talk(2, true)
	assert_true(teammate["first"])
	assert_false(teammate["paid"])
	assert_eq((teammate["lines"] as Array).back(), &"ramon_la_nasa_met_after_1")
	assert_false((teammate["lines"] as Array).has(&"ramon_la_nasa_offer_1"))


func test_a_first_talk_never_takes_the_wood() -> void:
	var talk := _talk()
	var first: Dictionary = talk.talk(1, true)
	assert_true(first["first"])
	assert_false(first["paid"], "he asks before he takes")
	assert_false(talk.quest_done)


func test_two_players_rotate_on_their_own() -> void:
	var talk := _talk()
	talk.talk(1, false)
	talk.talk(2, false)
	assert_eq(talk.talk(1, false)["lines"][0], &"ramon_chat_1")
	assert_eq(talk.talk(1, false)["lines"][0], &"ramon_chat_2")
	assert_eq(talk.talk(2, false)["lines"][0], &"ramon_chat_1", "the second player starts at the first line")


func test_his_figure_is_made_of_tracked_parts_in_his_own_colours() -> void:
	var look := NpcLookData.of(RAMON)
	assert_eq(look.clothing.size(), PaletteSwap.SHADES)
	var frame: Texture2D = NpcLookData.frame_of(RAMON)
	assert_not_null(frame)
	assert_eq(frame.get_size(), Vector2(32.0, 32.0), "a player's frame")
	var image: Image = frame.get_image()
	var key: Image = ArtTuning.standard().player_ramps.get_image()
	var keys: Dictionary[int, bool] = {}
	for shade: int in PaletteSwap.SHADES:
		keys[PaletteSwap.rgb_key(key.get_pixel(shade, PaletteSwap.KEY_ROW))] = true
	var own: int = 0
	for y: int in image.get_height():
		for x: int in image.get_width():
			var texel: Color = image.get_pixel(x, y)
			if texel.a <= 0.0:
				continue
			assert_false(keys.has(PaletteSwap.rgb_key(texel)), "no key-ramp colour is left at %d,%d" % [x, y])
			if PaletteSwap.rgb_key(texel) == PaletteSwap.rgb_key(look.clothing[1]):
				own += 1
	assert_gt(own, 0, "his shirt is drawn in his own base colour")
	assert_same(NpcBody.portrait_of(_npc()), frame, "with no portrait of his own, the panel shows the figure")
