extends GutTest
## cae-mal, with exactly 1 player, offline: what the items say they do to you, they do. Raw fish,
## crab, jutía, iguana, canned meat and turtle eggs sometimes poison (a drain of 20 health over 30 s, never
## below the floor) and noni ends it; the guao's touch burns the skin (10 over 20 s) and sábila ends it;
## an oyster cuts a bare hand and not a gloved one. Each shows its row on the meters panel, and the card
## says the risk.

const METERS_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")
const WORLD_ITEM_SCENE: PackedScene = preload("res://scenes/items/world_item.tscn")
const ST := DataEnums.Status
const RAW: Array[StringName] = [&"fish_raw", &"crab_raw", &"hutia_raw", &"iguana_raw", &"canned_food", &"turtle_eggs"]

var words: HudText = HudText.load_default()


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	EffectApplier.roll = Callable()
	WeatherManager.stop()


func _body() -> PlayerBody:
	var session := CrossingRig.make_session(self, 1)
	return session.body(1)


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


func _status_effect(item: ItemData) -> EffectData:
	for action: ItemUseData in item.uses:
		for effect: EffectData in action.effects:
			if effect.kind == EffectData.Kind.APPLY_STATUS:
				return effect
	return null


func _run(body: PlayerBody, seconds: float) -> void:
	var context := MeterContext.new()
	var step: float = 0.5
	for i: int in roundi(seconds / step):
		body.meters.tick(step, context)


func _pick(body: PlayerBody, id: StringName) -> void:
	var item := WORLD_ITEM_SCENE.instantiate() as WorldItem
	item.item_id = id
	item.position = body.global_position
	body.get_parent().add_child(item)
	item._on_interacted(body)


func _slot_of(body: PlayerBody, id: StringName) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			return index
	return -1


func test_every_raw_food_can_poison_and_says_so() -> void:
	for id: StringName in RAW:
		var effect := _status_effect(_item(id))
		assert_not_null(effect, "%s has its risk" % id)
		if effect == null:
			continue
		assert_eq(effect.status, ST.POISON)
		assert_true(EffectApplier.DRAINING.has(effect.status), "%s's poison is applied, not skipped" % id)
		assert_lt(effect.chance, 1.0, "only sometimes")
	var fish := ItemCardText.build(_item(&"fish_raw"), null, _body(), (load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning), words, "es")
	assert_string_contains(fish.text(), "A veces veneno", "the card says the risk")


# el-ingles-al-dia: the notice row holds one line, and "Hunger +35 (room for 10) · Energy +10 ·
# Sometimes p…" hid the one thing to know before eating it.
func test_solo_the_row_over_a_raw_food_says_its_risk_whole() -> void:
	var body := _body()
	for hunger: float in [20.0, 90.0]:
		body.meters.hunger = hunger
		body.meters.energy = 95.0
		for id: StringName in RAW:
			for action: ItemUseData in _item(id).uses:
				if not action.effects.any(func(effect: EffectData) -> bool: return effect.kind == EffectData.Kind.APPLY_STATUS):
					continue
				var risk: Dictionary[String, String] = {"es": "A veces veneno", "en": "Sometimes poison"}
				for locale: String in risk:
					var row: String = EffectLine.text(action, body, null, words, locale)
					assert_string_contains(row, risk[locale], "%s at hunger %d" % [id, hunger])
					assert_lte(HudStyle.text_px(row), EffectLine.MAX_PX)


func test_solo_bad_fish_poisons_drains_20_over_30_s_then_wears_off() -> void:
	var body := _body()
	# bien-comio-y-dormio: hungry, so what is measured is the drain alone and nothing mends.
	body.meters.hunger = 40.0
	body.meters.health = 100.0
	EffectApplier.roll = func() -> float: return 0.0
	var effect := _status_effect(_item(&"fish_raw"))
	EffectApplier.apply(effect, body, null)
	assert_true(body.meters.has_status(ST.POISON), "this time it went bad")
	assert_almost_eq(body.meters.status_drain_per_s(ST.POISON), 20.0 / 30.0, 0.0001)
	assert_almost_eq(body.meters.status_time_left(ST.POISON), 30.0, 0.001)
	_run(body, 15.0)
	assert_almost_eq(body.meters.health, 90.0, 0.2, "half the drain at half the time")
	_run(body, 16.0)
	assert_false(body.meters.has_status(ST.POISON), "it wears off")
	assert_almost_eq(body.meters.health, 80.0, 0.2, "20 in all")
	_run(body, 10.0)
	assert_almost_eq(body.meters.health, 80.0, 0.2, "and nothing after")


func test_solo_good_luck_means_no_poison() -> void:
	var body := _body()
	EffectApplier.roll = func() -> float: return 0.95
	EffectApplier.apply(_status_effect(_item(&"fish_raw")), body, null)
	assert_false(body.meters.has_status(ST.POISON), "the roll was over the chance")


func test_solo_poison_never_downs_or_kills() -> void:
	var body := _body()
	# bien-comio-y-dormio: hungry, so what is measured is the drain alone and nothing mends.
	body.meters.hunger = 40.0
	body.meters.health = 5.0
	EffectApplier.roll = func() -> float: return 0.0
	EffectApplier.apply(_status_effect(_item(&"canned_food")), body, null)
	_run(body, 40.0)
	assert_almost_eq(body.meters.health, body.meters.tuning.bleeding_floor, 0.001, "down to the floor and no further")
	assert_false(body.meters.downed)
	assert_false(body.meters.dead)


func test_solo_noni_ends_the_poison() -> void:
	var body := _body()
	# bien-comio-y-dormio: hungry, so what is measured is the drain alone and nothing mends.
	body.meters.hunger = 40.0
	body.meters.health = 100.0
	EffectApplier.roll = func() -> float: return 0.0
	EffectApplier.apply(_status_effect(_item(&"fish_raw")), body, null)
	_run(body, 6.0)
	var poisoned_at: float = body.meters.health
	for effect: EffectData in _item(&"noni").uses[0].effects:
		if effect.kind == EffectData.Kind.CURE_STATUS:
			EffectApplier.apply(effect, body, null)
	assert_false(body.meters.has_status(ST.POISON), "noni ends it")
	assert_eq(body.meters.status_drain_per_s(ST.POISON), 0.0)
	_run(body, 10.0)
	assert_almost_eq(body.meters.health, poisoned_at, 0.001, "no more drain")


func test_solo_the_guao_burns_and_sabila_soothes() -> void:
	var body := _body()
	body.meters.health = 100.0
	_pick(body, &"guao")
	assert_true(body.meters.has_status(ST.SUNBURN), "the touch burns")
	assert_almost_eq(body.meters.status_drain_per_s(ST.SUNBURN), 10.0 / 20.0, 0.0001)
	_run(body, 10.0)
	assert_almost_eq(body.meters.health, 95.0, 0.2)
	for effect: EffectData in _item(&"aloe").uses[0].effects:
		if effect.kind == EffectData.Kind.CURE_STATUS:
			EffectApplier.apply(effect, body, null)
	assert_false(body.meters.has_status(ST.SUNBURN), "sábila: 'pa' la quemadura también sirve'")
	var card := ItemCardText.build(_item(&"guao"), null, body, (load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning), words, "es")
	assert_string_contains(card.text(), "Ojo al cogerlo: quemadura", "the card warns of the burn once")
	assert_eq(ItemCardText.pickup_parts(_item(&"guao"), body, words, "es"), PackedStringArray(["quemadura (Salud -10 en 20 s)"]), "and how bad it is")
	assert_eq(ItemCardText.pickup_parts(_item(&"guao"), body, words, "en").size(), 1)


func test_solo_oysters_cut_a_bare_hand_and_not_a_gloved_one() -> void:
	var body := _body()
	_pick(body, &"oysters")
	assert_true(body.meters.has_status(ST.BLEEDING), "bare hands: cut")
	var cut: PackedStringArray = ItemCardText.pickup_parts(_item(&"oysters"), _body(), words, "es")
	assert_eq(cut, PackedStringArray(["sangrado (Salud -%d en %d s)" % [roundi(body.meters.tuning.bleeding_health_per_s * body.meters.tuning.bleeding_s), roundi(body.meters.tuning.bleeding_s)]]), "and the card says what it takes")
	assert_almost_eq(body.meters.bleeding_left_s, body.meters.tuning.bleeding_s, 0.001, "bleeding's own time")
	# Since equipment (#204) gloves work only worn: carried in the bag they do not shield the hand.
	var carried := _body()
	carried.inventory.add(&"gloves", 1)
	_pick(carried, &"oysters")
	assert_true(carried.meters.has_status(ST.BLEEDING), "gloves in the bag: cut")
	var gloved := _body()
	gloved.inventory.add(&"gloves", 1)
	assert_true(Equipo.toggle(gloved.inventory, _slot_of(gloved, &"gloves")), "the gloves go on")
	_pick(gloved, &"oysters")
	assert_false(gloved.meters.has_status(ST.BLEEDING), "gloves worn: no cut")


func test_solo_the_rows_say_envenenao_and_quemao() -> void:
	var meters := SurvivalMeters.new()
	meters.solo = true
	add_child_autofree(meters)
	var hud := METERS_SCENE.instantiate() as MetersHud
	add_child_autofree(hud)
	hud.bind(meters)
	var poisoned := hud.status_row(&"poisoned")
	var burnt := hud.status_row(&"burnt")
	assert_not_null(poisoned)
	assert_not_null(burnt)
	assert_false(poisoned.visible)
	assert_false(burnt.visible)
	meters.start_draining_status(ST.POISON, 30.0, -20.0)
	await wait_process_frames(1)
	assert_true(poisoned.visible, "Envenenao while it drains")
	assert_eq(poisoned.word.text, "Envenenao")
	meters.start_draining_status(ST.SUNBURN, 20.0, -10.0)
	await wait_process_frames(1)
	assert_true(burnt.visible)
	assert_eq(burnt.word.text, "Quemao")
	meters.set_status(ST.POISON, false)
	meters.set_status(ST.SUNBURN, false)
	await wait_process_frames(1)
	assert_false(poisoned.visible, "gone with the cure")
	assert_false(burnt.visible)
