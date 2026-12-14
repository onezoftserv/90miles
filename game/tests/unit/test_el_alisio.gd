extends GutTest
## el-alisio (weather-daynight "Weather states", "Trade wind after the squall", "Phase rolls repeat
## with the run seed", "Weather label"): the phase roll weighs each state by the chain family of the
## island the run is on, so the trade wind rises on some reef mornings, on fewer coast-cay ones and
## never on the sandbar's roll; once a run seed is set every roll draws from dice of its own, so a
## run's mornings repeat with its seed; a cycle never given a seed keeps its own generator; the
## weather window names the wind that fills a sail, under the squall's name and the forecast.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const FORECAST: SquallPressureTuning = preload("res://resources/squall_pressure.tres")
const P := DataEnums.DayPhase
const F := DataEnums.ChainFamily
const RUN_SEED: int = 2
const DAYS: int = 30
## test_run_hud.gd's weather band, the kit's teammate column and the crossing HUD's band.
const WEATHER_BAND_TOP: float = 4.0
const WEATHER_BAND_BOTTOM: float = 18.0
const KIT_TEAMMATE_LEFT: float = 502.0
const CROSSING_BAND: Rect2 = Rect2(0.0, 68.0, 640.0, 22.0)


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(200.0)


func _calm(weight: float = 3.0) -> WeatherData:
	var calm := WeatherData.new()
	calm.id = &"calm"
	calm.roll_weight = weight
	return calm


# A wind like the shipped trade wind: only by day, and only on the chains its data names.
func _wind() -> WeatherData:
	var wind := WeatherData.new()
	wind.id = &"wind"
	wind.is_clear = true
	wind.sails_work = true
	wind.duration_s = 180.0
	wind.allowed_phases.append(P.DAY)
	wind.family_weights[F.REEF] = 1.0
	wind.family_weights[F.COAST] = 0.25
	return wind


func _cycle(states: Array[WeatherData], rng_seed: int = 1) -> WeatherCycle:
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	return WeatherCycle.new(states, rng)


# One roll of `phase` on `day`, from open sky: the id it leaves.
func _roll(cycle: WeatherCycle, day: int, phase: DataEnums.DayPhase = DataEnums.DayPhase.DAY) -> StringName:
	cycle.apply(WeatherCycle.DEFAULT_ID, 0.0, &"", -1.0)
	cycle.on_phase_started(phase, day)
	return cycle.current.id


func _shipped(only_rolled: bool) -> Array[WeatherData]:
	var states: Array[WeatherData] = []
	for id: StringName in GameState.content.list_ids(WorldSky.WEATHER_TYPE):
		var state := GameState.content.get_entry(WorldSky.WEATHER_TYPE, id) as WeatherData
		if not only_rolled or state.trigger == WeatherData.Trigger.PHASE_ROLL:
			states.append(state)
	return states


# A sky of the shipped weather on chain `family` with `islands` reached.
func _sky(family: int, islands: int = 3, rng_seed: int = 1) -> WorldSky:
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	var sky := WorldSky.from_catalog(GameState.content, rng)
	sky.weather.family_source = func() -> int: return family
	sky.weather.islands_source = func() -> int: return islands
	return sky


# The morning roll of `day`: open sky a breath before the day phase, then over its line.
func _morning(sky: WorldSky, day: int) -> StringName:
	sky.weather.apply(WeatherCycle.DEFAULT_ID, 0.0, &"", -1.0)
	sky.clock.set_time(DayClock.DAY_START_S - 1.0, day)
	sky.advance(2.0)
	return sky.weather.current.id


# The days of a run under `run_seed` whose morning brings the trade wind.
func _wind_mornings(sky: WorldSky, run_seed: int) -> Array[int]:
	sky.start_at(DayClock.DAY_START_S - 1.0, run_seed)
	var found: Array[int] = []
	for day: int in range(1, DAYS + 1):
		if _morning(sky, day) == &"brisa":
			found.append(day)
	return found


func test_a_family_weight_rules_on_its_chain_and_the_roll_weight_elsewhere() -> void:
	var states: Array[WeatherData] = [_wind(), _calm()]
	assert_almost_eq(WeatherCycle.chance_of(states, &"wind", P.DAY, F.REEF), 0.25, 0.0001, "1 against calm's 3")
	assert_almost_eq(WeatherCycle.chance_of(states, &"wind", P.DAY, F.COAST), 0.25 / 3.25, 0.0001, "a quarter of that weight")
	assert_eq(WeatherCycle.chance_of(states, &"wind", P.DAY, F.SANDBAR), 0.0, "a chain its data does not name: its roll weight, 0")
	assert_eq(WeatherCycle.chance_of(states, &"wind", P.DAY, F.MANGROVE), 0.0)
	assert_eq(WeatherCycle.chance_of(states, &"wind", P.DAY), 0.0, "no island known: its roll weight")
	for phase: DataEnums.DayPhase in [P.DAWN, P.DUSK, P.NIGHT]:
		assert_eq(WeatherCycle.chance_of(states, &"wind", phase, F.REEF), 0.0, "only by day (phase %d)" % phase)
	var shade := _calm(2.0)
	shade.id = &"shade"
	shade.family_weights[F.REEF] = 0.0
	var mixed: Array[WeatherData] = [shade, _calm()]
	assert_eq(WeatherCycle.chance_of(mixed, &"shade", P.DAY, F.REEF), 0.0, "a family weight of 0 keeps it off that chain")
	assert_almost_eq(WeatherCycle.chance_of(mixed, &"shade", P.DAY, F.COAST), 0.4, 0.0001, "elsewhere its roll weight")


func test_chain_families_keep_a_state_to_its_chains() -> void:
	var fog := _calm(1.0)
	fog.id = &"fog"
	fog.chain_families.append(F.MANGROVE)
	var states: Array[WeatherData] = [fog, _calm()]
	assert_almost_eq(WeatherCycle.chance_of(states, &"fog", P.DAWN, F.MANGROVE), 0.25, 0.0001)
	assert_eq(WeatherCycle.chance_of(states, &"fog", P.DAWN, F.REEF), 0.0, "another chain")
	assert_eq(WeatherCycle.chance_of(states, &"fog", P.DAWN), 0.0, "no island known: none for a chain-bound state")


func test_the_cycle_reads_its_family_source() -> void:
	var cycle := _cycle([_wind(), _calm()] as Array[WeatherData])
	assert_eq(cycle.chain_family(), WeatherCycle.NO_FAMILY, "no source: none known")
	cycle.family_source = func() -> int: return F.REEF
	assert_eq(cycle.chain_family(), F.REEF)
	cycle.family_source = func() -> int: return -4
	assert_eq(cycle.chain_family(), WeatherCycle.NO_FAMILY, "a source that answers none")
	cycle.family_source = func() -> String: return "reef"
	assert_eq(cycle.chain_family(), WeatherCycle.NO_FAMILY, "a source that answers no family")
	var holder := Node.new()
	cycle.family_source = holder.get_index
	holder.free()
	assert_eq(cycle.chain_family(), WeatherCycle.NO_FAMILY, "a source that is gone")


func test_the_roll_follows_the_island_it_is_on() -> void:
	var cycle := _cycle([_wind(), _calm()] as Array[WeatherData], 31)
	var winds: Dictionary[int, int] = {}
	for family: int in [F.REEF, F.COAST, F.SANDBAR, WeatherCycle.NO_FAMILY]:
		cycle.family_source = func() -> int: return family
		winds[family] = 0
		for i: int in 400:
			if _roll(cycle, 1) == &"wind":
				winds[family] += 1
	assert_between(winds[F.REEF], 60, 140, "about 1 morning in 4 on the reef: %d of 400" % winds[F.REEF])
	assert_between(winds[F.COAST], 10, 55, "about 1 in 13 on the coast cay: %d of 400" % winds[F.COAST])
	assert_lt(winds[F.COAST], winds[F.REEF])
	assert_eq(winds[F.SANDBAR], 0, "never on the sandbar")
	assert_eq(winds[WeatherCycle.NO_FAMILY], 0, "never with no island")


func test_the_shipped_trade_wind_rolls_on_reef_and_coast_mornings() -> void:
	var brisa := GameState.content.get_entry(&"weather", &"brisa") as WeatherData
	assert_eq(brisa.trigger, WeatherData.Trigger.PHASE_ROLL)
	assert_eq(brisa.roll_weight, 0.0, "never on a chain that does not name it")
	assert_eq(brisa.allowed_phases, [P.DAY] as Array[DataEnums.DayPhase], "mornings: the day phase")
	assert_eq(brisa.family_weights.get(F.REEF), 1.0)
	assert_eq(brisa.family_weights.get(F.COAST), 0.25)
	assert_eq(brisa.family_weights.size(), 2)
	assert_true(brisa.is_clear and brisa.sails_work, "a clear wind that fills a sail")
	assert_eq(brisa.duration_s, 180.0, "the same three minutes as after a squall")
	assert_eq(brisa.followed_by_weather_id, &"calm")
	var squall := GameState.content.get_entry(&"weather", &"squall") as WeatherData
	assert_eq(squall.followed_by_weather_id, &"brisa", "the squall still leaves it behind")
	assert_eq(squall.trigger, WeatherData.Trigger.PRESSURE, "and still breaks from the pressure, never the roll")
	var rolled := _shipped(true)
	# Re-pinned 2026-12-13 (el-caloron): the heat dome's 0.4 shares the reef mornings with calm's 3.
	assert_almost_eq(WeatherCycle.chance_of(rolled, &"brisa", P.DAY, F.REEF), 1.0 / 4.4, 0.0001, "the reef: about 1 morning in 4")
	assert_almost_eq(WeatherCycle.chance_of(rolled, &"brisa", P.DAY, F.COAST), 0.25 / 3.25, 0.0001, "the coast cay: 1 in 13")
	for family: int in [F.SANDBAR, F.MANGROVE, WeatherCycle.NO_FAMILY]:
		assert_eq(WeatherCycle.chance_of(rolled, &"brisa", P.DAY, family), 0.0, "never on chain %d" % family)
	for phase: DataEnums.DayPhase in [P.DAWN, P.DUSK, P.NIGHT]:
		assert_eq(WeatherCycle.chance_of(rolled, &"brisa", phase, F.REEF), 0.0, "never in phase %d" % phase)
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_the_crossing_squall_chance_is_unchanged() -> void:
	# CrossingPlan weighs every weather with no island known: the trade wind adds nothing at sea.
	assert_almost_eq(WeatherCycle.chance_of(_shipped(false), &"squall", P.DAY), 0.25, 0.0001)


func test_a_seeded_run_repeats_its_mornings() -> void:
	var first := _wind_mornings(_sky(F.REEF, 3, 5), RUN_SEED)
	var again := _wind_mornings(_sky(F.REEF, 3, 6), RUN_SEED)
	assert_false(first.is_empty(), "some reef mornings bring the trade wind")
	assert_lt(first.size(), DAYS, "and not every one")
	assert_eq(again, first, "the same run seed, the same mornings, whatever the sky's own generator")
	assert_ne(_wind_mornings(_sky(F.REEF), RUN_SEED + 1), first, "another run seed, other mornings")
	assert_eq(_wind_mornings(_sky(F.SANDBAR), RUN_SEED), [] as Array[int], "the sandbar's mornings never bring it")


func test_each_roll_draws_from_dice_of_its_own() -> void:
	var sky := _sky(F.REEF)
	var mornings := _wind_mornings(sky, RUN_SEED)
	var day: int = mornings[0] if not mornings.is_empty() else 1
	for i: int in 5:
		assert_eq(_morning(sky, day), &"brisa", "the same morning rolled again rolls the same")
	var fresh := _sky(F.REEF)
	fresh.start_at(DayClock.DAY_START_S - 1.0, RUN_SEED)
	assert_eq(_morning(fresh, day), &"brisa", "rolled first, with no mornings before it: the same")
	assert_eq(_roll(sky.weather, day, P.DUSK), &"calm", "that day's dusk brings no wind")


func test_the_roll_seed_is_the_sha256_of_its_place() -> void:
	var expected: int = "2|7|1|3|tiempo".sha256_text().substr(0, 15).hex_to_int()
	assert_eq(WeatherCycle.roll_seed(2, 7, P.DAY, 3), expected)
	assert_gt(expected, 0)
	var places: Array[int] = [
		WeatherCycle.roll_seed(2, 7, P.DAY, 3), WeatherCycle.roll_seed(3, 7, P.DAY, 3),
		WeatherCycle.roll_seed(2, 8, P.DAY, 3), WeatherCycle.roll_seed(2, 7, P.DUSK, 3),
		WeatherCycle.roll_seed(2, 7, P.DAY, 4),
	]
	for i: int in places.size():
		for j: int in range(i + 1, places.size()):
			assert_ne(places[i], places[j], "places %d and %d" % [i, j])


func test_an_unseeded_cycle_keeps_its_own_generator() -> void:
	var states: Array[WeatherData] = [_wind(), _calm(1.0)]
	var first := _cycle(states, 77)
	var second := _cycle(states, 77)
	first.family_source = func() -> int: return F.REEF
	second.family_source = func() -> int: return F.REEF
	assert_false(first.is_seeded(), "never given a run seed")
	var bare := RandomNumberGenerator.new()
	bare.seed = 77
	var rolls: Array[StringName] = []
	for i: int in 40:
		var rolled: StringName = _roll(first, 1)
		rolls.append(rolled)
		assert_eq(_roll(second, 1), rolled, "the same generator, the same roll %d" % i)
		var expected: StringName = &"wind" if bare.randf() * 2.0 < 1.0 else &"calm"
		assert_eq(rolled, expected, "one draw of its own generator per roll, as before (%d)" % i)
	assert_true(rolls.has(&"wind") and rolls.has(&"calm"), "the same morning rolls on from its generator")
	first.seed_rolls(RUN_SEED)
	assert_true(first.is_seeded())


func test_starting_a_sky_seeds_its_rolls() -> void:
	var sky := _sky(F.REEF)
	assert_false(sky.weather.is_seeded())
	sky.start_at(0.0, RUN_SEED)
	assert_true(sky.weather.is_seeded(), "WorldSky.start_at hands the run seed to the rolls")


func test_a_client_never_rolls() -> void:
	var sky := _sky(F.REEF)
	sky.weather.rolls_enabled = false
	assert_eq(_wind_mornings(sky, RUN_SEED), [] as Array[int], "a client takes the host's weather")


func test_the_wind_name() -> void:
	assert_eq(RunHud.wind_name(&"brisa", "es"), "Brisa")
	assert_eq(RunHud.wind_name(&"brisa", "en"), "Trade wind")
	assert_eq(RunHud.wind_name(&"calm", "es"), "", "calm fills no sail")
	assert_eq(RunHud.wind_name(&"squall", "es"), "", "the squall names itself as weather")
	assert_eq(RunHud.wind_name(&"", "es"), "")
	assert_eq(RunHud.wind_name(&"nope", "es"), "")


func _session() -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.local_name = "Yuni"
	add_child_autofree(session)
	session.start()
	session.body(1).player_input.enabled = false
	return session


func _solo_in(weather_id: StringName, locale: String = "es") -> RunHud:
	WeatherManager.stop()
	WeatherManager.sky.start_at(200.0)
	var session := _session()
	session.locale = locale
	session.sky = WeatherManager.sky
	session.climate = WeatherManager.sky.climate
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	hud.squall_forecast.set_process(false)
	WeatherManager.sky.weather.start_weather(weather_id)
	hud.refresh()
	return hud


func test_the_trade_wind_names_itself_beside_the_phase() -> void:
	var hud := _solo_in(&"brisa")
	assert_true(hud.weather_panel.visible, "the wind that opens the sail's route is shown")
	assert_eq(hud.weather_label.text, "Brisa")
	WeatherManager.sky.weather.start_weather(&"calm")
	hud.refresh()
	assert_false(hud.weather_panel.visible, "calm: nothing to name")


func test_trade_wind_in_english_fits_its_window() -> void:
	var hud := _solo_in(&"brisa", "en")
	assert_eq(hud.weather_label.text, "Trade wind")
	await wait_process_frames(2)
	var rect := hud.weather_panel.get_global_rect()
	assert_true(rect.position.y >= WEATHER_BAND_TOP and rect.end.y <= WEATHER_BAND_BOTTOM, "inside y 4-18: %s" % rect)
	assert_true(rect.encloses(hud.weather_label.get_global_rect()), "Trade wind fits its window")
	for path: NodePath in [^"PhasePanel", ^"TeammatesPanel", ^"Needle", ^"NoteLabel", ^"Meters/Panel"]:
		var other_rect := (hud.get_node(path) as Control).get_global_rect()
		assert_false(rect.intersects(other_rect), "clear of %s %s" % [path, other_rect])
	assert_false(rect.intersects(hud.sign_note.card_rect()), "clear of the sign note's card")
	assert_lt(rect.end.x, KIT_TEAMMATE_LEFT, "left of the kit's teammate column")
	assert_false(rect.intersects(CROSSING_BAND), "above the crossing HUD's band")


func test_the_forecast_outranks_the_wind() -> void:
	var hud := _solo_in(&"brisa")
	WeatherManager.sky.weather.apply_forecast(true)
	hud.refresh()
	assert_eq(hud.weather_label.text, FORECAST.hint_es, "a squall felt coming is the news")
	WeatherManager.sky.weather.start_weather(&"squall")
	hud.refresh()
	assert_eq(hud.weather_label.text, "Turbonada", "and the squall itself over both")
