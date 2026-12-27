extends GutTest
## bien-comio-y-dormio with exactly 1 player, offline: a hurt player who keeps fed and watered mends
## slowly ashore, faster lying down (a siesta, a night by a fire), for the hunger it costs; not at sea,
## in the water, thirsty, hungry or with something still taking their health; full health costs nothing;
## and food off a fire heals a little, half once it has turned, nothing raw. A badly hurt player who eats
## and rests is back in shape before the next night.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const P := DataEnums.DayPhase
const M := DataEnums.Meter
const S := RestKeeper.State
const N := RestKeeper.Note
const STEP_S: float = 0.1
const SHADE: Vector2i = Vector2i(2, 2)
const NOON_S: float = 200.0
const HOT_FOOD: Dictionary[StringName, float] = {
	&"fish_cooked": 10.0, &"hutia_cooked": 10.0, &"iguana_cooked": 10.0, &"crab_cooked": 5.0,
	&"turtle_eggs_cooked": 5.0, &"bistec_toronja": 5.0, &"sancocho": 15.0, &"sancocho_salao": 15.0,
	&"sancocho_sazonao": 15.0,
}
const COLD_FOOD: Array[StringName] = [
	&"fish_raw", &"crab_raw", &"hutia_raw", &"iguana_raw", &"turtle_eggs", &"pescado_salao", &"canned_food",
	&"racion_americana", &"coco", &"mango", &"sea_grapes", &"mazacote", &"compota",
]

var tuning: RestTuning = RestTuning.standard()
var survival: SurvivalTuning = load("res://resources/survival_tuning.tres") as SurvivalTuning
var session: CoopSession
var keeper: RestKeeper
var body: PlayerBody
var waits: bool = false


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	waits = false
	var ground := GridTerrain.new()
	ground.set_shaded(Rect2i(SHADE, Vector2i.ONE))
	var holder := Node.new()
	add_child_autofree(holder)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.climate = ClimateState.new()
	holder.add_child(session)
	session.start()
	await wait_process_frames(2)
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	# The body's own first physics frame says so, and on a fast machine none has passed yet.
	body.meters.solo = true
	body.global_position = session.to_global(IslandLayout.cell_center(SHADE))
	keeper = RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(_rate: float) -> void: pass
	keeper.threat_source = func() -> bool: return false
	keeper.wait_source = func() -> bool: return waits
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.set_process(false)
	keeper.setup(session)
	_clock(P.DAY, NOON_S)


func after_each() -> void:
	Engine.time_scale = 1.0
	WeatherManager.stop()
	NetManager.leave()


func _clock(phase: DataEnums.DayPhase, time_s: float) -> void:
	session.climate.phase = phase
	session.climate.time_of_day_s = time_s
	session.climate.midday = time_s >= DayClock.MIDDAY_START_S and time_s < DayClock.MIDDAY_END_S


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		body.meters.tick(STEP_S, body._meter_context())
		keeper.step(STEP_S)


func _night_by_a_fire() -> void:
	_clock(P.NIGHT, DayClock.NIGHT_START_S)
	keeper.step(STEP_S)
	var fire := Node2D.new()
	session.add_child(fire)
	fire.global_position = body.global_position + Vector2(24.0, 0.0)
	fire.add_to_group(PlayerBody.FIRE_GROUP)


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


func _health_in(id: StringName) -> float:
	var total: float = 0.0
	for effect: EffectData in _item(id).uses[0].effects:
		if effect.kind == EffectData.Kind.METER_ADD and effect.meter == M.HEALTH:
			total += effect.amount
	return total


# --- resting ----------------------------------------------------------------------------------------

func test_the_numbers_are_data() -> void:
	assert_eq(survival.mend_health_per_s, 0.1)
	assert_eq(survival.mend_hunger_at, 50.0)
	assert_eq(survival.mend_thirst_at, 50.0)
	assert_eq(survival.heal_hunger_per_point, 0.25)
	assert_eq(tuning.heal_health_per_s, 0.2)
	assert_eq(tuning.heal_hunger_min, 20.0)


func test_well_fed_and_watered_a_body_mends_on_its_feet() -> void:
	body.meters.health = 40.0
	_run(30.0)
	assert_almost_eq(body.meters.health, 43.0, 0.01, "6 a minute")
	assert_almost_eq(body.meters.hunger, 100.0 - 30.0 * survival.hunger_per_s - 3.0 * survival.heal_hunger_per_point, 0.01, "for the food it costs")


func test_a_full_stomach_does_not_hold_back_a_fall() -> void:
	body.meters.health = 0.0
	body.meters.heal_from_food(1.0)
	assert_eq(body.meters.health, 0.0, "nothing mends at 0")
	body.meters.tick(STEP_S, MeterContext.new())
	assert_true(body.meters.last_stand or body.meters.dead, "they fall, fed or not")


func test_hungry_or_thirsty_it_does_not_mend() -> void:
	body.meters.health = 40.0
	body.meters.hunger = survival.mend_hunger_at - 0.1
	_run(5.0)
	assert_eq(body.meters.health, 40.0, "hungry")
	body.meters.hunger = 100.0
	body.meters.thirst = survival.mend_thirst_at - 0.1
	_run(5.0)
	assert_eq(body.meters.health, 40.0, "thirsty")


func test_not_at_sea_in_the_water_or_out_in_the_hurricane() -> void:
	for change: String in ["at_sea", "in_water", "storm"]:
		var context := MeterContext.new()
		body.meters.health = 40.0
		if change == "storm":
			context.storm_harm_per_s = 0.5
		else:
			context.set(change, true)
		body.meters.tick(1.0, context)
		assert_lte(body.meters.health, 40.0, change)


func test_a_wound_is_closed_before_it_mends() -> void:
	body.meters.health = 40.0
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	_run(10.0)
	assert_almost_eq(body.meters.health, 39.0, 0.01, "bleeding takes its own, and nothing comes back")
	body.meters.set_status(DataEnums.Status.BLEEDING, false)
	_run(10.0)
	assert_almost_eq(body.meters.health, 40.0, 0.01)


func test_the_last_point_does_not_mend_under_a_poison() -> void:
	body.meters.health = survival.bleeding_floor
	body.meters.start_draining_status(DataEnums.Status.POISON, 30.0, 20.0)
	_run(20.0)
	assert_eq(body.meters.health, survival.bleeding_floor, "still poisoned")


func test_a_siesta_heals_faster() -> void:
	body.meters.health = 40.0
	assert_eq(keeper.rest_for(1), N.NONE)
	_run(30.0)
	assert_eq(keeper.state_of(1), S.SIESTA)
	assert_almost_eq(body.meters.health, 40.0 + 30.0 * (tuning.heal_health_per_s + survival.mend_health_per_s), 0.02)


func test_a_night_asleep_heals_even_a_thirsty_player() -> void:
	_night_by_a_fire()
	body.meters.health = 30.0
	body.meters.thirst = 45.0
	assert_eq(keeper.rest_for(1), N.NONE)
	assert_eq(keeper.state_of(1), S.SLEEP)
	_run(tuning.full_night_s)
	assert_almost_eq(body.meters.health, 30.0 + tuning.full_night_s * tuning.heal_health_per_s, 0.05, "second by second, with no wait for dawn")


func test_waiting_for_the_dark_adds_nothing_of_its_own() -> void:
	waits = true
	_clock(P.DAY, tuning.siesta_end_s + 10.0)
	body.meters.health = 40.0
	body.meters.hunger = 45.0
	assert_eq(keeper.rest_for(1), N.NONE)
	assert_eq(keeper.state_of(1), S.WAIT)
	_run(30.0)
	assert_eq(body.meters.health, 40.0, "la-espera: the wait only makes dead time short")


func test_full_health_costs_no_hunger() -> void:
	keeper.rest_for(1)
	_run(30.0)
	assert_almost_eq(body.meters.hunger, 100.0 - 30.0 * survival.hunger_per_s, 0.01)
	assert_eq(body.meters.health, 100.0)


func test_an_empty_stomach_heals_nothing_and_healing_never_empties_one() -> void:
	body.meters.health = 40.0
	body.meters.hunger = tuning.heal_hunger_min
	keeper.rest_for(1)
	_run(10.0)
	assert_eq(body.meters.health, 40.0, "nothing in the stomach to heal with")
	body.meters.hunger = tuning.heal_hunger_min + 0.5
	for i: int in 200:
		body.meters.heal_from_food(tuning.heal_health_per_s * STEP_S, tuning.heal_hunger_min)
	assert_almost_eq(body.meters.hunger, tuning.heal_hunger_min, 0.0001, "healing stops at the mark")
	assert_between(body.meters.health, 41.5, 42.5)


func test_a_promise_keeps_its_price() -> void:
	body.meters.health_max = 80.0
	body.meters.health = 79.9
	keeper.rest_for(1)
	_run(10.0)
	assert_eq(body.meters.health, 80.0, "never past the most Salud they have left")


func test_the_fallen_do_not_heal() -> void:
	body.meters.health = 0.0
	body.meters.last_stand = true
	body.meters.heal_from_food(10.0)
	assert_eq(body.meters.health, 0.0)


# --- eating -----------------------------------------------------------------------------------------

func test_what_comes_off_a_fire_heals_a_little_and_nothing_else_does() -> void:
	for id: StringName in HOT_FOOD:
		assert_eq(_health_in(id), HOT_FOOD[id], String(id))
	for id: StringName in COLD_FOOD:
		assert_eq(_health_in(id), 0.0, String(id))


func test_solo_eats_a_roast_fish_hurt_and_with_a_full_stomach() -> void:
	body.meters.health = 50.0
	body.inventory.add(&"fish_cooked", 2)
	var slot: int = body.inventory.slots.find_custom(func(held: InventorySlot) -> bool: return held.item_id == &"fish_cooked")
	assert_true(session.use_for(1, slot, 0, 1))
	assert_almost_eq(body.meters.health, 60.0, 0.001)
	assert_eq(body.meters.hunger, 100.0, "worth eating for the health alone")


func test_a_fish_that_has_turned_heals_half() -> void:
	var turned: ItemUseData = Spoilage.action_for(_item(&"fish_cooked").uses[0], Spoilage.State.PASADO)
	for effect: EffectData in turned.effects:
		if effect.kind == EffectData.Kind.METER_ADD and effect.meter == M.HEALTH:
			assert_eq(effect.amount, 5.0)


# --- what the player sees ---------------------------------------------------------------------------

func test_the_salud_row_shows_its_green_arrow_while_they_mend() -> void:
	body.meters.health = 40.0
	var trend := MeterTrend.for_meter(M.HEALTH, survival)
	for i: int in 50:
		_run(STEP_S)
		trend.observe(body.meters.health, STEP_S)
	assert_eq(trend.mark(), MeterTrend.Mark.UP)


func test_the_card_says_the_health_in_a_roast_fish() -> void:
	body.meters.health = 50.0
	var card := ItemCardText.build(_item(&"fish_cooked"), null, body, load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning, HudText.load_default(), "es")
	assert_string_contains(card.text(), "Salud +10")


# --- the goal ---------------------------------------------------------------------------------------

func test_a_day_of_eating_and_resting_puts_a_hurt_player_back_in_shape() -> void:
	body.meters.health = 30.0
	body.meters.hunger = 60.0
	_clock(P.DAY, tuning.siesta_start_s)
	keeper.rest_for(1)
	_run(tuning.siesta_end_s - tuning.siesta_start_s - STEP_S)
	keeper.wake_for(1, N.NONE)
	body.inventory.add(&"fish_cooked", 1)
	var slot: int = body.inventory.slots.find_custom(func(held: InventorySlot) -> bool: return held.item_id == &"fish_cooked")
	assert_true(session.use_for(1, slot, 0, 1))
	body.meters.thirst = 80.0
	_night_by_a_fire()
	assert_eq(keeper.rest_for(1), N.NONE)
	_run(tuning.full_night_s)
	assert_gte(body.meters.health, 85.0, "a siesta, one fish and half a night by the fire")
	assert_gt(body.meters.hunger, tuning.heal_hunger_min, "and still something in the stomach")
