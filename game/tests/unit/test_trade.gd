extends GutTest
## trade: the content and the rules. Items carry a trade value (their own, else their category's),
## prices follow a trader's wariness, the player pays in units of what they hold out, and the three
## traders are data with handwritten lines. Then exactly 1 player, offline, through the shell:
## the panel follows a talk, the host takes and gives, a gift calms, and every refusal is told.

const RAMON: StringName = &"ramon"
const TRADERS: Array[StringName] = [&"ramon", &"mirta", &"tito"]
const STEP_S: float = 1.0 / 60.0

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_trade")
	rig.before()


func after_each() -> void:
	rig.after()


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


func test_food_and_junk_both_have_a_trade_value() -> void:
	var values := TradeValues.standard()
	assert_gt(values.value_of(_item(&"coco")), 0, "water is worth something")
	assert_gt(values.value_of(_item(&"fish_cooked")), 0, "food is worth something")
	assert_gt(values.value_of(_item(&"nails")), 0, "junk is worth something")
	assert_eq(values.value_of(_item(&"cuc_coin")), _item(&"cuc_coin").trade_value, "an item's own value wins")
	assert_gt(values.value_of(_item(&"cuc_coin")), values.value_of(_item(&"nails")), "a coin is worth more than a nail")
	assert_gt(values.value_of(_item(&"ration_book")), 0)
	assert_eq(values.value_of(null), 0)
	var worthless := ItemData.new()
	worthless.category = ItemData.Category.FOOD
	worthless.trade_value = -1
	assert_eq(values.value_of(worthless), 0, "below 0: worth nothing to anyone")
	var secret := ItemData.new()
	secret.conceal_radius_tiles = 2.0
	secret.trade_value = 9
	assert_eq(values.value_of(secret), 0, "a concealed item is never traded")
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := _item(id)
		if item.category == ItemData.Category.KEEPSAKE or item.category == ItemData.Category.TEXT:
			if item.trade_value == 0:
				assert_eq(values.value_of(item), 0, "%s: a keepsake or a text has no category value" % id)


func test_the_sums_of_a_trade() -> void:
	assert_eq(TradeRules.price(4, 0.0, 0.5), 4, "not wary: the plain price")
	assert_eq(TradeRules.price(4, 1.0, 0.5), 6, "fully wary: half as much again")
	assert_eq(TradeRules.price(4, 0.5, 0.5), 5)
	assert_eq(TradeRules.price(3, 0.5, 0.5), 4, "rounded up")
	assert_eq(TradeRules.units_for(5, 2), 3, "no change is given")
	assert_eq(TradeRules.units_for(4, 2), 2)
	assert_eq(TradeRules.units_for(4, 5), 1)
	assert_eq(TradeRules.units_for(4, 0), 0, "a worthless unit pays nothing")
	assert_almost_eq(TradeRules.calmed(0.6, 2, 0.1), 0.4, 0.0001)
	assert_eq(TradeRules.calmed(0.1, 5, 0.1), 0.0, "never below calm")
	var offer := TradeOfferData.new()
	offer.stock = 2
	assert_eq(TradeRules.left(offer, 1), 1)
	assert_eq(TradeRules.left(offer, 5), 0)
	offer.stock = 0
	assert_eq(TradeRules.left(offer, 5), -1, "no limit")


func test_the_three_traders_are_data_with_their_lines() -> void:
	var islands: Dictionary[int, bool] = {}
	for id: StringName in TRADERS:
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		var trader := TraderData.of(id)
		assert_not_null(npc, "resources/npcs/%s.tres" % id)
		assert_not_null(trader, "resources/npc_trader_%s.tres" % id)
		if npc == null or trader == null:
			continue
		assert_eq(npc.dialogue_mode, NpcData.DialogueMode.HANDWRITTEN, "%s is handwritten" % id)
		# la-caleta: Ramón also stands at his cove on the coast cay when it is rolled (a second rule,
		# after the trading one, which stays first).
		# Re-pinned 2026-12-13 (la-foto): Ramón's third rule waits on the last island.
		# Re-pinned 2026-12-13 (ramon-manglar): his fourth stands him on the mangrove as island 3.
		# Re-pinned 2026-12-15 (el-reparto): his fifth stands him on the rocky key as island 3.
		assert_eq(npc.spawn_rules.size(), 5 if id == &"ramon" else 1, "%s's spawn rules" % id)
		islands[npc.spawn_rules[0].min_island] = true
		assert_gt(trader.offers.size(), 0)
		var sells_rope_or_line: bool = false
		for offer: TradeOfferData in trader.offers:
			assert_gt(offer.value, 0, "%s/%s has a price" % [id, offer.id])
			if offer.is_favour():
				assert_gt(offer.effects.size(), 0, "%s/%s: a favour does something" % [id, offer.id])
				assert_false(offer.name_es.is_empty() or offer.name_en.is_empty(), "%s/%s: a favour is named in both languages" % [id, offer.id])
			else:
				assert_not_null(_item(offer.item_id), "%s/%s sells a real item" % [id, offer.id])
				sells_rope_or_line = sells_rope_or_line or [&"rope", &"fishing_line", &"line_spool"].has(offer.item_id)
			assert_lte(Letra.width_px("%s x%d: 99 chavitos" % [offer.display_name("es"), offer.count]), TradePanel.list_px(), "%s/%s: the row reads in the panel" % [id, offer.id])
		assert_true(sells_rope_or_line, "%s swaps for rope or line" % id)
		assert_gt(rig.check_dialogue(npc.dialogue_id, id), 8, "%s has lines" % id)
		var talk := NpcTalk.create(npc, GameState.content)
		for state: StringName in TradeRules.ANSWER_STATES.values():
			assert_false(talk.state_lines(state, 0).is_empty(), "%s answers %s" % [id, state])
		assert_not_null(NpcLookData.frame_of(id), "%s is drawn" % id)
	assert_eq(islands.size(), 3, "three traders on three islands")
	assert_true(TraderData.of(&"mirta").wary_start > 0.0 and TraderData.of(&"tito").wary_start > 0.0, "the two strangers start wary")
	assert_null(TraderData.of(&"eusebio"), "the informer is no trader")
	var favours: int = 0
	for id: StringName in TRADERS:
		for offer: TradeOfferData in TraderData.of(id).offers:
			favours += 1 if offer.is_favour() else 0
	assert_gte(favours, 2, "a favour can be bought too")


func test_solo_the_panel_follows_a_talk_and_the_host_trades() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var keeper := NpcKeeper.of(shell.session)
	var trades := keeper.trade
	var body := shell.session.body(1)
	var ramon := keeper.body_of(RAMON)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_not_null(trades.panel, "the HUD has the trade panel")
	assert_almost_eq(trades.wariness_of(RAMON), TraderData.of(RAMON).wary_start, 0.0001)
	# Before he has been met there is no trade.
	PeopleRig.hold(body, &"coco", 6)
	body.global_position = ramon.global_position + Vector2(8.0, 0.0)
	trades.send_ask(RAMON, 0, &"coco")
	assert_eq(trades.last_answer, TradeRules.Answer.NOT_NOW, "no trade with a stranger")
	assert_eq(body.inventory.count_id(&"coco"), 6)
	# A talk run to its last line opens the panel; one closed early does not.
	PeopleRig.talk(shell, RAMON)
	assert_false(trades.panel.is_open(), "a talk closed early opens nothing")
	ramon.interactable.use(body)
	assert_true(keeper.panel.is_open())
	for press: int in 12:
		keeper.panel.press()
		keeper.panel.press()
	assert_false(keeper.panel.is_open(), "the talk ran out")
	assert_true(trades.panel.is_open(), "and the trade panel opened")
	assert_true(shell.hud.list_open, "the prompt hides under it")
	assert_true(body.hud_holds_interact, "a press now belongs to the panel")
	assert_false(get_tree().paused, "nothing pauses")
	assert_true(Rect2(0.0, 0.0, 640.0, 360.0).encloses(trades.panel.panel_rect()))
	var rows: PackedStringArray = trades.panel.row_texts()
	assert_eq(rows[0], "Ofreces: Coco (vale 2)")
	assert_eq(rows[1], "Ramón: poca confianza, to' más caro")
	# Rope is worth 4; half wary at a markup of a half makes 5; cocos are worth 2: 3 cocos.
	assert_eq(trades.price_of(RAMON, 0), 5)
	assert_string_contains(rows[2], "Soga x1: 3 ")
	assert_string_contains(rows[-1], "[E]")
	# lo-que-falta-por-decir: until he answers, the panel says how to hold out something else.
	assert_string_contains(" ".join(rows), "cámbialo con [1-9]")
	trades.advance(1.0)
	assert_true(trades.panel.choose(0))
	assert_eq(trades.last_answer, TradeRules.Answer.OK)
	assert_eq(body.inventory.count_id(&"coco"), 3, "the host took three")
	assert_eq(body.inventory.count_id(&"rope"), 1, "and gave the rope")
	assert_eq(trades.sold_of(RAMON, 0), 1)
	assert_false(trades.panel.answer_text().is_empty(), "he answers in his own words")
	assert_false(" ".join(trades.panel.row_texts()).contains("[1-9]"), "in place of the tip")
	var hand: int = body.held_slot
	# Paid with the last of them: the hand is empty, or holds what the trade gave, and it was not the player's doing.
	var kept: InventorySlot = body.inventory.slots[hand]
	body.inventory.slots[hand] = InventorySlot.new()
	trades.panel._refresh()
	assert_false(trades.panel.answer_text().is_empty(), "his words stay after a trade that took all of it")
	body.inventory.slots[hand] = kept
	TouchNames.on = true
	assert_eq(trades.panel.hand_line(), "Ofreces lo que tienes en la mano: toca otra cosa abajo pa' cambiarlo.")
	TouchNames.away = true
	assert_false(trades.panel.hand_line().contains("toca"), "with a gamepad or keys in hand there is nothing to tap: " + trades.panel.hand_line())
	TouchNames.away = false
	TouchNames.on = false
	body.inventory.add(&"driftwood", 1)
	for slot: int in body.inventory.slots.size():
		if body.inventory.slots[slot] != null and body.inventory.slots[slot].item_id == &"driftwood":
			body.held_slot = slot
	trades.panel._refresh()
	assert_eq(trades.panel.answer_text(), "", "that was about the coconuts, not about the wood")
	body.held_slot = hand
	trades.panel._refresh()
	assert_true(trades.panel.is_open(), "the panel stays for another trade")
	# A gift: one coco, and he is less wary.
	trades.advance(1.0)
	assert_true(trades.panel.choose(trades.panel.choice_count() - 1))
	assert_eq(trades.last_answer, TradeRules.Answer.GIFT)
	assert_eq(body.inventory.count_id(&"coco"), 2)
	assert_lt(trades.wariness_of(RAMON), TraderData.of(RAMON).wary_start, "a gift calms him")
	# Asking too fast, with too little, and with nothing of worth.
	trades.send_ask(RAMON, 0, &"coco")
	assert_eq(trades.last_answer, TradeRules.Answer.NOT_NOW, "one ask at a time")
	trades.advance(1.0)
	trades.send_ask(RAMON, 1, &"coco")
	assert_eq(trades.last_answer, TradeRules.Answer.SHORT, "two cocos do not buy the line")
	assert_eq(body.inventory.count_id(&"coco"), 2, "nothing is taken on a refusal")
	trades.advance(1.0)
	trades.send_ask(RAMON, 0, &"rope")
	assert_eq(trades.last_answer, TradeRules.Answer.NOT_NOW, "the host reads the hand itself")
	# Out of reach the panel closes and the host refuses.
	body.global_position = ramon.global_position + Vector2(10.0 * IslandLayout.TILE, 0.0)
	trades.panel.step(STEP_S)
	assert_false(trades.panel.is_open(), "walking away closes it")
	assert_false(shell.hud.list_open)
	trades.advance(1.0)
	trades.send_ask(RAMON, 0, &"coco")
	assert_eq(trades.last_answer, TradeRules.Answer.NOT_NOW)


# una-cosa-por-otra: he sells rope, and whoever holds out rope would give five for one.
func test_solo_nobody_pays_for_a_thing_with_the_same_thing() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var trades := NpcKeeper.of(shell.session).trade
	var body := shell.session.body(1)
	var ramon := NpcKeeper.of(shell.session).body_of(RAMON)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	PeopleRig.hold(body, &"rope", 5)
	body.global_position = ramon.global_position + Vector2(8.0, 0.0)
	ramon.interactable.use(body)
	for press: int in 24:
		NpcKeeper.of(shell.session).panel.press()
	assert_true(trades.panel.is_open())
	assert_eq(trades.panel.row_texts()[2], "Soga x1: es lo mismo")
	assert_false(trades.panel._gets.visible, "the pictures say no price either")
	assert_eq(trades.panel._pays._shown_count, 1)
	assert_eq(trades.panel.row_texts()[2 + TraderData.of(RAMON).offers.size()], "Regalar: Soga x1", "one rope is not «sogas»")
	trades.advance(1.0)
	assert_false(trades.panel.choose(0), "nobody is asked")
	assert_eq(trades.panel.answer_text(), "Eso mismo es lo que tienes en la mano.")
	trades.send_ask(RAMON, 0, &"rope")
	assert_eq(trades.last_answer, TradeRules.Answer.NOT_NOW, "nor does the host take it from an older panel")
	assert_eq(body.inventory.count_id(&"rope"), 5)
	trades.advance(1.0)
	assert_true(trades.panel.choose(1), "for another thing he is asked as before")
	assert_ne(trades.last_answer, TradeRules.Answer.NOT_NOW)


func test_solo_a_price_of_one_names_no_plural() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var trades := NpcKeeper.of(shell.session).trade
	var body := shell.session.body(1)
	var ramon := NpcKeeper.of(shell.session).body_of(RAMON)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	PeopleRig.hold(body, &"cuc_coin", 1)
	body.global_position = ramon.global_position + Vector2(8.0, 0.0)
	ramon.interactable.use(body)
	for press: int in 24:
		NpcKeeper.of(shell.session).panel.press()
	assert_true(trades.panel.is_open())
	var worth: int = TradeValues.standard().value_of(NpcRole.held_item(body))
	for index: int in TraderData.of(RAMON).offers.size():
		var row: String = trades.panel.row_texts()[2 + index]
		var units: int = TradeRules.units_for(trades.price_of(RAMON, index), worth)
		assert_true(row.ends_with(": con 1 basta") if units == 1 else row.ends_with(": %d chavitos" % units), row)
	assert_eq(trades.panel.row_texts()[2], "Soga x1: con 1 basta", "one coin pays for his rope")


# He sells the beach mushroom, which nobody knows by its look before it is named.
func test_solo_he_does_not_say_what_an_unknown_plant_is() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var trades := NpcKeeper.of(shell.session).trade
	var body := shell.session.body(1)
	var ramon := NpcKeeper.of(shell.session).body_of(RAMON)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	PeopleRig.hold(body, &"hongo_playa", 9)
	assert_true(PlantLooks.hides(NpcRole.held_item(body), trades), "nobody has named it")
	body.global_position = ramon.global_position + Vector2(8.0, 0.0)
	ramon.interactable.use(body)
	for press: int in 24:
		NpcKeeper.of(shell.session).panel.press()
	assert_true(trades.panel.is_open())
	for row: String in trades.panel.row_texts():
		assert_false(row.contains("lo mismo"), row)
	var index: int = 0
	while TraderData.of(RAMON).offers[index].item_id != &"hongo_playa":
		index += 1
	trades.advance(1.0)
	assert_true(trades.panel.choose(index), "he is asked, as for any other thing")
	assert_ne(trades.last_answer, TradeRules.Answer.NOT_NOW)
	assert_false(PlantLooks.hides(GameState.content.get_entry(&"items", &"hongo_playa") as ItemData, trades), "and it has its name from then on")


func test_the_worth_and_the_count_stay_in_sight_beside_any_name() -> void:
	var words: HudText = HudText.load_default()
	for size: Letra.Size in [Letra.Size.LARGE, Letra.Size.NORMAL]:
		Letra.size = size
		for id: StringName in GameState.content.list_ids(&"items"):
			var item := GameState.content.get_entry(&"items", id) as ItemData
			for locale: String in ["es", "en"]:
				var thing: String = item.get_display_name(locale)
				for wide: bool in [true, false]:
					var room: float = TradePanel.row_width() if wide else TradePanel.list_px()
					var line: String = words.line(&"trade_offering", locale) % [thing, 5] if wide else words.line(&"trade_gift", locale) % thing
					var row: String = TradePanel.fitted(line, thing, room)
					assert_lte(Letra.width_px(row), room, row)
					assert_eq(row.right(3), line.right(3), row)
					assert_true(row == line or row.contains("…"), row)
	Letra.size = Letra.Size.NORMAL


func test_the_same_thing_is_told_in_one_row() -> void:
	var words: HudText = HudText.load_default()
	for size: Letra.Size in [Letra.Size.LARGE, Letra.Size.NORMAL]:
		Letra.size = size
		for file: String in ResourceLoader.list_directory("res://resources/"):
			if not file.begins_with("npc_trader_"):
				continue
			for offer: TradeOfferData in (load("res://resources/" + file) as TraderData).offers:
				for locale: String in ["es", "en"]:
					for said: StringName in [&"trade_row_one", &"trade_row_same"] as Array[StringName]:
						if said == &"trade_row_same" and offer.is_favour():
							continue
						var row: String = words.line(said, locale) % [offer.display_name(locale), offer.count]
						assert_eq(TradePanel.wrapped(row).size(), 1, "%s: %s" % [file, row])
		for locale: String in ["es", "en"]:
			assert_lte(TradePanel.wrapped(words.line(&"trade_same", locale)).size(), TradePanel.ANSWER_LINES)


func test_solo_his_favour_calms_him_and_stock_runs_out() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var keeper := NpcKeeper.of(shell.session)
	var trades := keeper.trade
	var body := shell.session.body(1)
	PeopleRig.talk(shell, RAMON)
	body.inventory.add(&"driftwood", 2)
	PeopleRig.talk(shell, RAMON)
	assert_true(keeper.talk_of(RAMON).quest_done, "the favour is done")
	assert_eq(trades.wariness_of(RAMON), 0.0, "and he trusts the party")
	assert_eq(trades.price_of(RAMON, 0), 4, "the plain price")
	body.inventory.remove_id(&"rope", body.inventory.count_id(&"rope"))
	PeopleRig.hold(body, &"cuc_coin", 6)
	body.global_position = keeper.body_of(RAMON).global_position + Vector2(8.0, 0.0)
	var stock: int = TraderData.of(RAMON).offers[0].stock
	for bought: int in stock:
		trades.advance(1.0)
		trades.send_ask(RAMON, 0, &"cuc_coin")
		assert_eq(trades.last_answer, TradeRules.Answer.OK)
	assert_eq(body.inventory.count_id(&"rope"), stock)
	assert_eq(body.inventory.count_id(&"cuc_coin"), 6 - stock, "one coin a rope")
	trades.advance(1.0)
	trades.send_ask(RAMON, 0, &"cuc_coin")
	assert_eq(trades.last_answer, TradeRules.Answer.SOLD_OUT)
	# A keepsake-like thing of no worth buys nothing.
	trades.advance(1.0)
	body.held_slot = -1
	trades.send_ask(RAMON, 1, &"cuc_coin")
	assert_eq(trades.last_answer, TradeRules.Answer.NOT_NOW, "nothing in hand")


func test_solo_a_favour_bought_from_a_wary_trader() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 4)
	var keeper := NpcKeeper.of(shell.session)
	var trades := keeper.trade
	var body := shell.session.body(1)
	assert_not_null(keeper.body_of(&"mirta"), "Mirta stands on the second reef")
	assert_null(keeper.body_of(RAMON))
	var heard: Array[StringName] = PeopleRig.talk(shell, &"mirta")
	assert_eq(heard[0], &"mirta_greet_1")
	var trader := TraderData.of(&"mirta")
	var plate: int = -1
	for index: int in trader.offers.size():
		if trader.offers[index].is_favour():
			plate = index
	assert_gte(plate, 0)
	body.meters.hunger = 20.0
	PeopleRig.hold(body, &"cuc_coin", 3)
	body.global_position = keeper.body_of(&"mirta").global_position + Vector2(8.0, 0.0)
	var wary_price: int = trades.price_of(&"mirta", plate)
	assert_gt(wary_price, trader.offers[plate].value, "wary: dearer")
	trades.send_ask(&"mirta", TradeKeeper.GIFT, &"cuc_coin")
	assert_eq(trades.last_answer, TradeRules.Answer.GIFT)
	assert_lt(trades.price_of(&"mirta", plate), wary_price, "a gift of worth brings the price down")
	trades.advance(1.0)
	trades.send_ask(&"mirta", plate, &"cuc_coin")
	assert_eq(trades.last_answer, TradeRules.Answer.OK)
	assert_gt(body.meters.hunger, 20.0, "the hot plate fed her")
	assert_eq(body.inventory.count_id(&"cuc_coin"), 1)
