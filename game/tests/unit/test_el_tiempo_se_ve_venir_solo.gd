extends GutTest
## el-tiempo-se-ve-venir (art-pass "The weather's colour comes on in seconds", "A storm's gusts are seen",
## "The hurricane is seen coming", "Rain lands on what is under it", "Thunder far off lights the sky";
## weather-daynight "Day cycle", "Night darkness"), with exactly 1 player, offline: no change of weather
## changes the light of the screen in one frame, and it always ends where the sky says; a gust is one front
## that everything answers; the hurricane has its own dread and its own rain; the night comes down slowly to
## the same dark as before. Drawing only: the sky never knows what the screen has got to.

const TINT_SCENE: PackedScene = preload("res://scenes/world/day_night_tint.tscn")
const T := DataEnums.Terrain
const S := StormRamp.Stage
const STEP_S: float = 1.0 / 30.0
const NOON_S: float = 200.0
## The most the light of the screen may change in a 30th of a second.
const MOST_A_STEP: float = 0.05
const VIEW := Rect2(100.0, 40.0, 640.0, 360.0)
const EPSILON: float = 0.0001

var sky: WorldSky
var tint: DayNightTint
var vfx: WeatherVfx
var overlay: StormOverlay


func before_each() -> void:
	WeatherManager.stop()
	sky = WeatherManager.sky
	sky.weather.rolls_enabled = false
	sky.start_at(NOON_S)
	HurtCues.reduce_flashes = false
	tint = TINT_SCENE.instantiate() as DayNightTint
	add_child_autofree(tint)
	tint.set_process(false)
	vfx = tint.get_node(^"WeatherVfx") as WeatherVfx
	vfx.set_process(false)
	overlay = vfx.get_node(NodePath(StormOverlay.NODE_NAME)) as StormOverlay
	overlay.set_process(false)
	overlay.shelter_override = 0


func after_each() -> void:
	HurtCues.reduce_flashes = false
	sky.weather.rolls_enabled = true
	sky.set_norte(0)
	sky.start_at(0.0)
	WeatherManager.stop()


# One frame of the screen, with the sky where it is.
func _frame() -> void:
	vfx.follow()
	tint.step(STEP_S)
	overlay.step(STEP_S)


# The largest change of light in one frame over `seconds` of the screen.
func _largest_step(seconds: float) -> float:
	var largest: float = 0.0
	var before: float = tint.color.get_luminance()
	for index: int in roundi(seconds / STEP_S):
		_frame()
		largest = maxf(largest, absf(tint.color.get_luminance() - before))
		before = tint.color.get_luminance()
	return largest


# --- the light of the screen ---------------------------------------------------------------------

func test_solo_no_weather_changes_the_light_in_one_frame_and_it_ends_where_the_sky_is() -> void:
	_frame()
	assert_eq(tint.color, sky.tint(), "calm: the sky's own tint")
	for id: StringName in [&"squall", &"calm", &"huracan", &"calm", &"brisa", &"calm"]:
		var was: Color = sky.tint()
		sky.weather.start_weather(id)
		var goal: Color = sky.tint()
		assert_eq(goal, sky.phase_tint() * sky.weather.current.canvas_tint, "the sky is in %s at once, for every rule" % id)
		assert_lt(_largest_step(10.0), MOST_A_STEP, "%s comes over the screen, it does not switch on" % id)
		assert_eq(tint.color, goal, "and ends on its own tint exactly")
		if id == &"huracan":
			assert_gt(was.get_luminance() - goal.get_luminance(), 0.3, "as dark as it ever was")


func test_solo_the_nortes_grey_closes_over_and_is_there_at_once_behind_a_fade() -> void:
	_frame()
	sky.set_norte(2)
	assert_lt(_largest_step(8.0), MOST_A_STEP, "the clouds close over, they do not pop in")
	assert_eq(tint.color, sky.tint())
	sky.set_norte(0)
	_frame()
	assert_ne(tint.color, sky.tint(), "on its way back")
	sky.set_norte(2)
	tint.snap()
	assert_eq(tint.shown_tint(), sky.phase_tint(true) * sky.weather_tint(), "an island reached under a norte is grey as the fade clears")
	assert_lt(tint.shown_tint().get_luminance(), sky.phase_tint(true).get_luminance())


func test_solo_what_is_drawn_to_match_the_screen_reads_the_screen() -> void:
	_frame()
	sky.weather.start_weather(&"huracan")
	_frame()
	assert_eq(DayNightTint.drawn(sky), tint.shown_tint(), "a fire's pool follows the screen's light")
	assert_ne(DayNightTint.drawn(sky), sky.tint())
	var other: WorldSky = WorldSky.from_catalog(GameState.content)
	assert_eq(DayNightTint.drawn(other), other.tint(), "a sky no tint shows: its own")


func test_solo_dusk_slides_and_night_comes_down_slowly_to_the_same_dark() -> void:
	var light: LightTuning = LightTuning.standard()
	var share: float = -1.0
	var before: float = -1.0
	var seconds: float = DayClock.DUSK_START_S
	while seconds < DayClock.NIGHT_START_S + 60.0:
		sky.clock.set_time(seconds, 1)
		var now: float = NightFall.share(sky.clock, light)
		assert_true(now >= share, "the night only comes down (%.1f s)" % seconds)
		assert_true(now - maxf(share, 0.0) < 0.03, "a little at a time (%.1f s)" % seconds)
		share = now
		var lit: float = sky.phase_tint().get_luminance()
		if before >= 0.0:
			assert_true(lit <= before + EPSILON and before - lit < MOST_A_STEP, "the light goes a little at a time (%.1f s)" % seconds)
		before = lit
		seconds += 0.5
	assert_eq(share, 1.0, "all of the dark")
	assert_eq(NightFall.sight_tiles(sky.clock, light, light.night_sight_tiles, 16.0), light.night_sight_tiles, "and the circle the night leaves")
	assert_eq(sky.phase_tint(), sky.tuning.phase_tints[DataEnums.DayPhase.NIGHT], "in the night's own colour")
	sky.clock.set_time(DayClock.DUSK_START_S - 10.0, 1)
	assert_eq(NightFall.share(sky.clock, light), 0.0, "none of it by day")
	sky.clock.set_time(light.open_s, 2)
	assert_eq(NightFall.share(sky.clock, light), 0.0, "and gone in the morning")


# --- the wind ------------------------------------------------------------------------------------

func test_solo_a_gust_is_one_front_that_crosses_from_the_east() -> void:
	for storm: StormRampTuning in [StormRampTuning.for_weather(&"squall"), StormRampTuning.for_weather(&"huracan")]:
		var a_day: float = DayClock.DAY_S / storm.gust_period_s
		assert_almost_eq(a_day, roundf(a_day), 0.001, "%s: whole gusts in a day, so the day's end cuts none" % storm.weather_id)
		var east_s: float = _front_at(640.0, storm)
		var west_s: float = _front_at(0.0, storm)
		assert_almost_eq(west_s - east_s, 640.0 / storm.gust_px_s, 0.1, "%s: it is in the east first" % storm.weather_id)
		var strongest: float = 0.0
		for tenth: int in roundi(storm.gust_period_s * 10.0):
			var share: float = WindGust.share(tenth * 0.1, 320.0, storm.gust_period_s, storm.gust_px_s)
			assert_eq(share, WindGust.share(tenth * 0.1, 320.0, storm.gust_period_s, storm.gust_px_s), "the same on every peer")
			strongest = maxf(strongest, share)
		assert_between(strongest, WindGust.WEAKEST, 1.0)


# Seconds of the day clock, from the second gust on, at which the gust is felt at `x_px`.
func _front_at(x_px: float, storm: StormRampTuning) -> float:
	var start: float = storm.gust_period_s * 3.0 - 640.0 / storm.gust_px_s
	for step: int in 2000:
		var now: float = start + step * 0.01
		if WindGust.age_s(now, x_px, storm.gust_period_s, storm.gust_px_s) < 0.02:
			return now
	return -1.0


func test_solo_a_gusts_edge_leans_and_stays_in_the_view() -> void:
	var storm: StormRampTuning = StormRampTuning.for_weather(&"squall")
	var seen: int = 0
	var edges: Dictionary[float, bool] = {}
	for second: int in 40:
		for row: Rect2 in WindGust.rows(second * 0.2, VIEW, storm.gust_period_s, storm.gust_px_s):
			assert_true(VIEW.encloses(row), "inside the view")
			seen += 1
			if row.position.x > VIEW.position.x:
				edges[row.position.x] = true
	assert_gt(seen, 0, "a gust crosses the view")
	assert_gt(edges.size(), 20, "and its edge is no straight line")


func test_solo_the_palms_bend_with_the_gust_and_most_in_the_hurricane() -> void:
	var art: ArtTuning = ArtTuning.standard()
	var most: Dictionary[StringName, float] = {}
	var least: Dictionary[StringName, float] = {}
	for id: StringName in [&"squall", &"huracan"]:
		sky.weather.start_weather(id)
		sky.weather.current_left_s -= 20.0
		var storm: StormRampTuning = StormRampTuning.for_weather(id)
		most[id] = 0.0
		least[id] = 9.0
		for tenth: int in roundi(storm.gust_period_s * 10.0):
			var lean: float = -PalmWind.skew(sky.weather, Vector2i(9, 9), 300.0 + tenth * 0.1, art)
			most[id] = maxf(most[id], lean)
			least[id] = minf(least[id], lean)
			var wind: float = PalmWind.blow(sky.weather, 152.0, 300.0 + tenth * 0.1, art)
			assert_lt(wind, 0.0, "%s blows west on anything that bends" % id)
		assert_gt(least[id], 0.0, "%s: never upright" % id)
		assert_gt(most[id], least[id] * 1.3, "%s: harder as a gust goes by" % id)
		assert_lt(most[id], 0.42, "%s: and never lying down" % id)
		assert_eq(PalmWind.skew(sky.weather, Vector2i(9, 9), 301.0, art, true), PalmWind.skew(sky.weather, Vector2i(9, 9), 304.0, art, true), "%s: still with reduced flashes" % id)
	assert_gt(most[&"huracan"], most[&"squall"], "the hurricane is the worst of them")


func test_solo_the_trade_wind_dies_before_a_storm_turns_the_palms() -> void:
	var art: ArtTuning = ArtTuning.standard()
	sky.weather.start_weather(&"brisa")
	sky.weather.current_left_s -= 10.0
	assert_gt(PalmWind.blow(sky.weather, 0.0, 10.0, art), 0.9, "east in the brisa")
	sky.weather.warn_weather(&"squall")
	var before: float = PalmWind.blow(sky.weather, 0.0, 10.0, art, true)
	while sky.weather.pending != null and sky.weather.pending_in_s > 0.1:
		sky.weather.pending_in_s -= 0.1
		var now: float = PalmWind.blow(sky.weather, 0.0, 10.0, art, true)
		assert_true(absf(now - before) < 0.15, "it turns, it does not flip (%.1f s before)" % sky.weather.pending_in_s)
		before = now
	assert_lt(before, 0.0, "west as the squall comes in")


func test_solo_a_shaken_palm_shakes_and_is_still_again() -> void:
	assert_eq(PalmWind.rattle(-1.0), 0.0)
	assert_eq(PalmWind.rattle(INF), 0.0, "a palm that shook nothing off")
	assert_gt(PalmWind.rattle(0.0), 0.0)
	assert_lt(PalmWind.rattle(PalmWind.RATTLE_STEP_S * 1.5), 0.0, "to and fro")
	assert_eq(PalmWind.rattle(1.0), 0.0, "over within half a second")


# --- the storms on screen ------------------------------------------------------------------------

func test_solo_the_hurricane_has_its_dread_its_arrival_and_its_own_rain() -> void:
	var storm: StormRampTuning = StormRampTuning.for_weather(&"huracan")
	assert_ne(storm, StormRampTuning.standard(), "not the squall's numbers")
	sky.weather.warn_weather(&"huracan")
	_frame()
	assert_eq(overlay.stage(), S.WARNING)
	assert_eq(overlay.streak_count(), 0, "dead still")
	assert_eq(overlay.rain_alpha(), 0.0, "and dry")
	assert_eq(overlay.litter_count(), 0)
	var art: ArtTuning = ArtTuning.standard()
	assert_eq(PalmWind.blow(sky.weather, 0.0, NOON_S, art), 0.0, "not a palm moves")
	var veils: Dictionary[float, bool] = {}
	var last: float = 0.0
	while sky.weather.pending_in_s > storm.arrive_s:
		_frame()
		assert_true(overlay.veil_alpha() >= last - EPSILON, "the green only deepens")
		last = overlay.veil_alpha()
		veils[snappedf(last, 0.001)] = true
		sky.weather.pending_in_s -= 1.0
	assert_eq(veils.size(), storm.warning_steps, "in whole steps")
	sky.weather.pending_in_s = 2.0
	_frame()
	assert_eq(overlay.stage(), S.ARRIVAL)
	assert_gt(overlay.streak_count(), 0, "then the wind")
	assert_gt(overlay.rain_alpha(), 0.0, "and the first rain")
	assert_lt(PalmWind.blow(sky.weather, 0.0, NOON_S, art), 0.0)
	sky.weather.start_weather(&"huracan")
	_frame()
	assert_eq(overlay.stage(), S.BLOW)
	var gale := vfx.shown as RainOverlay
	assert_not_null(gale)
	if gale == null:
		return
	sky.weather.start_weather(&"calm")
	vfx.follow()
	sky.weather.start_weather(&"squall")
	vfx.follow()
	var rain := vfx.shown as RainOverlay
	assert_gt(_flatness(gale), _flatness(rain), "its rain flies flatter than the squall's")
	assert_gt(overlay.streak_count(), 0)


# How many pixels to the side the steepest of `rain`'s planes goes for one down.
func _flatness(rain: RainOverlay) -> float:
	var least: float = 99.0
	for plane: RainPlane in rain.planes:
		least = minf(least, float(plane.slant.x) / plane.slant.y)
	return least


func test_solo_reduced_flashes_leave_the_sky_and_the_rain_and_take_what_streaks_and_blinks() -> void:
	HurtCues.reduce_flashes = true
	sky.weather.start_weather(&"squall")
	_frame()
	assert_eq(overlay.strength(), 1.0)
	assert_eq(overlay.streak_count(), 0, "no streak")
	assert_eq(overlay.litter_count(), 0, "nothing flies")
	assert_false(overlay.flicker.strike(), "the sky never flickers")
	assert_eq(overlay.flicker.light(), 0.0)
	assert_not_null(vfx.shown, "the rain falls")
	assert_lt(_largest_step(6.0), MOST_A_STEP)
	assert_eq(tint.color, sky.tint(), "and it is as dark")


func test_solo_thunder_lights_a_storms_sky_at_most_twice_a_second() -> void:
	watch_signals(overlay)
	AudioManager.sfx_played.emit(&"thunder")
	assert_signal_not_emitted(overlay, "sky_flickered", "not from a clear sky")
	sky.weather.start_weather(&"squall")
	_frame()
	AudioManager.sfx_played.emit(&"thunder")
	assert_signal_emit_count(overlay, "sky_flickered", 1)
	assert_gt(overlay.flicker.light(), 0.0, "the sky lights")
	AudioManager.sfx_played.emit(&"thunder")
	assert_signal_emit_count(overlay, "sky_flickered", 1, "one at a time")
	var pulses: int = 0
	var lit: bool = false
	for index: int in 30:
		var now: bool = overlay.flicker.light() > 0.0
		pulses += 1 if now and not lit else 0
		lit = now
		overlay.flicker.step(STEP_S)
	assert_eq(pulses, 2, "two pulses and no more")
	assert_eq(overlay.flicker.light(), 0.0)


func test_solo_a_gust_over_the_viewer_is_told_once() -> void:
	watch_signals(overlay)
	sky.weather.start_weather(&"squall")
	var storm: StormRampTuning = StormRampTuning.for_weather(&"squall")
	for tenth: int in roundi(storm.gust_period_s * 2.0 * 10.0):
		sky.clock.set_time(NOON_S + tenth * 0.1, 1)
		_frame()
	assert_between(get_signal_emit_count(overlay, "gust_rose"), 1, 3, "two gusts in two periods, each told once")


# --- the rain and what flies ---------------------------------------------------------------------

func test_solo_the_rain_falls_fast_in_planes_that_run_down_their_own_streaks() -> void:
	for id: StringName in [&"squall", &"huracan"]:
		sky.weather.start_weather(id)
		vfx.follow()
		var rain := vfx.shown as RainOverlay
		assert_gte(rain.planes.size(), 4, "%s: more than one plane" % id)
		var slowest: float = 9999.0
		var fastest: float = 0.0
		for plane: RainPlane in rain.planes:
			slowest = minf(slowest, plane.speed_px_s)
			fastest = maxf(fastest, plane.speed_px_s)
			var slid: Vector2i = plane.slid(3.0)
			assert_almost_eq(float(-slid.x) / float(slid.y), float(plane.slant.x) / float(plane.slant.y), 0.01, "%s: along its slant" % id)
			assert_eq(slid, plane.slid(3.0))
		assert_gt(slowest, 200.0, "%s: rain falls, it does not drift" % id)
		assert_gt(fastest, slowest * 1.2, "%s: the near rain passes the far" % id)


func test_solo_a_drop_lands_on_what_is_under_it() -> void:
	var grid := GridTerrain.new()
	grid.default_terrain = T.DEEP
	grid.fill_rect(Rect2i(0, 0, 4, 4), T.BEACH)
	grid.set_shaded(Rect2i(1, 1, 1, 1))
	assert_eq(RainOverlay.lands_on(grid, Vector2i(0, 0)), RainOverlay.Lands.GROUND)
	assert_eq(RainOverlay.lands_on(grid, Vector2i(9, 9)), RainOverlay.Lands.WATER)
	assert_eq(RainOverlay.lands_on(grid, Vector2i(1, 1)), RainOverlay.Lands.ROOF if grid.is_roofed(Vector2i(1, 1)) else RainOverlay.Lands.GROUND)
	assert_eq(RainOverlay.lands_on(null, Vector2i(9, 9)), RainOverlay.Lands.GROUND, "a view with nobody in it")


func test_solo_the_wind_tears_leaves_off_the_land_and_none_off_the_sea() -> void:
	var storm: StormRampTuning = StormRampTuning.for_weather(&"huracan")
	var sea := GridTerrain.new()
	sea.default_terrain = T.DEEP
	var bush := GridTerrain.new()
	bush.default_terrain = T.SCRUB
	assert_eq(_pieces(sea, storm), 0, "nothing flies off the open sea")
	assert_gt(_pieces(bush, storm), 50, "leaves and fronds fly off the bush")


# How many pieces are in the air, added up over 20 seconds, off `ground`.
func _pieces(ground: TerrainQuery, storm: StormRampTuning) -> int:
	var litter := WindLitter.new()
	var found: int = 0
	for tenth: int in 200:
		for index: int in storm.litter_max:
			var piece: Array = litter.piece_at(index, VIEW, tenth * 0.1, NOON_S + tenth * 0.1, storm, ground, Vector2.ZERO)
			if not piece.is_empty():
				found += 1
				assert_eq((piece[0] as Vector2).round(), piece[0], "whole pixels")
	return found


func test_nothing_here_rolls_a_die() -> void:
	for path: String in ["art/wind_gust.gd", "art/rain_plane.gd", "art/wind_streaks.gd", "art/wind_litter.gd", "art/cloud_veil.gd", "art/sky_flicker.gd", "art/bolt_art.gd", "art/scorch_marks.gd", "light/night_fall.gd"]:
		var source: String = (load("res://scripts/" + path) as GDScript).source_code
		for roll: String in ["randi", "randf", "RandomNumberGenerator", "randomize", "rand_range"]:
			assert_false(source.contains(roll), "%s uses no %s" % [path, roll])
