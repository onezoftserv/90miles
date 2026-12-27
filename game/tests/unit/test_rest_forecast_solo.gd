extends GutTest
## al-despertar with exactly 1 player, offline (survival-meters "What a night's sleep pays is said"): what RestForecast says
## a rest will leave is what the rest itself leaves, whatever the body lies down with. The night is really slept, by
## the same steps as in the game, and compared.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const P := DataEnums.DayPhase
const S := RestKeeper.State
const M := DataEnums.Meter
const N := RestKeeper.Note
const ST := DataEnums.Status
const STEP_S: float = 0.1
const SPOT: Vector2i = Vector2i(8, 2)
const SHADE: Vector2i = Vector2i(2, 2)

var tuning: RestTuning = RestTuning.standard()
var session: CoopSession
var keeper: RestKeeper
var body: PlayerBody
var fire: Fire


class Guest extends RestKeeper:
	func _is_host() -> bool:
		return false


# Something that stands there and gives or takes Ánimo, as a set piece or a broken raft does.
class Presence extends Node2D:
	var animo_aura_id: StringName = &""


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	_land()


func after_each() -> void:
	RestKeeper._set_engine_rate(1.0)
	WeatherManager.stop()
	NetManager.leave()


# A new body on new ground, so that nothing of the last night is left on it.
func _land() -> void:
	if session != null and is_instance_valid(session):
		session.free()
	fire = null
	var ground := GridTerrain.new()
	ground.set_shaded(Rect2i(SHADE, Vector2i.ONE))
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.climate = ClimateState.new()
	add_child_autofree(session)
	session.start()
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
	keeper.wait_source = func() -> bool: return false
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.set_process(false)
	keeper.setup(session)


func _clock(phase: DataEnums.DayPhase, time_s: float) -> void:
	session.climate.phase = phase
	session.climate.time_of_day_s = time_s


func _stand_on(cell: Vector2i) -> void:
	body.global_position = session.to_global(IslandLayout.cell_center(cell))


func _light(burns_s: float) -> void:
	fire = FIRE_SCENE.instantiate() as Fire
	session.add_child(fire)
	fire.set_physics_process(false)
	fire.global_position = body.global_position + Vector2(24.0, 0.0)
	fire.burn_s = burns_s
	fire._burn()
	fire.tens_left = floori(burns_s / 10.0)


# As the game runs it: the clock, the fire, the background's wear and the work in hand, the meters and the keeper.
func _lie(seconds: float) -> float:
	var slept_s: float = 0.0
	for i: int in roundi(seconds / STEP_S):
		if keeper.state_of(1) == S.AWAKE:
			break
		session.climate.time_of_day_s += STEP_S
		if fire != null:
			fire.advance(STEP_S)
		body.crafter.advance(STEP_S)
		body.meters.tick(STEP_S, body._meter_context())
		keeper.step(STEP_S)
		slept_s += STEP_S
	return slept_s


func test_solo_whatever_they_lie_down_with_the_offer_is_what_comes() -> void:
	var dice := RandomNumberGenerator.new()
	var oficios: Array[StringName] = [&"", &"maestro", &"mecanico", &"ex_militar", &"el_recomendado", &"pescador", &"medico"]
	var worst: Dictionary[String, float] = {"energy": 0.0, "health": 0.0, "a client's energy over": 0.0, "a client's Salud over": 0.0}
	var nights: int = 0
	for night: int in 120:
		dice.seed = 1000 + night
		_land()
		var by_day: bool = dice.randf() < 0.2
		body.background_id = oficios[dice.randi() % oficios.size()]
		var meters: SurvivalMeters = body.meters
		var left_s: float = dice.randf_range(20.0, 88.0 if by_day else 300.0)
		_clock(P.DAY if by_day else P.NIGHT, (tuning.siesta_end_s if by_day else DayClock.DAY_S) - left_s)
		var roof: bool = not by_day and dice.randf() < 0.5
		if by_day:
			_stand_on(SHADE)
		if roof:
			keeper._roof[body.cell()] = true
		if not by_day and (not roof or dice.randf() < 0.6):
			_light(dice.randf_range(20.0, 400.0))
		meters.set_value(M.MORALE, dice.randf_range(0.0, 60.0) if dice.randf() < 0.6 else 100.0)
		meters._retier()
		meters.set_value(M.HUNGER, dice.randf_range(0.0, 25.0) if dice.randf() < 0.6 else dice.randf_range(25.0, 100.0))
		meters.set_value(M.THIRST, dice.randf_range(1.0, 20.0) if dice.randf() < 0.3 else dice.randf_range(20.0, 100.0))
		meters.set_value(M.HEALTH, dice.randf_range(3.0, 100.0))
		meters.set_value(M.ENERGY, dice.randf_range(0.0, 45.0 if meters.hunger <= 0.0 else 100.0))
		var ails: PackedStringArray = _ail(dice)
		meters.tick(0.001, body._meter_context())
		var out: RestForecast.Outcome = keeper._what_comes(body)
		var had: Array[float] = [meters.energy, meters.health, meters.morale]
		var why: String = "night %d: %s%s, %.0f s, fire %.0f, hunger %.1f, thirst %.1f, energy %.1f, health %.1f, morale %.1f, %s" % [night, body.background_id, " under a roof" if roof else (" siesta" if by_day else ""), left_s, fire.burn_left_s if fire != null else -1.0, meters.hunger, meters.thirst, had[0], had[1], had[2], ails]
		assert_not_null(out, why)
		var told: RestForecast.Outcome = _guest()._what_comes(body)
		assert_eq(keeper.rest_for(1), N.NONE, why)
		var slept_s: float = _lie(left_s - 0.05)
		assert_almost_eq(slept_s, out.lasts_s, 1.0, "how long: " + why)
		if meters.last_stand or meters.downed or meters.dead:
			assert_almost_eq(out.health, -had[1], 0.5, "it is what runs out: " + why)
			continue
		assert_almost_eq(meters.energy - had[0], out.energy, 1.0, "energy: " + why)
		assert_almost_eq(meters.health - had[1], out.health, 1.0, "Salud: " + why)
		nights += 1
		worst["energy"] = maxf(worst["energy"], absf(meters.energy - had[0] - out.energy))
		worst["health"] = maxf(worst["health"], absf(meters.health - had[1] - out.health))
		# What a friend's own screen says of the same: that, or less, never more. Sea water and rum it cannot know of.
		if told == null or ails.has("sea water") or ails.has("rum"):
			continue
		assert_lt(told.energy, out.energy + 1.0, "a client's energy: " + why)
		assert_lt(told.said_health(), out.said_health() + 1.7, "a client's Salud: " + why)
		worst["a client's energy over"] = maxf(worst["a client's energy over"], told.energy - out.energy)
		worst["a client's Salud over"] = maxf(worst["a client's Salud over"], told.said_health() - out.said_health())
	assert_gt(nights, 90, "that many were slept to the end")
	gut.p("worst of %d: %s" % [nights, worst])


# A night with 150 s left by a fire that lasts it, and nothing wrong with them but no energy.
func _tired_by_a_fire() -> void:
	_clock(P.NIGHT, DayClock.DAY_S - 150.0)
	_light(400.0)
	body.meters.set_value(M.ENERGY, 0.0)


func _said(first: String = "Acostarte a dormir") -> String:
	return keeper.hint_text().trim_prefix("[R] %s" % first)


func test_solo_a_fire_that_the_rain_will_put_out() -> void:
	_tired_by_a_fire()
	assert_eq(_said(), " (Energía +100)")
	session.sky = WorldSky.from_catalog(GameState.content)
	session.sky.weather.warn_weather(&"squall")
	session.sky.weather.pending_in_s = 30.0
	assert_eq(_said(), " (Energía +24)", "it is called: thirty seconds, and the five it takes")
	body.inventory.add(&"driftwood")
	assert_eq(_said(), " (Energía +24)", "with wood for it too: the rain comes long before it burns low")
	body.inventory.remove_id(&"driftwood")
	session.sky.weather.start_weather(&"squall")
	assert_eq(_said(), " (Energía +3)", "it falls")
	fire._wet_s = 4.0
	assert_eq(_said(), "", "and it is nearly out")
	session.sky.weather.current_left_s = 0.5
	assert_eq(_said(), " (Energía +100)", "but the rain stops first")
	session.sky = null


func test_solo_the_tide_comes_in_where_they_lie() -> void:
	_tired_by_a_fire()
	_clock(P.NIGHT, 560.0)
	var tide := TideKeeper.new()
	tide.name = TideKeeper.NAME
	tide.tuning = load("res://resources/tide_tuning.tres") as TideTuning
	tide.live = GridTerrain.new()
	tide.low = true
	tide.set_process(false)
	tide.set_physics_process(false)
	session.add_child(tide)
	tide.set_process(false)
	tide.set_physics_process(false)
	tide._session = session
	assert_eq(_said(), " (Energía +100)", "dry ground")
	tide.band = [body.cell()] as Array[Vector2i]
	assert_eq(_said(), " (Energía +49)", "the sea is back in seventy seconds")
	# The low-tide chamber of a cave fills at the same turn, and takes its own from whoever it catches there.
	tide.band = [] as Array[Vector2i]
	assert_eq(_said(), " (Energía +100)")
	tide.chamber = [body.cell()] as Array[Vector2i]
	assert_eq(tide.catch_takes(body.cell()), tide.tuning.caught_meters)
	assert_eq(_said(), " (Energía +%d)" % roundi(49.0 + tide.tuning.caught_meters[M.ENERGY]), "and the chamber's rock with it")
	# And that is what they get up with.
	var ours: RestForecast.Outcome = keeper._what_comes(body)
	assert_eq(keeper.rest_for(1), N.NONE)
	_lie(69.95)
	body.terrain = tide.live
	tide._catch_players()
	assert_almost_eq(body.meters.energy, ours.energy, 0.5)
	keeper.wake_for(1, N.NONE)
	_clock(P.NIGHT, 560.0)
	body.meters.set_value(M.ENERGY, 95.0)
	assert_eq(_said(), " (Energía %d)" % roundi(5.0 + tide.tuning.caught_meters[M.ENERGY]), "a full body only loses by it")
	body.meters.set_value(M.ENERGY, 0.0)
	# At any second, not only at round ones.
	for left_s: float in [63.93333333, 72.08333333, 97.31666667]:
		_clock(P.NIGHT, 630.0 - left_s)
		assert_almost_eq(keeper._what_comes(body).energy, left_s * keeper.tuning.sleep_energy_per_s + tide.tuning.caught_meters[M.ENERGY], 0.01, "%s s" % left_s)
	_clock(P.NIGHT, 560.0)
	tide.chamber = [] as Array[Vector2i]
	# The last sandbar goes ring by ring, for good, and the fires on it with it.
	tide.band = [] as Array[Vector2i]
	tide.low = false
	tide.bar_floods = true
	tide.bar_limit_s = 360.0
	tide.bar_clock_s = 170.0
	tide.deepest_ring = 3
	var under_the_fire: Vector2i = CreatureNav.cell_of(fire.global_position)
	assert_ne(under_the_fire, body.cell())
	tide.rings = {body.cell(): 1, under_the_fire: 3}
	assert_eq(_said(), " (Energía +7)", "the next step takes the edge")
	tide.rings = {body.cell(): 2, under_the_fire: 3}
	assert_eq(_said(), " (Energía +70)", "the one after it")
	tide.rings = {body.cell(): 3, under_the_fire: 1}
	assert_eq(_said(), " (Energía +7)", "their fire is nearer the water than they are")
	tide.rings = {}
	assert_eq(_said(), " (Energía +100)")


func test_solo_a_siesta_ends_with_the_storm_it_waits_out() -> void:
	_clock(P.DAY, tuning.siesta_end_s - 80.0)
	_stand_on(SHADE)
	body.meters.set_value(M.ENERGY, 20.0)
	assert_eq(_said("Echar una siesta"), " (Energía +32)")
	var storm := HurricaneKeeper.new()
	storm.name = HurricaneKeeper.NAME
	storm.weather = GameState.content.get_entry(&"weather", &"huracan") as WeatherData
	storm._sky = WorldSky.from_catalog(GameState.content)
	session.add_child(storm)
	storm._sky.weather.start_weather(&"huracan")
	storm._sky.weather.current_left_s = 30.0
	assert_eq(_said("Echar una siesta"), " (Energía +12)")


func test_solo_a_job_left_at_the_bench_and_a_song() -> void:
	_tired_by_a_fire()
	_clock(P.NIGHT, DayClock.DAY_S - 100.0)
	body.meters.set_value(M.ENERGY, 20.0)
	body.meters.set_value(M.HUNGER, 7.0)
	assert_eq(_said(), " (Energía +70)")
	# The hunger of working is not the night's: with it the stomach would be empty before dawn.
	var rope := GameState.content.get_entry(&"recipes", &"rope_twist") as RecipeData
	body.crafter._recipe = rope
	body.crafter._station = fire
	var costs: float = rope.work_energy_per_s * body.crafter.bench_time_s()
	assert_true(body.crafter.is_crafting())
	assert_eq(_said(), " (Energía +%d)" % floori(70.0 - costs + 0.001))
	var takes_s: float = body.crafter.bench_time_s()
	var ours: RestForecast.Outcome = keeper._what_comes(body)
	body.crafter._recipe = null
	body.crafter._station = null
	# On a friend's own screen the crafter is idle: the host's row says what it works at.
	body.work_shown.clock = func() -> float: return 0.0
	body.work_shown.take([BodyTask.BENCH, body.global_position, 0.0, takes_s, "rope_twist"])
	var theirs: RestForecast.Outcome = _guest()._what_comes(body)
	assert_almost_eq(theirs.energy, ours.energy, 0.5)
	assert_almost_eq(theirs.said_health(), ours.said_health(), 0.5)
	body.work_shown.clear()
	# A song goes on over closed eyes, for what is left of it.
	var sabor := Sabor.of(body)
	for song: SaborSong in sabor.tuning.songs:
		if song.energy_per_s > 0.0:
			sabor.song_id = song.id
			sabor.song_left_s = 10.0
			assert_eq(_said(), " (Energía +%d)" % floori(70.0 + 10.0 * song.energy_per_s + 0.001))
	assert_gt(sabor.song_left_s, 0.0, "there is one that gives energy")


# A Fogata asks for no holding: it goes on being built beside whoever lies down, and working makes one hungrier.
func test_solo_a_build_that_goes_on_beside_them() -> void:
	_tired_by_a_fire()
	_clock(P.NIGHT, DayClock.DAY_S - 100.0)
	body.meters.set_value(M.ENERGY, 20.0)
	var site := (load("res://scenes/structures/build_site.tscn") as PackedScene).instantiate() as BuildSite
	site.recipe = GameState.content.get_entry(&"recipes", &"fire") as RecipeData
	session.add_child(site)
	site.global_position = body.global_position + Vector2(0.0, 16.0)
	for id: StringName in site.recipe.inputs:
		site.deposited[id] = site.recipe.inputs[id]
	for tag: DataEnums.ItemTag in site.recipe.input_tags:
		site.tags_deposited[tag] = site.recipe.input_tags[tag]
	assert_almost_eq(site.work_room(), 1.0, 0.001)
	var drains: float = SurvivalRules.hunger_drain(body.meter_context(), body.meters.tuning)
	var takes_s: float = body.crafter.recipe_time(site.recipe)
	assert_gt(takes_s, 10.0)
	# Enough for the night, and not for the job too.
	body.meters.set_value(M.HUNGER, drains * (100.0 + takes_s * 0.5))
	assert_eq(_said(), " (Energía +70)")
	assert_true(body.crafter.start_work(site))
	var ours: RestForecast.Outcome = keeper._what_comes(body)
	assert_lt(ours.energy, 69.0, "the stomach is empty before dawn")
	assert_lt(ours.said_health(), 0.0)
	# On a friend's own screen the crafter is idle: the host's row says only where they work.
	body.crafter.cancel()
	body.work_shown.clock = func() -> float: return 0.0
	body.work_shown.take([BodyTask.SITE, site.global_position, 0.0, WorkShown.SITE_ROW_S])
	var theirs: RestForecast.Outcome = _guest()._what_comes(body)
	assert_almost_eq(theirs.energy, ours.energy, 0.5)
	assert_almost_eq(theirs.said_health(), ours.said_health(), 0.5)
	body.work_shown.clear()
	# And that is what the night does.
	assert_true(body.crafter.start_work(site))
	body.meters.set_value(M.HEALTH, 90.0)
	ours = keeper._what_comes(body)
	assert_eq(keeper.rest_for(1), N.NONE)
	_lie(99.95)
	assert_almost_eq(body.meters.energy, 20.0 + ours.energy, 1.0)
	assert_almost_eq(body.meters.health, 90.0 + ours.health, 1.0)


# A build that lacks what it is made of is nobody's work: it wears no stomach, tonight or by day, until somebody puts the
# next thing in.
func test_solo_a_build_that_waits_for_wood_makes_nobody_hungrier() -> void:
	_tired_by_a_fire()
	_clock(P.NIGHT, DayClock.DAY_S - 100.0)
	body.meters.set_value(M.ENERGY, 20.0)
	var site := (load("res://scenes/structures/build_site.tscn") as PackedScene).instantiate() as BuildSite
	site.recipe = GameState.content.get_entry(&"recipes", &"fire") as RecipeData
	session.add_child(site)
	site.global_position = body.global_position + Vector2(0.0, 16.0)
	assert_eq(site.work_room(), 0.0)
	var drains: float = SurvivalRules.hunger_drain(body.meter_context(), body.meters.tuning)
	assert_true(body.crafter.start_work(site))
	assert_false(body.crafter.is_crafting())
	body.meters.set_value(M.HUNGER, drains * 150.0)
	assert_eq(_said(), " (Energía +70)")
	assert_eq(keeper.rest_for(1), N.NONE)
	_lie(99.95)
	assert_almost_eq(body.meters.hunger, drains * 50.0, 0.2)
	assert_almost_eq(body.meters.energy, 90.0, 1.0)
	# The last of it goes in, and the hands with it.
	keeper.wake_for(1, N.NONE)
	for id: StringName in site.recipe.inputs:
		site.deposited[id] = site.recipe.inputs[id]
	for tag: DataEnums.ItemTag in site.recipe.input_tags:
		site.tags_deposited[tag] = site.recipe.input_tags[tag]
	assert_true(body.crafter.is_crafting(), "whoever puts it there")
	body.crafter.advance(STEP_S)
	assert_lt(site.work_room(), 1.0)


# With a roof a dead fire wakes nobody: with company the Ánimo it gave stops, and nobody reads that it was dark.
func test_two_friends_under_a_roof_go_on_without_the_fire() -> void:
	_clock(P.NIGHT, DayClock.DAY_S - 130.0)
	keeper._roof[body.cell()] = true
	_light(10.0)
	_stand_by(&"balsa_rota")
	body.meters.set_value(M.ENERGY, 0.0)
	body.meters.set_value(M.MORALE, 100.0)
	body.meters._retier()
	body.meters.set_value(M.MORALE, 21.0)
	session._add_player(2)
	var friend: PlayerBody = session.body(2)
	friend.set_physics_process(false)
	friend.global_position = body.global_position + Vector2(0.0, 24.0)
	var plan: RestForecast = keeper._forecast(body, false)
	assert_false(plan.dark_without_fire)
	assert_eq(plan.dark_from_s, 10.0)
	assert_lt(plan.dark_morale_per_s, 0.0, "the broken raft weighs more than a friend lifts")
	var out: RestForecast.Outcome = plan.after(130.0)
	assert_eq(out.dark, 0.0)
	assert_lt(out.energy, 90.0, "it sinks, and saps them")


# What may be wrong with them, or round them, as they lie down.
func _ail(dice: RandomNumberGenerator) -> PackedStringArray:
	var ails: PackedStringArray = []
	var meters: SurvivalMeters = body.meters
	var may: Dictionary[String, Callable] = {
		"bleeds": func() -> void: meters.set_status(ST.BLEEDING, true),
		"bad food": func() -> void: meters.start_draining_status(ST.POISON, 30.0, 20.0),
		"a snake": func() -> void: meters.start_draining_status(ST.POISON, 60.0, 25.0),
		"rotten food": func() -> void: meters.add_over_time(M.HEALTH, -12.0, 20.0, DeathCause.ROTTEN),
		"manchineel": func() -> void:
			meters.boost_drain(M.THIRST, 2.0, 60.0, DeathCause.POISON)
			meters.add_over_time(M.HEALTH, -50.0, 60.0, DeathCause.POISON),
		"guao on a burn": func() -> void:
			meters.start_draining_status(ST.SUNBURN, 400.0, 0.0)
			meters.start_draining_status(ST.SUNBURN, 20.0, 10.0),
		"sea water": func() -> void: meters.add_over_time(M.THIRST, -30.0, 120.0),
		"rum": func() -> void:
			var due := EffectData.new()
			due.meter = M.THIRST
			due.amount = -10.0
			meters.delay_effect(due, 60.0),
		"stung": func() -> void: meters.set_status(ST.STUNG, true),
		"tough skin": func() -> void: meters.thirst_boost_factor = Puntos.least_thirst_factor(),
		"wood in the bag": func() -> void: body.inventory.add(&"driftwood"),
		"the photo": func() -> void: Recuerdos.equip(body, [&"foto_familia"] as Array[StringName]),
		"pomo_vacio": _stand_by.bind(&"pomo_vacio"),
		"balsa_rota": _stand_by.bind(&"balsa_rota"),
	}
	for what: String in may:
		if dice.randf() < 0.14:
			may[what].call()
			ails.append(what)
	return ails


func _stand_by(aura_id: StringName) -> void:
	var stands := Presence.new()
	stands.animo_aura_id = aura_id
	stands.add_to_group(AnimoAuras.GROUP)
	session.add_child(stands)
	stands.global_position = body.global_position + Vector2(0.0, 20.0)


# The keeper of a peer that is not the host, over the same player: it knows what is synced and no more.
func _guest() -> Guest:
	var guest := Guest.new()
	guest.threat_source = keeper.threat_source
	guest.storm_source = keeper.storm_source
	guest.blowing_source = keeper.blowing_source
	guest.wait_source = keeper.wait_source
	session.add_child(guest)
	guest.set_physics_process(false)
	guest.set_process(false)
	guest._session = session
	guest._roof = keeper._roof
	autofree(guest)
	return guest
