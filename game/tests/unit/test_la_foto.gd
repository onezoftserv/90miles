extends GutTest
## la-foto, the content and the pure rules (no shell): the photo from the blue raft is an item with
## its own icon, laid as a found page from island 4 beside the son's raft or an empty one, once a run
## and never doubled by a companion who finds texts; Ramón's second favour asks for it and pays the
## drum, the flag, the knot and himself (JOIN_PARTY, so no lot rolls him and the lot's count leaves
## him out); his last rule holds only on the journey's last island; NpcTalk takes later favours by
## list (the photo greeting and its ask at a first meeting, the hand-over later, the prompt naming
## it); the knot's run flag opens it in a profile; and his ending roles put his lines in the slots
## the spec names. One offline player through the shell is in test_la_foto_solo.gd, a host and a
## client in test_la_foto_net.gd.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const RAMON: StringName = &"ramon"
const PHOTO: StringName = &"foto_del_hijo"
const FAVOUR: StringName = &"ramon_la_foto"
const NASA: StringName = &"ramon_la_nasa"
const KNOT: StringName = &"nudo_pescador"
const FIRST_LINE_ES: String = "Rolandito. Mira cómo se ríe, el muy sinvergüenza. Nunca se quiso retratar serio."
const BEACH_ES: String = "Ramón se queda en la orilla con los pies en el agua y la foto en la mano. Al rato ya le preguntó a tres carros, a un cartero y a un perro."
const PIER_ES: String = "En el muelle Ramón le enseña la foto a to' el que pasa. Uno dice que a lo mejor: en una pizzería hay un flaco así, que come más de lo que vende."
const CHAIR_ES: String = "En la silla de Ramón 'tá la foto de un muchacho flaco riéndose en una balsa azul. Se ríe tanto que da pena 'tar triste al lao."
const LEFT_ES: String = "Ramón se quedó en el último cayo con su foto. Seguro que 'tá ahí todavía, preguntándole al mar, y ya el mar le saca el cuerpo."
const DECK_ES: String = "Al guardacostas Ramón no tiene que presentarse. «Otra vez tú, viejo». «Otra vez yo». Y le enseña la foto, por si acaso."
const BOAT_ES: String = "En el muelle alguien pregunta si es verdad que un viejo de Cojímar nos llevó un tramo en su bote. Es verdad. Él viró pa'trás, a seguir buscando."
## The plain pages each slot sits after.
const NINO_FIRST_ES: String = "Yunior es el primero en pisar la arena. Se vira pa' contar con los dedos, como le enseñaron en la escuela."
const DEVUELTO_DECK_ES: String = "La cubierta del guardacostas huele a petróleo y a café recalentado. Por lo menos no es de chícharo."
## A landing card's page is read in one go: Ramón's ending lines stay this short.
const PAGE_CHARS: int = 160

var perfil_path: String = UserTmp.path("test_la_foto_perfil.cfg")


func after_each() -> void:
	Journey.use(null)
	if FileAccess.file_exists(perfil_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(perfil_path))


func _npc() -> NpcData:
	return GameState.content.get_entry(&"npcs", RAMON) as NpcData


func _favour() -> QuestData:
	for quest: QuestData in _npc().quests:
		if quest.id == FAVOUR:
			return quest
	return null


func _talk() -> NpcTalk:
	return NpcTalk.create(_npc(), GameState.content, 5)


func _body() -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	body.player_input.enabled = false
	PeopleRig.empty_hands(body)
	return body


func _pages(ending: int, fates: Dictionary[StringName, int], flags: Array[StringName] = []) -> Array[String]:
	var raised: Dictionary[StringName, bool] = {}
	for flag: StringName in flags:
		raised[flag] = true
	var texts: Array[String] = []
	for page: Dictionary in EndingScene.pages(ending, GameState.content, "es", fates, DataEnums.Vessel.RAFT, 0, raised):
		texts.append(String(page["text"]))
	return texts


func _ramons(texts: Array[String]) -> Array[String]:
	var found: Array[String] = []
	for text: String in texts:
		if text in [BEACH_ES, PIER_ES, CHAIR_ES, LEFT_ES, DECK_ES, BOAT_ES]:
			found.append(text)
	return found


# --- the photo -------------------------------------------------------------------------------------

func test_the_photo_is_an_item_with_its_own_icon() -> void:
	var item := GameState.content.get_entry(&"items", PHOTO) as ItemData
	assert_not_null(item, "resources/items/foto_del_hijo.tres")
	if item == null:
		return
	assert_eq(item.category, ItemData.Category.ODDITY)
	assert_eq(item.spawn_weight, 0.0, "no loot table rolls it: it is laid as a found page")
	assert_true(item.kept_overboard, "a rider who falls into the sea keeps it")
	assert_not_null(item.sprite, "its own icon")
	assert_eq(item.get_display_name("es"), "Foto de la balsa azul")
	assert_false(item.name_en.is_empty() or item.description_en.is_empty())
	assert_string_contains(item.description_es, "«Pa' mi viejo. Nos vemos allá»")
	var raft := GameState.content.get_entry(&"pois", &"balsa_del_hijo") as PoiData
	assert_not_null(raft, "the son's raft, for an island that stands it")
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_the_photo_waits_for_island_four_and_lies_on_one_island() -> void:
	var table := FoundPageTable.standard()
	assert_eq(table.pages[0].item_id, &"receta_calafateo", "the recipe's row stays first")
	var rows: Array[FoundPage] = []
	for page: FoundPage in table.pages:
		if page.item_id == PHOTO:
			rows.append(page)
	assert_eq(rows.size(), 3)
	if rows.size() != 3:
		return
	# el-ciclon: the storm key has no empty raft and lays the photo at its wreck field.
	assert_eq([rows[0].poi_id, rows[1].poi_id, rows[2].poi_id], [&"balsa_del_hijo", &"balsa_vacia", &"campo_de_restos"], "beside the son's raft first, else an empty one, else the storm key's wreck field")
	for row: FoundPage in rows:
		assert_eq([row.from_island, row.islands_per_run, row.scaled_by_finds], [4, 1, false])
		assert_false(FoundPages.due(row, 3, [], 1.0), "never before island 4")
		assert_true(FoundPages.due(row, 4, [], 2.0), "island 4")
		assert_false(FoundPages.due(row, 5, [4], 2.0), "once a run, even with Tania finding texts")
		assert_true(FoundPages.due(row, 4, [4], 1.0), "again on the island it lay on when it loads again")
	var recipe: FoundPage = table.pages[0]
	assert_true(FoundPages.due(recipe, 4, [3], 2.0), "Tania still doubles the recipe's page")
	assert_false(FoundPages.due(recipe, 4, [3], 1.0))
	var plain := FoundPage.new()
	assert_eq([plain.from_island, plain.scaled_by_finds], [1, true], "a page that says nothing keeps the old rule")


func test_the_son_is_fiction_and_the_lines_fit() -> void:
	var talk := _talk()
	assert_eq(talk.line(&"ramon_la_foto_done_1").text_es, FIRST_LINE_ES)
	for text: String in [BEACH_ES, PIER_ES, CHAIR_ES, LEFT_ES, DECK_ES, BOAT_ES]:
		assert_lte(text.length(), PAGE_CHARS, "a short page: %s" % text)
	for state: StringName in [&"ending_beach", &"ending_pier", &"ending_chair", &"ending_left_behind", &"ending_deck", &"ending_boat"]:
		var ids: Array[StringName] = talk.state_lines(state, 1)
		assert_eq(ids.size(), 1, String(state))
		if ids.size() == 1:
			var line := talk.line(ids[0])
			assert_eq(line.speaker_id, &"narrator", "%s: the narrator tells it" % state)
			assert_lte(line.text_en.length(), PAGE_CHARS, "%s in English: a short page" % state)
	assert_eq(PeopleRig.new(self, "test_la_foto").check_dialogue(&"ramon_talk", RAMON) > 0, true)


# --- the favour ------------------------------------------------------------------------------------

func test_his_second_favour_asks_for_the_photo_and_pays_drum_flag_knot_and_himself() -> void:
	var npc := _npc()
	# Re-pinned 2026-12-13 (las-nasas): his traps come second, the photo last.
	assert_eq(npc.quests.size(), 3)
	assert_eq(npc.quests[0].id, NASA, "the nasa stays his first")
	assert_eq(npc.quests[2].id, FAVOUR, "the photo his last")
	var favour := _favour()
	assert_not_null(favour)
	if favour == null:
		return
	assert_eq([favour.name_es, favour.name_en], ["La foto", "The photo"])
	assert_eq(favour.steps.size(), 1)
	var asks: ConditionData = favour.steps[0].conditions[0]
	assert_eq([asks.kind, asks.ref_id, roundi(asks.amount), asks.scope], [ConditionData.Kind.HAS_ITEM, PHOTO, 1, ConditionData.Scope.ACTOR])
	var takes: EffectData = favour.steps[0].on_complete[0]
	assert_eq([takes.kind, takes.ref_id], [EffectData.Kind.TAKE_ITEM, PHOTO])
	var pays: Array = []
	for effect: EffectData in favour.rewards:
		pays.append([effect.kind, effect.ref_id])
	assert_eq(pays, [
		[EffectData.Kind.GIVE_ITEM, &"bidon"],
		[EffectData.Kind.SET_FLAG, &"ramon_photo"],
		[EffectData.Kind.UNLOCK_KEEPSAKE, KNOT],
		[EffectData.Kind.JOIN_PARTY, RAMON],
	])
	assert_not_null(GameState.content.get_entry(&"items", KNOT) as KeepsakeData, "the knot is a keepsake")
	assert_true(EffectLine.HANDLED.has(EffectData.Kind.UNLOCK_KEEPSAKE), "the card says nothing of it")


func test_he_joins_by_his_favour_never_by_the_lot() -> void:
	var npc := _npc()
	assert_not_null(npc.companion, "a companion block: his flask and one seat")
	assert_eq(npc.companion.seats, 1)
	assert_gt(npc.companion.flask_max, 0.0)
	assert_true(npc.companion.abilities.is_empty(), "no skill")
	assert_true(CompanionLot.joins_by_favour(npc))
	assert_false(CompanionLot.counts(npc), "the lot's three leave him out")
	assert_null(CompanionLot.lot_rule(npc))
	var papo := GameState.content.get_entry(&"npcs", &"papo") as NpcData
	assert_false(CompanionLot.joins_by_favour(papo), "Papo joins on a talk")
	assert_true(CompanionLot.counts(papo))
	assert_false(CompanionLot.counts(GameState.content.get_entry(&"npcs", &"mirta") as NpcData), "no block, not counted")
	for run_seed: int in [1, 2, 3, 20, 77, 400]:
		assert_false(CompanionLot.plan_for(run_seed, GameState.content).has(RAMON), "seed %d's lot has no Ramón" % run_seed)
	assert_eq(npc.ending_flags, [&"rode_with_ramon", &"ramon_photo", &"companion_ramon_alive", &"companion_ramon_left_behind"] as Array[StringName])


func test_his_last_rule_holds_only_on_the_last_island() -> void:
	var npc := _npc()
	var last: NpcSpawnRuleData = npc.spawn_rules[2]
	assert_true(last.last_island)
	assert_eq(last.min_island, 3)
	var count: int = Journey.island_count()
	assert_eq(NpcPlacement.rule_for(npc, Journey.island_id(count), count), last, "the journey's last island")
	assert_null(NpcPlacement.rule_for(npc, Journey.island_id(count - 1), count - 1), "not the one before")
	# A journey of four: the fourth is the last.
	var short := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	short.islands = [&"sandbar", &"coast_cay", &"reef_traps", &"reef_traps"] as Array[StringName]
	short.island_miles = PackedInt32Array([0, 6, 20, 40])
	short.act_starts = PackedInt32Array([1])
	Journey.use(short)
	assert_eq(NpcPlacement.rule_for(npc, &"reef_traps", 4), last)
	assert_eq(NpcPlacement.rule_for(npc, &"reef_traps", 3), npc.spawn_rules[0], "island 3 keeps his traps")
	# A journey of two whose last is the coast cay: below his island range, and no boat in the cove.
	short.islands = [&"sandbar", &"coast_cay"] as Array[StringName]
	short.island_miles = PackedInt32Array([0, 6])
	assert_null(NpcPlacement.rule_for(npc, &"coast_cay", 2, [&"raft"] as Array[StringName]))
	var plain := NpcSpawnRuleData.new()
	assert_false(plain.last_island, "a rule that says nothing holds anywhere in its range")


func test_a_first_meeting_with_the_photo_greets_it_and_asks_for_it() -> void:
	var talk := _talk()
	var body := _body()
	body.inventory.add(PHOTO, 1)
	assert_eq(talk.payable(body), _favour(), "the photo pays his second favour")
	var met: Dictionary = talk.talk(1, true, body)
	assert_true(met["first"])
	assert_false(met["paid"], "a first talk never takes it")
	assert_eq(met["lines"], [&"ramon_greet_photo_1", &"ramon_greet_photo_2", &"ramon_la_foto_offer_1"] as Array[StringName], "he sees it, then asks for it")
	assert_eq(body.inventory.count_id(PHOTO), 1)
	var paid: Dictionary = talk.talk(1, true, body)
	assert_true(paid["paid"])
	assert_eq(paid["quest"], FAVOUR)
	assert_eq(paid["lines"], [&"ramon_la_foto_done_1", &"ramon_la_foto_done_2", &"ramon_la_foto_done_3", &"ramon_la_foto_done_4"] as Array[StringName])
	assert_true(talk.is_done(FAVOUR))
	assert_false(talk.quest_done, "the nasa is still open")
	assert_true(talk.quest_open())
	assert_eq(talk.later_done(), [FAVOUR] as Array[StringName])
	assert_eq(talk.done_flag(_favour()), &"ramon_la_foto_done")
	assert_eq(talk.done_flag(), &"ramon_la_nasa_done", "the first favour's flag by default")
	assert_null(talk.payable(body), "done once a run")
	var after: Dictionary = talk.talk(1, true, body)
	assert_false(after["paid"])
	assert_eq(after["lines"].size(), 2, "a chat line and one about the open nasa")
	assert_string_starts_with(String(after["lines"][0]), "ramon_chat_")


func test_with_both_in_hand_he_asks_for_the_photo_then_pays_in_his_list_order() -> void:
	var talk := _talk()
	var body := _body()
	body.inventory.add(PHOTO, 1)
	body.inventory.add(&"driftwood", 2)
	var met: Dictionary = talk.talk(1, true, body)
	assert_eq(met["lines"].slice(-1), [&"ramon_la_foto_offer_1"] as Array[StringName], "the photo's ask, even with the wood in hand")
	assert_eq(talk.payable(body), talk.quest, "the first open favour in his list")
	assert_eq(talk.prompt_text("es", true, talk.payable(body)), "Darle la madera a Ramón")
	assert_eq(talk.talk(1, true, body)["quest"], NASA, "the first hold pays the trap")
	assert_eq(talk.payable(body), _favour())
	assert_eq(talk.prompt_text("es", true, talk.payable(body)), "Darle la foto a Ramón")
	assert_eq(talk.prompt_text("en", true, talk.payable(body)), "Give Ramón the photo")
	assert_eq(talk.talk(1, true, body)["quest"], FAVOUR, "the second pays the photo")
	assert_null(talk.payable(body))
	assert_eq(talk.prompt_text("es", talk.can_pay(body), talk.payable(body)), "Hablar con Ramón")


func test_without_a_player_only_the_first_favour_is_paid() -> void:
	var talk := _talk()
	talk.mark_met(2)
	var paid: Dictionary = talk.talk(2, true)
	assert_eq(paid["quest"], NASA, "an older caller pays the first favour")
	assert_false(talk.talk(2, true)["paid"], "and never a later one")
	assert_null(talk.payable(null))
	var first := _talk()
	var plain: Dictionary = first.talk(3, false, _body())
	assert_eq(plain["lines"].slice(-2), [&"ramon_la_nasa_offer_1", &"ramon_la_nasa_offer_2"] as Array[StringName], "no photo: the nasa's ask as before")
	assert_false(plain["lines"].has(&"ramon_greet_photo_1"))


func test_a_favour_done_elsewhere_is_told_by_id() -> void:
	var talk := _talk()
	talk.set_done(FAVOUR, true)
	assert_true(talk.is_done(FAVOUR))
	assert_false(talk.quest_done)
	talk.quest_done = true
	assert_true(talk.is_done(NASA), "the first favour's property writes the same set")
	talk.set_done(FAVOUR, false)
	assert_false(talk.is_done(FAVOUR))
	assert_null(talk.favour(&"no_such_favour"))
	talk.set_done(&"", true)
	assert_eq(talk.later_done(), [] as Array[StringName], "an empty id marks nothing")


# --- the knot --------------------------------------------------------------------------------------

func test_the_knots_flag_opens_it_in_a_profile_once() -> void:
	assert_eq(Recuerdos.unlock_flag(KNOT), &"keepsake_nudo_pescador")
	var perfil := Perfil.load_from(perfil_path)
	assert_false(perfil.has_keepsake(KNOT))
	assert_eq(Recuerdos.open_from_flags(perfil, {} as Dictionary[StringName, bool]), [] as Array[StringName], "no flags, nothing")
	var flags: Dictionary[StringName, bool] = {Recuerdos.unlock_flag(KNOT): true, &"keepsake_no_such_thing": true, &"ramon_photo": true}
	assert_eq(Recuerdos.open_from_flags(perfil, flags), [KNOT] as Array[StringName], "the knot, and nothing for an id that is no keepsake")
	assert_true(perfil.has_keepsake(KNOT))
	assert_true(Perfil.load_from(perfil_path).has_keepsake(KNOT), "saved for good")
	assert_eq(Recuerdos.open_from_flags(perfil, flags), [] as Array[StringName], "held already")
	var knot := GameState.content.get_entry(&"items", KNOT) as KeepsakeData
	assert_eq(knot.unlock_hint_es, "Cruza tres veces en balsa, o llévale a Ramón la foto de su hijo.")
	assert_eq(knot.unlock_count, 3, "the three raft crossings still open it")


# --- the endings -----------------------------------------------------------------------------------

func test_arrived_he_stands_on_the_beach_of_todos_and_el_nino_and_at_the_pier() -> void:
	var arrived: Dictionary[StringName, int] = {RAMON: EndingRoleData.NpcEndState.ARRIVED}
	var todos := _pages(DataEnums.Ending.TODOS, arrived, [&"ramon_photo", &"companion_ramon_alive"])
	assert_eq(_ramons(todos), [BEACH_ES] as Array[String], "Todos: the beach")
	var nino := _pages(DataEnums.Ending.EL_NINO, arrived, [&"ramon_photo", &"companion_ramon_alive"])
	assert_eq(_ramons(nino), [BEACH_ES] as Array[String], "El Niño: the beach")
	assert_eq(nino.find(BEACH_ES), nino.find(NINO_FIRST_ES) + 1, "right after Yunior sets foot on the sand")
	var lql := _pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, arrived, [&"ramon_photo", &"companion_ramon_alive", &"rode_with_ramon"])
	assert_eq(_ramons(lql), [PIER_ES] as Array[String], "Los que llegamos: the pier, and no mention of his boat")
	assert_eq(_ramons(_pages(DataEnums.Ending.SOLO, arrived)), [] as Array[String], "Solo has no slot for him")


func test_lost_he_leaves_an_empty_chair_two_ways() -> void:
	var died := _pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, {RAMON: EndingRoleData.NpcEndState.DIED} as Dictionary[StringName, int], [&"ramon_photo"])
	assert_eq(_ramons(died), [CHAIR_ES] as Array[String])
	var left := _pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, {RAMON: EndingRoleData.NpcEndState.LEFT_BEHIND} as Dictionary[StringName, int], [&"ramon_photo", &"companion_ramon_left_behind"])
	assert_eq(_ramons(left), [LEFT_ES] as Array[String])
	assert_eq(_ramons(_pages(DataEnums.Ending.TODOS, {RAMON: EndingRoleData.NpcEndState.DIED} as Dictionary[StringName, int])), [] as Array[String], "no beach for one who did not arrive")


func test_on_the_cutter_he_needs_no_introduction() -> void:
	var aboard: Dictionary[StringName, int] = {RAMON: EndingRoleData.NpcEndState.ANY}
	var devuelto := _pages(DataEnums.Ending.DEVUELTO, aboard, [&"ramon_photo", &"companion_ramon_alive"])
	assert_eq(_ramons(devuelto), [DECK_ES] as Array[String])
	assert_eq(devuelto.find(DECK_ES), devuelto.find(DEVUELTO_DECK_ES) + 1, "right after the deck's smell")
	assert_eq(_ramons(_pages(DataEnums.Ending.DEVUELTO, aboard, [&"ramon_photo"])), [] as Array[String], "lost before the cutter: nothing")
	assert_eq(_ramons(_pages(DataEnums.Ending.DEVUELTO, {} as Dictionary[StringName, int])), [] as Array[String], "never with the party: nothing")


func test_his_boat_is_remembered_at_the_pier_when_he_never_came() -> void:
	var none: Dictionary[StringName, int] = {}
	var rode := _pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, none, [&"rode_with_ramon"])
	assert_eq(_ramons(rode), [BOAT_ES] as Array[String], "the mention at the pier")
	assert_eq(_ramons(_pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, none, [&"rode_with_ramon", &"ramon_photo"])), [] as Array[String], "not once he came along")
	assert_eq(_ramons(_pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, none)), [] as Array[String], "not when nobody rode it")
	assert_eq(_ramons(_pages(DataEnums.Ending.TODOS, none, [&"rode_with_ramon"])), [] as Array[String], "only in Los que llegamos")
