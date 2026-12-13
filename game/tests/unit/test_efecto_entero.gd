extends GutTest
## efecto-entero (crafting-inventory "Drain multipliers", "Rolled outcomes", "A use that needs a
## fire says so"): the item effects content-batch-3 wrote that nothing ran yet. With exactly 1
## player, offline, through the real use path.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
## The beach mushroom's second use is eating it (its first rubs it into a fish for bait).
const EAT_USE: int = 1


func after_each() -> void:
	EffectApplier.roll = Callable()
	NetManager.leave()


func _solo() -> Array:
	NetManager.start_solo()
	WeatherManager.stop()
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	session.climate = ClimateState.new()
	add_child_autofree(session)
	session.start()
	await wait_process_frames(2)
	var body := session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.changed.emit()
	return [session, body]


func _slot_of(body: PlayerBody, id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			return i
	return -1


func _context() -> MeterContext:
	var context := MeterContext.new()
	return context


# --- drain multipliers ---------------------------------------------------------------------------

func test_a_drain_multiplier_doubles_thirst_for_its_seconds_only() -> void:
	var plain := SurvivalMeters.new()
	var boosted := SurvivalMeters.new()
	add_child_autofree(plain)
	add_child_autofree(boosted)
	boosted.boost_drain(DataEnums.Meter.THIRST, 2.0, 60.0)
	assert_eq(boosted.drain_boost(DataEnums.Meter.THIRST), 2.0)
	assert_eq(boosted.drain_boost(DataEnums.Meter.HUNGER), 1.0, "only the named meter")
	for i: int in 10:
		plain.tick(1.0, _context())
		boosted.tick(1.0, _context())
	var plain_loss: float = 100.0 - plain.thirst
	var boosted_loss: float = 100.0 - boosted.thirst
	assert_gt(plain_loss, 0.0, "thirst drains in this context")
	assert_almost_eq(boosted_loss, plain_loss * 2.0, 0.01, "twice the thirst while it runs")
	for i: int in 60:
		boosted.tick(1.0, _context())
	assert_eq(boosted.drain_boost(DataEnums.Meter.THIRST), 1.0, "over after its 60 s")


func test_a_second_multiplier_keeps_the_stronger_and_the_longer() -> void:
	var meters := SurvivalMeters.new()
	add_child_autofree(meters)
	meters.boost_drain(DataEnums.Meter.THIRST, 2.0, 10.0)
	meters.boost_drain(DataEnums.Meter.THIRST, 1.5, 60.0)
	assert_eq(meters.drain_boost(DataEnums.Meter.THIRST), 2.0, "the stronger, not the product")
	for i: int in 30:
		meters.tick(1.0, _context())
	assert_eq(meters.drain_boost(DataEnums.Meter.THIRST), 2.0, "the longer time")


func test_solo_eating_manchineel_doubles_thirst() -> void:
	var parts: Array = await _solo()
	var body: PlayerBody = parts[1]
	body.meters.hunger = 50.0
	body.inventory.add(&"manzanillo", 1)
	assert_true(ItemUser.use(body, _slot_of(body, &"manzanillo"), 0))
	assert_eq(body.meters.drain_boost(DataEnums.Meter.THIRST), 2.0, "the little apple of death: thirst ×2")


# --- rolled outcomes -----------------------------------------------------------------------------

func test_solo_the_beach_mushroom_gives_one_outcome_of_its_roll() -> void:
	var parts: Array = await _solo()
	var body: PlayerBody = parts[1]
	body.meters.hunger = 50.0
	body.inventory.add(&"hongo_playa", 2)
	EffectApplier.roll = func() -> float: return 0.1
	assert_true(ItemUser.use(body, _slot_of(body, &"hongo_playa"), EAT_USE))
	assert_true(body.meters.has_status(DataEnums.Status.HALLUCINATING), "a low roll lands on the visions (0.4)")
	assert_almost_eq(body.meters.hunger, 50.0, 0.01, "and not the meal")
	body.meters.set_status(DataEnums.Status.HALLUCINATING, false)
	body.meters.hallucinating = false
	EffectApplier.roll = func() -> float: return 0.7
	assert_true(ItemUser.use(body, _slot_of(body, &"hongo_playa"), EAT_USE))
	assert_false(body.meters.has_status(DataEnums.Status.HALLUCINATING), "a high roll is the meal")
	assert_gt(body.meters.hunger, 55.0, "+10 hunger (0.6)")


func test_a_roll_group_picks_by_weight_and_may_pick_nothing() -> void:
	var a := EffectData.new()
	a.roll_group = 1
	a.chance = 0.3
	var b := EffectData.new()
	b.roll_group = 1
	b.chance = 0.3
	var alone := EffectData.new()
	var effects: Array[EffectData] = [a, b, alone]
	EffectApplier.roll = func() -> float: return 0.2
	assert_eq(EffectApplier.rolled(effects), [a, alone] as Array[EffectData])
	EffectApplier.roll = func() -> float: return 0.5
	assert_eq(EffectApplier.rolled(effects), [b, alone] as Array[EffectData])
	EffectApplier.roll = func() -> float: return 0.9
	assert_eq(EffectApplier.rolled(effects), [alone] as Array[EffectData], "0.6 to 1 rolls nothing")


# --- a use that needs a fire ---------------------------------------------------------------------

func test_solo_wild_tobacco_with_no_fire_says_it_needs_one() -> void:
	var parts: Array = await _solo()
	var session: CoopSession = parts[0]
	var body: PlayerBody = parts[1]
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	body.inventory.add(&"tabaco_silvestre", 1)
	var slot: int = _slot_of(body, &"tabaco_silvestre")
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.CONDITION, "no fire near")
	var line: String = hud.strip.refusal_line(ItemUser.Reason.CONDITION, slot, 0)
	assert_eq(line, hud.strip.text.refusal(&"need_fire", Habla.locale), "names the fire, not 'Ahora no se puede'")
