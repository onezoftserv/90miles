extends GutTest
## la-cama with exactly 1 player, offline (no hosting, no port, no second peer), on a bare session and
## the shipped content: the bed as data and the content check's reports (content-data "Bed data"); the
## body cared for in the bed and a whole day's restore, which leaves the maximum, the ceiling and the
## luto alone (survival-meters "A day in the family's bed"); the keeper's bed: lying down at any hour,
## the refusals in their order (the hurricane, a threat, an empty thirst), the day counted over the
## stay, what gets a sleeper up and what does not, the faster pace for a party of one (weather-daynight
## "The night goes faster while the party sleeps"), the hour they get up, the flag and the waking line.
## The keeper is stepped by hand, and the rate goes to a recorder, never the engine.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FADE_SCENE: PackedScene = preload("res://scenes/shell/screen_fade.tscn")
const P := DataEnums.DayPhase
const S := RestKeeper.State
const N := RestKeeper.Note
const HOUSE: StringName = &"casa_de_la_familia"
const SLEPT_FLAG: StringName = &"cama_familia_dormida"
const STEP_S: float = 0.5
const SHADE: Vector2i = Vector2i(2, 2)
const NOON_S: float = 200.0
## 14:00 on the one clock (dawn is 06:00, 30 s an hour).
const TWO_PM_S: float = 240.0

var catalog: ContentCatalog
var session: CoopSession
var keeper: RestKeeper
var body: PlayerBody
var fade: ScreenFade
var bed: BedData
var rates: Array[float] = []
var threat: bool = false
var storm: bool = false
var woke: Array[int] = []


func before_all() -> void:
	catalog = GameState.content


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	rates.clear()
	woke.clear()
	threat = false
	storm = false
	var ground := GridTerrain.new()
	ground.set_shaded(Rect2i(SHADE, Vector2i.ONE))
	var holder := Node.new()
	add_child_autofree(holder)
	fade = FADE_SCENE.instantiate() as ScreenFade
	holder.add_child(fade)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.climate = ClimateState.new()
	holder.add_child(session)
	session.start()
	await wait_process_frames(2)
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	keeper = RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(rate: float) -> void: rates.append(rate)
	keeper.threat_source = func() -> bool: return threat
	keeper.storm_source = func() -> bool: return storm
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.setup(session, [])
	keeper.woke.connect(func(_peer: int, why: int) -> void: woke.append(why))
	bed = (catalog.get_entry(&"pois", HOUSE) as PoiData).bed
	_clock(P.DAY, NOON_S)
	body.global_position = session.to_global(IslandLayout.cell_center(SHADE))


func after_each() -> void:
	Engine.time_scale = 1.0
	WeatherManager.stop()
	NetManager.leave()


func _clock(phase: DataEnums.DayPhase, time_s: float) -> void:
	session.climate.phase = phase
	session.climate.time_of_day_s = time_s
	session.climate.midday = time_s >= DayClock.MIDDAY_START_S and time_s < DayClock.MIDDAY_END_S


# A still body in the shade at dawn: nothing in the world harms it.
static func _calm() -> MeterContext:
	var context := MeterContext.new()
	context.shaded = true
	return context


# The keeper and the body's meters for `seconds`, the clock turning with them (a day wraps at 720 s).
func _sleep(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		body.meters.tick(STEP_S, body._meter_context())
		session.climate.time_of_day_s = fposmod(session.climate.time_of_day_s + STEP_S, DayClock.DAY_S)
		keeper.step(STEP_S)


# --- the bed as data ---------------------------------------------------------------------------------

func test_the_familys_bed_is_data_and_no_other_poi_names_one() -> void:
	assert_not_null(bed, "the family's house names its bed")
	if bed == null:
		return
	assert_almost_eq(bed.day_s, 720.0, 0.0001, "a whole day of the clock")
	assert_almost_eq(bed.day_s, DayClock.DAY_S, 0.0001, "the same hour the next day")
	assert_almost_eq(bed.hold_s, 1.0, 0.0001)
	assert_eq(bed.slept_flag, SLEPT_FLAG)
	var named: Array[StringName] = []
	for id: StringName in catalog.list_ids(&"pois"):
		var poi := catalog.get_entry(&"pois", id) as PoiData
		if poi != null and poi.bed != null:
			named.append(id)
	assert_eq(named, [HOUSE] as Array[StringName], "only the family's house names a bed")


func test_the_content_check_reports_a_bed_with_no_day_or_no_hold() -> void:
	assert_eq(ContentValidator._check_bed("pois/%s" % HOUSE, catalog.get_entry(&"pois", HOUSE)), PackedStringArray(), "the family's bed is sound")
	var poi := PoiData.new()
	poi.id = &"cama_mala"
	poi.bed = BedData.new()
	poi.bed.day_s = 0.0
	var problems: PackedStringArray = ContentValidator._check_bed("pois/cama_mala", poi)
	assert_eq(problems.size(), 1, "a bed with no day")
	if problems.size() == 1:
		assert_string_contains(problems[0], "day_s")
	poi.bed.day_s = 720.0
	poi.bed.hold_s = -1.0
	problems = ContentValidator._check_bed("pois/cama_mala", poi)
	assert_eq(problems.size(), 1, "a bed with no hold")
	if problems.size() == 1:
		assert_string_contains(problems[0], "hold_s")


func test_the_players_bed_state_is_the_keepers() -> void:
	assert_eq(PlayerBody.REST_BED, S.BED as int, "the body names the keeper's BED by value")


# --- the body in the bed (survival-meters) ----------------------------------------------------------

func test_cared_for_thirst_and_hunger_hold_and_an_empty_one_does_no_harm() -> void:
	var meters: SurvivalMeters = body.meters
	meters.thirst = 5.0
	meters.hunger = 0.0
	var health: float = meters.health
	var context := _calm()
	context.cared_for = true
	for i: int in roundi(600.0 / STEP_S):
		meters.tick(STEP_S, context)
	assert_almost_eq(meters.thirst, 5.0, 0.0001, "thirst holds")
	assert_almost_eq(meters.hunger, 0.0, 0.0001, "hunger holds")
	assert_almost_eq(meters.health, health, 0.0001, "an empty stomach does no harm")
	context.cared_for = false
	meters.tick(STEP_S, context)
	assert_lt(meters.thirst, 5.0, "out of the bed, thirst falls again")
	assert_lt(meters.health, health, "and the empty stomach costs health")


func test_cared_for_a_status_still_runs_its_course() -> void:
	var meters: SurvivalMeters = body.meters
	meters.set_status(DataEnums.Status.BLEEDING, true)
	var left: float = meters.bleeding_left_s
	var context := _calm()
	context.cared_for = true
	meters.tick(1.0, context)
	assert_lt(meters.bleeding_left_s, left, "the bleed's time runs in the bed")


func test_restore_all_restores_a_beaten_body() -> void:
	var meters: SurvivalMeters = body.meters
	meters.health = 40.0
	meters.thirst = 30.0
	meters.hunger = 20.0
	meters.energy = 10.0
	meters.morale = 15.0
	meters.heat = meters.tuning.sunstroke_at + 5.0
	meters.sunstroke = true
	meters.set_status(DataEnums.Status.BLEEDING, true)
	meters.set_status(DataEnums.Status.SUNBURN, true)
	meters.start_draining_status(DataEnums.Status.POISON, 30.0, 10.0)
	meters.set_wetness(5.0)
	meters.force_vision(20.0)
	meters.add_over_time(DataEnums.Meter.HEALTH, -20.0, 30.0, DeathCause.OTHER)
	meters.boost_drain(DataEnums.Meter.THIRST, 3.0, 60.0)
	var later := EffectData.new()
	later.kind = EffectData.Kind.METER_ADD
	later.meter = DataEnums.Meter.HEALTH
	later.amount = -25.0
	meters.delay_effect(later, 10.0)
	meters.restore_all()
	assert_almost_eq(meters.health, meters.health_max, 0.0001, "health to its maximum")
	assert_almost_eq(meters.thirst, SurvivalMeters.MAX_VALUE, 0.0001, "thirst full")
	assert_almost_eq(meters.hunger, SurvivalMeters.MAX_VALUE, 0.0001, "hunger full")
	assert_almost_eq(meters.energy, SurvivalMeters.MAX_ENERGY, 0.0001, "energy full")
	assert_almost_eq(meters.morale, meters.morale_ceiling, 0.0001, "morale to its ceiling")
	assert_almost_eq(meters.heat, 0.0, 0.0001, "cool")
	assert_false(meters.sunstroke, "no sunstroke")
	assert_eq(meters.status_flags, 0, "no status at all")
	assert_almost_eq(meters.bleeding_left_s, 0.0, 0.0001, "no bleed's time")
	assert_almost_eq(meters.burn_left_s, 0.0, 0.0001, "no burn's time")
	assert_almost_eq(meters.wetness, 0.0, 0.0001, "dry")
	assert_almost_eq(meters.vision_left_s, 0.0, 0.0001, "no visions")
	assert_almost_eq(meters.drain_boost(DataEnums.Meter.THIRST), 1.0, 0.0001, "no drain boost")
	var context := _calm()
	context.cared_for = true
	for i: int in roundi(40.0 / STEP_S):
		meters.tick(STEP_S, context)
	assert_almost_eq(meters.health, meters.health_max, 0.0001, "nothing still to come: no course, no poison, no delayed harm")


func test_restore_all_leaves_the_maximum_the_ceiling_and_the_luto() -> void:
	var meters: SurvivalMeters = body.meters
	meters.health_max = 90.0
	meters.morale_ceiling = 70.0
	meters.luto_marks = PackedInt32Array([3])
	meters.health = 30.0
	meters.morale = 10.0
	meters.restore_all()
	assert_almost_eq(meters.health, 90.0, 0.0001, "to the lower maximum")
	assert_almost_eq(meters.morale, 70.0, 0.0001, "to the luto's ceiling")
	assert_almost_eq(meters.health_max, 90.0, 0.0001, "the maximum stays")
	assert_almost_eq(meters.morale_ceiling, 70.0, 0.0001, "grief is not slept off")
	assert_eq(meters.luto_marks, PackedInt32Array([3]), "the luto stays")


func test_restore_all_does_nothing_to_a_downed_or_dead_body() -> void:
	var meters: SurvivalMeters = body.meters
	meters.thirst = 20.0
	meters.downed = true
	meters.restore_all()
	assert_almost_eq(meters.thirst, 20.0, 0.0001, "down: nothing")
	meters.downed = false
	meters.dead = true
	meters.restore_all()
	assert_almost_eq(meters.thirst, 20.0, 0.0001, "dead: nothing")


# --- the keeper's bed --------------------------------------------------------------------------------

func test_a_lone_player_lies_down_at_any_hour_and_the_party_sleeps() -> void:
	for at: float in [NOON_S, DayClock.DUSK_START_S, DayClock.NIGHT_START_S + 60.0, 10.0]:
		_clock(P.DAY, at)
		assert_eq(keeper.lie_in_bed(1, bed), N.NONE, "at %0.0f s" % at)
		assert_eq(keeper.state_of(1), S.BED)
		assert_eq(body.rest_state, PlayerBody.REST_BED, "the body lies in the bed on this peer")
		keeper.ask_wake()
		assert_eq(keeper.state_of(1), S.AWAKE)
	_clock(P.DAY, TWO_PM_S)
	body.global_position = session.to_global(IslandLayout.cell_center(SHADE + Vector2i(6, 0)))
	assert_eq(keeper.lie_in_bed(1, bed), N.NONE, "out of the shade too: the house is the bed's roof")
	assert_eq(keeper.lie_in_bed(1, bed), N.NONE, "already in it")
	keeper.step(STEP_S)
	assert_true(keeper.all_asleep(), "one player is the whole party")
	assert_eq(rates, [tuning_rate()] as Array[float], "the day goes by at the night's pace")
	assert_eq(keeper.asleep, 1)
	keeper._process(0.016)
	assert_eq(keeper.overlay.title_shown(), "Durmiendo en la cama de la familia…")
	assert_eq(keeper.overlay.count_shown(), "Te levantas mañana a las 14:00", "one player: the hour, no count")
	keeper.ask_wake()
	keeper.step(STEP_S)
	assert_eq(rates.back(), 1.0, "up: time runs as it did")


func tuning_rate() -> float:
	return keeper.tuning.sleep_rate


func test_the_refusals_come_in_their_order_and_are_told() -> void:
	storm = true
	threat = true
	body.meters.thirst = 0.0
	assert_eq(keeper.lie_in_bed(1, bed), N.BED_STORM, "the hurricane first")
	assert_eq(keeper.last_note, N.BED_STORM)
	assert_eq(keeper.note_text(N.BED_STORM), "Esa cama, pa' cuando pase el ciclón.")
	storm = false
	assert_eq(keeper.lie_in_bed(1, bed), N.THREAT, "then a threat")
	threat = false
	assert_eq(keeper.lie_in_bed(1, bed), N.THIRST, "then an empty thirst")
	assert_eq(keeper.state_of(1), S.AWAKE, "nothing changed")
	assert_eq(body.rest_state, 0)
	body.meters.thirst = 1.0
	assert_eq(keeper.lie_in_bed(1, bed), N.NONE)
	keeper.ask_wake()
	body.meters.downed = true
	assert_eq(keeper.lie_in_bed(1, bed), N.NOT_TIME, "down: they cannot lie down at all")
	assert_eq(keeper.lie_in_bed(1, null), N.NOT_TIME, "no bed")


func test_neither_dawn_nor_a_fire_nor_an_empty_meter_gets_them_up() -> void:
	_clock(P.NIGHT, DayClock.NIGHT_START_S + 200.0)
	keeper.step(STEP_S)
	assert_eq(keeper.lie_in_bed(1, bed), N.NONE, "at night with no fire and no roof")
	body.meters.thirst = 0.0
	body.meters.hunger = 0.0
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.BED, "an empty thirst gets nobody up from the bed")
	_clock(P.DAWN, 0.0)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.BED, "nor does dawn")
	_clock(P.DUSK, DayClock.DUSK_START_S)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.BED, "nor dusk")
	assert_eq(woke, [] as Array[int], "nothing woke them")


func test_a_whole_day_restores_them_sets_the_flag_and_gets_them_up() -> void:
	var meters: SurvivalMeters = body.meters
	meters.health = 40.0
	meters.thirst = 30.0
	meters.hunger = 20.0
	meters.energy = 10.0
	meters.set_status(DataEnums.Status.BLEEDING, true)
	meters.set_status(DataEnums.Status.SUNBURN, true)
	_clock(P.DAY, TWO_PM_S)
	assert_eq(keeper.lie_in_bed(1, bed), N.NONE)
	assert_almost_eq(keeper.bed_until_s, TWO_PM_S, 0.0001, "the same hour the next day")
	assert_eq(RestKeeper.clock_text(keeper.bed_until_s), "14:00")
	_sleep(700.0)
	assert_eq(keeper.state_of(1), S.BED, "not yet")
	assert_false(session.run_record.has_flag(SLEPT_FLAG))
	_sleep(20.0)
	assert_eq(keeper.state_of(1), S.AWAKE, "up after a whole day")
	assert_eq(woke, [N.WOKE_BED as int] as Array[int])
	assert_eq(keeper.last_note, N.WOKE_BED)
	assert_eq(keeper.note_text(N.WOKE_BED), "Dormiste un día entero en la cama de la familia. Te levantas de paquete.")
	assert_almost_eq(meters.health, meters.health_max, 0.0001)
	assert_almost_eq(meters.thirst, SurvivalMeters.MAX_VALUE, 0.0001)
	assert_almost_eq(meters.hunger, SurvivalMeters.MAX_VALUE, 0.0001)
	assert_almost_eq(meters.energy, SurvivalMeters.MAX_ENERGY, 0.0001)
	assert_false(meters.has_status(DataEnums.Status.BLEEDING), "no bleed")
	assert_false(meters.has_status(DataEnums.Status.SUNBURN), "no sunburn")
	assert_true(session.run_record.has_flag(SLEPT_FLAG), "the run remembers the day in the bed")
	assert_almost_eq(keeper.slept_in_bed_s(1), 0.0, 0.0001, "the count starts again")
	assert_almost_eq(keeper.bed_until_s, -1.0, 0.0001, "no hour to get up at")
	keeper.step(STEP_S)
	assert_eq(rates.back(), 1.0, "up: time runs as it did")


func test_up_before_the_day_is_out_gets_nothing_and_the_day_adds_up() -> void:
	body.meters.thirst = 30.0
	_clock(P.DAY, TWO_PM_S)
	keeper.lie_in_bed(1, bed)
	_sleep(300.0)
	assert_almost_eq(keeper.slept_in_bed_s(1), 300.0, 0.001)
	body.intent.direction = Vector2.RIGHT
	keeper.step(STEP_S)
	body.intent.direction = Vector2.ZERO
	assert_eq(keeper.state_of(1), S.AWAKE, "their own move gets them up")
	assert_eq(woke, [N.NONE as int] as Array[int], "with no line")
	assert_almost_eq(body.meters.thirst, 30.0, 0.0001, "nothing restored yet")
	assert_almost_eq(keeper.slept_in_bed_s(1), 300.0, 0.001, "the stay keeps what they slept")
	assert_eq(keeper.lie_in_bed(1, bed), N.NONE, "lying down again")
	assert_almost_eq(keeper.bed_until_s, fposmod(session.climate.time_of_day_s + 420.0, DayClock.DAY_S), 0.001, "the rest of the day")
	_sleep(415.0)
	assert_eq(keeper.state_of(1), S.BED, "not yet")
	# The last 5 s: up on the step that ends the day, before the meters tick awake.
	_sleep(5.0)
	assert_eq(keeper.state_of(1), S.AWAKE)
	assert_almost_eq(body.meters.thirst, SurvivalMeters.MAX_VALUE, 0.0001, "restored when 420 s more have passed")


func test_a_hit_gets_them_up_and_a_slow_drain_does_not() -> void:
	keeper.lie_in_bed(1, bed)
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	_sleep(5.0)
	assert_eq(keeper.state_of(1), S.BED, "bleeding is no hit")
	body.meters.harm(5.0, DeathCause.OTHER)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE)
	assert_eq(keeper.last_note, N.WOKE_HIT)


func test_a_raid_gets_them_up_and_nobody_lies_down_until_it_is_over() -> void:
	keeper.lie_in_bed(1, bed)
	threat = true
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE, "a raid's warning gets them up at once")
	assert_eq(keeper.last_note, N.WOKE_THREAT, "the night's raid line")
	assert_eq(keeper.lie_in_bed(1, bed), N.THREAT, "not while it is on")
	threat = false
	assert_eq(keeper.lie_in_bed(1, bed), N.NONE, "over: the bed again")


func test_the_hour_they_get_up_reads_on_the_clock() -> void:
	assert_eq(RestKeeper.clock_text(0.0), "06:00", "dawn")
	assert_eq(RestKeeper.clock_text(TWO_PM_S), "14:00")
	assert_eq(RestKeeper.clock_text(15.0), "06:30", "half an hour")
	assert_eq(RestKeeper.clock_text(DayClock.DAY_S - 30.0), "05:00", "the hour before dawn")
	assert_eq(RestKeeper.clock_text(DayClock.DAY_S + TWO_PM_S), "14:00", "a day on, the same hour")
	keeper.bed_until_s = TWO_PM_S
	assert_eq(keeper.bed_text("es"), "Te levantas a las 14:00")
	assert_eq(keeper.bed_text("en"), "You get up at 14:00")


# la-cama-de-verdad: the hold that lies them down is still held as the ring closes.
func test_the_hold_that_lies_them_down_does_not_get_them_up() -> void:
	_clock(P.DAY, TWO_PM_S)
	body.intent.interact_held = true
	assert_eq(keeper.lie_in_bed(1, bed), N.NONE)
	_sleep(3.0)
	assert_eq(keeper.state_of(1), S.BED, "the button is still down from lying down")
	body.intent.interact_held = false
	_sleep(1.0)
	assert_eq(keeper.state_of(1), S.BED)
	body.intent.interact_held = true
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE, "a press of its own gets them up")
	assert_eq(keeper.lie_in_bed(1, bed), N.NONE)
	body.intent.direction = Vector2.RIGHT
	keeper.step(STEP_S)
	body.intent = MoveIntent.new()
	assert_eq(keeper.state_of(1), S.AWAKE, "and a step does with the button down")
