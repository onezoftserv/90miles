extends GutTest
## island-stop and island-pressure's sea heat cap, 1 player, offline: the toldo replaces the cap
## (island-pressure D6: "capped until the toldo ships", its `SurvivalRules.sea_heat_capped` being the
## one switch; island-stop design.md D7). The shipped tuning turns the cap off everywhere at sea.
## Through a real 1-player crossing launched from the shell at 11:00 in calm weather (the rider's own
## context says at sea, from the session's departures):
## - a bare raft's rider is sunstruck again;
## - a toldo's rider is in shade, so heat falls and they are never sunstruck;
## - one who boards sunstruck under a toldo clears it within 55 s.
## With the switch turned back on by hand, shade at sea still falls past the cap.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const HOUR_S: float = 30.0
const STEP_S: float = 0.1
const TOLDO: StringName = &"raft_toldo"
var settings_path: String = UserTmp.path("test_toldo_heat_settings.cfg")

var shell: GameShell
var session: CoopSession
var body: PlayerBody


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


# Midday, in direct sun, at sea.
func _sun_at_sea() -> MeterContext:
	var context := MeterContext.new()
	context.phase = DataEnums.DayPhase.DAY
	context.midday = true
	context.at_sea = true
	return context


# A solo run whose sandbar raft, with `fitted` on it, launches at `hour` (6 is dawn) with the rider at
# `heat`; the island's boats are taken away so a day launch starts.
func _launch(hour: float, heat: float, fitted: Array) -> Crossing:
	NetManager.start_solo()
	WeatherManager.stop()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	WeatherManager.sky.weather.rolls_enabled = false
	await wait_physics_frames(3)
	WeatherManager.stop()
	WeatherManager.sky.start_at((hour - 6.0) * HOUR_S)
	for boat: Creature in LaunchSight.boats_of(session):
		boat.get_parent().remove_child(boat)
		boat.queue_free()
	var site := session.get_node("RaftSite") as BuildSite
	for id: StringName in site.recipe.inputs:
		site.deposited[id] = site.recipe.inputs[id]
	site.work(1.0)
	var raft := session.get_node("Raft") as Raft
	raft.fittings.assign(fitted)
	body.global_position = raft.global_position
	body.meters.heat = heat
	if heat >= body.meters.tuning.sunstroke_at:
		body.meters.tick(0.0, MeterContext.new())
	raft.interactable.interacted.emit(body)
	assert_true(session.has_left(CoopSession.HOST_ID), "the raft launched")
	await wait_physics_frames(2)
	return shell.crossings[0] as Crossing


# The rider's meters for `seconds` aboard, as the host's physics frame ticks them; returns the peak
# heat and whether sunstroke came.
func _ride(seconds: float) -> Array:
	var peak: float = body.meters.heat
	var struck: bool = false
	for i: int in roundi(seconds / STEP_S):
		body._tick_meters(STEP_S)
		peak = maxf(peak, body.meters.heat)
		struck = struck or (body.meters.sunstroke and i > 0)
	return [peak, struck]


func test_the_shipped_tuning_turns_the_sea_cap_off() -> void:
	var tuning := load("res://resources/survival_tuning.tres") as SurvivalTuning
	assert_lt(tuning.sea_heat_cap, 0.0, "a negative cap is the switch off")
	assert_false(SurvivalRules.sea_heat_capped(_sun_at_sea(), tuning), "no cap at sea, for every vessel")


func test_a_bare_raft_at_midday_brings_sunstroke_again() -> void:
	var crossing := await _launch(11.0, 40.0, [])
	assert_eq(crossing.fittings, [] as Array[StringName])
	var context := body._meter_context()
	assert_true(context.at_sea and context.midday and context.in_direct_sun(), "at sea, in the midday sun on the deck")
	var seen := _ride(45.0)
	assert_true(seen[1], "sunstruck: the cap no longer holds heat at 59")
	assert_almost_eq(body.meters.heat, 100.0, 0.001, "40 + 1.5/s for 40 s, then held at 100 by the sun")


func test_under_the_toldo_heat_falls_and_never_sunstrikes() -> void:
	var crossing := await _launch(11.0, 40.0, [TOLDO])
	assert_true(crossing.deck_shaded())
	var context := body._meter_context()
	assert_true(context.at_sea and context.shaded, "at sea, in the toldo's shade")
	var start: float = body.meters.heat
	var seen := _ride(60.0)
	assert_false(seen[1], "never sunstruck")
	assert_almost_eq(seen[0], start, 0.001, "it never rose")
	assert_lte(start, 40.0)
	assert_almost_eq(body.meters.heat, 0.0, 0.001, "40 falls at 0.75/s to 0")


func test_boarding_sunstruck_under_the_toldo() -> void:
	await _launch(12.0, 100.0, [TOLDO])
	assert_true(body.meters.sunstroke, "sunstruck as they board")
	var start: float = body.meters.heat
	_ride(55.0)
	assert_almost_eq(body.meters.heat, start - 0.75 * 55.0, 0.001, "falling 0.75/s for 55 s, from about 100")
	assert_lt(body.meters.heat, 60.0)
	assert_false(body.meters.sunstroke, "over, below 60")


func test_with_the_switch_back_on_shade_still_falls_past_the_cap() -> void:
	var capped := (load("res://resources/survival_tuning.tres") as SurvivalTuning).duplicate() as SurvivalTuning
	capped.sea_heat_cap = 59.0
	var sun := _sun_at_sea()
	assert_true(SurvivalRules.sea_heat_capped(sun, capped), "the one switch still works")
	assert_almost_eq(SurvivalRules.next_heat(59.0, sun, capped, 1.0), 59.0, 0.0001, "a bare deck held at the cap")
	var shade := _sun_at_sea()
	shade.shaded = true
	assert_almost_eq(SurvivalRules.next_heat(59.0, shade, capped, 1.0), 58.25, 0.0001, "the toldo's shade falls past it")
