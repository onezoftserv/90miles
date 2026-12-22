extends GutTest
## cada-cosa-sirve (crafting-inventory "Every item has a use and says it", "The tire's sandals", "The
## expired pills", "One horn is enough", inventory-hud "Item card"), with exactly 1 player, offline.
## The first two tests read every item of the game: a new one with nothing to do, or that says
## nothing about itself, fails here with its name.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const R := ItemUser.Reason
const TAGS_READ: Array[DataEnums.ItemTag] = [DataEnums.ItemTag.TINDER, DataEnums.ItemTag.FUEL]
## Items one table names as what they are for, by the table that reads them.
const READ_BY: Dictionary[StringName, String] = {
	&"mapa_sin_norte": "secret_tuning: with the broken compass, the way to the secret cay",
	&"fardo": "fardo_tuning: its owners look for it and tow whoever hands it over",
	&"net_tangled": "food_tuning: a hold untangles it into the net",
	&"caldero": "caldero: the pot",
	&"carnada_dormida": "creatures' counters: puts them to sleep",
	&"wreck_battery": "radio, GPS and the boatman",
	&"carta_de_caridad": "the captain reads it at the capture (beat_la_captura)",
	&"guao": "a trap: it burns whoever picks it",
	&"cuc_coin": "npc_trade_values: worth points to a trader",
}

var session: CoopSession = null
var me: PlayerBody = null


func before_each() -> void:
	NetManager.start_solo()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()


func after_each() -> void:
	EffectApplier.roll = Callable()
	NetManager.leave()


func _items() -> Array[ItemData]:
	var found: Array[ItemData] = []
	for id: StringName in GameState.content.list_ids(&"items"):
		found.append(GameState.content.get_entry(&"items", id) as ItemData)
	return found


func _slot_of(item_id: StringName) -> int:
	for i: int in me.inventory.slots.size():
		if me.inventory.slots[i].item_id == item_id:
			return i
	return -1


# What recipes, routes, quests, companions and other items' uses ask for, by item id.
func _asked_for() -> Dictionary[StringName, bool]:
	var asked: Dictionary[StringName, bool] = {}
	for id: StringName in GameState.content.list_ids(&"recipes"):
		var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
		for input: StringName in recipe.inputs:
			asked[input] = true
	for id: StringName in GameState.content.list_ids(&"routes"):
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		for step: CareStepData in route.care_steps:
			for item_id: StringName in step.item_ids:
				asked[item_id] = true
		_conditions(route.requirements, asked)
		_conditions(route.rider_requirements, asked)
	for id: StringName in GameState.content.list_ids(&"npcs"):
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		for quest: QuestData in npc.quests:
			for step: QuestStepData in quest.steps:
				_conditions(step.conditions, asked)
	for item: ItemData in _items():
		for use: ItemUseData in item.uses:
			_conditions(use.conditions, asked)
	var boatman := load("res://resources/npc_boatman_yoyo.tres") as Resource
	for part: StringName in boatman.get(&"accepted_parts"):
		asked[part] = true
	return asked


func _conditions(conditions: Array[ConditionData], asked: Dictionary[StringName, bool]) -> void:
	for condition: ConditionData in conditions:
		if condition == null:
			continue
		if condition.kind == ConditionData.Kind.HAS_ITEM or condition.kind == ConditionData.Kind.ITEM_IN_HAND:
			asked[condition.ref_id] = true
		var children: Array[ConditionData] = []
		for child: DataPart in condition.children:
			children.append(child as ConditionData)
		_conditions(children, asked)


func test_every_item_does_something() -> void:
	var asked: Dictionary[StringName, bool] = _asked_for()
	var idle: PackedStringArray = []
	for item: ItemData in _items():
		var tagged: bool = item.tags.any(func(tag: DataEnums.ItemTag) -> bool: return TAGS_READ.has(tag))
		if item is KeepsakeData or item is TextData or not item.uses.is_empty() or not item.capabilities.is_empty() or not item.modifiers.is_empty() \
				or tagged or asked.has(item.id) or READ_BY.has(item.id):
			continue
		idle.append(String(item.id))
	assert_eq(idle.size(), 0, "nothing in the game uses: %s" % ", ".join(idle))


func test_every_item_says_what_it_is_for() -> void:
	var silent: PackedStringArray = []
	for item: ItemData in _items():
		var keepsake := item as KeepsakeData
		if item is TextData:
			continue
		if (item.description_es.is_empty() or item.description_en.is_empty()) and (keepsake == null or keepsake.effect_es.is_empty() or keepsake.effect_en.is_empty()):
			silent.append(String(item.id))
	assert_eq(silent.size(), 0, "no words on the card of: %s" % ", ".join(silent))


func test_a_keepsakes_card_says_its_effect() -> void:
	var tuning := load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning
	var medal := GameState.content.get_entry(&"items", &"medalla_caridad") as KeepsakeData
	for locale: String in ["es", "en"]:
		var card: ItemCardText = ItemCardText.build(medal, null, me, tuning, HudText.load_default(), locale)
		var effect: String = medal.effect_en if locale == "en" else medal.effect_es
		assert_string_contains(" ".join(card.lines), effect, "%s: what the medal does" % locale)


func test_solo_a_tire_becomes_sandals_with_no_bench() -> void:
	me.inventory.add(&"tire", 1)
	assert_eq(ItemUser.check(me, _slot_of(&"tire"), 0), R.CONDITION, "it wants a blade and a rope")
	me.inventory.add(&"knife", 1)
	assert_eq(ItemUser.check(me, _slot_of(&"tire"), 0), R.CONDITION, "and a rope")
	me.inventory.add(&"rope", 1)
	assert_true(session.use_for(CoopSession.HOST_ID, _slot_of(&"tire"), 0, 0))
	assert_eq(me.inventory.count_id(&"sandals"), 1)
	assert_eq(me.inventory.count_id(&"tire") + me.inventory.count_id(&"rope"), 0, "the tire and the rope are spent")
	assert_eq(me.inventory.count_id(&"knife"), 1)


func _swallow(dice: float) -> void:
	EffectApplier.roll = func() -> float: return dice
	me.inventory.add(&"pastillas_vencidas", 1)
	assert_true(session.use_for(CoopSession.HOST_ID, _slot_of(&"pastillas_vencidas"), 0, 0))
	assert_eq(me.inventory.count_id(&"pastillas_vencidas"), 0, "swallowed")


func test_solo_the_pills_heal_do_nothing_or_harm() -> void:
	me.meters.health = 40.0
	_swallow(0.2)
	assert_almost_eq(me.meters.health, 70.0, 0.01, "half the time they pick you up")
	_swallow(0.55)
	assert_true(me.meters.has_status(DataEnums.Status.POISON), "now and then they make you sick")
	me.meters.set_status(DataEnums.Status.POISON, false)
	_swallow(0.9)
	assert_almost_eq(me.meters.health, 70.0, 0.01, "the rest they do nothing")
	assert_false(me.meters.has_status(DataEnums.Status.POISON))


func test_solo_a_medico_never_takes_the_bad_one() -> void:
	me.background_id = &"medico"
	me.meters.health = 40.0
	_swallow(0.55)
	assert_false(me.meters.has_status(DataEnums.Status.POISON), "a doctor reads the label")


func test_solo_a_second_conch_leaves_no_second_horn() -> void:
	me.meters.hunger = 10.0
	me.inventory.add(&"conch", 2)
	for i: int in 2:
		assert_true(session.use_for(CoopSession.HOST_ID, _slot_of(&"conch"), 0, 0))
	assert_eq(me.inventory.count_id(&"conch"), 0)
	assert_eq(me.inventory.count_id(&"conch_horn"), 1, "one horn is enough")


func test_solo_the_ration_book_lights_a_fire() -> void:
	me.inventory.add(&"ration_book", 1)
	assert_eq(me.inventory.count_tag(DataEnums.ItemTag.TINDER), 1, "its pages are tinder")
