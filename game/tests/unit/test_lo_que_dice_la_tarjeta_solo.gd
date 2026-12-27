extends GutTest
## lo-que-dice-la-tarjeta with exactly 1 player, offline, through the real shell on a real reef: what the
## food, the water and the medicine say on their row and their card is what they do when they are used.
## Noni ends any poison, the manchineel's and the lionfish's too, and the "Envenenao" row shows while one
## runs; a chance reads as a chance; a gain already had today is not promised again, nor paid for; turned
## food says what it gives now; and nobody opens a can with their teeth, in the hand, the pot or for a friend.

const M := DataEnums.Meter
const S := DataEnums.Status
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const CHINO: StringName = &"el_chino"
const STEP_S: float = 0.5

var settings_path: String = UserTmp.path("test_lo_que_dice_la_tarjeta_solo_settings.cfg")
var words: HudText = HudText.load_default()
var card_tuning: ItemCardTuning = load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning
var reef: FoodReef
var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()


func after_each() -> void:
	EffectApplier.roll = Callable()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _land() -> void:
	await reef.land(self, settings_path)
	body = reef.body
	assert_eq(reef.session.peer_ids().size(), 1, "one offline player")


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


func _fill(value: float) -> void:
	for meter: DataEnums.Meter in [M.THIRST, M.HUNGER, M.ENERGY, M.MORALE, M.HEALTH]:
		body.meters.set_value(meter, value)


# Uses `id` through the host's own path, as the button does. Returns whether it was taken.
func _use(id: StringName) -> bool:
	var slot: int = _slot(id)
	var plan := UsePlan.choose(body, slot, reef.session)
	return plan.use_index >= 0 and reef.session.use_for(CoopSession.HOST_ID, slot, plan.use_index, plan.target_peer)


# The last empty slot, which nothing the test adds lands in.
func _empty_slot() -> int:
	for i: int in range(body.inventory.slots.size() - 1, -1, -1):
		if body.inventory.slots[i].item_id.is_empty():
			return i
	return -1


func _slot(id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			return i
	return -1


# `seconds` of an idle, shaded, fed player: only what is on the body moves the meters.
func _live(seconds: float) -> void:
	var context := MeterContext.new()
	for i: int in roundi(seconds / STEP_S):
		body.meters.tick(STEP_S, context)


func _card(id: StringName, locale: String = "es") -> String:
	var held: InventorySlot = body.inventory.slots[_slot(id)] if _slot(id) >= 0 else null
	return ItemCardText.build(_item(id), held, body, card_tuning, words, locale).text()


func _line(id: StringName, use: int = 0, locale: String = "es") -> String:
	return EffectLine.text(_item(id).uses[use], body, null, words, locale)


# --- noni and what it promises -------------------------------------------------------------------

func test_solo_noni_ends_the_manchineels_poison_and_the_thirst_it_brought() -> void:
	await _land()
	_fill(100.0)
	body.inventory.add(&"manzanillo", 1)
	body.inventory.add(&"noni", 1)
	assert_true(_use(&"manzanillo"))
	_live(6.0)
	assert_true(body.meters.has_status(S.POISON), "the manchineel is a poison, and says so")
	assert_almost_eq(body.meters.poison_left_s, 54.0, 0.01, "with the time it has left")
	assert_almost_eq(body.meters.poison_span_s, 60.0, 0.01)
	assert_eq(body.meters.health_owed, 45.0, "what is left of its 50")
	assert_true(_use(&"noni"))
	var after: float = body.meters.health
	assert_false(body.meters.has_status(S.POISON))
	assert_eq(body.meters.health_owed, 0.0, "nothing more to lose")
	assert_eq(body.meters.drain_boost(M.THIRST), 1.0, "and no more thirst than anybody's")
	_live(60.0)
	assert_almost_eq(body.meters.health, after, 0.01, "noni draws it out, nasty as it is")


func test_solo_left_alone_the_manchineel_still_runs_its_minute_and_its_row_with_it() -> void:
	await _land()
	_fill(100.0)
	body.inventory.add(&"manzanillo", 1)
	var row: StatusRow = reef.shell.hud.meters.status_row(&"poisoned")
	assert_true(_use(&"manzanillo"))
	_live(30.0)
	assert_almost_eq(body.meters.health, 75.0, 0.01, "half of its 50 in half its minute")
	reef.shell.hud.meters.step(0.1)
	assert_true(row.visible, "\"Envenenao\" shows while it runs")
	_live(30.0)
	assert_almost_eq(body.meters.health, 50.0, 0.1, "50 over 60 s, as its row says")
	assert_false(body.meters.has_status(S.POISON), "and it goes with it")
	assert_eq(body.meters.drain_boost(M.THIRST), 1.0)
	reef.shell.hud.meters.step(0.1)
	assert_false(row.visible)


func test_solo_noni_takes_the_lionfishs_venom_even_from_a_player_who_needs_nothing_else() -> void:
	await _land()
	_fill(100.0)
	IdentifyKeeper.of(reef.session).identify(&"noni")
	body.inventory.add(&"noni", 2)
	var fish := GameState.content.get_entry(&"creatures", &"pez_leon") as CreatureData
	assert_false(_use(&"noni"), "nothing to cure: it stays in the bag")
	for effect: EffectData in fish.contact_effects:
		EffectApplier.apply(effect, body, body)
	assert_true(body.meters.has_status(S.POISON), "its note calls it venom, and so does the row")
	assert_gt(body.meters.drain_boost(M.THIRST), 1.0)
	assert_true(_use(&"noni"))
	assert_eq(body.meters.drain_boost(M.THIRST), 1.0, "the thirst went with it")
	assert_false(body.meters.has_status(S.POISON))


func test_solo_noni_does_not_touch_what_is_no_poison() -> void:
	await _land()
	_fill(100.0)
	body.meters.add_over_time(M.HEALTH, -12.0, 20.0, DeathCause.ROTTEN)
	body.meters.boost_drain(M.HUNGER, 3.0, 60.0)
	body.meters.start_draining_status(S.POISON, 30.0, 20.0)
	body.meters.set_status(S.POISON, false)
	assert_eq(body.meters.health_owed, 12.0, "rotten food is not poison: it runs its course")
	assert_eq(body.meters.drain_boost(M.HUNGER), 3.0, "nor is another hunger")


func test_solo_a_poison_kept_with_the_run_can_still_be_cured_after() -> void:
	await _land()
	_fill(100.0)
	body.inventory.add(&"manzanillo", 1)
	assert_true(_use(&"manzanillo"))
	_live(6.0)
	var kept: Dictionary = RunSnapshot.take_own(reef.shell.travel, body)
	body.meters.restore_all()
	RunSnapshot.put_own(reef.shell.travel, kept, body)
	assert_true(body.meters.has_status(S.POISON))
	assert_eq(body.meters.drain_boost(M.THIRST), 2.0)
	body.meters.set_status(S.POISON, false)
	assert_eq(body.meters.drain_boost(M.THIRST), 1.0)
	_live(60.0)
	assert_gte(body.meters.health, 94.9, "it takes nothing more, whatever a fed body mends")


# --- a chance is a chance -------------------------------------------------------------------------

func test_solo_the_pills_and_the_mushroom_promise_only_a_maybe() -> void:
	await _land()
	_fill(40.0)
	# Changed 2026-12-23 (lo-que-cuesta): with what the poison takes; the card also says how often.
	assert_eq(_line(&"pastillas_vencidas"), "A veces Salud +30 · A veces veneno (Salud -20 en 30 s)")
	assert_eq(_line(&"pastillas_vencidas", 0, "en"), "Sometimes Health +30 · Sometimes poison (Health -20 over 30 s)")
	var eat: int = _eating(&"hongo_playa")
	assert_eq(_line(&"hongo_playa", eat), "A veces visiones · A veces Hambre +10 y Energía +10")
	assert_eq(_line(&"hongo_playa", eat, "en"), "Sometimes visions · Sometimes Hunger +10 and Energy +10")
	IdentifyKeeper.of(reef.session).identify(&"hongo_playa")
	body.inventory.add(&"hongo_playa", 1)
	body.inventory.add(&"pastillas_vencidas", 2)
	for id: StringName in [&"hongo_playa", &"pastillas_vencidas"]:
		assert_string_contains(_card(id).replace("\n  ", " ").replace("(10 %: ", "("), _line(id, eat if id == &"hongo_playa" else 0), "%s: the card and the row" % id)
	# And a maybe is what they are.
	EffectApplier.roll = func() -> float: return 0.75
	assert_true(_use(&"pastillas_vencidas"))
	assert_eq(body.meters.health, 40.0, "nothing this time")
	EffectApplier.roll = func() -> float: return 0.2
	assert_true(_use(&"pastillas_vencidas"))
	assert_gte(body.meters.health, 70.0, "and this time they did")
	body.background_id = &"medico"
	assert_eq(_line(&"pastillas_vencidas"), "A veces Salud +30", "a Médico never takes a bad one, and still not every one heals")


func test_solo_a_maybe_says_how_much_of_it_would_land() -> void:
	await _land()
	_fill(40.0)
	body.meters.health = 90.0
	body.meters.hunger = 96.0
	assert_eq(_line(&"pastillas_vencidas"), "A veces Salud +30 (cabían 10) · A veces veneno (Salud -20 en 30 s)")
	assert_eq(_line(&"hongo_playa", _eating(&"hongo_playa")), "A veces visiones · A veces Hambre +10 (cabían 4) y Energía +10")


func test_solo_every_roll_of_every_item_reads_as_a_maybe() -> void:
	await _land()
	_fill(40.0)
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := _item(id)
		for use: ItemUseData in item.uses:
			for effect: EffectData in use.effects:
				if effect.roll_group <= 0 or effect.chance >= 1.0:
					continue
				var alone := ItemUseData.new()
				alone.effects = [effect] as Array[EffectData]
				for locale: String in ["es", "en"]:
					var said: String = EffectLine.text(alone, body, null, words, locale)
					assert_true(said.begins_with(words.line(&"effect_maybe", locale) % ""), "%s: '%s'" % [id, said])


func _eating(id: StringName) -> int:
	var uses: Array[ItemUseData] = _item(id).uses
	for index: int in uses.size():
		if uses[index].action == ItemUseData.UseAction.EAT:
			return index
	return -1


func test_solo_the_rum_warns_of_the_second_swig() -> void:
	await _land()
	_fill(40.0)
	body.inventory.add(&"rum", 1)
	assert_string_contains(_line(&"rum"), "2 seguíos: visiones")
	assert_string_contains(_line(&"rum", 0, "en"), "2 in a row: visions")
	assert_false(_line(&"rum").ends_with("…"), "whole: %s" % _line(&"rum"))
	assert_false(_line(&"rum", 0, "en").ends_with("…"), "whole: %s" % _line(&"rum", 0, "en"))
	assert_true(_use(&"rum"))
	assert_false(body.meters.has_status(S.HALLUCINATING))
	assert_true(_use(&"rum"))
	assert_true(body.meters.has_status(S.HALLUCINATING), "two in a row and you see things")
	assert_string_contains(_item(&"rum").description_es, "Dos seguíos y ves visiones")
	assert_string_contains(_item(&"rum").description_en, "Two in a row")


func test_solo_a_row_too_long_cuts_what_it_feeds_and_never_what_it_costs_or_cures() -> void:
	await _land()
	_fill(100.0)
	for locale: String in ["es", "en"]:
		var costs := PackedStringArray(["2 seguíos: visiones", "Energía -10", "Sed -10 a los 60 s"] if locale == "es" else ["2 in a row: visions", "Energy -10", "Thirst -10 after 60 s"])
		for cost: String in costs:
			assert_string_contains(_line(&"rum", 0, locale), cost)
		assert_true(_line(&"rum", 0, locale).begins_with(EffectLine.SEPARATOR.join(costs)), "the risk, what it takes, and then the rest: %s" % _line(&"rum", 0, locale))
	# A full stomach and a rotten steak: the 12 health is what there is to know.
	var rotten: ItemUseData = Spoilage.action_for(_item(&"bistec_toronja").uses[0], Spoilage.State.PODRIDO)
	assert_string_contains(EffectLine.text(rotten, body, null, words, "es"), "Salud -12 en 20 s")
	assert_string_contains(EffectLine.text(rotten, body, null, words, "en"), "Health -12 over 20 s")
	assert_string_contains(_line(&"noni", 0, "en"), "Cures poison")
	for id: StringName in GameState.content.list_ids(&"items"):
		for use: ItemUseData in _item(id).uses:
			var now: ItemUseData = Spoilage.action_for(use, Spoilage.State.PODRIDO) if _item(id).spoil_s > 0.0 else use
			for effect: EffectData in now.effects:
				if effect.kind == EffectData.Kind.METER_ADD and effect.meter == M.HEALTH and effect.amount < 0.0:
					assert_true(EffectLine.text(now, body, null, words, "en").contains("Health %d over" % roundi(effect.amount)), String(id))


# --- once a day --------------------------------------------------------------------------------------

func test_solo_a_gain_already_had_today_is_not_promised_again() -> void:
	await _land()
	for id: StringName in [&"milordo", &"bistec_toronja"]:
		_fill(40.0)
		body.inventory.add(id, 3)
		assert_string_contains(_line(id), "Ánimo +", "the day's first")
		assert_true(_use(id))
		var morale: float = body.meters.morale
		assert_gt(morale, 40.0)
		assert_false(_line(id).contains("Ánimo"), "said again: %s" % _line(id))
		assert_false(_card(id).contains("Ánimo +"), "nor on its card")
		assert_true(_use(id), "it still feeds")
		assert_eq(body.meters.morale, morale, "and the second lifts nobody")
	# With nothing else to give, the second one of the day is not swallowed for nothing.
	_fill(100.0)
	body.meters.morale = 40.0
	assert_false(_use(&"milordo"), "no thirst and no more cheer today: it stays in the bag")
	assert_eq(body.inventory.count_id(&"milordo"), 1)
	WeatherManager.sky.clock.day += 1
	assert_string_contains(_line(&"milordo"), "Ánimo +3", "tomorrow is another day")
	assert_true(_use(&"milordo"))
	assert_gt(body.meters.morale, 40.0)


func test_solo_the_botija_and_the_ball_say_what_is_left_of_the_day() -> void:
	await _land()
	_fill(40.0)
	for id: StringName in [&"botija", &"pelota", &"pelota_firmada"]:
		assert_string_contains(_line(id), "Ánimo +", String(id))
		for effect: EffectData in _item(id).uses[0].effects:
			EffectApplier.apply(effect, body, null)
		assert_eq(_line(id), "Hace ruido", "%s: only noise is left today" % id)


func test_solo_the_chargers_second_time_of_the_day_is_refused_for_what_it_is() -> void:
	await _land()
	_fill(40.0)
	body.climate.phase = DataEnums.DayPhase.DAY
	body.climate.weather_id = &"brisa"
	var slot: int = reef.in_hand(&"cargador_solar")
	assert_string_contains(_line(&"cargador_solar"), "Ánimo +6")
	assert_true(_use(&"cargador_solar"))
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.NOTHING_TO_DO, "its songs come once a day")
	# At 46 Ánimo nobody is "de lo más bien": what is in the way is the day.
	var strip: InventoryStrip = reef.shell.hud.strip
	assert_eq(strip.refusal_line(ItemUser.Reason.NOTHING_TO_DO, slot, 0), words.refusal(&"wasted_today", "es"))
	assert_eq(words.refusal(&"wasted_today", "es"), "Por hoy ya no da más.")
	assert_eq(words.refusal(&"wasted_today", "en"), "That's all it gives today.")
	body.inventory.add(&"milordo", 2)
	assert_true(_use(&"milordo"))
	body.meters.thirst = 100.0
	assert_eq(strip.refusal_line(ItemUser.Reason.NOTHING_TO_DO, _slot(&"milordo"), 0), "No tienes sed.", "a drink is still for the thirst")
	WeatherManager.sky.clock.day += 1
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.OK)


# --- food that turned ---------------------------------------------------------------------------------

func test_solo_the_card_of_turned_food_tells_what_it_does_now() -> void:
	await _land()
	_fill(40.0)
	# Turning: half of it, and the time it has before it rots.
	body.inventory.add(&"fish_raw", 1, -1, 300.0)
	var card: String = _card(&"fish_raw")
	assert_string_contains(card, "Pescado crudo (pasao)")
	assert_string_contains(card, "Hambre +15 ")
	assert_string_contains(card, "Pasao: le quedan 5 min")
	assert_false(card.contains("Fresco"), "it is not fresh")
	assert_string_contains(_card(&"fish_raw", "en"), "Turning: 5 min left")
	assert_string_contains(card, "Candela 20 s: Pescado asado", "it still roasts")
	# Rotten: what little it feeds, what it costs, and no clock.
	body.inventory.slots[_slot(&"fish_raw")].spoil_left_s = 0.0
	card = _card(&"fish_raw")
	assert_string_contains(card, "Pescado crudo (podrío)")
	assert_string_contains(card, "Hambre +8 ")
	assert_string_contains(card.replace("\n  ", " "), "Salud -12 en 20 s")
	assert_string_contains(card, "Podrío: no te lo comas")
	assert_false(card.contains("Se echa a perder"), "no fresh food's clock")
	assert_false(card.contains("Pescao salao"), "the sun dries no rotten fish")
	assert_false(card.contains("Pescado asado"), "and the fire gives it back rotten")
	assert_string_contains(_card(&"fish_raw", "en"), "Rotten: don't eat it")
	assert_string_contains(_card(&"fish_raw", "en"), "Raw fish (rotten)")
	var hunger: float = body.meters.hunger
	EffectApplier.roll = func() -> float: return 0.99
	assert_true(_use(&"fish_raw"))
	assert_almost_eq(body.meters.hunger, hunger + 7.5, 0.01)
	_live(20.0)
	assert_almost_eq(body.meters.health, 28.0, 0.01, "and the 12 it said")


func test_solo_the_strips_own_card_drops_what_rotten_food_goes_into() -> void:
	await _land()
	var strip: InventoryStrip = reef.shell.hud.strip
	body.inventory.add(&"fish_raw", 1, -1, 0.0)
	var card: String = strip.card_text(_slot(&"fish_raw")).text()
	assert_string_contains(card, "(podrío)")
	assert_false(card.contains("Salar la pesca"), "no recipe takes rotten catch: %s" % card)
	body.inventory.slots[_slot(&"fish_raw")].spoil_left_s = _item(&"fish_raw").spoil_s
	assert_false(strip.card_text(_slot(&"fish_raw")).text().contains("podrío"))


# --- the can, by hand, in the pot and for a friend -----------------------------------------------------

func test_solo_the_pot_asks_for_what_opens_the_can() -> void:
	await _land()
	var fire := FIRE_SCENE.instantiate() as Fire
	reef.session.add_child(fire)
	fire.set_physics_process(false)
	fire.global_position = body.global_position
	fire.light()
	var pot := Caldero.attach_to(fire)
	reef.in_hand(&"caldero")
	assert_true(pot.mount(body))
	var slot: int = reef.in_hand(&"canned_food", 2)
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.CONDITION, "the hand refuses it")
	assert_eq(InteractPrompt.tool_lines(pot.interactable, body, words, "es"), PackedStringArray(["Te falta con qué abrir la lata."]))
	assert_eq(InteractPrompt.tool_lines(pot.interactable, body, words, "en"), PackedStringArray(["You need something to open the can."]))
	pot.interactable.interacted.emit(body)
	assert_eq(pot.ids(), [] as Array[StringName], "and so does the pot")
	assert_eq(body.inventory.count_id(&"canned_food"), 2)
	assert_eq(body.inventory.count_id(&"caldero"), 0, "no empty can out of a shut one")
	# Nor does the fire's own row send for a can that will not go in: it names what does.
	body.held_slot = _empty_slot()
	assert_eq(Candela.lines(pot.interactable, body, words, "es"), PackedStringArray([words.line(&"pot_needs", "es") % pot.table.min_ingredients]))
	body.inventory.add(&"fish_raw", 1)
	assert_eq(Candela.lines(pot.interactable, body, words, "es"), PackedStringArray([words.line(&"pot_hand", "es") % "Pescado crudo"]))
	# With pliers it goes in, and they wear as they do by hand.
	body.inventory.add(&"pliers", 1)
	assert_eq(Candela.lines(pot.interactable, body, words, "es"), PackedStringArray([words.line(&"pot_hand", "es") % _item(&"canned_food").get_display_name("es")]))
	body.held_slot = _slot(&"canned_food")
	var before: int = body.inventory.slots[_slot(&"pliers")].uses_left
	assert_eq(InteractPrompt.tool_lines(pot.interactable, body, words, "es"), PackedStringArray())
	pot.interactable.interacted.emit(body)
	assert_eq(pot.ids(), [&"canned_food"] as Array[StringName])
	assert_eq(body.inventory.slots[_slot(&"pliers")].uses_left, before - 1)
	assert_true(_use(&"canned_food"), "by hand, the other one")
	assert_eq(body.inventory.slots[_slot(&"pliers")].uses_left, before - 2, "for the same wear")
	assert_eq(body.inventory.count_id(&"caldero"), 1, "the can eaten leaves its tin; the one in the pot, with the dish (una-lata-un-caldero)")
	# A coconut cracks on a rock and salt opens itself: neither asks for anything.
	for id: StringName in [&"coco", &"salt"]:
		body.held_slot = reef.in_hand(id)
		assert_eq(InteractPrompt.tool_lines(pot.interactable, body, words, "es"), PackedStringArray(), String(id))
		pot.interactable.interacted.emit(body)
	assert_eq(pot.ids(), [&"canned_food", &"coco", &"salt"] as Array[StringName])


func test_solo_the_suero_that_stands_you_up_cools_you_too() -> void:
	await _land()
	body.meters.heat = 80.0
	body.meters.thirst = 20.0
	body.meters.harm(200.0, DeathCause.OTHER)
	assert_true(body.meters.last_stand, "alone, a last stand")
	body.inventory.add(&"suero_casero", 1)
	assert_true(_use(&"suero_casero"))
	assert_false(body.meters.last_stand)
	assert_almost_eq(body.meters.heat, 70.0, 0.5)


func test_solo_a_companion_eats_the_can_a_player_can_open() -> void:
	await _land()
	var keeper := CompanionKeeper.of(reef.session)
	keeper._join(CHINO, body.global_position)
	var chino := keeper.body_of(CHINO)
	var member: CompanionKeeper.Member = keeper.members[CHINO]
	member.state.hunger = 20.0
	body.global_position = chino.global_position + Vector2(8.0, 0.0)
	reef.in_hand(&"canned_food", 2)
	# Nothing that opens it: the prompt says why, and nobody blames the food.
	assert_eq(InteractPrompt.tool_lines(chino.interactable, body, words, "es"), PackedStringArray(["Te falta con qué abrir la lata."]))
	assert_string_starts_with(keeper.prompt_for(chino, body, "es"), "Hablar")
	chino.interactable.use(body)
	assert_eq(body.inventory.count_id(&"canned_food"), 2)
	assert_false(String(_heard()).contains("food_refused"), "no word about raw or rotten: %s" % _heard())
	# With a knife the player opens it for him, as for themself.
	body.inventory.add(&"knife", 1)
	var before: int = body.inventory.slots[_slot(&"knife")].uses_left
	assert_eq(keeper.prompt_for(chino, body, "es"), "Darle de comer a El Chino")
	assert_eq(InteractPrompt.tool_lines(chino.interactable, body, words, "es"), PackedStringArray())
	chino.interactable.use(body)
	assert_eq(body.inventory.count_id(&"canned_food"), 1, "he eats it")
	assert_almost_eq(member.state.hunger, 50.0, 0.1)
	assert_string_starts_with(String(_heard()), "el_chino_fed")
	assert_eq(body.inventory.slots[_slot(&"knife")].uses_left, before - 1, "the knife wears")
	assert_eq(body.inventory.count_id(&"caldero"), 1, "and the empty can is the player's, as when they eat it")
	# So is the horn a conch leaves.
	member.state.hunger = 20.0
	body.inventory.slots[_slot(&"canned_food")].clear()
	reef.in_hand(&"conch")
	chino.interactable.use(body)
	assert_eq(body.inventory.count_id(&"conch"), 0)
	assert_eq(body.inventory.count_id(&"conch_horn"), 1, "the shell stays with who opened it")
	# Raw stays raw.
	reef.in_hand(&"fish_raw")
	chino.interactable.use(body)
	assert_eq(body.inventory.count_id(&"fish_raw"), 1)
	assert_string_starts_with(String(_heard()), "el_chino_food_refused")


func test_solo_yunior_joins_on_a_can_a_player_can_open() -> void:
	await _land()
	var npcs := NpcKeeper.of(reef.session)
	var keeper := CompanionKeeper.of(reef.session)
	var yunior := GameState.content.get_entry(&"npcs", &"yunior") as NpcData
	var standing := NpcKeeper.BODY_SCENE.instantiate() as NpcBody
	standing.setup(yunior, npcs)
	add_child_autofree(standing)
	reef.in_hand(&"canned_food")
	assert_eq(npcs.prompt_for(&"yunior", body, "es"), "Hablar con Yunior", "a shut can is no meal yet")
	assert_eq(InteractPrompt.tool_lines(standing.interactable, body, words, "es"), PackedStringArray(["Te falta con qué abrir la lata."]))
	assert_eq(keeper._first_meal(&"yunior", body, yunior.companion, body.global_position), CompanionKeeper.ASK_FOOD, "and he still asks for food")
	assert_eq(body.inventory.count_id(&"canned_food"), 1)
	body.inventory.add(&"pliers", 1)
	assert_eq(npcs.prompt_for(&"yunior", body, "es"), "Darle de comer a Yunior")
	assert_eq(InteractPrompt.tool_lines(standing.interactable, body, words, "es"), PackedStringArray())
	assert_eq(keeper._first_meal(&"yunior", body, yunior.companion, body.global_position), CompanionKeeper.JOIN)
	# se-te-ve-en-el-cuerpo: and it is seen in the hand that gives it.
	var gift := Giving.of(reef.session).gift_of(CoopSession.HOST_ID)
	assert_true(gift != null and gift.item_id == &"canned_food")
	await wait_process_frames(2)
	assert_true(keeper.has_joined(&"yunior"))
	assert_eq(body.inventory.count_id(&"canned_food"), 0)
	assert_eq(body.inventory.count_id(&"caldero"), 1)
	# Nobody who joins by talking is handed a can on the way.
	var talker := NpcKeeper.BODY_SCENE.instantiate() as NpcBody
	talker.setup(GameState.content.get_entry(&"npcs", CHINO) as NpcData, npcs)
	add_child_autofree(talker)
	body.inventory.slots[_slot(&"pliers")].clear()
	reef.in_hand(&"canned_food")
	assert_eq(InteractPrompt.tool_lines(talker.interactable, body, words, "es"), PackedStringArray())


func test_solo_a_companion_turns_the_seas_food_down_for_the_red_tide_and_says_so() -> void:
	await _land()
	var keeper := CompanionKeeper.of(reef.session)
	keeper._join(CHINO, body.global_position)
	var chino := keeper.body_of(CHINO)
	var member: CompanionKeeper.Member = keeper.members[CHINO]
	member.state.hunger = 20.0
	body.global_position = chino.global_position + Vector2(8.0, 0.0)
	reef.session.run_record.set_flag(MareaRoja.FLAG)
	reef.in_hand(&"fish_cooked")
	chino.interactable.use(body)
	assert_eq(body.inventory.count_id(&"fish_cooked"), 1, "he turns it down")
	assert_eq(_heard(), &"el_chino_food_red_tide", "roasted, fresh and known: the tide is what is wrong with it")
	# What is rotten is rotten, tide or no tide.
	body.inventory.slots[_slot(&"fish_cooked")].spoil_left_s = 0.0
	chino.interactable.use(body)
	assert_string_starts_with(String(_heard()), "el_chino_food_refused")
	reef.session.run_record.clear_flag(MareaRoja.FLAG)
	body.inventory.slots[_slot(&"fish_cooked")].spoil_left_s = _item(&"fish_cooked").spoil_s
	chino.interactable.use(body)
	assert_eq(body.inventory.count_id(&"fish_cooked"), 0, "with the tide gone he eats it")


func test_solo_a_companion_is_given_boiled_water_and_the_water_pouch() -> void:
	await _land()
	var keeper := CompanionKeeper.of(reef.session)
	keeper._join(CHINO, body.global_position)
	var chino := keeper.body_of(CHINO)
	var member: CompanionKeeper.Member = keeper.members[CHINO]
	body.global_position = chino.global_position + Vector2(8.0, 0.0)
	for id: StringName in [&"agua_hervida", &"bolsa_de_agua"]:
		member.flask = 0.0
		member.state.flask = 0.0
		chino.show_state(member.state)
		reef.in_hand(id)
		assert_eq(keeper.prompt_for(chino, body, "es"), "Darle agua a El Chino", String(id))
		chino.interactable.use(body)
		assert_eq(body.inventory.count_id(id), 0, "%s poured in" % id)
		assert_eq(member.flask, 50.0, "as a cup of rain")


func _heard() -> StringName:
	var heard: Array[StringName] = NpcKeeper.of(reef.session).last_heard
	return heard[0] if not heard.is_empty() else &""
