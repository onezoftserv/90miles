extends GutTest
## un-texto-a-la-vez with exactly 1 player, offline (no hosting, no port, no second peer): one text at a time,
## and every text at its time. A covered notice comes back whole or not at all; what the player has to say waits
## for a talk to end unless it is a danger; the guards' jokes are read, once each; the smoke's word does not flip;
## a crossing opens with what is true aboard; the norte, a burn and the king tide know what hour it is; the lesson
## of the fork is for whoever has not learned it; and what floats by is announced before it is lost.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const P := HudNotice.Priority
const K := CrossingBeat.Kind
const V := DataEnums.Meter
const TICK: float = 1.0 / 60.0
const NAVIGATOR_ITEMS: Array[StringName] = [&"compass", &"charts"]
const PATROL: CreatureData = preload("res://resources/creatures/patrol_boat.tres")

var words: HudText = HudText.load_default()
var sea: CrossingText = CrossingText.standard()
# What this player's game remembers: "<stem>_<place>" -> true (RecuerdosKeeper.turn).
var said: Dictionary[String, bool] = {}
var rig: PeopleRig = null
var fixtures: bool = false


# A signal fire whose squads go out and come back when the test says.
class Fogata extends Humareda:
	var ashore: bool = false

	func _docked_for_fire() -> bool:
		return ashore


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	said.clear()


func after_each() -> void:
	if rig != null:
		rig.after()
		rig = null
	if fixtures:
		Journey.use(null)
		FixtureIslands.take_out()
		fixtures = false
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()


func _turn(stem: String, count: int, from: int = 0) -> int:
	for n: int in count:
		var place: int = (from + n) % count
		if not said.has("%s_%d" % [stem, place]):
			said["%s_%d" % [stem, place]] = true
			return place
	return from % count


# A run of one player under a sky of its own, `at_s` seconds since dawn.
func _session(at_s: float = 100.0) -> CoopSession:
	var sky := WorldSky.from_catalog(GameState.content)
	sky.start_at(at_s, 31)
	sky.weather.rolls_enabled = false
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.sky = sky
	session.climate = sky.climate
	session.world_state = {"run_seed": 31}
	add_child_autofree(session)
	session.start()
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	assert_true(session.multiplayer.get_peers().is_empty(), "no second peer")
	return session


func _over_head(session: CoopSession) -> String:
	var bubble := session.body(1).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	return bubble.text if bubble != null else ""


# Somebody is telling the lone player something.
func _talk(session: CoopSession) -> NpcTalkPanel:
	var panel := NpcTalkPanel.new()
	panel.set_process(false)
	add_child_autofree(panel)
	panel.bind(session)
	var line := DialogueLineData.new()
	line.text_es = "Yunior, doce años, de Santa Cruz del Norte."
	panel.play(GameState.content.get_entry(&"npcs", &"ramon") as NpcData, [line] as Array[DialogueLineData])
	assert_true(panel.is_open())
	return panel


func _spanish(pairs: PackedStringArray) -> Array[String]:
	var out: Array[String] = []
	for i: int in range(0, pairs.size(), 2):
		out.append(pairs[i])
	return out


# --- 1: a notice that comes back comes back whole ---------------------------------------------------------

func _notice() -> HudNotice:
	var row := (load("res://scenes/ui/hud_notice.tscn") as PackedScene).instantiate() as HudNotice
	row.set_process(false)
	add_child_autofree(row)
	return row


func test_solo_a_covered_notice_comes_back_with_its_whole_time() -> void:
	var row := _notice()
	row.show_line("Le vas cogiendo la vuelta: Navegación 1", 5.0, P.NEWS)
	row._process(1.0)
	row.show_line("Más pa'lante el rumbo se parte.", 4.0, P.ALERT)
	row._process(4.0 + TICK)
	assert_eq(row.shown_text(), "Le vas cogiendo la vuelta: Navegación 1", "it comes back")
	row._process(4.9)
	assert_eq(row.shown_text(), "Le vas cogiendo la vuelta: Navegación 1", "for as long as it takes to read")
	row._process(0.2)
	assert_eq(row.shown_text(), "")


func test_solo_a_notice_read_for_most_of_its_time_does_not_come_back() -> void:
	var row := _notice()
	row.show_line("Le vas cogiendo la vuelta: Navegación 1", 5.0, P.NEWS)
	row._process(3.0)
	row.show_line("Más pa'lante el rumbo se parte.", 4.0, P.ALERT)
	assert_eq(row.waiting_text(), "")
	row._process(4.0 + TICK)
	assert_eq(row.shown_text(), "", "it was read")


func test_solo_a_notice_under_the_black_waits_for_the_picture() -> void:
	var row := _notice()
	var dark: Array[bool] = [true]
	row.set(&"covered", func() -> bool: return dark[0])
	row.show_line("Le vas cogiendo la vuelta: Navegación 1", 2.0, P.NEWS)
	row._process(3.0)
	dark[0] = false
	row._process(1.9)
	assert_eq(row.shown_text(), "Le vas cogiendo la vuelta: Navegación 1", "its time starts with the picture")
	row._process(0.2)
	assert_eq(row.shown_text(), "")


# --- 2: your own head waits its turn ----------------------------------------------------------------------

func test_solo_the_norte_waits_for_a_talk_to_end() -> void:
	var session := _session()
	var watch := NorteWatch.new()
	watch.set_process(false)
	add_child_autofree(watch)
	watch.bind(session, 1, null)
	var panel := _talk(session)
	session.sky.set_norte(1)
	watch.step()
	assert_eq(_over_head(session), "", "somebody is talking")
	panel.close()
	watch.step()
	assert_eq(_over_head(session), watch.tuning.lines_es[0], "said when they are done")


func test_solo_a_forecast_told_too_late_is_not_told() -> void:
	var session := _session()
	var watch := SquallForecast.new()
	watch.set_process(false)
	add_child_autofree(watch)
	watch.bind(session, 1, null)
	var panel := _talk(session)
	session.sky.weather.forecast = true
	watch.step()
	assert_eq(watch.last_line, "", "somebody is talking")
	session.sky.weather.forecast = false
	watch.step()
	panel.close()
	watch.step()
	assert_eq(watch.last_line, "", "the squall is here: it says so itself")
	panel = _talk(session)
	session.sky.weather.forecast = true
	watch.step()
	panel.close()
	watch.step()
	assert_false(watch.last_line.is_empty(), "still on its way: told")


func test_solo_only_the_worst_of_a_meter_cuts_in_on_a_talk() -> void:
	var session := _session()
	var voices := MeterVoices.new()
	voices.set_process(false)
	add_child_autofree(voices)
	voices.bind(session)
	voices.tick(voices.tuning.settle_s + 0.1)
	var keys: Array[StringName] = []
	voices.line_spoken.connect(func(_peer: int, key: StringName, _line: StringName) -> void: keys.append(key))
	var panel := _talk(session)
	var meters: SurvivalMeters = session.body(1).meters
	meters.hunger = 45.0
	voices.tick(1.0)
	assert_eq(keys, [] as Array[StringName], "hungry can wait")
	meters.thirst = 20.0
	voices.tick(1.0)
	assert_eq(keys, [&"thirst_25"] as Array[StringName], "dying of thirst cannot")
	panel.close()
	AlbumRig.free_bubble_in(session)
	voices.tick(voices.tuning.cooldown_s)
	assert_eq(keys, [&"thirst_25", &"hunger_50"] as Array[StringName], "the rest once the talk is over")


func test_solo_a_harmless_animal_waits_for_the_talk_and_a_shark_does_not() -> void:
	rig = PeopleRig.new(self, "test_un_texto_a_la_vez_solo")
	rig.before()
	var reef := FoodReef.new()
	await reef.land(self, rig.settings_path)
	var album := AlbumKeeper.of(reef.session)
	album.set_process(false)
	for creature: Creature in (reef.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner).creatures():
		creature.queue_free()
	await wait_process_frames(1)
	AlbumRig.hush(album)
	album.perfil.album_seen = PackedStringArray()
	var panel := _talk(reef.session)
	var pelican: String = _put(reef, &"pelican")
	album.step(1.0)
	album.step(1.0)
	assert_eq(album.said, [] as Array[String], "a pelican can wait")
	assert_false(album.perfil.has_seen(&"pelican"), "and is not used up")
	panel.close()
	album.step(1.0)
	assert_eq(album.said, [pelican] as Array[String])
	AlbumRig.free_bubble_in(reef.session)
	album.step(30.0)
	panel = _talk(reef.session)
	var shark: String = _put(reef, &"reef_shark")
	album.step(1.0)
	assert_eq(album.said, [pelican, shark] as Array[String], "a shark cuts in on anybody")


func _put(reef: FoodReef, id: StringName) -> String:
	var data := GameState.content.get_entry(&"creatures", id) as CreatureData
	var made := reef.session.spawn_creature(data, reef.session.to_local(reef.body.global_position) + Vector2(32.0, 0.0))
	made.set_physics_process(false)
	return data.sight_line_es


func test_solo_the_landing_line_waits_for_the_talk_and_grows_old() -> void:
	rig = PeopleRig.new(self, "test_un_texto_a_la_vez_solo")
	rig.before()
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var watch: VariantWatch = shell.hud.variant_watch
	watch.set_process(false)
	watch.bind(shell.session, 1, shell.hud.notice)
	AlbumRig.free_bubble_in(shell.session)
	watch.last_line = ""
	var panel := _talk(shell.session)
	watch.step(VariantWatch.DELAY_S + 0.1)
	assert_eq(watch.last_line, "", "somebody is talking")
	panel.close()
	watch.step(0.1)
	assert_false(watch.last_line.is_empty(), "said when they are done")
	AlbumRig.free_bubble_in(shell.session)
	# lo-que-acaba-de-pasar: as if it had not been told in this run.
	watch._told_at.clear()
	watch.bind(shell.session, 1, shell.hud.notice)
	watch.last_line = ""
	panel = _talk(shell.session)
	watch.step(VariantWatch.DELAY_S + 0.1)
	watch.step(200.0)
	panel.close()
	watch.step(0.1)
	assert_eq(watch.last_line, "", "after three minutes the place has been seen")


# --- 3: the guards' jokes are read ------------------------------------------------------------------------

# A patrol boat in sight in `session` at vigilance `level`.
func _boat(session: CoopSession) -> Creature:
	var boat := Creature.make(PATROL)
	boat.set_physics_process(false)
	session.add_child(boat)
	boat.state_id = PatrolRoute.State.LAP
	(boat.get_node(^"PatrolLook") as PatrolLook).set_process(false)
	_look(boat).step(0.0)
	return boat


func _look(boat: Creature) -> PatrolLook:
	return boat.get_node(^"PatrolLook") as PatrolLook


func test_solo_one_boat_calls_the_level_and_the_next_says_it_is_the_same() -> void:
	var session := _session()
	session.next_way = _turn
	var boats: Array[Creature] = [_boat(session), _boat(session), _boat(session)]
	var calls: Array[String] = []
	session.call_shown.connect(func(_speaker: Node2D, text: String) -> void: calls.append(text))
	var all := func(seconds: float) -> void:
		for boat: Creature in boats:
			_look(boat).step(seconds)
	for boat: Creature in boats:
		boat.vigilance = 1
	all.call(0.0)
	assert_eq(calls, [PATROL.patrol.vigil_line(1, "es")] as Array[String], "one of three")
	all.call(1.0)
	assert_eq(calls.size(), 1, "the others wait until it has been read")
	# la-ultima-lectura: and it is the same only while the first one's words are still in the ear.
	all.call(8.0)
	all.call(8.0)
	assert_eq(calls, [PATROL.patrol.vigil_line(1, "es"), "¡Lo mismo que dijo la otra lancha!"] as Array[String], "the second says so, the third nothing")
	for boat: Creature in boats:
		boat.vigilance = 2
	all.call(10.0)
	all.call(10.0)
	all.call(10.0)
	assert_eq(calls.size(), 3, "the next level is called once, and the joke is not told twice on an island")
	assert_eq(calls[2], PATROL.patrol.vigil_line(2, "es"))


func test_solo_the_level_waits_until_that_boats_last_call_was_read() -> void:
	var session := _session()
	session.next_way = _turn
	var boat := _boat(session)
	var calls: Array[String] = []
	session.call_shown.connect(func(_speaker: Node2D, text: String) -> void: calls.append(text))
	boat.alert_serial += 1
	boat.state_id = PatrolRoute.State.DOCKED
	boat.vigilance = 1
	_look(boat).step(0.0)
	assert_eq(calls.size(), 1, "the alert")
	# la-ultima-lectura: an alert that is over with its call still up says nothing of its end.
	boat.alert_serial += 1
	boat.state_id = PatrolRoute.State.LAP
	_look(boat).step(0.0)
	_look(boat).step(CallWindows.show_s(calls[0]) - 0.5)
	assert_eq(calls.size(), 1, "still being read")
	_look(boat).step(0.6)
	assert_eq(calls.size(), 2)
	assert_eq(calls[1], PATROL.patrol.vigil_line(1, "es"))


# --- 4: the smoke does not flip ---------------------------------------------------------------------------

func test_solo_the_guard_is_back_only_after_a_while_with_nobody_ashore() -> void:
	var fogata := Fogata.new()
	autofree(fogata)
	fogata.tuning = HumaredaTuning.standard()
	fogata.done = true
	fogata.drawn = true
	fogata.fire_px = Vector2.ZERO
	fogata.ashore = true
	fogata.step(0.1)
	assert_eq(fogata.said, [Humareda.BUSY_LINE] as Array[StringName], "the good news at once")
	fogata.ashore = false
	fogata.step(9.0)
	assert_true(fogata.hides_launch(Vector2(1000.0, 0.0)), "and what it says goes on being true")
	fogata.ashore = true
	fogata.step(0.1)
	fogata.ashore = false
	fogata.step(15.0)
	assert_eq(fogata.said, [Humareda.BUSY_LINE] as Array[StringName], "two boats taking turns say nothing new")
	fogata.step(5.1)
	assert_eq(fogata.said, [Humareda.BUSY_LINE, Humareda.WATCHING_LINE] as Array[StringName])
	assert_false(fogata.busy)


# --- 5: the start of a crossing ---------------------------------------------------------------------------

# A raft of one player in the Gulf Stream.
func _stream(navigator: bool, beats: Array[RefCounted] = []) -> Crossing:
	var session := CrossingRig.make_session(self, 1)
	session.next_way = _turn
	if navigator:
		for id: StringName in NAVIGATOR_ITEMS:
			session.body(1).inventory.add(id, 1)
	var crossing := CrossingRig.launch_on(session, &"tarp_sail", [1] as Array[int], 100.0, 90.0, beats)
	crossing.in_stream = true
	_sea_hud(crossing).local_peer = 1
	return crossing


func _sea_hud(crossing: Crossing) -> CrossingHud:
	return crossing.get_node(^"Hud") as CrossingHud


func test_solo_the_cutters_warning_comes_after_the_streams_line() -> void:
	var crossing := _stream(false, [CrossingBeat.create(60.0, K.CUTTER, 0, 1)] as Array[RefCounted])
	var hud := _sea_hud(crossing)
	CrossingRig.run(crossing, 1.0)
	assert_eq(hud.current_line("es"), sea.stream_opening[0])
	CrossingRig.run(crossing, sea.stream_line_s)
	var warned: Array[String] = _spanish(CutterTuning.standard().warn_start)
	assert_true(warned.has(hud.current_line("es")), hud.current_line("es"))
	CrossingRig.run(crossing, CutterTuning.standard().line_s)
	assert_true(warned.has(hud.current_line("es")), "for its whole time")


func test_solo_nothing_opens_a_crossing_before_its_sea_is_known() -> void:
	var crossing := _stream(false, [CrossingBeat.create(60.0, K.CUTTER, 0, 1)] as Array[RefCounted])
	crossing.in_stream = false
	crossing.entered = false
	assert_eq(_sea_hud(crossing).current_line("es"), "", "no warning flashes for a frame before the Strait's page")


func test_solo_with_the_course_held_the_stream_can_go_by_itself() -> void:
	var opened: Array[String] = []
	for _time: int in 3:
		var crossing := _stream(true)
		CrossingRig.run(crossing, 1.0)
		opened.append(_sea_hud(crossing).current_line("es"))
	assert_eq(opened[0], "La corriente del Golfo va pa'l este. Contigo arriba, que vaya sola.")
	for line: String in opened:
		assert_eq(opened.count(line), 1, line)
		assert_false(line.contains("aguanta el rumbo"), "nobody has to hold what is held: %s" % line)
		assert_true(line.contains("arriba"), "and staying aboard is what holds it: %s" % line)


func test_solo_back_aboard_the_course_is_held_in_other_words() -> void:
	var crossing := _stream(true)
	crossing.in_stream = false
	var hud := _sea_hud(crossing)
	CrossingRig.run(crossing, 0.2)
	assert_eq(hud.current_line("es"), sea.drift_held[0])
	CrossingRig.run(crossing, 4.0)
	var lines: Array[String] = []
	for _time: int in 2:
		crossing.throw_in(1)
		CrossingRig.run(crossing, 0.2)
		crossing._set_state(1, Crossing.Rider.ABOARD)
		CrossingRig.run(crossing, 0.2)
		assert_eq(crossing.drift.mode, CrossingDrift.Mode.HELD)
		lines.append(crossing.drift.line_for(crossing, sea, "es"))
	assert_eq(lines[0], "De vuelta arriba, y la corriente haciéndose la boba.")
	assert_ne(lines[1], lines[0])
	assert_false(_spanish(sea.drift_held).has(lines[1]), "no cheer for the steering of somebody who fell in")


func test_the_level_after_the_navigators_gives_its_own_prize() -> void:
	var tuning := PracticaTuning.standard()
	var level: int = DriftTuning.standard().navigator_skill_level
	var skill := DataEnums.Skill.NAVIGATION
	assert_eq(tuning.gives_line(skill, level, "es"), HudText.pick(tuning.stream_line, "es"))
	assert_eq(tuning.gives_line(skill, level + 1, "es"), "Caerte al agua te cansa menos.")


func test_solo_a_lesson_that_jumps_over_the_navigators_level_still_gives_its_prize() -> void:
	var practica := Practica.of(_session().body(1))
	var prize: String = HudText.pick(PracticaTuning.standard().stream_line, "es")
	practica.teach(DataEnums.Skill.NAVIGATION, 1)
	assert_false(practica.news_line(DataEnums.Skill.NAVIGATION, 1, "es").contains(prize))
	practica.teach(DataEnums.Skill.NAVIGATION, 2, true)
	assert_string_contains(practica.news_line(DataEnums.Skill.NAVIGATION, 3, "es"), prize)
	practica.teach(DataEnums.Skill.NAVIGATION, 1)
	assert_false(practica.news_line(DataEnums.Skill.NAVIGATION, 4, "es").contains(prize), "given once")


# --- 6: the norte does not miss the sun at night ----------------------------------------------------------

func _norte(session: CoopSession) -> NorteWatch:
	var watch := NorteWatch.new()
	watch.set_process(false)
	add_child_autofree(watch)
	watch.bind(session, 1, null)
	return watch


func test_solo_by_night_nobody_misses_the_sun() -> void:
	var session := _session(DayClock.NIGHT_START_S + 5.0)
	session.climate.phase = DataEnums.DayPhase.NIGHT
	var watch := _norte(session)
	session.sky.set_norte(2)
	watch.step()
	assert_eq(_over_head(session), watch.tuning.night_line("es"))
	var others: Array[DialogueLineData] = OtrosOjos.ways().pool(&"norte_2_noche")
	assert_eq(others.size(), 2, "three ways")
	for line: DialogueLineData in others:
		assert_string_contains(line.text_es, "Mañana")
		assert_string_contains(line.text_es, "el mar")


func test_solo_nobody_misses_the_still_in_a_downpour() -> void:
	var session := _session()
	var watch := _norte(session)
	session.sky.weather.start_weather(&"squall")
	session.sky.set_norte(2)
	watch.step()
	assert_eq(_over_head(session), "", "the bottles are filling")
	session.sky.weather.start_weather(&"calm")
	watch.step()
	assert_eq(_over_head(session), watch.tuning.lines_es[1], "told when the rain stops")
	AlbumRig.free_bubble_in(session)
	session.sky.set_norte(0)
	watch.step()
	session.sky.weather.start_weather(&"squall")
	session.sky.set_norte(2)
	watch.step()
	session.sky.set_norte(3)
	watch.step()
	assert_eq(_over_head(session), watch.tuning.lines_es[2], "a worse level speaks in its place")


# --- 7: the moon was last night, and other hours ----------------------------------------------------------

func test_the_king_tide_told_at_noon_had_its_moon_last_night() -> void:
	var ways: Array[String] = [words.line(&"marea_viva_coming", "es")]
	var english: Array[String] = [words.line(&"marea_viva_coming", "en")]
	for line: DialogueLineData in OtrosOjos.ways().pool(&"marea_viva_coming"):
		ways.append(line.text_es)
		english.append(line.text_en)
	assert_eq(ways.size(), 3)
	for line: String in ways:
		assert_string_contains(line.to_lower(), "anoche")
		assert_string_contains(line, "pa' las matas")
	for line: String in english:
		assert_string_contains(line, "last night")
		assert_string_contains(line.to_lower(), "up by the palms")


func test_solo_burnt_and_told_by_night() -> void:
	for night: bool in [false, true]:
		var session := _session(DayClock.NIGHT_START_S + 5.0 if night else 100.0)
		var voices := MeterVoices.new()
		voices.set_process(false)
		add_child_autofree(voices)
		voices.bind(session)
		var keys: Array[StringName] = []
		voices.line_spoken.connect(func(_peer: int, key: StringName, _line: StringName) -> void: keys.append(key))
		voices.tick(0.1)
		session.body(1).meters.set_status(DataEnums.Status.SUNBURN, true)
		voices.tick(0.1)
		assert_eq(keys.size(), 1)
		assert_eq(String(keys[0]).begins_with("burnt_noche"), night, String(keys[0]))
	var lines := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
	assert_eq(lines.count(&"burnt_noche"), 3, "three ways, as every wound")
	for line: DialogueLineData in lines.pool(&"burnt_noche"):
		assert_string_contains(line.text_es.to_lower(), "sábila")
		assert_false(line.text_es.contains("sombra"), "no shade to run to by night")


func test_the_nailon_line_speaks_of_the_sun_it_is_said_under() -> void:
	var line: DialogueLineData = DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID).pool(MeterVoices.STILL_HINT_KEY)[0]
	assert_eq(line.text_es, "Con este nailon, un pomo y este sol saco agua dulce. Lo armo en lo pelao.")


# --- 8: the road splits -----------------------------------------------------------------------------------

func test_solo_the_forks_lesson_is_told_once_a_run_and_to_who_needs_it() -> void:
	FixtureIslands.put_in()
	fixtures = true
	Journey.use(ForkJourney.make([&"chain_b", &"chain_c"] as Array[StringName], &"chain_a"))
	rig = PeopleRig.new(self, "test_un_texto_a_la_vez_solo")
	rig.before()
	var shell := rig.shell()
	assert_true(shell.travel.fork_ahead())
	var fork: RumboWords = shell.hud.rumbo_words
	fork._tell_fork()
	assert_string_contains(fork.last_line, "la flecha que 'tá al lao de la balsa", "a new player learns what the post is for")
	fork._tell_fork()
	assert_string_starts_with(fork.last_line, "Más pa'lante el rumbo se parte: ")
	assert_false(fork.last_line.contains("flecha"), "once: %s" % fork.last_line)
	var perfil := RecuerdosKeeper.of(shell.session).perfil
	perfil.log_run(1, 1, false, "")
	perfil.log_run(4, 3, false, "")
	fork.set(&"_fork_told", false)
	fork._tell_fork()
	assert_string_contains(fork.last_line, "flecha", "one crossing run is not two")
	perfil.log_run(2, 2, false, "")
	fork.set(&"_fork_told", false)
	fork._tell_fork()
	assert_false(fork.last_line.contains("flecha"), "who has crossed in two runs knows it")


# --- 9: what is out there ---------------------------------------------------------------------------------

func test_solo_what_floats_by_is_told_before_it_is_lost() -> void:
	var tuning := CrossingTuning.standard()
	for id: StringName in [&"naufrago", &"tortuga_enredada", &"cardumen"]:
		var session := CrossingRig.make_session(self, 1)
		session.next_way = _turn
		var piece: int = tuning.flotsam_items.find(id)
		var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, 60.0, [CrossingBeat.create(40.0, K.FLOTSAM, 3, piece)] as Array[RefCounted])
		var hud := _sea_hud(crossing)
		hud.local_peer = 1
		CrossingRig.run(crossing, 40.0 - tuning.hazard_lead_s + 0.2)
		var met := EncounterTuning.of(tuning, id)
		assert_eq(LineWays.count(met.sight_line), 3, "%s: three ways" % id)
		assert_eq(hud.current_line("es"), "" if met.sight_line.is_empty() else met.sight_line[0], String(id))
		assert_string_contains(hud.current_line("es"), "rrímate", "%s: it says what to do" % id)


func test_the_castaway_left_behind_has_the_last_laugh() -> void:
	var met := EncounterTuning.of(CrossingTuning.standard(), &"naufrago")
	assert_eq(met.lost_line[0], "El náufrago se quedó atrás. Gritó que habló con la Virgen, y que ella ya viene.")


# --- 10: two texts for one thing --------------------------------------------------------------------------

func _sight(id: StringName) -> String:
	return (GameState.content.get_entry(&"creatures", id) as CreatureData).sight_line_es


func test_the_second_text_of_a_thing_adds_and_does_not_repeat() -> void:
	assert_false(_sight(&"el_ciclon").contains("Ahí 'tá"), "the hurricane was announced a moment ago")
	assert_false(_sight(&"medusas").contains("ira"), "the crossing's row gives the order")
	assert_false(_sight(&"tiburon_toro").contains("solo"), "advice somebody alone can follow")
	assert_string_contains(_sight(&"tiburon_toro"), "orilla")
	assert_false(_sight(&"pelican").contains("que tú"), "the player speaks of themselves")
	var storm := load("res://resources/hurricane_tuning.tres") as HurricaneTuning
	var passed: Array[String] = [storm.line(HurricaneWatch.PASSED, "es"), storm.line(HurricaneWatch.PASSED, "en")]
	for line: DialogueLineData in OtrosOjos.ways().pool(&"ciclon_passed"):
		passed.append_array([line.text_es, line.text_en])
	assert_eq(passed.size(), 6)
	for line: String in passed:
		assert_false(line.contains("brisa") or line.contains("wind"), "the notice tells the breeze: %s" % line)
	for sight: SeaSightData in SeaSightTable.standard().sights:
		if sight.id == &"domino":
			assert_false(sight.line[0].contains("pareja"), "nobody is alone with two companions aboard")
		if sight.id == &"cake":
			assert_false(sight.line[0].contains("mis quince"), "the player has no gender")


# --- 11: hints that are only hints ------------------------------------------------------------------------

func test_a_hint_names_nobody_the_player_has_not_met() -> void:
	var seen: int = 0
	for path: String in ["res://resources/islands/sandbar.tres", "res://resources/islands/variants/sandbar_gemelos.tres"]:
		for line: String in _hints(path):
			if line.contains("en su barco"):
				seen += 1
				assert_string_contains(line.to_lower(), "un pescador")
				assert_false(line.contains("Ramón"), path)
	for path: String in ["res://resources/islands/coast_cay.tres", "res://resources/islands/variants/coast_cay_caserio.tres"]:
		for line: String in _hints(path):
			if line.contains("La Esperanza II en la caleta"):
				seen += 1
				assert_string_ends_with(line, "Por tres clavos te lleva al próximo cayo.")
	assert_eq(seen, 4, "each of the four islands has its hint")
	assert_string_contains(words.line(&"chapuzon_anchor", "es"), "el capitán")


# Every Spanish hint written in the file `path`.
func _hints(path: String) -> PackedStringArray:
	var out := PackedStringArray()
	for row: String in FileAccess.get_file_as_string(path).split("\n"):
		if row.begins_with("hint_es = "):
			out.append(row.trim_prefix("hint_es = ").trim_prefix("\"").trim_suffix("\""))
	return out


# --- 12: the summary --------------------------------------------------------------------------------------

func test_the_summary_says_what_is_true_of_one_and_of_any_run() -> void:
	var was: String = TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	assert_eq(SummaryScreen.format_companions(2, 1), "2 a salvo, 1 sin llegar")
	TranslationServer.set_locale("en")
	assert_eq(SummaryScreen.format_companions(2, 1), "2 safe, 1 never got there")
	TranslationServer.set_locale(was)
	for line: String in FileAccess.get_file_as_string("res://resources/nombretes.tres").split("\n"):
		assert_false(line.contains("nadie le vio hacer na'"), "a captain may have seen it all")
	var tips := DeathLines.from_catalog(GameState.content, &"death_tips")
	for line: DialogueLineData in tips.pool(&"thirst"):
		assert_false(line.text_es.contains("no hay pozo"), "every way of the tip is news: %s" % line.text_es)
	for line: DialogueLineData in DeathLines.from_catalog(GameState.content, &"death_one_liners").pool(&"thirst"):
		assert_false(line.text_es.contains("esperando la lluvia"), line.text_es)


# --- Already in the game: the six ways of the visions (runs15) --------------------------------------------

func test_solo_visions_are_told_in_six_ways_and_none_twice_until_all_were() -> void:
	rig = PeopleRig.new(self, "test_un_texto_a_la_vez_solo")
	rig.before()
	var shell := rig.shell()
	await wait_process_frames(2)
	var ways: Array[String] = _spanish(words.lines[&"seeing_things"])
	assert_eq(ways.size(), 6)
	var hud := shell.hud
	var word: String = hud.meters.shown().animo.vision_word("es")
	var told: Array[String] = []
	for _time: int in ways.size():
		hud.notice.clear()
		hud._on_animo_mark(word)
		told.append(hud.notice.shown_text())
	assert_eq(told, ways, "the plain one first, then each of the others")
