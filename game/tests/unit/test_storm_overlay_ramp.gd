extends GutTest
## storm-overlay-ramp (art "The squall builds on screen"), with exactly 1 player's screen, offline:
## the overlay under the day-night tint is nothing in a clear sky, a thin veil at the forecast,
## grows in whole steps through the warning with a light rain near its end, hands over to the
## weather's own rain and tint while the squall falls, and steps back out after it on its own
## clock. Under cover everything thins, the squall's rain included. "Reducir destellos" draws no
## streak. It never changes the sky.

const TINT_SCENE: PackedScene = preload("res://scenes/world/day_night_tint.tscn")
const S := StormRamp.Stage

var tuning: StormRampTuning = StormRampTuning.standard()
var tint: DayNightTint
var vfx: WeatherVfx
var overlay: StormOverlay
var cycle: WeatherCycle


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	HurtCues.reduce_flashes = false
	cycle = WeatherManager.sky.weather
	tint = TINT_SCENE.instantiate() as DayNightTint
	add_child_autofree(tint)
	vfx = tint.get_node(^"WeatherVfx") as WeatherVfx
	overlay = vfx.get_node_or_null(NodePath(StormOverlay.NODE_NAME)) as StormOverlay
	if overlay != null:
		overlay.set_process(false)
		overlay.shelter_override = 0


func after_each() -> void:
	HurtCues.reduce_flashes = false
	cycle.apply_forecast(false)
	cycle.forecast = false
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()


func _state() -> Dictionary:
	return WeatherManager.sky.to_state()


func test_the_numbers_are_data() -> void:
	assert_not_null(tuning, "storm_ramp.tres loads")
	assert_true(cycle.knows(tuning.weather_id))
	assert_lt(tuning.forecast_strength, tuning.warning_from, "the forecast is the faintest")
	assert_lt(tuning.warning_from, tuning.warning_to)
	assert_lte(tuning.warning_to, 1.0)
	assert_gte(tuning.warning_steps, 3, "the warning has steps to see")
	assert_between(tuning.shelter_factor, 0.05, 0.6, "cover thins it, and still shows it")


func test_the_stage_is_read_from_the_sky_every_peer_has() -> void:
	assert_eq(StormRamp.stage_of(cycle, tuning.weather_id), S.CLEAR)
	cycle.apply_forecast(true)
	assert_eq(StormRamp.stage_of(cycle, tuning.weather_id), S.FORECAST, "the synced forecast flag")
	cycle.warn_weather(tuning.weather_id)
	assert_eq(StormRamp.stage_of(cycle, tuning.weather_id), S.WARNING, "the warned weather")
	cycle.start_weather(tuning.weather_id)
	assert_eq(StormRamp.stage_of(cycle, tuning.weather_id), S.BLOW)
	cycle.start_weather(&"calm")
	assert_eq(StormRamp.stage_of(cycle, tuning.weather_id), S.CLEAR)
	assert_eq(StormRamp.stage_of(null, tuning.weather_id), S.CLEAR)


func test_the_strength_only_moves_in_whole_steps() -> void:
	assert_eq(StormRamp.strength(S.CLEAR, 0.0, tuning), 0.0)
	assert_eq(StormRamp.strength(S.FORECAST, 0.7, tuning), tuning.forecast_strength)
	assert_eq(StormRamp.strength(S.BLOW, 0.3, tuning), 1.0)
	var seen: Array[float] = []
	var last: float = -1.0
	for i: int in 101:
		var now: float = StormRamp.strength(S.WARNING, i / 100.0, tuning)
		assert_gte(now, last, "it never falls back during the warning")
		if now != last:
			seen.append(now)
			last = now
	assert_eq(seen.size(), tuning.warning_steps, "exactly the tuning's steps")
	assert_almost_eq(seen[0], tuning.warning_from, 0.0001)
	assert_almost_eq(seen[-1], tuning.warning_to, 0.0001)
	var falls: Array[float] = []
	last = 2.0
	for i: int in 101:
		var now: float = StormRamp.strength(S.PASSING, i / 100.0, tuning)
		assert_lte(now, last, "it never comes back while passing")
		if now != last:
			falls.append(now)
			last = now
	assert_almost_eq(falls[0], tuning.passing_from, 0.0001)
	assert_eq(falls[-1], 0.0, "and ends at nothing")
	assert_eq(falls.size(), tuning.passing_steps + 1)


func test_solo_the_squall_builds_blows_and_steps_back_out() -> void:
	assert_not_null(overlay, "the tint's WeatherVfx holds a StormOverlay")
	var before: Dictionary = _state()
	var sky_tint: Color = WeatherManager.sky.tint()
	overlay.step(0.1)
	assert_eq(overlay.stage(), S.CLEAR)
	assert_eq(overlay.strength(), 0.0, "a clear sky draws nothing")
	assert_eq(overlay.veil_alpha(), 0.0)
	assert_eq(overlay.streak_count(), 0)
	cycle.apply_forecast(true)
	overlay.step(0.1)
	assert_eq(overlay.stage(), S.FORECAST)
	var forecast_veil: float = overlay.veil_alpha()
	assert_gt(forecast_veil, 0.0, "the forecast is a thin veil")
	assert_gt(overlay.streak_count(), 0, "and a few streaks of wind")
	assert_eq(overlay.rain_alpha(), 0.0, "no rain yet")
	cycle.warn_weather(tuning.weather_id)
	overlay.step(0.1)
	assert_eq(overlay.stage(), S.WARNING)
	var early: float = overlay.veil_alpha()
	assert_gt(early, forecast_veil, "the warning is darker than the forecast")
	assert_eq(overlay.rain_alpha(), 0.0, "still dry at its start")
	cycle.pending_in_s = cycle.pending.warning_lead_s * 0.02
	overlay.step(0.1)
	assert_gt(overlay.veil_alpha(), early, "darker as it nears")
	assert_gt(overlay.rain_alpha(), 0.0, "and the first rain falls before the blow")
	assert_almost_eq(overlay.strength(), tuning.warning_to, 0.0001)
	var late_streaks: int = overlay.streak_count()
	cycle.start_weather(tuning.weather_id)
	vfx.follow()
	overlay.step(0.1)
	assert_eq(overlay.stage(), S.BLOW)
	assert_eq(overlay.strength(), 1.0)
	assert_eq(overlay.veil_alpha(), 0.0, "the weather's own tint is on now")
	assert_not_null(vfx.shown, "RainOverlay falls as before")
	assert_gt(overlay.rain_alpha(), 0.0, "the light rain stays under it while it comes on")
	cycle.current_left_s -= RainOverlay.ENTER_S
	overlay.step(0.1)
	assert_eq(overlay.rain_alpha(), 0.0, "then its own rain is all there is")
	assert_gte(overlay.streak_count(), late_streaks, "the wind is at its most")
	cycle.start_weather(&"calm")
	vfx.follow()
	overlay.step(0.1)
	assert_eq(overlay.stage(), S.PASSING, "it saw the blow end")
	assert_almost_eq(overlay.strength(), tuning.passing_from, 0.0001)
	assert_gt(overlay.veil_alpha(), 0.0, "the grey lingers")
	assert_gt(overlay.rain_alpha(), 0.0, "with the last rain")
	overlay.step(tuning.passing_s * 0.5)
	assert_lt(overlay.strength(), tuning.passing_from, "thinner")
	assert_gt(overlay.strength(), 0.0)
	overlay.step(tuning.passing_s)
	assert_eq(overlay.stage(), S.CLEAR, "and gone")
	assert_eq(overlay.strength(), 0.0)
	var after: Dictionary = _state()
	assert_eq(after["weather"], before["weather"], "the overlay never wrote the sky")
	assert_eq(WeatherManager.sky.tint(), sky_tint, "nor its tint")


func test_an_overlay_that_never_saw_the_blow_does_not_pass() -> void:
	overlay.step(0.1)
	assert_eq(overlay.stage(), S.CLEAR, "calm after a calm: nothing")
	cycle.warn_weather(tuning.weather_id)
	overlay.step(0.1)
	cycle.apply(&"calm", 0.0, &"", -1.0)
	overlay.step(0.1)
	assert_eq(overlay.stage(), S.CLEAR, "a warning that came to nothing leaves no passing rain")


func test_under_cover_the_overlay_and_the_rain_thin() -> void:
	cycle.start_weather(tuning.weather_id)
	vfx.follow()
	overlay.step(0.1)
	var rain := vfx.shown as CanvasItem
	assert_not_null(rain)
	assert_eq(overlay.thinning(), 1.0, "in the open: all of it")
	assert_almost_eq(rain.modulate.a, 1.0, 0.0001)
	var open_streaks: int = overlay.streak_count()
	overlay.shelter_override = 1
	overlay.step(tuning.shelter_ease_s * 0.5)
	assert_between(overlay.thinning(), tuning.shelter_factor + 0.01, 0.99, "it eases in")
	overlay.step(tuning.shelter_ease_s * 4.0)
	assert_almost_eq(overlay.thinning(), tuning.shelter_factor, 0.0001, "under cover: the tuning's share")
	assert_almost_eq(rain.modulate.a, tuning.shelter_factor, 0.0001, "the squall's rain thins too")
	assert_lt(overlay.streak_count(), open_streaks, "fewer streaks")
	overlay.shelter_override = 0
	overlay.step(tuning.shelter_ease_s * 4.0)
	assert_almost_eq(rain.modulate.a, 1.0, 0.0001, "back in the open it is whole again")
	# The warning's veil thins the same way.
	cycle.start_weather(&"calm")
	overlay.step(tuning.passing_s * 2.0)
	overlay.step(0.1)
	cycle.warn_weather(tuning.weather_id)
	overlay.step(0.1)
	var open_veil: float = overlay.veil_alpha()
	overlay.shelter_override = 1
	overlay.step(tuning.shelter_ease_s * 4.0)
	assert_almost_eq(overlay.veil_alpha(), open_veil * tuning.shelter_factor, 0.0001)


func test_reducir_destellos_draws_no_streak_and_does_not_ease() -> void:
	cycle.start_weather(tuning.weather_id)
	vfx.follow()
	overlay.step(0.1)
	assert_gt(overlay.streak_count(), 0)
	HurtCues.reduce_flashes = true
	assert_eq(overlay.streak_count(), 0, "no streak moves across the screen")
	overlay.shelter_override = 1
	overlay.step(0.01)
	assert_almost_eq(overlay.thinning(), tuning.shelter_factor, 0.0001, "the thinning is at once, with no ease")
	assert_eq(overlay.strength(), 1.0, "the steps are unchanged")


func test_the_shelter_is_the_viewed_players_shaded_cell() -> void:
	overlay.shelter_override = -1
	assert_false(overlay.sheltered(), "no camera, no shelter")
	var body := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as PlayerBody
	add_child_autofree(body)
	body.player_input.enabled = false
	var grid := GridTerrain.new()
	grid.fill_rect(Rect2i(0, 0, 4, 4), DataEnums.Terrain.BEACH)
	body.terrain = grid
	body.position = IslandLayout.cell_center(Vector2i(1, 1))
	# A frame first: run straight after test_status_net (as CI's GUT shards order them), the
	# camera's make_current() did not take until the test had yielded once (2026-12-14).
	await get_tree().process_frame
	body.camera.make_current()
	assert_true(body.camera.is_current(), "the body's camera is the view")
	assert_false(overlay.sheltered(), "open sand")
	grid.shaded[Vector2i(1, 1)] = true
	assert_true(overlay.sheltered(), "the same cell under a roof, a canopy or the toldo")
	assert_almost_eq(overlay.thin_goal(), tuning.shelter_factor, 0.0001)
