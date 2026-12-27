extends GutTest
## la-ultima-lectura (the player's own voice, the notice row and the sky) with exactly 1 player, offline (no
## hosting, no port, no second peer): one sunstroke is told once; the body knows that it rains and that at sea
## there is no well; the still's hint comes where a still can stand; nobody is sent to a fire that cannot burn;
## the second king tide had no full moon last night; a line with nothing on it has more than one way to say so;
## and the station's bag goes on from the station's bread.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const S := DataEnums.Status
const T := DataEnums.Terrain
const STEP_S: float = 0.1
## The least there is to read between two lines of one body: MeterVoiceTuning.cooldown_s.
const LONG_S: float = 200.0

var words: HudText = HudText.load_default()
var threat: ThreatTuning = load(ThreatTuning.STANDARD_PATH) as ThreatTuning
var session: CoopSession = null
var body: PlayerBody = null
var voices: MeterVoices = null
# The line sets the player spoke from, in order.
var said: Array[StringName] = []
var rig: PeopleRig = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	said = []


func after_each() -> void:
	if rig != null:
		rig.after()
		rig = null
	WeatherManager.stop()
	NetManager.leave()


# One player at noon on a sand flat of `ground`, under a sky of its own, whose body says what it feels.
func _start(ground: T = T.BEACH) -> void:
	var sky := WorldSky.from_catalog(GameState.content)
	sky.start_at(DayClock.DAY_S * 0.3, 31)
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
	_stand_on(ground)
	voices = MeterVoices.new()
	voices.set_process(false)
	add_child_autofree(voices)
	voices.bind(session)
	voices.line_spoken.connect(func(_peer: int, key: StringName, _line: StringName) -> void: said.append(key))
	voices.tick(voices.tuning.settle_s + STEP_S)


# Another island, all of it `ground`, with a roof somewhere on it: the usual words.
func _stand_on(ground: T) -> void:
	var land := GridTerrain.new()
	land.fill_rect(Rect2i(-20, -20, 40, 40), ground)
	land.set_shaded(Rect2i(-20, -20, 1, 1))
	session.terrain = land
	body.terrain = land


func _hush() -> void:
	AlbumRig.free_bubble_in(session)


# The line set spoken from after `delta` more seconds with nothing over the head, "" for none.
func _next(delta: float = LONG_S) -> StringName:
	_hush()
	said = []
	voices.tick(delta)
	return said[0] if not said.is_empty() else &""


func _lines() -> DeathLines:
	return DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)


func _strike() -> void:
	body.meters.heat = 100.0
	body.meters.sunstroke = true


func _burn() -> void:
	body.meters.set_status(S.SUNBURN, true)
	body.meters.burn_left_s = body.meters.tuning.sunburn_s


# --- a wound, a swim and the meter they move ------------------------------------------------------------

func test_solo_a_wound_and_the_heat_are_not_told_in_one_breath() -> void:
	_start()
	body.meters.heat = 60.0
	body.meters.set_status(S.BLEEDING, true)
	assert_eq(_next(STEP_S), &"bleeding")
	assert_eq(_next(voices.tuning.cooldown_s - 1.0), &"", "the same advice, a few seconds later")
	assert_eq(_next(1.1), &"heat_50_bleeding", "in its turn")


# The two lines that follow each other in one body, for a player who hears either for the first time.
func test_solo_one_step_does_not_echo_the_one_before() -> void:
	var lines := _lines()
	for pair: Array in [[&"health_50", &"health_25", "Ay, mi madre"], [&"heat_25", &"sunstroke", "dos "]]:
		for turn: int in 4:
			var both: Array[String] = [lines.line_for(pair[0], 0, turn).text_es, lines.line_for(pair[1], 0, turn).text_es]
			assert_false(both.all(func(line: String) -> bool: return line.contains(pair[2])), str(both))


# --- one sunstroke, told once --------------------------------------------------------------------------

func test_solo_a_sunstroke_is_told_once_and_its_burn_when_it_has_passed() -> void:
	_start()
	body.meters.heat = 60.0
	assert_eq(_next(), &"heat_50")
	# Past the second mark while the first line still holds the turn, and at once the stroke with its burn.
	body.meters.heat = 80.0
	assert_eq(_next(1.0), &"", "held back by the line before")
	_strike()
	_burn()
	assert_eq(_next(0.1), &"sunstroke", "the stroke speaks first")
	for _time: int in 4:
		assert_eq(_next(), &"", "no warning of what has come, and no burn yet")
	body.meters.sunstroke = false
	body.meters.heat = 55.0
	assert_eq(_next(), &"burnt", "the burn is still there: its cure is of use now")
	assert_eq(_next(), &"")


func test_solo_the_heat_speaks_again_after_a_stroke() -> void:
	_start()
	body.meters.heat = 60.0
	assert_eq(_next(), &"heat_50")
	_strike()
	assert_eq(_next(), &"sunstroke")
	assert_eq(_next(), &"")
	body.meters.sunstroke = false
	body.meters.heat = 10.0
	assert_eq(_next(), &"")
	body.meters.heat = 60.0
	assert_eq(_next(), &"heat_50", "rearmed as ever")
	body.meters.heat = 80.0
	assert_eq(_next(), &"heat_25")


func test_solo_a_burn_that_healed_under_the_stroke_is_not_told() -> void:
	_start()
	_strike()
	_burn()
	assert_eq(_next(), &"sunstroke")
	body.meters.set_status(S.SUNBURN, false)
	body.meters.sunstroke = false
	body.meters.heat = 0.0
	assert_eq(_next(), &"")


func test_solo_a_plants_burn_does_not_wait_for_the_stroke() -> void:
	_start()
	_strike()
	assert_eq(_next(), &"sunstroke")
	body.meters.set_status(S.SUNBURN, true)
	body.meters.burn_left_s = 20.0
	assert_eq(_next(), MeterVoices.SAP_KEY, "seconds long, and nothing to do with the sun")


func test_solo_a_burn_told_in_the_water_sends_nobody_into_it() -> void:
	_start(T.SHALLOWS)
	_burn()
	assert_eq(_next(), &"burnt_in_water")
	for line: DialogueLineData in _lines().pool(&"burnt_in_water"):
		assert_string_contains(line.text_es.to_lower(), "sábila")
		assert_false(line.text_es.to_lower().contains("sombra"), line.text_es)
	# Told once the stroke has passed, they may stand in the shade already: none is an order to walk there.
	for line: DialogueLineData in _lines().pool(&"burnt"):
		for order: String in ["pa' la sombra", "un techo"]:
			assert_false(line.text_es.to_lower().contains(order), line.text_es)


# Out at sea the island the player left is still there, and its cells are water under the raft: on deck, dry, they
# heard "de aquí al agua", and in the water that there is aloe ashore.
func test_solo_a_burn_told_at_sea_speaks_of_no_shore_nearby() -> void:
	for swims: bool in [false, true]:
		_start()
		var built := IslandLayout.build(load("res://resources/islands/sandbar.tres") as IslandLayoutData)
		session.terrain = built.terrain
		body.left_island = true
		if not swims:
			CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, 90.0, [])
		_burn()
		assert_eq(_next(), &"burnt_at_sea", "swims: %s" % swims)


# The last bar has no roof: under a grey sky or with an open cut nobody is sent to one there either.
func test_solo_where_no_cell_gives_shade_neither_cloud_nor_cut_names_a_roof() -> void:
	_start()
	var bar := GridTerrain.new()
	bar.fill_rect(Rect2i(-20, -20, 40, 40), T.BEACH)
	session.terrain = bar
	body.terrain = bar
	assert_false(bar.has_shade())
	body.meters.set_status(S.BLEEDING, true)
	assert_eq(_next(), &"bleeding")
	body.meters.heat = 60.0
	assert_eq(_next(), &"heat_50_bleeding_no_shade")
	bar.set_shaded(Rect2i(-20, -20, 1, 1))
	body.meters.heat = 80.0
	assert_eq(_next(), &"heat_25_bleeding", "a roof goes up, and it may be named")
	var lines := _lines()
	var cut: Array[StringName] = [&"heat_50_bleeding_no_shade", &"heat_25_bleeding_no_shade"]
	var grey: Array[StringName] = [&"heat_50_nublao_no_shade", &"heat_25_nublao_no_shade", &"burnt_nublao_no_shade"]
	for key: StringName in cut + grey:
		assert_eq(lines.count(key), 3, key)
		for line: DialogueLineData in lines.pool(key):
			assert_string_contains(line.text_es.to_lower(), "herida" if cut.has(key) else "al agua")
			assert_string_contains(line.text_en.to_lower(), "the cut" if cut.has(key) else "into the water")


func test_solo_under_a_grey_sky_on_the_bar_the_water_is_named_alone() -> void:
	_start()
	var bar := GridTerrain.new()
	bar.fill_rect(Rect2i(-20, -20, 40, 40), T.BEACH)
	session.terrain = bar
	body.terrain = bar
	session.sky.set_norte(NorteTuning.standard().cloud_from_level)
	body.meters.heat = 60.0
	assert_eq(_next(), &"heat_50_nublao_no_shade")
	body.meters.heat = 80.0
	assert_eq(_next(), &"heat_25_nublao_no_shade")


# al-caido-lo-suyo: whoever the guard holds can go under no roof nor into the water, whatever they burn with.
func test_solo_in_the_guards_hands_nobody_is_sent_under_a_roof() -> void:
	_start()
	body.set_captive(true)
	body.meters.heat = 60.0
	assert_eq(_next(), &"heat_50_preso")
	body.meters.heat = 80.0
	assert_eq(_next(), &"heat_25_preso")
	_strike()
	assert_eq(_next(), &"sunstroke_preso")
	body.meters.sunstroke = false
	body.meters.heat = 0.0
	body.inventory.add(&"aloe", 1)
	_burn()
	assert_eq(_next(), &"burnt_preso", "nor told to use what tied hands cannot")
	body.set_captive(false)
	assert_eq(_next(), &"", "a burn is told once")
	var lines := _lines()
	for key: StringName in [&"heat_50_preso", &"heat_25_preso", &"sunstroke_preso", &"burnt_preso"] as Array[StringName]:
		assert_eq(lines.count(key), 3, key)
		for line: DialogueLineData in lines.pool(key):
			for order: String in ["techo", "al agua", "chapuzón", "coco"]:
				assert_false(line.text_es.to_lower().contains(order), line.text_es)
			for order: String in ["roof", "into the water", "dip", "coconut"]:
				assert_false(line.text_en.to_lower().contains(order), line.text_en)


func test_solo_in_the_guards_hands_under_a_grey_sky_the_heat_goes_unsaid() -> void:
	_start()
	body.set_captive(true)
	session.sky.set_norte(NorteTuning.standard().cloud_from_level)
	body.meters.heat = 60.0
	assert_eq(_next(), &"", "they speak of a sun in sight")


func test_the_warning_of_a_stroke_under_a_grey_sky_comes_before_it() -> void:
	for line: DialogueLineData in _lines().pool(&"heat_25_nublao"):
		if line.text_es.contains("insolación"):
			assert_string_contains(line.text_es, "Viene")
			assert_string_contains(line.text_en, "coming")


# --- the visions wait for the body ---------------------------------------------------------------------

func _shell() -> GameShell:
	rig = PeopleRig.new(self, "test_la_ultima_lectura_cuerpo_solo")
	rig.before()
	var shell := rig.shell()
	session = shell.session
	body = session.body(1)
	body.set_physics_process(false)
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	return shell


func test_solo_the_visions_wait_until_the_stroke_was_read() -> void:
	var shell := _shell()
	await wait_process_frames(2)
	var hud := shell.hud
	hud.notice.clear()
	_hush()
	hud.meter_voices.tick(hud.meter_voices.tuning.settle_s + STEP_S)
	_strike()
	body.meters.force_vision()
	await wait_process_frames(4)
	assert_true(OwnVoice.has_bubble(session, 1), "the body says it")
	assert_eq(hud.notice.shown_text(), "", "and nothing else does meanwhile")
	hud.meter_voices.held = true
	_hush()
	await wait_process_frames(2)
	var told: String = hud.notice.shown_text()
	assert_true(_spanish(words.lines[&"seeing_things"]).has(told), "then what the eyes do: %s" % told)
	assert_almost_eq(hud.notice._for_s, HudNotice.read_s(told), 0.001, "for as long as it takes to read")


# cabos-de-los-textos: a phone at 30 pictures looks at the bars in one picture and lets the body speak in the next
# (PhoneThrift), and the stroke may come before either.
func test_solo_the_visions_wait_on_a_phone_that_takes_turns_too() -> void:
	for first: int in 2:
		var shell := _shell()
		await wait_process_frames(2)
		var hud := shell.hud
		hud.set_process(false)
		var thrift := PhoneThrift.new()
		thrift.take(hud.meters)
		thrift.take(hud.meter_voices)
		for _i: int in 2 + first:
			thrift.picture(1.0 / 30.0, true)
		hud.notice.clear()
		_hush()
		hud.meter_voices.tick(hud.meter_voices.tuning.settle_s + STEP_S)
		_strike()
		body.meters.force_vision()
		for picture: int in 4:
			thrift.picture(1.0 / 30.0, true)
			hud._process(1.0 / 30.0)
			assert_eq(hud.notice.shown_text(), "", "picture %d, whoever is first: %d" % [picture, first])
		assert_true(OwnVoice.has_bubble(session, 1), "the body says it")
		hud.meter_voices.held = true
		_hush()
		hud._process(1.0 / 30.0)
		assert_true(_spanish(words.lines[&"seeing_things"]).has(hud.notice.shown_text()), "then what the eyes do")
		thrift.picture(1.0 / 30.0, false)
		rig.after()
		rig = null


func test_solo_visions_that_are_over_are_not_told() -> void:
	var shell := _shell()
	await wait_process_frames(2)
	var hud := shell.hud
	hud.notice.clear()
	session.show_bubble(body, "Mira pa'llá.", null, 60.0)
	body.meters.force_vision()
	await wait_process_frames(3)
	assert_eq(hud.notice.shown_text(), "")
	body.meters.set_status(S.HALLUCINATING, false)
	body.meters.vision_left_s = 0.0
	body.meters.hallucinating = false
	await wait_process_frames(2)
	_hush()
	await wait_process_frames(3)
	assert_eq(hud.notice.shown_text(), "", "old news")


func _spanish(pairs: PackedStringArray) -> Array[String]:
	var out: Array[String] = []
	for i: int in range(0, pairs.size(), 2):
		out.append(pairs[i])
	return out


# --- the body under the rain, and at sea ---------------------------------------------------------------

func test_solo_nobody_melts_in_a_downpour() -> void:
	_start()
	session.sky.weather.start_weather(&"squall")
	body.meters.heat = 80.0
	for _time: int in 3:
		assert_eq(_next(), &"", "the rain is cooling them")
	session.sky.weather.start_weather(&"calm")
	body.meters.heat = 10.0
	assert_eq(_next(), &"")
	body.meters.heat = 60.0
	assert_eq(_next(), &"heat_50", "the sun is back")


func test_solo_thirsty_in_the_rain_they_look_for_something_to_catch_it_with() -> void:
	_start()
	session.sky.weather.start_weather(&"squall")
	body.meters.thirst = 45.0
	assert_eq(_next(), &"thirst_50_lloviendo")
	body.meters.thirst = 20.0
	assert_eq(_next(), &"thirst_25_lloviendo")
	body.meters.thirst = 0.0
	assert_eq(_next(), &"thirst_0_lloviendo")
	var catches := RegEx.create_from_string("(?i)(lona|recogedor)")
	for key: StringName in [&"thirst_50_lloviendo", &"thirst_25_lloviendo", &"thirst_0_lloviendo"]:
		assert_gte(_lines().count(key), 3, String(key))
		for line: DialogueLineData in _lines().pool(key):
			assert_not_null(catches.search(line.text_es), "%s: %s" % [line.id, line.text_es])
			assert_true(line.text_en.to_lower().contains("tarp") or line.text_en.contains("rain catcher"), "%s: %s" % [line.id, line.text_en])


# lo-que-hay-aqui: low spirits in the rain ask for no fire.
func test_solo_with_low_spirits_in_the_rain_they_ask_for_no_fire() -> void:
	_start()
	session.sky.weather.start_weather(&"squall")
	body.meters.morale = 45.0
	assert_eq(_next(), &"morale_50_lloviendo")
	body.meters.morale = 20.0
	assert_eq(_next(), &"morale_25_lloviendo")
	for key: StringName in [&"morale_50_lloviendo", &"morale_25_lloviendo"]:
		assert_gte(_lines().count(key), 3, String(key))
		for line: DialogueLineData in _lines().pool(key):
			assert_false(line.text_es.to_lower().contains("candela"), "%s: %s" % [line.id, line.text_es])
			assert_false(line.text_en.to_lower().contains("fire"), "%s: %s" % [line.id, line.text_en])


# lo-que-se-dice-y-lo-que-hay: a burn told under the rain speaks of a sun that is to come back.
func test_solo_a_burn_told_in_the_rain_has_no_sun_to_run_from() -> void:
	_start()
	session.sky.weather.start_weather(&"squall")
	body.meters.set_status(S.SUNBURN, true)
	assert_eq(_next(), &"burnt_lloviendo")
	assert_gte(_lines().count(&"burnt_lloviendo"), 3)
	for line: DialogueLineData in _lines().pool(&"burnt_lloviendo"):
		assert_string_contains(line.text_es.to_lower(), "sábila")
		assert_true(line.text_es.contains("cuando"), "shade once it is out again: %s" % line.text_es)
	# On an island with no shade it is still the water, and nobody is sent to look for a roof.
	var bar := GridTerrain.new()
	bar.fill_rect(Rect2i(-20, -20, 40, 40), T.BEACH)
	session.terrain = bar
	body.terrain = bar
	body.meters.set_status(S.SUNBURN, false)
	_next()
	body.meters.set_status(S.SUNBURN, true)
	assert_has([&"burnt_no_shade", &"burnt_nublao_no_shade"], _next())


func test_solo_at_sea_nobody_asks_for_a_well() -> void:
	_start()
	body.left_island = true
	# It rains there too, and no rain catcher goes along.
	session.sky.weather.start_weather(&"squall")
	body.meters.thirst = 45.0
	assert_eq(_next(), &"thirst_50_at_sea")
	body.meters.thirst = 20.0
	assert_eq(_next(), &"thirst_25_at_sea")
	body.meters.thirst = 0.0
	assert_eq(_next(), &"thirst_0_at_sea")
	for key: StringName in [&"thirst_50_at_sea", &"thirst_25_at_sea", &"thirst_0_at_sea"]:
		assert_gte(_lines().count(key), 3, String(key))
		for line: DialogueLineData in _lines().pool(key):
			# Nor for a drink from the bag: nobody drinks on a crossing (`ItemUser.Reason.AT_SEA`).
			for never: String in ["pozo", "recogedor", "lona", "bolsa"]:
				assert_false(line.text_es.to_lower().contains(never), "%s: %s" % [line.id, line.text_es])
			assert_false(line.text_en.contains("a well"), "%s: %s" % [line.id, line.text_en])


func test_solo_two_cries_of_one_thirst_are_not_in_one_breath() -> void:
	_start()
	body.meters.thirst = 0.0
	assert_eq(_next(1.0), &"thirst_0")
	body.meters.health = 45.0
	assert_eq(_next(6.0), &"", "the first was read a moment ago")
	assert_eq(_next(voices.tuning.cooldown_s), &"thirst_0", "and now again")


# A norte's grey sky does not cool anybody, at sea no more than ashore, but there is no sun to complain of.
func test_solo_at_sea_under_a_grey_sky_nobody_complains_of_the_sun() -> void:
	_start(T.DEEP)
	body.left_island = true
	session.sky.set_norte(NorteTuning.standard().cloud_from_level)
	body.meters.heat = 60.0
	assert_eq(_next(), &"heat_50_at_sea_nublao")
	var lines := _lines()
	for turn: int in lines.count(&"heat_50_at_sea_nublao"):
		assert_false(lines.line_for(&"heat_50_at_sea_nublao", 0, turn).text_es.contains("solazo"))


# A fire is what brings the boat: the word that one keeps you company waits until it has gone.
func test_solo_nobody_thinks_of_a_fire_with_the_guard_in_sight() -> void:
	_start()
	session.sky.start_at(DayClock.NIGHT_START_S + 5.0, 31)
	assert_true(session.climate.phase == DataEnums.DayPhase.NIGHT)
	var boat := session.spawn_creature(GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData, Vector2(300.0, 0.0))
	boat.set_physics_process(false)
	boat.state_id = PatrolRoute.State.LAP
	assert_eq(GuardSounds.guards_about(session), [boat] as Array[Creature])
	for _time: int in 8:
		assert_ne(_next(4.0), MeterLessons.ALONE, "it is out there")
	boat.state_id = PatrolRoute.State.AWAY
	assert_eq(GuardSounds.guards_about(session), [] as Array[Creature])
	var after: Array[StringName] = []
	for _time: int in 4:
		after.append(_next(4.0))
	assert_has(after, MeterLessons.ALONE, "now it is of use")


func test_no_two_last_cries_end_alike() -> void:
	for locale: String in ["es", "en"]:
		var ends: Dictionary[String, StringName] = {}
		for line: DialogueLineData in _lines().pool(&"thirst_0"):
			var end: String = " ".join(line.raw_in(locale).split(" ").slice(-3))
			assert_false(ends.has(end), "%s and %s: %s" % [line.id, ends.get(end, &""), end])
			ends[end] = line.id


func test_thirst_blames_no_sun() -> void:
	for line: DialogueLineData in _lines().pool(&"thirst_50"):
		assert_false(line.text_es.contains(" sol"), "%s is said at midnight too: %s" % [line.id, line.text_es])
		assert_false(line.text_en.contains("the sun"), "%s: %s" % [line.id, line.text_en])


# --- the still where a still can stand -----------------------------------------------------------------

func _carry_a_still() -> void:
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(MeterVoices.JUG_ID, 1)
	body.inventory.add(MeterVoices.NAILON_ID, 1)


func test_solo_nobody_plans_a_still_on_a_steel_deck_or_in_the_rain() -> void:
	_start(T.STEEL_DECK)
	_carry_a_still()
	body.meters.thirst = 45.0
	assert_eq(_next(), &"thirst_50", "the thirst, and no still on a buoy")
	assert_eq(_next(), &"")
	_stand_on(T.BEACH)
	session.sky.weather.start_weather(&"squall")
	assert_eq(_next(), &"", "nor in a downpour")
	session.sky.weather.start_weather(&"calm")
	assert_eq(_next(), MeterVoices.STILL_HINT_KEY, "it was kept for sand and sun")


func test_solo_nobody_plans_a_still_on_a_bar_that_goes_under() -> void:
	_start()
	_carry_a_still()
	var tide := TideKeeper.new()
	tide.name = TideKeeper.NAME
	tide.bar_floods = true
	tide.set_process(false)
	tide.set_physics_process(false)
	session.add_child(tide)
	body.meters.thirst = 45.0
	assert_eq(_next(), &"thirst_50")
	assert_eq(_next(), &"", "six minutes of sand")


func test_solo_the_still_is_explained_twice_a_run_and_not_on_every_cay() -> void:
	_start()
	_carry_a_still()
	var told: Array[StringName] = []
	voices.line_spoken.connect(func(_peer: int, key: StringName, line: StringName) -> void:
		if key == MeterVoices.STILL_HINT_KEY:
			told.append(line))
	for _island: int in 4:
		_stand_on(T.BEACH)
		body.meters.thirst = 100.0
		_next()
		body.meters.thirst = 45.0
		_next()
		_next()
	assert_eq(told.size(), 2, "each way once")
	assert_ne(told[0], told[-1])


# --- crabs, and no fire to stand by --------------------------------------------------------------------

func _notice() -> HudNotice:
	var row := (load("res://scenes/ui/hud_notice.tscn") as PackedScene).instantiate() as HudNotice
	row.set_process(false)
	add_child_autofree(row)
	return row


# What the row says as a wave leaves its nest under `weather_id`.
func _raid_under(weather_id: StringName) -> String:
	_start()
	var spawner := CreatureSpawner.new()
	spawner.stage = 1
	spawner.journey_index = 3
	session.add_child(spawner)
	spawner.setup(session, COAST_CAY)
	spawner.set_physics_process(false)
	spawner.spawn_permanent()
	body.global_position = IslandLayout.cell_center(spawner.built.solo_spawn)
	spawner.apply_phase(DataEnums.DayPhase.NIGHT)
	while spawner.raid.state == RaidDirector.Stage.WAITING:
		spawner.raid.step(0.5)
	var warning := RaidWarning.new()
	warning.set_process(false)
	add_child_autofree(warning)
	var row := _notice()
	warning.bind(session, row, 1)
	assert_true(warning.is_warning())
	session.sky.weather.start_weather(weather_id)
	while spawner.raid.state == RaidDirector.Stage.WARNING:
		spawner.raid.step(0.5)
	# They leave the nest with their own next thought.
	for raider: Creature in spawner.raid.raiders():
		raider.advance(STEP_S)
	row.clear()
	warning.step()
	var told: String = row.shown_text()
	remove_child(session)
	session.queue_free()
	return told


func test_solo_in_a_squall_the_crabs_send_nobody_to_the_fire() -> void:
	assert_eq(_raid_under(&"calm"), threat.raid_line("es"), "in dry weather water or fire")
	var told: String = _raid_under(&"squall")
	assert_eq(told, Habla.of_pair(threat.raid_rain_line, "es"))
	assert_string_contains(told, "¡Pa'l agua")
	assert_false(told.contains("a la candela"), told)


func test_solo_in_the_hurricane_the_crabs_send_nobody_into_the_sea() -> void:
	var told: String = _raid_under(&"huracan")
	assert_eq(told, Habla.of_pair(threat.raid_storm_line, "es"))
	assert_string_contains(told, "ciclón")
	assert_false(told.contains("Al agua") or told.contains("Pa'l agua"), told)


func test_every_way_of_the_crabs_in_bad_weather_says_what_can_be_done() -> void:
	var rain: Array[String] = [Habla.of_pair(threat.raid_rain_line, "es")]
	var storm: Array[String] = [Habla.of_pair(threat.raid_storm_line, "es")]
	for line: DialogueLineData in OtrosOjos.ways().pool(RaidWarning.RAIN_KEY):
		rain.append(line.text_es)
	for line: DialogueLineData in OtrosOjos.ways().pool(RaidWarning.STORM_KEY):
		storm.append(line.text_es)
	assert_gte(rain.size(), 2)
	for line: String in rain + storm:
		assert_string_contains(line.to_lower(), "cangrejo")
	for line: String in rain:
		assert_string_contains(line, "¡Pa'l agua")
	for line: String in storm:
		assert_string_contains(line.to_lower(), "palo")


## The bread line is the crabs'.
func test_the_bread_line_belongs_to_the_crabs() -> void:
	var crab := GameState.content.get_entry(&"creatures", &"raid_crab") as CreatureData
	assert_string_contains(crab.sight_line_es, "pan")
	for key: StringName in [&"morale_50", &"morale_25"]:
		for line: DialogueLineData in _lines().pool(key):
			assert_false(line.text_es.contains("cola del pan") or line.text_en.contains("bread line"), "%s: %s" % [line.id, line.text_es])


# --- the second king tide ------------------------------------------------------------------------------

func test_solo_the_second_king_tide_had_no_full_moon_last_night() -> void:
	_start()
	session.run_record.set_flag(MareaViva.FLAG)
	var built := IslandLayout.build(load("res://resources/islands/sandbar.tres") as IslandLayoutData)
	session.terrain = built.terrain
	body.terrain = built.terrain
	var keeper := TideKeeper.new()
	keeper.name = TideKeeper.NAME
	session.add_child(keeper)
	keeper.setup(session, built, 7)
	var viva := MareaViva.standard()
	var watch := MareaWatch.new()
	watch.set_process(false)
	add_child_autofree(watch)
	watch.bind(session, 1, null)
	var told: Array[String] = []
	for _day: int in 3:
		for seconds: float in [200.0, viva.from_s - viva.warn_s + 1.0]:
			session.climate.time_of_day_s = seconds
			keeper.step()
			watch.last_line = ""
			_hush()
			watch.step()
		told.append(watch.last_line)
	assert_eq(told[0], words.line(&"marea_viva_coming", "es"), "the moon was last night")
	for line: String in told.slice(1):
		assert_eq(line, words.line(&"marea_viva_again", "es"), "and nobody forgot it by the next day")


# It is told where it comes in: not on a raft that has left, and after a screen that would have hidden it.
func test_solo_the_king_tide_is_told_ashore_and_once_it_can_be_read() -> void:
	_start()
	session.run_record.set_flag(MareaViva.FLAG)
	var built := IslandLayout.build(load("res://resources/islands/sandbar.tres") as IslandLayoutData)
	session.terrain = built.terrain
	body.terrain = built.terrain
	var keeper := TideKeeper.new()
	keeper.name = TideKeeper.NAME
	session.add_child(keeper)
	keeper.setup(session, built, 7)
	var viva := MareaViva.standard()
	var watch := MareaWatch.new()
	watch.set_process(false)
	add_child_autofree(watch)
	watch.bind(session, 1, null)
	body.left_island = true
	session.climate.time_of_day_s = viva.from_s - viva.warn_s + 1.0
	keeper.step()
	assert_true(keeper.king_coming())
	watch.step()
	assert_eq(watch.last_line, "", "at sea it wets nobody's fire")
	body.left_island = false
	watch.screen_shown = true
	watch.step()
	assert_eq(watch.last_line, "", "nobody would read it")
	watch.screen_shown = false
	_hush()
	watch.step()
	assert_eq(watch.last_line, words.line(&"marea_viva_coming", "es"), "the first one, in the first one's words")
	watch.last_line = ""
	watch.step()
	assert_eq(watch.last_line, "", "once")


func test_no_way_of_the_second_king_tide_says_last_night() -> void:
	var ways: Array[String] = [words.line(&"marea_viva_again", "es")]
	var english: Array[String] = [words.line(&"marea_viva_again", "en")]
	for line: DialogueLineData in OtrosOjos.ways().pool(&"marea_viva_again"):
		ways.append(line.text_es)
		english.append(line.text_en)
	assert_gte(ways.size(), 2)
	for line: String in ways:
		assert_false(line.to_lower().contains("anoche"), line)
		assert_string_contains(line.to_lower(), "pa' las matas")
	for line: String in english:
		assert_false(line.to_lower().contains("last night"), line)
		assert_string_contains(line.to_lower(), "up by the palms")


# --- nothing on the line -------------------------------------------------------------------------------

func test_solo_an_empty_hook_is_told_in_other_words() -> void:
	var shell := _shell()
	await wait_process_frames(2)
	var ways: Array[String] = _spanish(words.lines[HandWork.NO_BITE])
	assert_eq(ways.size(), 3)
	var told: Array[String] = []
	for _time: int in 4:
		shell.hud.notice.clear()
		body.fished.emit(HandWork.NO_BITE)
		told.append(shell.hud.notice.shown_text())
	assert_eq(told, [ways[0], ways[1], ways[2], ways[0]] as Array[String], "by turns")
	for line: String in ways:
		assert_string_contains(line, "Dale otra vez.")
	shell.hud.notice.clear()
	body.fished.emit(HandWork.NO_ROOM)
	assert_eq(shell.hud.notice.shown_text(), words.line(HandWork.NO_ROOM, "es"), "the others as they were")


# --- the station's bread and the station's bag ---------------------------------------------------------

func test_the_stations_bag_goes_on_from_its_bread() -> void:
	var station := SinGasolinaTuning.standard()
	assert_string_contains(station.of_jabita("es", 0), "la misma agua con azúcar")
	assert_string_contains(station.of_jabita("en", 0), "the same sugar water")
	for nth: int in 3:
		assert_string_contains(station.of_party("es", nth), "agua con azúcar")
		assert_string_contains(station.of_party("en", nth), "sugar water")
		assert_string_contains(station.of_self(nth, "es").to_lower(), "agua con azúcar")
		assert_string_contains(station.of_self(nth, "en").to_lower(), "sugar water")


func test_caught_on_the_first_cay_the_officer_names_the_station() -> void:
	var read: int = 0
	for state: DialogueStateData in (load("res://resources/dialogue/beat_la_captura.tres") as DialogueData).states:
		for line: DialogueLineData in state.lines:
			if not String(line.id).begins_with("captura_primer_cayo"):
				continue
			read += 1
			assert_string_contains(line.text_es, "la unidad")
			assert_string_contains(line.text_en, "the station")
			assert_string_contains(line.text_es, "mismo")
	assert_eq(read, 4, "for one and for several, in two ways")
