extends GutTest
## de-que-fue (survival-meters "Cause ids"; endings-progression "Death one-liners"), with exactly 1
## player, offline: a death names what did it. A rock or floating wood that kills a swimmer, rotten
## food and the manzanillo each record a cause of their own, with its label and its own one-liners,
## where they all read "causa desconocida" before; an effect that takes health must name its cause.

const K := CrossingBeat.Kind
const NEW_CAUSES: Array[StringName] = [DeathCause.ROCK, DeathCause.DEBRIS, DeathCause.ROTTEN, DeathCause.POISON]


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	NetManager.leave()


func _meters() -> SurvivalMeters:
	var meters := SurvivalMeters.new()
	add_child_autofree(meters)
	meters.solo = true
	return meters


# Ticks `meters` on land for `seconds` in 1 s steps, with thirst and hunger kept full so neither
# names the death.
func _live(meters: SurvivalMeters, seconds: int) -> void:
	for i: int in seconds:
		meters.thirst = 100.0
		meters.hunger = 100.0
		meters.tick(1.0, MeterContext.new())


# A lone swimmer at `health` in the line of a `kind` beat 30 s into a swim crossing, after it passes.
func _swimmer_hit_by(kind: CrossingBeat.Kind, health: float, extra: int = 0) -> PlayerBody:
	var crossing := CrossingRig.make(self, &"binoculars_swim", 1, 0.0, 60.0, [CrossingBeat.create(30.0, kind, 0, extra)])
	var body := crossing.body_of(1)
	body.meters.solo = true
	CrossingRig.run(crossing, 25.0)
	body.global_position = crossing.deck_center()
	body.meters.health = health
	CrossingRig.run(crossing, 6.0)
	return body


func test_solo_a_rock_that_kills_a_swimmer_is_the_cause() -> void:
	var body := _swimmer_hit_by(K.ROCK, 10.0)
	assert_true(body.meters.dead, "the rock's 15 takes the 10, and at sea there is no last stand")
	assert_eq(DeathCause.of(body.meters), DeathCause.ROCK)
	assert_eq(DeathCause.label(DeathCause.ROCK, GameState.content), "las piedras")


func test_solo_a_waterspout_that_kills_a_swimmer_is_not_a_rock() -> void:
	var body := _swimmer_hit_by(K.ROCK, 10.0, CrossingBeat.WATERSPOUT)
	assert_true(body.meters.dead)
	assert_eq(DeathCause.of(body.meters), DeathCause.WATERSPOUT)
	assert_eq(DeathCause.label(DeathCause.WATERSPOUT, GameState.content), "la tromba")


func test_solo_floating_wood_that_kills_a_swimmer_is_the_cause() -> void:
	var body := _swimmer_hit_by(K.DEBRIS, 4.0)
	assert_true(body.meters.dead, "the wood's 5 takes the 4")
	assert_eq(DeathCause.of(body.meters), DeathCause.DEBRIS)
	assert_eq(DeathCause.label(DeathCause.DEBRIS, GameState.content), "palos en el agua")


func test_solo_rotten_food_that_kills_is_the_cause() -> void:
	var meters := _meters()
	meters.health = 5.0
	var harms: int = 0
	for effect: EffectData in FoodTuning.standard().podrido_effects:
		if effect.kind == EffectData.Kind.METER_ADD and effect.meter == DataEnums.Meter.HEALTH and effect.amount < 0.0:
			harms += 1
		EffectApplier.add_meter_to(effect, meters)
	assert_gt(harms, 0, "eating podrido takes health")
	_live(meters, 9)
	assert_true(meters.last_stand, "12 over 20 s takes the 5 in under 9 s")
	_live(meters, 13)
	assert_true(meters.dead, "and the 12 s last stand runs out")
	assert_eq(DeathCause.of(meters), DeathCause.ROTTEN)
	assert_eq(DeathCause.label(DeathCause.ROTTEN, GameState.content), "comida podrida")


func test_solo_the_manzanillo_that_kills_is_poison() -> void:
	var meters := _meters()
	meters.health = 10.0
	var item := GameState.content.get_entry(&"items", &"manzanillo") as ItemData
	EffectApplier.add_meter_to(item.uses[0].effects[0], meters)
	_live(meters, 30)
	assert_true(meters.dead, "50 over 60 s takes the 10 in 12 s, then the last stand")
	assert_eq(DeathCause.of(meters), DeathCause.POISON)
	assert_eq(DeathCause.label(DeathCause.POISON, GameState.content), "veneno")


func test_a_named_loss_at_once_records_its_cause() -> void:
	var meters := _meters()
	meters.health = 5.0
	meters.add(DataEnums.Meter.HEALTH, -10.0, DeathCause.POISON)
	assert_true(meters.last_stand)
	_live(meters, 12)
	assert_eq(DeathCause.of(meters), DeathCause.POISON)


func test_each_new_cause_is_a_fixed_id_with_a_label_and_lines_of_its_own() -> void:
	var lines := DeathLines.from_catalog(GameState.content)
	for cause: StringName in NEW_CAUSES:
		assert_true(DeathCause.FIXED.has(cause), String(cause))
		assert_eq(DeathCause.checked(cause, GameState.content), cause, "%s comes through from the host" % cause)
		assert_ne(DeathCause.label(cause, null), DeathCause.LABELS[DeathCause.OTHER], String(cause))
		assert_gte(lines.count(cause), 2, "%s has its own lines" % cause)
	assert_eq(lines.line_for(DeathCause.ROCK, 0, 0).id, &"death_rock_1")
	var summary := RunSummary.new()
	summary._add_dead("Yoel", 1, DeathCause.ROCK, 0, lines, GameState.content, "es")
	assert_eq(summary.entries[0]["cause_label"], "las piedras", "the summary reads the label")
	assert_eq(summary.entries[0]["line_id"], &"death_rock_1", "and the rock's own line")


func test_an_effect_that_takes_health_must_name_its_cause() -> void:
	var catalog := GameState.content
	var effect := EffectData.new()
	effect.meter = DataEnums.Meter.HEALTH
	effect.amount = -10.0
	assert_eq(ContentValidator._check_harm_cause(catalog, "items/x", "uses[0].effects[0].", effect).size(), 1, "no cause: a problem")
	effect.cause = &"tiburon_volador"
	assert_eq(ContentValidator._check_harm_cause(catalog, "items/x", "", effect).size(), 1, "an unknown cause: a problem")
	effect.cause = DeathCause.POISON
	assert_eq(ContentValidator._check_harm_cause(catalog, "items/x", "", effect).size(), 0)
	effect.cause = &"reef_shark"
	assert_eq(ContentValidator._check_harm_cause(catalog, "items/x", "", effect).size(), 0, "a creature is a cause")
	var heal := EffectData.new()
	heal.meter = DataEnums.Meter.HEALTH
	heal.amount = 10.0
	assert_eq(ContentValidator._check_harm_cause(catalog, "items/x", "", heal).size(), 0, "a gain names nothing")


func test_the_shipped_harms_name_their_causes() -> void:
	assert_eq(ContentValidator.validate(ContentCatalog.new()), PackedStringArray())
	var manzanillo := GameState.content.get_entry(&"items", &"manzanillo") as ItemData
	assert_eq(manzanillo.uses[0].effects[0].cause, DeathCause.POISON)
	for effect: EffectData in FoodTuning.standard().podrido_effects:
		if effect.kind == EffectData.Kind.METER_ADD and effect.meter == DataEnums.Meter.HEALTH and effect.amount < 0.0:
			assert_eq(effect.cause, DeathCause.ROTTEN, "the podrido harm is not in the catalog, so it is checked here")
