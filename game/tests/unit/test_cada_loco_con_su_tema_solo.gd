extends GutTest
## cada-loco-con-su-tema (skills "A level's notice gives what it gave you", ui-shell "Room for none of it is said in
## words", "Nobody thinks of a fire under the rain", "A raft mended takes its news off the row") with exactly 1 player,
## offline (no hosting, no port, no second peer): what a run says to a Maestro, a Médico or a Músico is true of them.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const NOTICE_SCENE: PackedScene = preload("res://scenes/ui/hud_notice.tscn")
const TEXT: HudText = preload("res://resources/hud_text.tres")
const NAV := DataEnums.Skill.NAVIGATION
const MAESTRO: StringName = &"maestro"
const PESCADOR: StringName = &"pescador"
const STEP_S: float = 0.1

var session: CoopSession = null
var body: PlayerBody = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# One player on a beach at `clock_s`, under a sky of its own where the weather changes only by the test's hand.
func _start(clock_s: float = DayClock.DAY_S * 0.3) -> void:
	var sky := WorldSky.from_catalog(GameState.content)
	sky.start_at(clock_s, 31)
	sky.weather.rolls_enabled = false
	session = SESSION_SCENE.instantiate() as CoopSession
	session.sky = sky
	session.climate = sky.climate
	session.world_state = {"run_seed": 31}
	add_child_autofree(session)
	session.start()
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	assert_true(session.multiplayer.get_peers().is_empty(), "no second peer")
	body = session.body(1)
	body.set_physics_process(false)
	body.player_input.enabled = false
	var land := GridTerrain.new()
	land.fill_rect(Rect2i(-20, -20, 40, 40), DataEnums.Terrain.BEACH)
	land.set_shaded(Rect2i(-20, -20, 1, 1))
	session.terrain = land
	body.terrain = land


# --- a prize for what they could do already ---

func test_solo_a_maestro_is_not_given_the_course_they_already_hold() -> void:
	_start()
	var practica := Practica.of(body)
	var prize: String = HudText.pick(PracticaTuning.standard().stream_line, "es")
	body.background_id = MAESTRO
	var told: String = _navigator(practica)
	assert_false(told.contains(prize), told)
	assert_string_contains(told, "Caerte al agua te cansa menos.", "it says what the level does give")


func test_solo_whoever_did_not_know_the_course_is_told_of_it() -> void:
	_start()
	var practica := Practica.of(body)
	body.background_id = PESCADOR
	assert_string_contains(_navigator(practica), HudText.pick(PracticaTuning.standard().stream_line, "es"))


# The notice of the level from which anybody holds the course, reached one level at a time.
func _navigator(practica: Practica) -> String:
	var holds: int = DriftTuning.standard().navigator_skill_level
	for _level: int in holds:
		practica.teach(NAV, 1)
	return practica.news_line(NAV, holds, "es")


# --- no room for it ---

# The Médico's first bag and the Músico's: the thing in the hand on the first beach, with every meter full.
func test_solo_with_no_room_for_it_the_row_says_so_in_words() -> void:
	_start()
	assert_eq(_row(&"aloe", "es"), "Cura quemadura, sangrado y picada · Salud +5 (no cabe)")
	assert_eq(_row(&"aloe", "en").right(19), "Health +5 (no room)")
	body.meters.health = 98.0
	assert_eq(_row(&"aloe", "es").right(19), "Salud +5 (cabían 2)")
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := GameState.content.get_entry(&"items", id) as ItemData
		for use: ItemUseData in item.uses:
			for locale: String in ["es", "en"]:
				var line: String = EffectLine.text(use, body, null, TEXT, locale)
				assert_false(line.contains("(cabían 0)") or line.contains("(room for 0)"), "%s: %s" % [id, line])


func test_solo_in_high_spirits_the_maracas_have_no_room() -> void:
	_start()
	body.meters.morale = body.meters.morale_ceiling
	assert_string_contains(_row(&"maracas", "es"), "Ánimo +8 (no cabe)")


func _row(id: StringName, locale: String) -> String:
	return EffectLine.text((GameState.content.get_entry(&"items", id) as ItemData).uses[0], body, null, TEXT, locale)


# --- a fire in the rain ---

func test_solo_nobody_thinks_of_a_fire_under_a_rain_that_puts_it_out() -> void:
	_start(DayClock.NIGHT_START_S + 5.0)
	assert_eq(session.climate.phase, DataEnums.DayPhase.NIGHT)
	var said: Array[StringName] = []
	var voices := MeterVoices.new()
	voices.set_process(false)
	add_child_autofree(voices)
	voices.bind(session)
	voices.line_spoken.connect(func(_peer: int, key: StringName, _line: StringName) -> void: said.append(key))
	session.sky.weather.start_weather(&"squall")
	voices.tick(voices.tuning.settle_s + STEP_S)
	for _time: int in 8:
		AlbumRig.free_bubble_in(session)
		voices.tick(4.0)
	assert_does_not_have(said, MeterLessons.ALONE, "no fire stays lit")
	session.sky.weather.start_weather(&"calm")
	for _time: int in 8:
		AlbumRig.free_bubble_in(session)
		voices.tick(4.0)
	assert_has(said, MeterLessons.ALONE, "it has cleared: now it is of use")


# --- a raft mended with its news half read ---

func _readout(value: float) -> RaftReadout:
	return RaftReadout.of_vessel("", value, 100.0, [] as Array[StringName], true)


# "The landing loosened the lashings" has been up for a second when the raft is mended, whose own line goes over it.
func test_solo_the_landing_is_not_told_again_after_the_mend() -> void:
	var notice := NOTICE_SCENE.instantiate() as HudNotice
	add_child_autofree(notice)
	notice.set_process(false)
	notice.pages.set_process(false)
	var wear := LandingWear.new()
	wear.step(STEP_S, _readout(100.0), true)
	wear.step(LandingWear.SETTLE_S + STEP_S, _readout(65.0), false)
	assert_true(wear.say(notice, TEXT, "es"))
	var cost: String = TEXT.line(LandingWear.KEY, "es") % 35
	assert_eq(notice.shown_text(), cost)
	notice._process(1.0)
	notice.show_line("Listo: Remiendo", 2.0, HudNotice.Priority.ALERT)
	assert_true(notice.has_line(cost), "it waits, to be read whole")
	wear.step(STEP_S, _readout(65.0), false)
	assert_false(wear.say(notice, TEXT, "es"))
	assert_true(notice.has_line(cost), "nothing has been mended yet")
	wear.step(STEP_S, _readout(100.0), false)
	assert_false(wear.say(notice, TEXT, "es"))
	assert_false(notice.has_line(cost), "the lashings are tight again")
	assert_eq(notice.shown_text(), "Listo: Remiendo", "and the mend's own line stays")
	# The next landing is told of like the first.
	notice.clear()
	wear.step(STEP_S, _readout(100.0), true)
	wear.step(LandingWear.SETTLE_S + STEP_S, _readout(90.0), false)
	assert_true(wear.say(notice, TEXT, "es"))
	assert_eq(notice.shown_text(), TEXT.line(LandingWear.KEY, "es") % 10)
