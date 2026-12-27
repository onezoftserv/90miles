extends GutTest
## item-card (specs/inventory-hud "Item card", "The card says only what the run does", "The card
## opens on a held button", "The card fits the HUD"): the card's rows from real items, and the card
## on the HUD of a run with exactly 1 player, offline.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)


# An item that says how long it keeps under a field name of its own, and a slot that says what is left.
class KeepingItem:
	extends ItemData
	var test_keeps_s: float = 240.0


class KeepingSlot:
	extends InventorySlot
	var test_left_s: float = 0.0


var tuning: ItemCardTuning
var words: HudText
var session: CoopSession
var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	tuning = load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning
	words = HudText.load_default()
	session = SESSION_SCENE.instantiate() as CoopSession
	session.local_name = "Yuni"
	add_child_autofree(session)
	session.start()
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false


func after_each() -> void:
	Input.action_release(InventoryStrip.CARD_ACTION)


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


func _held(id: StringName, count: int = 1) -> InventorySlot:
	var slot := InventorySlot.new()
	slot.item_id = id
	slot.count = count
	slot.uses_left = _item(id).durability
	# lo-que-dice-la-tarjeta: as fresh as the bag takes it (a slot with nothing left holds food gone podrido).
	slot.spoil_left_s = _item(id).spoil_s
	return slot


func _card(id: StringName, count: int = 1, locale: String = "es") -> ItemCardText:
	return ItemCardText.build(_item(id), _held(id, count), body, tuning, words, locale)


func _hud() -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	return hud


# --- data --------------------------------------------------------------------------------------------

func test_the_tuning_loads_with_every_word_in_both_languages() -> void:
	assert_not_null(tuning)
	assert_eq(tuning.problems(), PackedStringArray())
	assert_eq(tuning.row_width(), 256.0)
	assert_eq(tuning.head_width(), 231.0, "con-su-dibujo: beside the picture")


func test_only_tags_the_run_acts_on_have_a_note() -> void:
	# Crabs and gulls take FOOD (CreatureWorld.is_food). SHINY and MEAT draw nothing yet: no note.
	# Re-pinned 2026-12-13 (fruta-roja): UNKNOWN is acted on now (an unknown plant shows only its run's
	# look), and its note is the one line an unnamed plant's card keeps.
	var tags: Array[DataEnums.ItemTag] = []
	tags.assign(tuning.tag_notes.keys())
	assert_eq(tags, [DataEnums.ItemTag.FOOD, DataEnums.ItemTag.UNKNOWN] as Array[DataEnums.ItemTag])


# --- rows --------------------------------------------------------------------------------------------

func test_a_stack_of_cocos_shows_weight_uses_cooling_and_what_it_asks_for() -> void:
	var card := _card(&"coco", 3)
	assert_eq(card.lines[0], "Coco x3")
	assert_eq(card.tone(0), ItemCardText.Tone.TITLE)
	var coco := _item(&"coco")
	var point_weight: String = InventoryStrip.decimal(coco.weight, ",")
	assert_eq(card.lines[1], "Peso %s · x3 = %s de 30" % [point_weight, InventoryStrip.decimal(coco.weight * 3.0, ",")])
	var all: String = card.text()
	assert_string_contains(all, "Beber: Sed +15")
	assert_string_contains(all, "Calor -20", "the wave-1 cooling is on the card")
	assert_string_contains(all, "pide con qué abrir el coco", "the use that needs a blade says so")
	for line: String in card.lines:
		assert_true(Letra.width_px(line) <= tuning.row_width(), "'%s' fits its row" % line)
	assert_true(card.size() <= tuning.max_rows)


func test_a_use_on_a_teammate_is_listed_only_with_teammates() -> void:
	var coco := _item(&"coco")
	var solo := ItemCardText.build(coco, _held(&"coco"), body, tuning, words, "es", PackedStringArray(), true)
	var coop := ItemCardText.build(coco, _held(&"coco"), body, tuning, words, "es", PackedStringArray(), false)
	assert_false(solo.text().contains("A otro: "), "nobody to give it to:\n%s" % solo.text())
	assert_string_contains(coop.text(), "A otro: Beber: Levanta")
	assert_string_contains(solo.text(), "Beber: Sed +10 · Calor -10", "the use without a blade, on one row")
	assert_false(solo.text().contains("cabían"), "the card says what the item is worth, not what would land now")


func test_one_unit_shows_its_weight_against_the_limit() -> void:
	var card := _card(&"coco", 1)
	assert_eq(card.lines[0], "Coco")
	assert_eq(card.lines[1], "Peso %s de 30" % InventoryStrip.decimal(_item(&"coco").weight, ","))


func test_a_tool_shows_its_uses_left_what_it_is_good_for_and_its_verbs_in_hand() -> void:
	var held := _held(&"machete")
	held.uses_left = 12
	var card := ItemCardText.build(_item(&"machete"), held, body, tuning, words, "es")
	var all: String = card.text()
	assert_string_contains(all, "Le quedan 12 de %d usos" % _item(&"machete").durability)
	assert_string_contains(all, "Sirve pa' abrir el coco")
	assert_string_contains(all, "abrir camino")
	assert_string_contains(all, "En la mano: tumbar cocos", "tool-verbs: the machete knocks coconuts down")
	assert_string_contains(all, "cosechar más rápido")
	held.uses_left = 1
	card = ItemCardText.build(_item(&"machete"), held, body, tuning, words, "es")
	var row: int = Array(card.lines).find("Le quedan 1 de %d usos" % _item(&"machete").durability)
	assert_gt(row, 0)
	assert_eq(card.tone(row), ItemCardText.Tone.WARN, "the last use is a warning")


# sin-que-te-vea: the numbers are the fight's own.
func test_solo_a_weapon_says_its_hit_and_what_a_surprise_is_worth() -> void:
	assert_string_contains(_card(&"machete").text(), "Golpe: 20 · sin que te vea: 60")
	assert_string_contains(_card(&"knife").text(), "Golpe: 10 · sin que te vea: 50", "a short blade is for the back")
	assert_string_contains(_card(&"spear").text().replace("\n ", ""), "llega a 2 pasos")
	assert_string_contains(_card(&"broken_bottle").text().replace("\n ", ""), "lo deja sangrando")
	assert_string_contains(_card(&"machete", 1, "en").text(), "Hit: 20 · if unseen: 60")
	assert_false(_card(&"machete").text().contains("llega a"), "no farther than a hand")
	assert_false(_card(&"coco").text().contains("Golpe"), "a coconut is no weapon")
	var pelea := Pelea.new()
	for id: StringName in [&"machete", &"knife", &"spear", &"broken_bottle", &"pelota", &"cuchillo_abuelo"]:
		assert_eq(ItemCardText.weapon_parts(_item(id), body, tuning, "es")[0], "Golpe: %d" % roundi(pelea.damage_for(body, _item(id), null)), "%s as it strikes" % id)


func test_the_tool_in_hand_rows_follow_the_verb_table() -> void:
	var table := ToolVerbTable.new()
	var verb := ToolVerb.new()
	verb.target_kind = &"some_new_target"
	verb.capability = _item(&"machete").capabilities[0]
	verb.prompt_id = &"knock_coco"
	table.verbs = [verb]
	var phrases: PackedStringArray = ItemCardText.tool_phrases(_item(&"machete"), tuning, words, "es", table)
	assert_eq(phrases, PackedStringArray([words.prompt_verb(&"knock_coco", "es").to_lower()]), "a kind with no phrase falls back to its prompt verb")
	assert_eq(ItemCardText.tool_phrases(_item(&"coco"), tuning, words, "es", table), PackedStringArray(), "an item with no capability has no verb")


func test_the_fire_wood_says_what_it_adds_to_a_fire_and_what_it_goes_into() -> void:
	var feed: StringName = body.inventory.tuning.fire_feed_item_id
	var card := ItemCardText.build(_item(feed), _held(feed, 2), body, tuning, words, "es", PackedStringArray(["Fogata", "Balsa", "Toldo", "Nasa"]))
	var all: String = card.text()
	assert_string_contains(all, "Leña: +%s de candela" % ItemCardText.span(body.inventory.tuning.fire_feed_s, tuning, "es"))
	assert_string_contains(all, "Pa' hacer: Fogata, Balsa, Toldo…", "at most max_recipes names")
	assert_eq(ItemCardText.fuel_row(_item(&"coco"), body, tuning, "es"), "")


func test_what_picking_it_up_does_and_what_its_tag_draws_are_warnings() -> void:
	# fruta-roja: an unnamed plant's card tells nothing, so the party knows the guao here.
	IdentifyKeeper.of(session).identify(&"guao", false)
	var guao := _card(&"guao")
	var row: int = -1
	for i: int in guao.size():
		if guao.lines[i].begins_with("Ojo al cogerlo: "):
			row = i
	assert_gt(row, 0, "the guao warns before you touch it:\n%s" % guao.text())
	assert_eq(guao.tone(row), ItemCardText.Tone.WARN)
	var fish := _card(&"fish_raw")
	var note: int = Array(fish.lines).find(tuning.tag_note(DataEnums.ItemTag.FOOD, "es"))
	assert_gt(note, 0)
	assert_eq(fish.tone(note), ItemCardText.Tone.WARN)


func test_spoilage_is_read_by_name_and_shows_only_for_an_item_that_says_it() -> void:
	var named := tuning.duplicate() as ItemCardTuning
	named.spoil_fields = [&"no_such_field", &"test_keeps_s"]
	named.spoil_left_fields = [&"no_such_field", &"test_left_s"]
	var item := KeepingItem.new()
	item.id = &"test_keeping"
	item.name_es = "Pescao de prueba"
	item.weight = 0.5
	assert_eq(ItemCardText.spoil_seconds(item, named), 240.0)
	var card := ItemCardText.build(item, null, body, named, words, "es")
	var row: int = Array(card.lines).find("Se echa a perder en 4 min")
	assert_gt(row, 0, card.text())
	assert_eq(card.tone(row), ItemCardText.Tone.WARN)
	var slot := KeepingSlot.new()
	slot.count = 1
	# Changed 2026-12-23 (lo-que-cuesta): it counted to when it rots; fresh ends sooner, when it feeds half.
	slot.test_left_s = 150.0
	card = ItemCardText.build(item, slot, body, named, words, "es")
	assert_gt(Array(card.lines).find("Fresco: %d s más, después alimenta la mitad" % roundi(150.0 - Spoilage.tuning().pasado_below * 240.0)), 0, card.text())
	item.test_keeps_s = 0.0
	assert_false(ItemCardText.build(item, slot, body, named, words, "es").text().contains("perder"), "an item that never spoils")
	var plain := ItemData.new()
	plain.name_es = "Cosa"
	assert_eq(ItemCardText.spoil_seconds(plain, named), 0.0, "an item with no such field")
	assert_eq(ItemCardText.spoil_left(InventorySlot.new(), named), 0.0)
	assert_eq(ItemCardText.spoil_left(null, named), 0.0)


func test_the_standard_fields_are_the_ones_items_and_slots_have_when_they_have_them() -> void:
	# The fields belong to another change (salpreso); whatever the item has today, the card agrees.
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := _item(id)
		var says: float = float(item.get(&"spoil_s")) if &"spoil_s" in item else 0.0
		assert_eq(ItemCardText.spoil_seconds(item, tuning), maxf(says, 0.0), id)
		# Only a row of numbers counts: an item's own words may say it never goes off.
		var card := _card(id)
		var tells: bool = false
		for row: int in card.lines.size():
			for word: StringName in [&"spoils", &"spoils_left"] as Array[StringName]:
				tells = tells or (card.tone(row) == ItemCardText.Tone.WARN and card.lines[row].begins_with(tuning.word(word, "es").get_slice("%s", 0)))
		assert_eq(tells, says > 0.0, "%s's card" % id)


## Changed 2026-12-12 (equipment): worn slots and passive modifiers now run, so the hat's card says
## how it goes on and what it gives worn. Cooking (cooks_into) is still data the run does not read,
## so it stays off. (The item's own description may still talk about it: that row is the game's
## lore, left out here.) It was "fields the run does not read yet stay off the card", with the hat
## at a name and a weight.
func test_gear_says_what_it_gives_and_cooking_stays_off_the_card() -> void:
	var bare := tuning.duplicate() as ItemCardTuning
	bare.description_rows = 0
	var hat := ItemCardText.build(_item(&"straw_hat"), _held(&"straw_hat"), body, bare, words, "es")
	assert_eq(hat.lines[0], _item(&"straw_hat").name_es)
	assert_string_contains(hat.text(), "Ponerse")
	assert_string_contains(hat.text(), "Puesto: calor -30%")
	assert_string_contains(hat.text(), "la turbonada se lo lleva")
	var raw := _card(&"fish_raw").text()
	# Re-pinned (la-candela-dice): fires roast since a-la-brasa, so the card says it.
	assert_string_contains(raw, "Candela 20 s: %s" % _item(&"fish_cooked").name_es)


func test_the_card_is_english_in_english_and_keeps_the_weight_point() -> void:
	var card := _card(&"coco", 3, "en")
	assert_string_contains(card.lines[1], "Weight ")
	assert_string_contains(card.lines[1], " of 30")
	assert_string_contains(card.text(), "Drink: ")
	assert_false(card.text().contains("Peso"))


## Changed 2026-12-12 (equipment): gear rows print percents ("calor -30%"), so the unfilled-word
## check looks for a format code (%s, %d, %+d, %%...) instead of any "%". It was `contains("%")`.
func test_every_item_of_the_game_makes_a_card_that_fits() -> void:
	var checked: int = 0
	var unfilled := RegEx.create_from_string("%[-+0-9.]*[sdcoxXfv%]")
	for id: StringName in GameState.content.list_ids(&"items"):
		for locale: String in ["es", "en"]:
			var card := _card(id, 2, locale)
			assert_between(card.size(), 2, tuning.max_rows, "%s has a title and a weight at least" % id)
			for line: String in card.lines:
				assert_true(Letra.width_px(line) <= tuning.row_width(), "%s: '%s' fits" % [id, line])
				assert_null(unfilled.search(line), "%s: no unfilled word in '%s'" % [id, line])
		checked += 1
	assert_gt(checked, 40)
	assert_eq(ItemCardText.build(null, null, body, tuning, words).size(), 0, "no item, no card")


## la-ficha-entera: the words of an item say what it is for ("llévalo en la mano y dáselo al perro"),
## and two rows of them cut most items mid-sentence.
func test_every_card_shows_its_words_whole_in_both_languages() -> void:
	var cut_cards := PackedStringArray()
	for id: StringName in GameState.content.list_ids(&"items"):
		for locale: String in ["es", "en"]:
			if _card(id, 1, locale).text().contains(ItemCardText.ELLIPSIS):
				cut_cards.append("%s (%s)" % [id, locale])
	assert_eq(cut_cards.size(), 0, "cut: " + ", ".join(cut_cards))


## la-ficha-entera: sábila has one use, for a teammate or for oneself; alone its card said nothing.
func test_solo_a_use_that_also_works_on_oneself_is_listed() -> void:
	assert_eq(session.peer_ids().size(), 1, "one offline player")
	var aloe := _card(&"aloe")
	assert_string_contains(aloe.text(), "Untar: Cura")
	assert_false(aloe.text().contains("A otro: "), aloe.text())


## la-ficha-entera: the words take the rows left, never a row of what the item does.
func test_the_words_give_way_to_the_numbers() -> void:
	var small := tuning.duplicate() as ItemCardTuning
	small.max_rows = 6
	var card := ItemCardText.build(_item(&"coco"), _held(&"coco"), body, small, words, "es")
	assert_eq(card.size(), 6)
	assert_string_contains(card.text(), "Beber: Sed +10")


func test_wrapping_never_splits_a_part_and_indents_what_follows() -> void:
	var rows: PackedStringArray = ItemCardText.wrap_parts(PackedStringArray(["Beber: Sed +15", "Hambre +5", "Energía +10", "Calor -20"]), " · ", 160.0)
	assert_eq(rows, PackedStringArray(["Beber: Sed +15 · Hambre +5 ·", "  Energía +10 · Calor -20"]))
	assert_eq(ItemCardText.wrap_parts(PackedStringArray(["x".repeat(40)]), " · ", Letra.width_px("xxxxxxxxx…")), PackedStringArray(["xxxxxxxxx…"]))
	assert_eq(ItemCardText.wrap_parts(PackedStringArray(["Gasta Madera de la costa"]), " · ", Letra.width_px("Gasta Madera")), PackedStringArray(["Gasta Madera", "  de la costa"]), "a part too long breaks at its words")
	assert_eq(ItemCardText.wrap_words("uno dos tres cuatro", Letra.width_px("uno dos")), PackedStringArray(["uno dos", "tres", "cuatro"]))


# --- on the HUD, one player --------------------------------------------------------------------------

func test_the_card_button_is_a_key_and_a_gamepad_button_nothing_else_uses() -> void:
	assert_true(InputMap.has_action(InventoryStrip.CARD_ACTION))
	var keys: int = 0
	var pads: int = 0
	for event: InputEvent in InputMap.action_get_events(InventoryStrip.CARD_ACTION):
		keys += 1 if event is InputEventKey else 0
		pads += 1 if event is InputEventJoypadButton else 0
	assert_eq([keys, pads], [1, 1], "one key and one gamepad button")
	assert_false(InputLabels.label_for(InventoryStrip.CARD_ACTION, InputLabels.Device.KEYBOARD).is_empty())
	assert_false(InputLabels.label_for(InventoryStrip.CARD_ACTION, InputLabels.Device.GAMEPAD).is_empty(), "the gamepad button has a name")


func test_holding_the_button_shows_the_card_and_letting_go_hides_it() -> void:
	var hud := _hud()
	var strip := hud.strip
	assert_eq(session.peer_ids().size(), 1, "one offline player")
	body.inventory.add(&"coco", 3)
	strip.select(0)
	strip._process(0.016)
	assert_false(strip.card_shown(), "hidden until asked for")
	assert_eq(strip.card_hint.text, "[%s] Ficha" % InputLabels.label_for(InventoryStrip.CARD_ACTION, InputLabels.Device.KEYBOARD), "the hint names the key")
	assert_true(strip.card_hint.visible)
	Input.action_press(InventoryStrip.CARD_ACTION)
	strip._process(0.016)
	assert_true(strip.card_shown())
	assert_eq(strip.card.shown().lines[0], "Coco x3")
	for i: int in 30:
		strip._process(0.016)
	assert_eq(strip.card_builds, 1, "built once while nothing changes")
	body.inventory.remove_id(&"coco", 1)
	strip._process(0.016)
	assert_eq(strip.card.shown().lines[0], "Coco x2", "it follows the inventory")
	Input.action_release(InventoryStrip.CARD_ACTION)
	strip._process(0.016)
	assert_false(strip.card_shown())


func test_an_empty_slot_has_no_card_and_no_hint() -> void:
	var hud := _hud()
	var strip := hud.strip
	body.inventory.add(&"coco", 1)
	strip.select(5)
	Input.action_press(InventoryStrip.CARD_ACTION)
	strip._process(0.016)
	assert_false(strip.card_shown())
	assert_false(strip.card_hint.visible)
	assert_eq(strip.card_text(5).size(), 0)


func test_the_card_fits_the_view_and_covers_no_other_window() -> void:
	var hud := _hud()
	var strip := hud.strip
	for id: StringName in [&"coco", &"machete", &"fish_raw", &"driftwood", &"rum"]:
		body.inventory.add(id, 1)
	Input.action_press(InventoryStrip.CARD_ACTION)
	var tallest: Rect2 = ItemCard.card_rect(tuning.max_rows, tuning)
	assert_true(VIEW.encloses(tallest), "the tallest card is inside 640x360")
	for index: int in 5:
		strip.select(index)
		strip._process(0.016)
		assert_true(strip.card_shown(), "slot %d" % index)
		var rect: Rect2 = strip.card.get_global_rect()
		assert_true(VIEW.encloses(rect), "inside the view")
		assert_eq(rect.size.x, tuning.width_px)
		assert_false(rect.intersects(hud.meters.panel_rect()), "clear of the meters")
		assert_false(rect.intersects(strip.notice.panel.get_global_rect()), "clear of the notice row")
		assert_false(rect.intersects(strip.item_line_panel.get_global_rect()), "clear of the item line")
		assert_false(rect.intersects(strip.strip_rect()), "clear of the slots")
		assert_false(rect.intersects(hud.get_node(^"PhasePanel").get_global_rect()), "clear of the clock")
	assert_false(tallest.intersects(hud.meters.panel_rect()), "even at its tallest")
	assert_false(strip.card_hint_panel.get_global_rect().intersects(strip.weight_panel.get_global_rect()), "the hint sits above the weight")
	assert_true(VIEW.encloses(strip.card_hint_panel.get_global_rect()))
	assert_true(hud.panel_rects().has(strip.card.panel.get_global_rect()), "the prompt keeps clear of it like any HUD window")


func test_the_card_hides_under_a_screen_and_while_the_input_is_taken() -> void:
	var hud := _hud()
	var strip := hud.strip
	body.inventory.add(&"coco", 1)
	strip.select(0)
	Input.action_press(InventoryStrip.CARD_ACTION)
	strip._process(0.016)
	assert_true(strip.card_shown())
	strip.input_open = func() -> bool: return false
	strip._process(0.016)
	assert_false(strip.card_shown(), "the pause menu has the input")
	strip.input_open = func() -> bool: return true
	strip._process(0.016)
	assert_true(strip.card_shown())
	hud.set_screen_shown(true)
	strip._process(0.016)
	assert_false(strip.card_shown(), "a screen is over the run")


func test_the_card_changes_nothing_in_the_inventory_or_the_meters() -> void:
	var hud := _hud()
	body.inventory.add(&"coco", 2)
	body.inventory.add(&"machete", 1)
	hud.strip._process(0.016)
	var before: Array = [body.inventory.to_net(), body.meters.thirst, body.meters.hunger, body.meters.heat, body.held_slot]
	Input.action_press(InventoryStrip.CARD_ACTION)
	for i: int in 20:
		hud.strip._process(0.016)
	assert_eq([body.inventory.to_net(), body.meters.thirst, body.meters.hunger, body.meters.heat, body.held_slot], before)
