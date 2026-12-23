extends GutTest
## lo-que-dice-la-tarjeta, the words and the data with no run: every sentence that a food, a water or a
## medicine says is held against the data that decides it: who takes the sleepy bait, what opens a can,
## where the mango and the sugar come from, what a cracked coconut loses, what aloe cures, what is drunk
## at sea; every fresh water goes in a companion's flask; and a drink does to a downed teammate what it
## does to whoever drinks it.

const M := DataEnums.Meter
const S := DataEnums.Status
const K := EffectData.Kind


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


func _creature(id: StringName) -> CreatureData:
	return GameState.content.get_entry(&"creatures", id) as CreatureData


# What a use does to whoever it goes on, but standing them up: "kind meter status amount over".
func _done(use: ItemUseData) -> PackedStringArray:
	var out := PackedStringArray()
	for effect: EffectData in use.effects:
		if effect.kind != K.REVIVE:
			out.append("%d %d %d %.1f %.1f" % [effect.kind, effect.meter, effect.status, effect.amount, effect.duration_s])
	return out


func test_a_drink_given_does_what_the_same_drink_taken_does() -> void:
	var checked: int = 0
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := _item(id)
		var given: int = UsePlan.first_reviving_use(item, true)
		if given < 0:
			continue
		checked += 1
		assert_eq(_done(item.uses[given]), _done(item.uses[0]), "%s, on a downed teammate" % id)
	assert_gte(checked, 7, "coconut, suero and every fresh water")


func test_every_companion_takes_every_fresh_water_that_stands_a_player_up() -> void:
	var companions: int = 0
	for id: StringName in GameState.content.list_ids(&"npcs"):
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		if npc.companion == null or npc.companion.flask_max <= 0.0:
			continue
		companions += 1
		for item_id: StringName in GameState.content.list_ids(&"items"):
			if UsePlan.first_reviving_use(_item(item_id), true) >= 0:
				assert_gt(CompanionVitals.fill_of(npc.companion, item_id), 0.0, "%s takes %s" % [id, item_id])
		for item_id: StringName in [&"agua_hervida", &"bolsa_de_agua"]:
			assert_eq(CompanionVitals.fill_of(npc.companion, item_id), CompanionVitals.fill_of(npc.companion, &"rain_cup"), "%s: %s as a cup of rain" % [id, item_id])
		for item_id: StringName in [&"agua_de_piscina", &"seawater_cup"]:
			assert_eq(CompanionVitals.fill_of(npc.companion, item_id), 0.0, "%s takes no %s" % [id, item_id])
	assert_eq(companions, 10)


func test_every_companion_refuses_with_a_true_reason() -> void:
	# They eat what is turning and refuse what is rotten, so no refusal blames the turning; and the red
	# tide has its own line, since what it spoils is neither raw, rotten nor unknown.
	for id: StringName in GameState.content.list_ids(&"npcs"):
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		if npc.companion == null or not npc.companion.has_meters:
			continue
		var tide: Array[DialogueLineData] = []
		for data: DialogueData in _talks_of(id):
			for state: DialogueStateData in data.states:
				if state.state == CompanionKeeper.FOOD_RED_TIDE:
					tide.append_array(state.lines)
				if state.state != CompanionKeeper.FOOD_REFUSED:
					continue
				for line: DialogueLineData in state.lines:
					for word: String in ["pasao", "pasado", "pasá", "turning", "fresco", "fresh"]:
						assert_false((line.text_es + " " + line.text_en).to_lower().contains(word), "%s: %s" % [line.id, word])
		assert_eq(tide.size(), 1, "%s has a word for the red tide" % id)
		for line: DialogueLineData in tide:
			assert_string_contains(line.text_es, "marea roja")
			assert_string_contains(line.text_en, "red tide")


func _talks_of(npc_id: StringName) -> Array[DialogueData]:
	var talks: Array[DialogueData] = []
	for id: StringName in GameState.content.list_ids(&"dialogue"):
		var data := GameState.content.get_entry(&"dialogue", id) as DialogueData
		if data != null and data.npc_id == npc_id:
			talks.append(data)
	return talks


func test_the_bait_names_exactly_who_dozes_off_with_it() -> void:
	var takers: Array[StringName] = []
	var bait := _item(&"carnada_dormida")
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := _creature(id)
		if data != null and Feeding.counter_for(data, bait) != null:
			takers.append(id)
	takers.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	assert_eq(takers, [&"crab_nest", &"fisherman_dog", &"reef_shark", &"tiburon_toro"] as Array[StringName])
	for named: Array in [["cangrejera", "crab nest"], ["perro del pescador", "fisherman's dog"], ["tiburón de arrecife", "reef shark"], ["tiburón toro", "bull shark"]]:
		assert_string_contains(bait.description_es.to_lower(), named[0])
		assert_string_contains(bait.description_en.to_lower(), named[1])
	assert_false(_item(&"hongo_playa").description_es.contains("cualquiera"), "not just anything")
	assert_false(_item(&"hongo_playa").description_en.contains("anything"))


func test_the_can_names_everything_that_opens_it() -> void:
	var can := _item(&"canned_food")
	var openers: int = 0
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := _item(id)
		if not item.capabilities.has(DataEnums.Capability.OPEN_CAN):
			continue
		openers += 1
		# "Cuchillo del abuelo" is a knife: one of the two words the card says is in every opener's name.
		var named: Array[String] = ["cuchillo", "alicate"]
		assert_true(named.any(func(word: String) -> bool: return item.name_es.to_lower().contains(word) and can.description_es.contains(word)), "%s opens it" % id)
		named = ["knife", "pliers"]
		assert_true(named.any(func(word: String) -> bool: return item.name_en.to_lower().contains(word) and can.description_en.contains(word)), "%s opens it" % id)
	assert_eq(openers, 3)


func test_a_cracked_coconut_says_what_is_lost() -> void:
	var coco := _item(&"coco")
	var whole: Dictionary[int, float] = _gains(coco.uses[0])
	var cracked: Dictionary[int, float] = _gains(coco.uses[2])
	assert_true(coco.uses[2].conditions.is_empty())
	assert_false(cracked.has(M.HUNGER), "the meat is lost")
	assert_between(cracked[M.THIRST] / whole[M.THIRST], 0.6, 0.7, "two thirds of the water, not half")
	assert_string_contains(coco.description_es, "la masa se pierde")
	assert_string_contains(coco.description_en, "loses the meat")
	assert_false(coco.description_es.contains("media agua"))
	assert_false(coco.description_en.contains("half"))


func _gains(use: ItemUseData) -> Dictionary[int, float]:
	var gains: Dictionary[int, float] = {}
	for effect: EffectData in use.effects:
		if effect.kind == K.METER_ADD:
			gains[effect.meter] = gains.get(effect.meter, 0.0) + effect.amount
	return gains


func test_aloe_promises_only_the_sting_it_cures() -> void:
	var stingers: Array[StringName] = []
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := _creature(id)
		for effect: EffectData in data.contact_effects if data != null else []:
			if effect.kind == K.APPLY_STATUS and effect.status == S.POISON:
				stingers.append(id)
	assert_true(stingers.has(&"hormigas"), "the ants' sting is a poison")
	assert_false(UsePlan.cured_statuses(_item(&"aloe").uses[0]).has(S.POISON), "which aloe does not cure")
	assert_true(UsePlan.cured_statuses(_item(&"aloe").uses[0]).has(S.STUNG))
	assert_string_contains(_item(&"aloe").description_es, _creature(&"aguaviva").name_es.to_lower())
	assert_string_contains(_item(&"aloe").description_en, _creature(&"aguaviva").name_en.to_lower())


func test_nothing_names_a_place_it_may_not_be_from() -> void:
	# The rum also comes from the tax yacht, the wedding, the domino's box and the committee; the cup of a
	# well, from the queue at the village's too, so its card promises no lighthouse and no lack of a line.
	var places: Dictionary[StringName, Array] = {
		&"mango": ["faro", "lighthouse"],
		&"azucar": ["carguero", "freighter"],
		&"rum": ["barco", "bodega", "boat", "hold"],
		&"well_cup": ["faro", "sin cola", "no hay que", "lighthouse", "no line", "don't have to"],
	}
	for id: StringName in places:
		var item := _item(id)
		for place: String in places[id]:
			assert_false((item.description_es + item.description_en).to_lower().contains(place), "%s is also got elsewhere: %s" % [id, place])
	var queue := GameState.content.get_entry(&"set_pieces", &"la_cola") as SetPieceData
	assert_true(queue.choices.any(func(choice: ChoiceData) -> bool:
		return choice.effects.any(func(effect: EffectData) -> bool: return effect.kind == K.GIVE_ITEM and effect.ref_id == &"well_cup")), "the queue gives the well's cup")


func test_the_tip_for_the_thirsty_is_one_that_helps() -> void:
	# At sea the host refuses every use of what is carried, so filling the bag saves nobody there.
	var body := autofree((load("res://scenes/player/player.tscn") as PackedScene).instantiate()) as PlayerBody
	add_child(body)
	body.inventory.add(&"rain_cup", 1)
	assert_eq(UsePlan.actor_reason(body, true, 0, 0), ItemUser.Reason.AT_SEA)
	remove_child(body)
	var tips := DeathLines.from_catalog(GameState.content, DeathLines.TIPS_ID)
	var said: DialogueLineData = null
	for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", &"death_tips") as DialogueData).states:
		for line: DialogueLineData in state.lines:
			if line.id == &"tip_thirst_2":
				said = line
	assert_gte(tips.count(&"thirst"), 2, "and those of la-misma-piedra")
	assert_string_contains(said.text_es, "antes de zarpar")
	assert_string_contains(said.text_en, "before you set off")
	for vessel: String in ["pomo", "jug"]:
		assert_false((said.text_es + said.text_en).contains(vessel), "no %s to fill: it is drunk ashore" % vessel)
