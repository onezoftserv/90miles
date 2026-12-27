extends GutTest
## al-despertar with exactly 1 player, offline: a rest runs the world up to twenty times as fast behind closed
## eyes, so what it does is said (survival-meters "What a night's sleep pays is said", ui-shell "What a rest did is said
## on waking"): the offer names the energy and the Salud it gives and the Ánimo a night in the dark takes; a hurt
## player sees their Salud beside their energy, and why it stands still; and on waking each bar says by how much
## it moved.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const FADE_SCENE: PackedScene = preload("res://scenes/shell/screen_fade.tscn")
const P := DataEnums.DayPhase
const S := RestKeeper.State
const M := DataEnums.Meter
const N := RestKeeper.Note
const STEP_S: float = 0.1
const SPOT: Vector2i = Vector2i(8, 2)
const SHADE: Vector2i = Vector2i(2, 2)

var tuning: RestTuning = RestTuning.standard()
var session: CoopSession
var keeper: RestKeeper
var body: PlayerBody
var fade: ScreenFade
var waits: bool = false
var paces: Array[float] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	waits = false
	paces.clear()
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
	_stand_on(SPOT)
	keeper = RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(_rate: float) -> void: pass
	keeper.threat_source = func() -> bool: return false
	keeper.storm_source = func() -> bool: return false
	keeper.blowing_source = func() -> bool: return false
	keeper.wait_source = func() -> bool: return waits
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.set_process(false)
	keeper.setup(session)
	_clock(P.NIGHT, DayClock.NIGHT_START_S)
	keeper.step(STEP_S)


func after_each() -> void:
	RestKeeper._set_engine_rate(1.0)
	WeatherManager.stop()
	NetManager.leave()


func _clock(phase: DataEnums.DayPhase, time_s: float) -> void:
	session.climate.phase = phase
	session.climate.time_of_day_s = time_s


func _stand_on(cell: Vector2i) -> void:
	body.global_position = session.to_global(IslandLayout.cell_center(cell))


# A small fire as it is built: lit, burning its recipe's seconds.
func _small_fire() -> Fire:
	var fire := FIRE_SCENE.instantiate() as Fire
	session.add_child(fire)
	fire.set_physics_process(false)
	fire.global_position = body.global_position + Vector2(24.0, 0.0)
	fire.burn_s = (GameState.content.get_entry(&"recipes", SleepLines.FIRE_RECIPE) as RecipeData).burn_s
	fire._burn()
	return fire


# The clock, the fire, the meters and the keeper together, for `seconds` or until the player is up.
func _lie(seconds: float, fire: Fire = null) -> void:
	for i: int in roundi(seconds / STEP_S):
		if keeper.state_of(1) == S.AWAKE:
			return
		session.climate.time_of_day_s += STEP_S
		if fire != null:
			fire.advance(STEP_S)
		body.meters.tick(STEP_S, body._meter_context())
		keeper.step(STEP_S)



func _hud() -> MetersHud:
	var hud := (load("res://scenes/ui/meters_hud.tscn") as PackedScene).instantiate() as MetersHud
	add_child_autofree(hud)
	hud.set_process(false)
	hud.bind(body.meters)
	hud.step(0.3)
	return hud


# What row `meter` says beside it, `seconds` after the last frame.
func _word(hud: MetersHud, meter: DataEnums.Meter, seconds: float = 0.0) -> String:
	for i: int in ceili(seconds / 0.1):
		hud.step(0.1)
	return hud.why_tags().word_of(meter)


# A roof over the player: a night's bed with no light.
func _roof_over() -> void:
	keeper._roof[body.cell()] = true


# The same with this player's own screen drawn all the while.
func _watch(seconds: float, fire: Fire = null, each: Callable = func() -> void: pass) -> void:
	for i: int in roundi(seconds / STEP_S):
		each.call()
		_lie(STEP_S, fire)
		keeper._process(STEP_S)


# --- the offer ----------------------------------------------------------------------------------------

func test_solo_the_offer_says_the_health_too() -> void:
	_small_fire()
	body.meters.energy = 40.0
	body.meters.health = 70.0
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir (Energía +60, Salud +30)")
	body.meters.energy = 100.0
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir (Salud +30)")
	body.meters.health = 10.0
	body.meters.hunger = tuning.heal_hunger_min + 5.0
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir (Salud +10)", "no more than the stomach lasts for")
	body.meters.hunger = tuning.heal_hunger_min
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir", "and nothing on an empty one")


func test_solo_lying_down_hungry_says_what_it_costs() -> void:
	# Hunger ends before the night does: from there on the body holds half its energy, and loses Salud.
	for row: Array in [[10.0, 40.0, "Energía +10, Salud -20 de hambre"], [0.0, 40.0, "Energía +10, Salud -60 de hambre"], [10.0, 80.0, "Energía -30, Salud -20 de hambre"], [16.0, 40.0, "Energía +60"]]:
		_clock(P.NIGHT, DayClock.NIGHT_START_S)
		var fire := _small_fire()
		fire.burn_left_s = 400.0
		body.meters.health = 100.0
		body.meters.thirst = 100.0
		body.meters.morale = 100.0
		body.meters.hunger = row[0]
		body.meters.energy = row[1]
		assert_eq(keeper.hint_text(), "[R] Acostarte a dormir (%s)" % row[2])
		var numbers := RegEx.create_from_string("[+-]\\d+")
		var said: Array[RegExMatch] = numbers.search_all(keeper.hint_text())
		assert_eq(keeper.rest_for(1), N.NONE)
		_lie(299.5, fire)
		assert_eq(keeper.state_of(1), S.SLEEP, "hunger wakes nobody")
		keeper.ask_wake()
		assert_almost_eq(body.meters.energy - float(row[1]), float(said[0].get_string()), 1.0, "energy: %s" % [row])
		assert_almost_eq(body.meters.health - 100.0, float(said[1].get_string()) if said.size() > 1 else 0.0, 1.0, "Salud: %s" % [row])
		fire.free()
	assert_eq(SleepLines.offer(10.0, HudText.load_default(), "en", -20.0), " (Energy +10, Health -20 from hunger)")


func test_solo_an_oficio_that_empties_its_own_stomach_is_counted() -> void:
	var fire := _small_fire()
	fire.burn_left_s = 400.0
	body.meters.hunger = 16.0
	body.meters.energy = 40.0
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir (Energía +60)")
	body.background_id = &"maestro"
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir (Energía +10, Salud -6 de hambre)")


func test_solo_a_sunk_animo_takes_from_what_is_offered() -> void:
	var fire := _small_fire()
	fire.burn_left_s = 400.0
	body.meters.set_value(DataEnums.Meter.MORALE, 5.0)
	body.meters._retier()
	assert_gt(body.meters.animo_tier_data().energy_per_s, 0.0)
	body.meters.energy = 20.0
	_clock(P.NIGHT, DayClock.DAY_S - 100.0)
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir (Energía +60)")
	keeper.rest_for(1)
	_lie(99.5, fire)
	assert_almost_eq(body.meters.energy, 80.0, 1.0, "and that is what comes")


func test_solo_the_dark_that_sinks_the_animo_is_counted_too() -> void:
	# Low Ánimo and no light: some way into the night it sinks, and from there on it saps their strength.
	for row: Array in [[22.0, 5.0, 120.0], [22.0, 0.0, 140.0], [21.0, 25.0, 100.0], [40.0, 10.0, 120.0]]:
		_clock(P.NIGHT, DayClock.DAY_S - float(row[2]))
		_roof_over()
		body.meters.set_value(DataEnums.Meter.MORALE, 100.0)
		body.meters._retier()
		body.meters.set_value(DataEnums.Meter.MORALE, row[0])
		body.meters._retier()
		assert_eq(body.meters.animo_tier_data().energy_per_s, 0.0, "not sunk yet")
		body.meters.energy = row[1]
		body.meters.thirst = 100.0
		body.meters.hunger = 100.0
		var said: RegExMatch = RegEx.create_from_string("Energía \\+(\\d+)").search(keeper.hint_text())
		assert_not_null(said, keeper.hint_text())
		assert_eq(keeper.rest_for(1), N.NONE)
		_lie(float(row[2]) - 0.5)
		keeper.ask_wake()
		assert_almost_eq(body.meters.energy - float(row[1]), float(said.get_string(1)), 1.2, "%s" % [row])


func test_solo_a_wound_and_hunger_are_added_up() -> void:
	var fire := _small_fire()
	fire.burn_left_s = 400.0
	_clock(P.NIGHT, DayClock.DAY_S - 100.0)
	body.meters.hunger = 0.0
	body.meters.energy = 50.0
	body.meters.health = 60.0
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	body.meters.tick(0.001, body._meter_context())
	assert_gt(body.meters.health_owed, 0.0)
	var worst: int = floori(-20.0 - body.meters.health_owed * 100.0 / body.meters.bleeding_left_s + 0.001)
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir (Salud %d)" % worst, "not hunger's alone, so it does not say so")
	keeper.rest_for(1)
	_lie(99.5, fire)
	assert_gte(body.meters.health - 60.0, float(worst), "and never worse than what was said")
	assert_almost_eq(body.meters.health - 60.0, float(worst), 1.6)


func test_solo_with_little_salud_hunger_ends_the_rest() -> void:
	var fire := _small_fire()
	fire.burn_left_s = 400.0
	body.meters.hunger = 0.0
	body.meters.energy = 0.0
	body.meters.health = 10.0
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir (Energía +35, Salud -10 de hambre)", "fifty seconds is all they have")


func test_solo_the_offer_warns_of_a_night_in_the_dark() -> void:
	_roof_over()
	body.meters.energy = 40.0
	var lost: int = roundi((DayClock.DAY_S - DayClock.NIGHT_START_S) * body.meters.tuning.morale_alone_night_per_s)
	assert_gt(lost, 0)
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir (Energía +60, Ánimo -%d a oscuras)" % lost)
	assert_eq(SleepLines.offer(60.0, HudText.load_default(), "en", 30.0, 25.0), " (Energy +60, Health +30, Morale -25 in the dark)")
	# The family's photo eases it, on the offer as in the night.
	assert_eq(Recuerdos.equip(body, [&"foto_familia"] as Array[StringName]).size(), 1)
	var eased: float = body.meters.morale_drain_factor
	assert_lt(eased, 1.0)
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir (Energía +60, Ánimo -%d a oscuras)" % roundi(SleepLines.night_left_s(session.climate.time_of_day_s) * (body.meters.tuning.morale_alone_night_per_s * eased) + 0.001))
	var fire := _small_fire()
	fire.burn_left_s = 400.0
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir (Energía +60)", "a fire that lasts the night keeps them company")


func test_solo_under_a_roof_the_fires_end_is_counted() -> void:
	_roof_over()
	var fire := _small_fire()
	body.meters.energy = 40.0
	var dark_s: float = (DayClock.DAY_S - DayClock.NIGHT_START_S) - fire.burn_left_s
	assert_gt(dark_s, 60.0, "a small fire does not last the night")
	var lost: int = roundi(dark_s * body.meters.tuning.morale_alone_night_per_s)
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir (Energía +60, Ánimo -%d a oscuras)" % lost)
	keeper.rest_for(1)
	_lie(299.0, fire)
	assert_almost_eq(body.meters.morale, 100.0 - lost, 1.5, "and that is what it took")


func test_solo_the_offer_is_never_better_than_the_night() -> void:
	for row: Array in [[25.0, 0.0], [30.0, 0.0], [40.0, 0.0], [70.0, 0.0], [70.0, 12.0]]:
		_clock(P.NIGHT, DayClock.NIGHT_START_S)
		var fire := _small_fire()
		fire.burn_left_s = 400.0
		body.meters.energy = 40.0
		body.meters.health = 30.0
		body.meters.thirst = 100.0
		body.meters.hunger = row[0]
		if float(row[1]) > 0.0:
			body.meters.start_draining_status(DataEnums.Status.SUNBURN, 20.0, row[1])
			body.meters.tick(0.001, body._meter_context())
		var mended: float = keeper._forecast(body, false).after(SleepLines.night_left_s(session.climate.time_of_day_s)).health
		assert_gt(mended, 0.0)
		keeper.rest_for(1)
		_lie(299.0, fire)
		keeper.ask_wake()
		assert_gte(body.meters.health - 30.0, mended - 0.5, "hunger %s, a wound of %s" % row)
		fire.free()


func test_solo_the_offer_ends_where_the_thirst_does() -> void:
	# At night by a fire, and in the shade at siesta time: a sleeper with no Sed left gets up.
	for row: Array in [[P.NIGHT, 4.0], [P.NIGHT, 9.0], [P.DAY, 4.0], [P.DAY, 9.0]]:
		var by_day: bool = row[0] == P.DAY
		_clock(row[0], tuning.siesta_start_s if by_day else DayClock.NIGHT_START_S)
		_stand_on(SHADE if by_day else SPOT)
		var fire: Fire = null
		if not by_day:
			fire = _small_fire()
			fire.burn_left_s = 400.0
		body.meters.energy = 5.0
		body.meters.health = 30.0
		body.meters.hunger = 100.0
		body.meters.morale = 100.0
		body.meters.thirst = row[1]
		var numbers := RegEx.create_from_string("[+-]\\d+")
		var said: Array[RegExMatch] = numbers.search_all(keeper.hint_text())
		assert_eq(said.size(), 2, keeper.hint_text())
		assert_eq(keeper.rest_for(1), N.NONE)
		_lie(290.0, fire)
		assert_eq(keeper.state_of(1), S.AWAKE, "thirst got them up")
		assert_lte(body.meters.thirst, 0.5)
		assert_almost_eq(body.meters.energy, 5.0 + float(said[0].get_string()), 1.5, "Sed %s: %s" % [row[1], keeper.last_note])
		assert_almost_eq(body.meters.health, 30.0 + float(said[1].get_string()), 1.5)
		if fire != null:
			fire.free()


func test_solo_what_was_offered_is_what_comes() -> void:
	var fire := _small_fire()
	body.meters.health = 60.0
	body.meters.energy = 30.0
	# Under where a body mends by itself, so the rest alone is measured.
	body.meters.thirst = body.meters.tuning.mend_thirst_at - 1.0
	fire.advance(fire.burn_left_s - 60.0)
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir (Energía +42, Salud +12)")
	keeper.rest_for(1)
	_lie(90.0, fire)
	assert_eq(keeper.state_of(1), S.AWAKE)
	assert_almost_eq(body.meters.energy, 72.0, 0.6)
	assert_almost_eq(body.meters.health, 72.0, 0.6)


# --- over closed eyes ---------------------------------------------------------------------------------

func test_solo_a_hurt_sleeper_sees_their_health_rise() -> void:
	_small_fire()
	body.meters.health = 60.0
	body.meters.energy = 90.0
	keeper.rest_for(1)
	keeper._process(0.016)
	assert_eq(keeper.overlay.health_shown(), 60.0)
	_watch(30.0)
	assert_eq(keeper.overlay._health.trend_mark.mark, MeterTrend.Mark.UP)
	assert_eq(keeper.overlay._energy.trend_mark.mark, MeterTrend.Mark.NONE, "nothing left to gain")
	assert_gt(keeper.overlay.health_shown(), 65.0)
	assert_eq(keeper.overlay.count_shown(), "Pilas cargadas. La Salud sigue subiendo", "a reason to stay down")
	body.meters.health = body.meters.health_max
	keeper._process(0.016)
	assert_eq(keeper.overlay.health_shown(), body.meters.health_max, "it stays to see it full")
	assert_eq(keeper.overlay.count_shown(), "Pilas cargadas: energía completa")
	assert_false(keeper.overlay._health.get_rect().intersects(keeper.overlay._energy.get_rect()), "side by side")
	keeper.ask_wake()
	keeper._process(0.016)
	assert_eq(keeper.overlay.health_shown(), -1.0)


func test_solo_a_whole_sleeper_sees_the_energy_alone() -> void:
	_small_fire()
	body.meters.energy = 20.0
	keeper.rest_for(1)
	keeper._process(0.016)
	assert_eq(keeper.overlay.health_shown(), -1.0)
	assert_eq(keeper.overlay.energy_shown(), 20.0)


func test_solo_an_empty_stomach_says_why_the_health_stands_still() -> void:
	_small_fire()
	body.meters.health = 60.0
	body.meters.energy = 20.0
	body.meters.hunger = tuning.heal_hunger_min
	keeper.rest_for(1)
	keeper._process(0.016)
	assert_eq(keeper.overlay.count_shown(), "Con esta hambre la Salud no sube")
	_watch(4.0)
	assert_eq(keeper.overlay._health.trend_mark.mark, MeterTrend.Mark.NONE)
	body.meters.hunger = 0.0
	_watch(4.0)
	assert_eq(keeper.overlay.count_shown(), "El hambre te 'tá comiendo la Salud: levántate y come")
	assert_eq(keeper.overlay._health.trend_mark.mark, MeterTrend.Mark.DOWN)


func test_solo_the_words_and_the_arrow_say_what_the_health_does() -> void:
	_small_fire()
	body.meters.health = 60.0
	body.meters.energy = 100.0
	keeper.rest_for(1)
	# A wound that takes more than the rest gives, then one that takes less.
	body.meters.start_draining_status(DataEnums.Status.SUNBURN, 20.0, 20.0)
	_watch(8.0)
	assert_lt(body.meters.health, 56.0)
	assert_eq(keeper.overlay._health.trend_mark.mark, MeterTrend.Mark.DOWN)
	assert_eq(keeper.overlay.count_shown(), "Pilas cargadas: energía completa", "never that it goes on rising")
	_watch(16.0)
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	_watch(8.0)
	assert_eq(keeper.overlay._health.trend_mark.mark, MeterTrend.Mark.UP, "it bleeds less than it mends")
	assert_eq(keeper.overlay.count_shown(), "Pilas cargadas. La Salud sigue subiendo")


func test_solo_in_the_familys_bed_the_health_stands_still() -> void:
	var bed := BedData.new()
	bed.day_s = 720.0
	body.meters.health = 50.0
	assert_eq(keeper.lie_in_bed(1, bed), N.NONE)
	_watch(6.0)
	assert_eq(body.meters.health, 50.0)
	assert_eq(keeper.overlay._health.trend_mark.mark, MeterTrend.Mark.NONE)
	# With a friend still up they see the island with an eye open, and neither hunger nor thirst takes anything there.
	body.meters.hunger = 0.0
	body.meters.energy = 100.0
	keeper.needed = 2
	keeper._process(STEP_S)
	assert_true(keeper.waits_for_friends())
	assert_eq(keeper.overlay.count_shown(), "1 de 2 durmiendo", "the bed cares for them: nothing eats their Salud")


func test_solo_with_an_eye_open_the_words_go_by_the_same_arrows() -> void:
	# Somebody else is still up: the bars over closed eyes are not on show, and what is said of them holds.
	var fire := _small_fire()
	body.meters.health = 60.0
	body.meters.energy = 100.0
	assert_eq(keeper.rest_for(1), N.NONE)
	for i: int in 60:
		_lie(STEP_S, fire)
		keeper.needed = 2
		keeper._process(STEP_S)
	assert_true(keeper.waits_for_friends())
	assert_eq(keeper.overlay.health_shown(), -1.0)
	assert_string_contains(keeper.overlay.count_shown(), "Pilas cargadas. La Salud sigue subiendo")
	keeper.ask_wake()
	keeper._process(STEP_S)
	assert_true(keeper._rest_trends.is_empty(), "the next rest starts its own")


func test_solo_mosquitoes_on_a_sleeper_are_said() -> void:
	# Lying in the shade to wait for the dark, with a cloud of them over it: they take more than the wait gives.
	_clock(P.DUSK, 850.0)
	_stand_on(SHADE)
	waits = true
	body.meters.energy = 60.0
	var cloud := Creature.SCENE.instantiate() as Creature
	cloud.data = GameState.content.get_entry(&"creatures", &"mosquitos") as CreatureData
	session.add_child(cloud)
	cloud.set_physics_process(false)
	cloud.set_process(false)
	cloud.global_position = body.global_position
	assert_eq(MeterWhy.bites_on(body), {M.ENERGY: 0.5, M.MORALE: 0.5} as Dictionary[int, float])
	assert_eq(keeper.rest_for(1), N.NONE)
	assert_eq(keeper.state_of(1), S.WAIT)
	_watch(5.0, null, func() -> void: body.meters.add(M.ENERGY, -0.5 * STEP_S, &"mosquitos"))
	assert_lt(body.meters.energy, 60.0)
	assert_eq(keeper.overlay._energy.trend_mark.mark, MeterTrend.Mark.DOWN, "the arrow goes the way the number does")
	assert_eq(keeper.overlay.count_shown(), "Los bichos se 'tán dando banquete contigo: candela, o acuéstate en otro lao")
	for locale: String in ["es", "en"]:
		assert_lt(Letra.width_px(SleepLines.trouble(body.meters, true, HudText.load_default(), locale)), 600.0)
	# With the party's count before it, it breaks in two rows and stays on the screen, in both sizes of letter.
	var was: Letra.Size = Letra.size
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = size
		var row: Label = keeper.overlay._count
		for locale: String in ["es", "en"]:
			var line: String = "1 de 2 durmiendo. " + SleepLines.trouble(body.meters, true, HudText.load_default(), locale)
			keeper.overlay.show_resting("a", line, "b", "", true)
			assert_eq(keeper.overlay.count_shown(), line)
			assert_lte(Letra.widest_px(row.text.split("\n")), RestOverlay.VIEW.x - 2.0 * RestOverlay.COUNT_MARGIN_PX)
			assert_eq(row.text.replace("\n", " "), line)
			assert_gte(keeper.overlay._wake.position.y, row.position.y + Letra.row_px() * row.text.split("\n").size(), "how to get up stands under it")
			assert_true(keeper.overlay.table_rect().encloses(Rect2(320.0, row.position.y, 1.0, Letra.row_px() * row.text.split("\n").size())))
	Letra.size = was
	keeper.overlay.show_awake()
	# A fire's smoke keeps them off, and nothing more is said of them.
	_small_fire()
	assert_true(MeterWhy.bites_on(body).is_empty())
	_watch(5.0)
	assert_eq(keeper.overlay.count_shown(), "")
	assert_eq(keeper.overlay._energy.trend_mark.mark, MeterTrend.Mark.UP)


# --- on waking ----------------------------------------------------------------------------------------

func test_solo_each_bar_says_what_the_night_did() -> void:
	var hud := _hud()
	var fire := _small_fire()
	body.meters.health = 60.0
	body.meters.energy = 10.0
	body.meters.thirst = 90.0
	body.meters.hunger = 90.0
	hud.step(0.3)
	keeper.rest_for(1)
	hud.step(0.3)
	var before: Dictionary[int, int] = {}
	for meter: DataEnums.Meter in WakingBill.METERS:
		before[meter] = roundi(body.meters.value(meter))
	_lie(120.0, fire)
	keeper.ask_wake()
	assert_eq(keeper.state_of(1), S.AWAKE)
	hud.step(0.1)
	assert_false(_word(hud, M.ENERGY).begins_with("+"), "a client's last word of the rest may still be on its way")
	assert_eq(_word(hud, M.ENERGY, 0.6), "+%d" % (roundi(body.meters.energy) - before[M.ENERGY]))
	assert_eq(_word(hud, M.HEALTH), "+%d" % (roundi(body.meters.health) - before[M.HEALTH]))
	assert_eq(_word(hud, M.THIRST), "%d" % (roundi(body.meters.thirst) - before[M.THIRST]))
	assert_eq(_word(hud, M.HUNGER), "%d" % (roundi(body.meters.hunger) - before[M.HUNGER]))
	assert_true(_word(hud, M.HUNGER).begins_with("-"))
	assert_false(_word(hud, M.HEALTH, WakingBill.SHOWN_S + 0.6).begins_with("+"), "for its time")


func test_solo_a_night_in_the_dark_says_what_it_took() -> void:
	var hud := _hud()
	_roof_over()
	body.meters.morale = 80.0
	keeper.rest_for(1)
	hud.step(0.3)
	_lie(60.0)
	hud.step(0.3)
	keeper.ask_wake()
	hud.step(0.1)
	var lost: int = roundi(body.meters.morale) - 80
	assert_lt(lost, 0)
	assert_eq(_word(hud, M.MORALE, 0.6), "%d a oscuras" % lost)


# Under a note nobody reads what the night took, so its seconds wait until the note has gone.
func test_solo_a_note_does_not_eat_what_the_night_did() -> void:
	var hud := _hud()
	var lies_over: Array[bool] = [false]
	hud.why_tags().under = func(_letters: Rect2) -> bool: return lies_over[0]
	_roof_over()
	body.meters.morale = 80.0
	keeper.rest_for(1)
	hud.step(0.3)
	_lie(60.0)
	hud.step(0.3)
	keeper.ask_wake()
	hud.step(0.1)
	var told: String = "%d a oscuras" % (roundi(body.meters.morale) - 80)
	assert_eq(_word(hud, M.MORALE, 1.0), told)
	lies_over[0] = true
	assert_eq(_word(hud, M.MORALE, WakingBill.SHOWN_S + 4.0), "")
	lies_over[0] = false
	assert_eq(_word(hud, M.MORALE, WakingBill.SHOWN_S - 2.0), told, "it is still to be read")
	assert_ne(_word(hud, M.MORALE, 3.0), told, "for its time")


func test_solo_the_animo_row_stays_for_what_the_night_took() -> void:
	# With the family's photo it falls too slowly for an arrow, and a row that rests hides: not with this to tell.
	var hud := _hud()
	_roof_over()
	body.meters.morale = 100.0
	body.meters.morale_drain_factor = 0.7
	keeper.rest_for(1)
	for i: int in 1200:
		_lie(STEP_S)
		hud.step(STEP_S)
	assert_eq(hud.trend_for(M.MORALE).mark(), MeterTrend.Mark.NONE)
	assert_false(hud.row_shown(M.MORALE))
	keeper.ask_wake()
	assert_between(body.meters.morale, MetersHud.MORALE_REST, 97.0)
	hud.step(0.1)
	assert_string_starts_with(_word(hud, M.MORALE, 1.0), "-")
	assert_true(hud.row_shown(M.MORALE), "as long as the word is there")
	_word(hud, M.MORALE, WakingBill.SHOWN_S + MetersHud.MORALE_LINGER_S + MeterTrend.WINDOW_S)
	assert_false(hud.row_shown(M.MORALE))


func test_solo_nothing_moved_says_nothing() -> void:
	var hud := _hud()
	var fire := _small_fire()
	keeper.rest_for(1)
	hud.step(0.3)
	_lie(0.5, fire)
	keeper.ask_wake()
	hud.step(0.1)
	assert_eq(_word(hud, M.ENERGY, 0.6), "")
	assert_eq(_word(hud, M.HEALTH), "")


func test_solo_another_body_on_show_forgets_the_rest() -> void:
	var hud := _hud()
	body.meters.energy = 10.0
	_small_fire()
	keeper.rest_for(1)
	hud.step(0.3)
	_lie(30.0)
	hud.bind(null)
	hud.bind(body.meters)
	keeper.ask_wake()
	hud.step(0.1)
	assert_false(_word(hud, M.ENERGY, 0.6).begins_with("+"), "it was not there for the start of it")


func test_solo_whoever_goes_down_asleep_reads_no_bill() -> void:
	var hud := _hud()
	body.meters.energy = 10.0
	_small_fire()
	keeper.rest_for(1)
	hud.step(0.3)
	_lie(30.0)
	body.meters.downed = true
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE)
	hud.step(0.1)
	assert_eq(_word(hud, M.ENERGY, 0.6), "", "they have other things to read")
	body.meters.downed = false
	assert_eq(_word(hud, M.ENERGY, 0.6), "")


# --- when lying down is refused -----------------------------------------------------------------------

func test_solo_not_now_says_when_and_what_helps_meanwhile() -> void:
	_clock(P.DAY, tuning.siesta_end_s + 60.0)
	assert_eq(keeper.rest_for(1), N.NOT_TIME)
	body.meters.energy = 100.0
	var hour: String = keeper.note_text(N.NOT_TIME)
	assert_false(hour.is_empty())
	assert_eq(hour, hour.strip_edges())
	body.meters.energy = 60.0
	assert_eq(keeper.note_text(N.NOT_TIME), hour + " " + HudText.load_default().line(&"rest_meanwhile_eat", "es"), "a meal is what helps")
	body.meters.hunger = 0.0
	body.meters.energy = 45.0
	assert_eq(keeper.note_text(N.NOT_TIME), hour + " " + HudText.load_default().line(&"rest_meanwhile_eat", "es"), "and most of all with an empty stomach")
	body.meters.energy = 10.0
	assert_eq(keeper.note_text(N.NOT_TIME), hour + " " + HudText.load_default().line(&"rest_meanwhile_still", "es"), "and standing still, for the first quarter")


func test_solo_out_in_the_sun_the_worn_out_read_where_to_lie_down() -> void:
	_clock(P.DAY, tuning.siesta_start_s + 10.0)
	assert_eq(keeper.refusal_for(body), N.NO_SHADE)
	body.meters.energy = 40.0
	assert_eq(keeper.hint_text(), "")
	body.meters.energy = 20.0
	assert_string_starts_with(keeper.hint_text(), HudText.load_default().line(&"rest_hint_roof", "es").get_slice("%s", 0))
	assert_ne(keeper.hint_text(), "")


func test_solo_the_wait_says_that_it_pays_to_whoever_needs_it() -> void:
	_clock(P.DUSK, 850.0)
	_stand_on(SHADE)
	waits = true
	var pays: String = HudText.load_default().line(&"rest_wait_pays", "es")
	body.meters.energy = 40.0
	assert_string_ends_with(keeper.hint_text(), pays)
	body.meters.energy = 100.0
	assert_ne(keeper.hint_text(), "")
	assert_false(keeper.hint_text().contains(pays), "a rested one gains nothing by it")
	# Nor does one whose stomach would be empty by nightfall, who gets up with half at most.
	_clock(P.DAY, 100.0)
	body.meters.hunger = 10.0
	body.meters.energy = 60.0
	assert_ne(keeper.hint_text(), "")
	assert_false(keeper.hint_text().contains(pays), keeper.hint_text())
	body.meters.energy = 30.0
	assert_string_ends_with(keeper.hint_text(), pays)
