extends GutTest
## palmas-al-viento (specs/art-pass "Palms lean in the trade wind", specs/audio "The trade wind blows
## on the island"; design.md D1-D8): the lean's pure rules in PalmWind, a palm look's three sprites
## and nest point, a perched gull on a leaning crown, and the breeze level. One player, offline,
## wherever a session is needed. test_palmas_al_viento_solo.gd plays it through the shell.

const PALM_SCENE: PackedScene = preload("res://scenes/levels/palm.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CALM: WeatherData = preload("res://resources/weather/calm.tres")
const SQUALL: WeatherData = preload("res://resources/weather/squall.tres")
const BRISA: WeatherData = preload("res://resources/weather/brisa.tres")
## The seagull brain's perched state (as test_creature_art.gd reads it).
const PERCH: int = 0
const EPSILON: float = 0.0001

var settings_path: String = UserTmp.path("test_palmas_al_viento_settings.cfg")
var tuning: ArtTuning
var reduce_flashes_was: bool = false


func before_each() -> void:
	tuning = ArtTuning.standard()
	reduce_flashes_was = HurtCues.reduce_flashes
	HurtCues.reduce_flashes = false


func after_each() -> void:
	HurtCues.reduce_flashes = reduce_flashes_was
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


# A cycle over the shipped weathers and `extra`, never rolling.
func _cycle(extra: Array[WeatherData] = []) -> WeatherCycle:
	var states: Array[WeatherData] = [CALM, SQUALL, BRISA]
	states.append_array(extra)
	var cycle := WeatherCycle.new(states, RandomNumberGenerator.new())
	cycle.rolls_enabled = false
	return cycle


# A wind of the test's own, warned `lead_s` ahead, that leans the palms.
func _warned_wind(lead_s: float) -> WeatherData:
	var wind := WeatherData.new()
	wind.id = &"viento_de_prueba"
	wind.tell = WeatherData.Tell.PALMS_LEAN
	wind.warning_lead_s = lead_s
	wind.duration_s = 60.0
	wind.is_clear = true
	return wind


# --- the rules ----------------------------------------------------------------------------------

func test_the_shipped_brisa_tells_the_palms_to_lean_east_and_nothing_else_does() -> void:
	assert_eq(BRISA.tell, WeatherData.Tell.PALMS_LEAN, "D1: the brisa's tell")
	assert_eq(PalmWind.side(BRISA), 1.0, "D2: east, the way it drifts an unsteered raft")
	assert_ne(CALM.tell, WeatherData.Tell.PALMS_LEAN)
	assert_ne(SQUALL.tell, WeatherData.Tell.PALMS_LEAN)


func test_the_lean_eases_in_from_the_brisas_start_and_out_over_its_last_seconds() -> void:
	var cycle := _cycle()
	var ease_s: float = tuning.palm_lean_ease_s
	assert_eq(PalmWind.share(cycle, ease_s), 0.0, "calm: no lean")
	cycle.start_weather(&"brisa")
	assert_almost_eq(PalmWind.share(cycle, ease_s), 0.0, EPSILON, "the wind just risen")
	cycle.advance(ease_s / 2.0)
	assert_almost_eq(PalmWind.share(cycle, ease_s), 0.5, EPSILON, "half way in")
	cycle.advance(ease_s)
	assert_almost_eq(PalmWind.share(cycle, ease_s), 1.0, EPSILON, "all the way in")
	cycle.advance(BRISA.duration_s - ease_s * 2.0)
	assert_almost_eq(PalmWind.share(cycle, ease_s), 0.5, EPSILON, "half way out, %.1f s left" % cycle.current_left_s)
	cycle.advance(ease_s)
	assert_eq(cycle.current.id, &"calm", "calm follows")
	assert_eq(PalmWind.share(cycle, ease_s), 0.0, "upright again")


func test_a_warned_wind_that_leans_the_palms_eases_them_in_from_its_warning() -> void:
	var wind := _warned_wind(10.0)
	var cycle := _cycle([wind])
	var ease_s: float = tuning.palm_lean_ease_s
	cycle.warn_weather(wind.id)
	assert_eq(cycle.pending, wind, "warned")
	assert_eq(PalmWind.leaning(cycle), wind)
	assert_almost_eq(PalmWind.share(cycle, ease_s), 0.0, EPSILON, "just warned")
	cycle.advance(ease_s / 2.0)
	assert_almost_eq(PalmWind.share(cycle, ease_s), 0.5, EPSILON)
	cycle.advance(ease_s)
	assert_almost_eq(PalmWind.share(cycle, ease_s), 1.0, EPSILON)


func test_still_air_leans_no_palm() -> void:
	var cycle := _cycle()
	cycle.start_weather(&"calm")
	cycle.advance(5.0)
	assert_null(PalmWind.leaning(cycle), "calm leans nothing")
	for time_s: float in [0.0, 0.7, 1.3, 333.3]:
		assert_eq(PalmWind.skew(cycle, Vector2i(4, 7), time_s, tuning), 0.0, "calm at %.1f s" % time_s)
	assert_eq(PalmWind.share(null, 2.0), 0.0, "no sky, no lean")


## el-tiempo-se-ve-venir: a squall is not the trade wind (it tells no PALMS_LEAN), but it bends the palms
## the other way, west, as its rain falls, and harder than the brisa does.
func test_a_squall_bends_the_palms_west_and_tells_no_trade_wind() -> void:
	var cycle := _cycle()
	cycle.start_weather(&"squall")
	cycle.advance(5.0)
	assert_null(PalmWind.leaning(cycle), "it is no trade wind")
	assert_eq(PalmWind.share(cycle, tuning.palm_lean_ease_s), 0.0)
	for time_s: float in [0.0, 0.7, 1.3, 333.3]:
		assert_lt(PalmWind.skew(cycle, Vector2i(4, 7), time_s, tuning), -tuning.palm_lean_rad, "west at %.1f s" % time_s)


func test_the_side_follows_the_weathers_push_then_its_drift_then_east() -> void:
	var wind := WeatherData.new()
	assert_eq(PalmWind.side(wind), 1.0, "no push and no drift: east")
	wind.unsteered_drift = Vector2(-1.0, 0.0)
	assert_eq(PalmWind.side(wind), -1.0, "a westward drift")
	wind.wind_push = Vector2(0.5, 0.5)
	assert_eq(PalmWind.side(wind), 1.0, "the push wins over the drift")
	wind.wind_push = Vector2(-0.2, 1.0)
	assert_eq(PalmWind.side(wind), -1.0, "only the push's x counts")
	assert_eq(PalmWind.side(null), 1.0)


func test_a_west_wind_leans_the_crowns_west() -> void:
	var wind := _warned_wind(0.0)
	wind.wind_push = Vector2(-1.0, 0.0)
	var cycle := _cycle([wind])
	cycle.start_weather(wind.id)
	cycle.advance(tuning.palm_lean_ease_s + 1.0)
	assert_almost_eq(PalmWind.skew(cycle, Vector2i(2, 2), 0.0, tuning, true), -tuning.palm_lean_rad, EPSILON)


func test_in_the_brisa_a_palm_sways_around_its_lean_and_holds_it_with_reduced_flashes() -> void:
	var cycle := _cycle()
	cycle.start_weather(&"brisa")
	cycle.advance(tuning.palm_lean_ease_s + 1.0)
	var cell := Vector2i(12, 9)
	var low: float = INF
	var high: float = -INF
	for step: int in 48:
		var time_s: float = 100.0 + step * tuning.palm_sway_period_s / 48.0
		var skew: float = PalmWind.skew(cycle, cell, time_s, tuning)
		low = minf(low, skew)
		high = maxf(high, skew)
		assert_almost_eq(PalmWind.skew(cycle, cell, time_s, tuning, true), tuning.palm_lean_rad, EPSILON, "still: the lean at %.2f s" % time_s)
	assert_gte(low, tuning.palm_lean_rad - tuning.palm_sway_rad - EPSILON, "never further back than the sway")
	assert_lte(high, tuning.palm_lean_rad + tuning.palm_sway_rad + EPSILON, "never further over than the sway")
	assert_gt(high - low, tuning.palm_sway_rad * 1.8, "it sways both ways over a period")
	assert_gt(low, 0.0, "it always leans east")


func test_neighbouring_palms_sway_out_of_step() -> void:
	for cell: Vector2i in [Vector2i(3, 4), Vector2i(0, 0), Vector2i(-7, 12), Vector2i(40, 31)]:
		var phase: float = PalmWind.phase(cell)
		assert_true(phase >= 0.0 and phase < TAU, "a phase in [0, TAU)")
		for step: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, -1)]:
			var apart: float = absf(phase - PalmWind.phase(cell + step))
			apart = minf(apart, TAU - apart)
			assert_gt(apart, TAU / 6.0, "D5: %s and its neighbour %s at least a sixth of a sway apart" % [cell, cell + step])
	assert_eq(PalmWind.phase(Vector2i(3, 4)), PalmWind.phase(Vector2i(3, 4)), "the same cell, the same phase")


func test_the_numbers_keep_the_lean_small_and_the_sway_whole_in_a_day() -> void:
	assert_gt(tuning.palm_lean_rad, 0.05, "D3: a lean you can see")
	assert_lte(tuning.palm_lean_rad + tuning.palm_sway_rad, 0.15, "D3: small enough that the outline holds")
	assert_lt(tuning.palm_sway_rad, tuning.palm_lean_rad, "the sway never stands the palm up")
	assert_gt(tuning.palm_lean_ease_s, 0.0)
	var sways: float = DayClock.DAY_S / tuning.palm_sway_period_s
	assert_almost_eq(sways, roundf(sways), 0.001, "D5: %.3f sways a day, a whole number" % sways)
	var crown: Vector2 = PalmWind.crown_offset(StructureArtData.standard().nest_point * Vector2.DOWN, tuning.palm_lean_rad)
	assert_between(crown.x, 4.0, 8.0, "the crown of a palm three people tall moves 4 to 8 px")


func test_the_crown_offset_keeps_the_trunk_base_and_moves_the_crown_downwind() -> void:
	assert_eq(PalmWind.crown_offset(Vector2.ZERO, 0.1), Vector2.ZERO, "the base stays")
	var nest: Vector2 = PalmWind.crown_offset(Vector2(0.0, -34.0), 0.1)
	assert_almost_eq(nest.x, 34.0 * sin(0.1), EPSILON, "east by the height's share")
	assert_almost_eq(nest.y, -34.0 * cos(0.1), EPSILON)
	assert_eq(PalmWind.crown_offset(Vector2(0.0, -34.0), 0.0), Vector2(0.0, -34.0), "upright: unchanged")


# --- the looks ----------------------------------------------------------------------------------

# A palm with 3 coconuts in a fresh arena, drawn once.
func _palm(at: Vector2) -> Palm:
	var arena := Node2D.new()
	add_child_autofree(arena)
	var palm := PALM_SCENE.instantiate() as Palm
	palm.position = at
	arena.add_child(palm)
	palm.coconuts = 3
	return palm


func _look(structure: Node) -> StructureLook:
	var look := structure.get_node(NodePath(StructureLook.NODE_NAME)) as StructureLook
	look.step()
	return look


# The shared sky in the brisa, `blown_s` seconds after it rose, its clock at `time_s`.
func _brisa(blown_s: float, time_s: float = 300.0) -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(time_s)
	WeatherManager.sky.weather.start_weather(&"brisa")
	WeatherManager.sky.weather.advance(blown_s)


func test_a_palm_look_leans_its_palm_and_coconuts_together_in_the_brisa_and_stands_up_in_calm() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(300.0)
	var palm := _palm(Vector2(200.0, 136.0))
	var look := _look(palm)
	assert_true(look.still.visible and look.coconuts.visible, "the palm and its coconuts drawn")
	assert_eq(look.still.skew, 0.0, "calm: upright")
	assert_eq(look.lean_skew, 0.0)
	_brisa(tuning.palm_lean_ease_s + 1.0)
	look = _look(palm)
	var cell: Vector2i = PalmWind.cell_of(palm.global_position)
	var expected: float = PalmWind.skew(WeatherManager.sky.weather, cell, WeatherManager.sky.clock.time_of_day_s, tuning)
	assert_almost_eq(look.still.skew, expected, EPSILON, "the brisa: the lean PalmWind gives")
	assert_between(look.still.skew, tuning.palm_lean_rad - tuning.palm_sway_rad, tuning.palm_lean_rad + tuning.palm_sway_rad, "leaning east")
	assert_eq(look.coconuts.skew, look.still.skew, "the coconuts with the crown")
	assert_eq(look.nest.skew, look.still.skew, "the nest sprite with the crown")
	assert_eq(look.coconuts.offset, look.still.offset, "on the palm's frame")
	assert_eq(palm.position, Vector2(200.0, 136.0), "the palm never moves")
	assert_eq(look.position, Vector2.ZERO, "nor its look")
	var nest: Vector2 = look.nest_point()
	var upright: Vector2 = StructureArtData.standard().perch_point(look.palm_look)
	assert_almost_eq(nest.x, palm.global_position.x + upright.x - upright.y * sin(look.lean_skew), 0.01, "the nest point leans with the crown")
	assert_gt(nest.x, palm.global_position.x + upright.x, "further east than on an upright palm")
	WeatherManager.sky.weather.start_weather(&"calm")
	look = _look(palm)
	assert_eq(look.still.skew, 0.0, "calm again: upright")
	assert_eq(look.coconuts.skew, 0.0)
	assert_eq(look.nest_point(), palm.global_position + upright, "the nest point back where it was")


func test_with_reduced_flashes_a_palm_holds_its_lean() -> void:
	NetManager.start_solo()
	HurtCues.reduce_flashes = true
	var palm := _palm(Vector2(88.0, 120.0))
	for time_s: float in [300.0, 300.6, 301.2, 301.9]:
		_brisa(tuning.palm_lean_ease_s + 1.0, time_s)
		assert_almost_eq(_look(palm).still.skew, tuning.palm_lean_rad, EPSILON, "at %.1f s" % time_s)


func test_no_other_structure_leans_in_the_brisa() -> void:
	NetManager.start_solo()
	_brisa(tuning.palm_lean_ease_s + 1.0)
	var arena := Node2D.new()
	add_child_autofree(arena)
	var bench := Workbench.new()
	arena.add_child(bench)
	var look := _look(bench)
	assert_true(look.still.visible, "the workbench drawn")
	assert_eq(look.still.skew, 0.0, "a workbench stands")
	assert_eq(look.lean_skew, 0.0)


## One player, offline, through the shell: the sandbar's perched gull stays on its nest as its palm
## leans, and its synced position does not move (D6).
func test_a_solo_players_perched_gull_stays_on_the_nest_of_a_leaning_palm() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(300.0)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(CoopSession.HOST_ID).player_input.enabled = false
	await wait_physics_frames(2)
	WeatherManager.stop()
	var gull: Creature = null
	for each: Creature in (shell.session.get_node(^"Creatures") as CreatureSpawner).creatures(&"seagull"):
		if each.state_id == PERCH:
			gull = each
	assert_not_null(gull, "a perched gull")
	if gull == null:
		return
	var palm: Palm = null
	for node: Node in shell.island.get_node(^"Palms").get_children():
		if (node as Palm).global_position == gull.global_position:
			palm = node as Palm
	assert_not_null(palm, "the gull's palm")
	if palm == null:
		return
	var at: Vector2 = gull.position
	_brisa(tuning.palm_lean_ease_s + 1.0)
	var look := _look(palm)
	var creature_look := gull.get_node(^"Look") as CreatureLook
	creature_look.step(0.0)
	var sprite := gull.get_node(^"Look/Sprite") as AnimatedSprite2D
	var frame: Texture2D = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	var feet := Vector2(sprite.global_position.x, sprite.global_position.y + frame.get_size().y / 2.0)
	assert_gt(look.lean_skew, 0.0, "the palm leans")
	assert_almost_eq(feet.x, look.nest_point().x, 0.01, "the feet on the leaning nest, across")
	assert_almost_eq(feet.y, look.nest_point().y, 0.01, "and up")
	assert_gt(feet.x, palm.global_position.x + StructureArtData.standard().perch_point(look.palm_look).x + 2.0, "further east than on an upright palm")
	assert_eq(gull.position, at, "the synced position untouched")
	WeatherManager.sky.weather.start_weather(&"calm")
	look = _look(palm)
	creature_look.step(0.0)
	feet = Vector2(sprite.global_position.x, sprite.global_position.y + frame.get_size().y / 2.0)
	assert_eq(feet, look.nest_point(), "calm: on the upright nest")


# --- the breeze ---------------------------------------------------------------------------------

func test_the_breeze_plays_the_wind_softly_on_an_island_and_never_over_the_crossing_or_the_squall() -> void:
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	var day := DataEnums.DayPhase.DAY
	assert_true(RunAmbience.is_breeze(&"brisa", bank), "D7: the brisa brings a breeze")
	assert_false(RunAmbience.is_breeze(&"calm", bank))
	assert_false(RunAmbience.is_breeze(&"squall", bank))
	assert_false(RunAmbience.is_breeze(&"", bank))
	assert_gt(bank.wind_breeze, 0.0)
	assert_lt(bank.wind_breeze, bank.wind_crossing, "softer than at sea")
	assert_eq(RunAmbience.levels(false, day, false, bank, true)[&"wind"], bank.wind_breeze, "ashore in the brisa")
	assert_eq(RunAmbience.levels(false, day, false, bank, false)[&"wind"], 0.0, "ashore in calm: silent")
	assert_eq(RunAmbience.levels(false, day, false, bank)[&"wind"], 0.0, "the old call: no breeze")
	assert_eq(RunAmbience.levels(true, day, false, bank, true)[&"wind"], bank.wind_crossing, "riding: the crossing's wind")
	assert_eq(RunAmbience.levels(false, day, true, bank, true)[&"wind"], bank.wind_squall, "a squall: its own")
	assert_eq(RunAmbience.levels(false, day, false, bank, true)[&"birds_day"], bank.birds_day_level, "the birds still sing in a breeze")
