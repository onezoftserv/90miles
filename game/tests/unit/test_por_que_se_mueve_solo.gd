extends GutTest
## por-que-se-mueve with exactly 1 player, offline: the words beside the meters over the player's real body
## (the ground, the hour, the fire, the work), and what the character says once of how their body works
## (ui-shell "Why a meter moves", "The rules of the meters are said"). One test has a friend down beside them.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")
const M := DataEnums.Meter
const STEP_S: float = 0.1
const LAND: Vector2i = Vector2i(8, 2)

var session: CoopSession
var ground: GridTerrain
var body: PlayerBody
var hud: MetersHud
var voices: MeterVoices


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	var holder := Node.new()
	add_child_autofree(holder)
	ground = GridTerrain.new()
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.climate = ClimateState.new()
	holder.add_child(session)
	session.start()
	await wait_process_frames(2)
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	body.global_position = session.to_global(IslandLayout.cell_center(LAND))
	hud = HUD_SCENE.instantiate() as MetersHud
	add_child_autofree(hud)
	hud.set_process(false)
	hud.bind(body.meters)
	voices = MeterVoices.new()
	add_child_autofree(voices)
	voices.set_process(false)
	voices.bind(session)
	voices.tick(voices.tuning.settle_s + 0.1)
	watch_signals(voices)
	_hour(DataEnums.DayPhase.DAWN, 0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _hour(phase: DataEnums.DayPhase, time_s: float, midday: bool = false) -> void:
	session.climate.phase = phase
	session.climate.time_of_day_s = time_s
	session.climate.midday = midday


# The meters' rules, the HUD and the voices together for `seconds`. Returns the keys said, in order.
func _live(seconds: float, move: Vector2 = Vector2.ZERO, run: bool = false) -> Array[StringName]:
	var said: Array[StringName] = []
	var before: int = get_signal_emit_count(voices, "line_spoken")
	for i: int in roundi(seconds / STEP_S):
		body.intent = MoveIntent.create(move, run, false, false)
		body.advance(STEP_S)
		body._tick_meters(STEP_S)
		hud.step(STEP_S)
		voices.tick(STEP_S)
		if get_signal_emit_count(voices, "line_spoken") > before:
			before = get_signal_emit_count(voices, "line_spoken")
			said.append(get_signal_parameters(voices, "line_spoken")[1])
			var bubble := body.get_node_or_null(^"SpeechBubble")
			if bubble != null:
				bubble.free()
	return said


func _fire_beside() -> Fire:
	var fire := FIRE_SCENE.instantiate() as Fire
	session.add_child(fire)
	fire.set_physics_process(false)
	fire.global_position = body.global_position + Vector2(24.0, 0.0)
	fire.burn_s = 100.0
	fire._burn()
	return fire


func test_solo_the_sun_and_the_roof() -> void:
	_hour(DataEnums.DayPhase.DAY, 200.0, true)
	_live(5.0)
	assert_eq(hud.why_key(M.THIRST), MeterWhy.SUN)
	assert_eq(hud.why_key(M.HEAT), MeterWhy.SUN)
	# The same noon, under a roof.
	ground.set_shaded(Rect2i(LAND, Vector2i.ONE))
	_live(7.0)
	assert_eq(hud.why_key(M.THIRST), &"", "its own pace again")
	assert_eq(hud.why_key(M.HEAT), &"")


# a-solas made whoever is alone in the run thirstier at rest: two arrows with no word stayed on for the Mecánico for ever.
func test_solo_out_of_the_sun_the_second_arrow_goes_with_the_word() -> void:
	body.background_id = &"mecanico"
	var arrows := hud.bar_for(M.THIRST).trend_mark
	_hour(DataEnums.DayPhase.DAY, 100.0)
	_live(6.0)
	assert_eq(arrows.mark, MeterTrend.Mark.DOWN_FAST)
	ground.set_shaded(Rect2i(LAND, Vector2i.ONE))
	_live(8.0)
	assert_almost_eq(hud._trends[M.THIRST].rate(), -0.13, 0.001, "a fifth more for being alone, and his own wear")
	assert_eq(arrows.mark, MeterTrend.Mark.DOWN)
	assert_eq(hud.why_key(M.THIRST), &"")
	# Somebody comes in, and it is a party's thirst again, with a party's arrows.
	session._add_player(2)
	session.body(2).set_physics_process(false)
	_live(1.0)
	assert_almost_eq(hud._trends[M.THIRST].fast_per_s, body.meters.tuning.thirst_per_s * 1.5 * MeterTrend.SLACK, 0.0001)


func test_solo_cooking_at_noon() -> void:
	_hour(DataEnums.DayPhase.DAY, 200.0, true)
	ground.set_shaded(Rect2i(LAND, Vector2i.ONE))
	var fire := _fire_beside()
	for i: int in 60:
		FireHeat.warm(fire, session.climate, STEP_S)
		_live(STEP_S)
	assert_eq(hud.why_key(M.HEAT), MeterWhy.FIRE, "one fire under a roof heats, and says so")
	fire.free()


func test_solo_sea_water_is_said_once_the_rate_has_settled() -> void:
	_hour(DataEnums.DayPhase.DAY, 100.0)
	_live(6.0)
	ground.set_shaded(Rect2i(LAND, Vector2i.ONE))
	body.meters.set_status(DataEnums.Status.POISON, true)
	for i: int in 40:
		_live(STEP_S)
		assert_false(hud.why_key(M.THIRST) in [MeterWhy.SALT, MeterWhy.POISON], "whoever has just left the sun has drunk nothing")
	body.meters.set_status(DataEnums.Status.POISON, false)
	var cup := GameState.content.get_entry(&"items", &"seawater_cup") as ItemData
	for use: ItemUseData in cup.uses:
		for effect: EffectData in use.effects:
			if effect.meter == M.THIRST and effect.amount < 0.0:
				body.meters.add_over_time(effect.meter, effect.amount, effect.duration_s)
	_live(9.0)
	assert_eq(hud.why_key(M.THIRST), MeterWhy.SALT)
	assert_eq(hud.why_tags().word_of(M.THIRST), "sal")


# The old word stays until the new one has settled: the plate never blinks out between the two.
func test_solo_the_salt_takes_the_place_of_the_sun() -> void:
	_hour(DataEnums.DayPhase.DAY, 100.0)
	_live(6.0)
	assert_eq(hud.why_key(M.THIRST), MeterWhy.SUN)
	body.meters.add_over_time(M.THIRST, -30.0, 120.0)
	var words: Array[StringName] = [MeterWhy.SUN]
	for i: int in roundi(9.0 / STEP_S):
		_live(STEP_S)
		if hud.why_key(M.THIRST) != words.back():
			words.append(hud.why_key(M.THIRST))
	assert_eq(words, [MeterWhy.SUN, MeterWhy.SALT] as Array[StringName])


func test_solo_a_lone_musico_reads_that_it_is_the_music() -> void:
	body.background_id = &"musico"
	body.meters.morale = 40.0
	var fire := _fire_beside()
	_live(5.0)
	assert_eq(MeterWhy.word(hud.why_key(M.MORALE), "es"), "candela")
	var sabor := Sabor.of(body)
	sabor.auto = false
	sabor.value = sabor.tuning.max_value
	assert_true(sabor.play())
	for i: int in 50:
		sabor.step(STEP_S)
		_live(STEP_S)
	assert_eq(hud.why_key(M.MORALE), MeterWhy.MUSIC)
	# At the dominoes one hears it too; asleep it is the sleep that gives the strength.
	assert_eq(Sabor.heard_by(body).id, &"bolero")
	body.meters.energy = 60.0
	for row: Array in [[PlayerBody.REST_TABLE, MeterWhy.MUSIC], [PlayerBody.REST_SLEEP, &""]]:
		body.rest_state = row[0]
		assert_eq(MeterWhy.of(body.meters, body).reason(M.ENERGY, MeterTrend.Mark.UP, 0.3), row[1])
	body.rest_state = 0
	body.meters.dead = true
	assert_null(Sabor.heard_by(body), "nobody plays on from the dead")
	body.meters.dead = false
	fire.free()


func test_solo_the_hurricane_lets_a_tired_player_lie_down() -> void:
	_hour(DataEnums.DayPhase.DAY, RestTuning.standard().siesta_end_s + 10.0)
	assert_false(MeterWhy._may_lie_down(body))
	var storm := HurricaneKeeper.new()
	storm.name = HurricaneKeeper.NAME
	session.add_child(storm)
	storm.set_process(false)
	storm.set_physics_process(false)
	var data := GameState.content.get_entry(&"weather", &"huracan") as WeatherData
	assert_not_null(data)
	var states: Array[WeatherData] = [GameState.content.get_entry(&"weather", &"calm") as WeatherData, data]
	var sky := WorldSky.new(states, load(WorldSky.TUNING_PATH) as DayCycleTuning)
	storm._sky = sky
	storm.weather = data
	assert_false(MeterWhy._may_lie_down(body), "not while the sky is only what it is")
	sky.weather.current = data
	assert_true(storm.is_blowing())
	assert_true(MeterWhy._may_lie_down(body), "the rest button offers to wait it out")
	storm.free()


func test_two_friends_one_down_near_and_far() -> void:
	_hour(DataEnums.DayPhase.DAY, 100.0)
	body.meters.morale = 60.0
	session._add_player(2)
	var friend := session.body(2)
	friend.player_input.enabled = false
	friend.set_physics_process(false)
	friend.meters.solo = false
	friend.meters.add(M.HEALTH, -friend.meters.health)
	assert_true(friend.meters.downed)
	friend.global_position = body.global_position + Vector2(3.0 * PlayerBody.TILE_SIZE, 0.0)
	_live(6.0)
	assert_eq(hud.why_key(M.MORALE), &"", "beside them their company gives half of it back: too slow for an arrow")
	friend.global_position = body.global_position + Vector2(7.0 * PlayerBody.TILE_SIZE, 0.0)
	_live(6.0)
	assert_eq(hud.why_key(M.MORALE), MeterWhy.FALLEN)
	assert_eq(hud.why_tags().word_of(M.MORALE), "cayó alguien")


func test_solo_what_to_do_stays_lit() -> void:
	body.meters.health = 60.0
	body.meters.hunger = 40.0
	_live(WhyTags.FRESH_S + 3.0)
	assert_eq(hud.why_key(M.HEALTH), MeterWhy.EAT)
	assert_eq(hud.why_tags().color_of(M.HEALTH), HudStyle.CREAM, "it is there to be done, so it never goes quiet")


func test_solo_running_and_getting_the_breath_back() -> void:
	_hour(DataEnums.DayPhase.DAY, RestTuning.standard().siesta_start_s)
	body.meters.energy = 90.0
	_live(4.0, Vector2.RIGHT, true)
	assert_eq(hud.why_key(M.ENERGY), MeterWhy.RUN)
	body.global_position = session.to_global(IslandLayout.cell_center(LAND))
	body.meters.energy = 15.0
	_live(4.0)
	assert_eq(hud.why_key(M.ENERGY), &"", "the breath has not come yet")
	var said := _live(8.0)
	assert_eq(hud.why_key(M.ENERGY), MeterWhy.BREATH)
	said.append_array(_live(25.0))
	assert_almost_eq(body.meters.energy, body.meters.tuning.breather_energy_cap, 0.01)
	assert_eq(hud.why_key(M.ENERGY), MeterWhy.EAT_OR_SLEEP, "that is all standing still gives")
	assert_true(said.has(MeterLessons.BREATH), "and they say so: %s" % [said])
	_hour(DataEnums.DayPhase.DAY, RestTuning.standard().siesta_end_s + 10.0)
	_live(1.0)
	assert_eq(hud.why_key(M.ENERGY), MeterWhy.EAT, "at an hour when the rest key says no, a meal")
	body.meters.energy = 10.0
	assert_false(_live(45.0).has(MeterLessons.BREATH), "once a run")


func test_solo_a_meal_is_not_the_breath() -> void:
	body.meters.energy = body.meters.tuning.breather_energy_cap - 3.0
	var said := _live(1.0)
	body.meters.gain_energy(10.0)
	said.append_array(_live(12.0))
	assert_false(said.has(MeterLessons.BREATH), "eating is not catching one's breath: %s" % [said])


func test_solo_alone_in_the_dark_and_by_a_fire() -> void:
	_hour(DataEnums.DayPhase.NIGHT, DayClock.NIGHT_START_S)
	var said := _live(12.0)
	assert_eq(hud.why_key(M.MORALE), MeterWhy.ALONE)
	assert_true(hud.bar_for(M.MORALE).visible)
	assert_eq(said, [MeterLessons.ALONE] as Array[StringName])
	_fire_beside()
	_live(4.0)
	assert_ne(hud.why_key(M.MORALE), MeterWhy.ALONE, "a fire keeps them company")


# lo-que-hay-aqui: "a fire would do me good" is no use while the rain puts every fire out.
func test_solo_nobody_thinks_of_a_fire_in_the_rain() -> void:
	_hour(DataEnums.DayPhase.NIGHT, DayClock.NIGHT_START_S)
	session.climate.rain = true
	assert_does_not_have(_live(12.0), MeterLessons.ALONE)
	session.climate.rain = false
	assert_has(_live(12.0), MeterLessons.ALONE, "it is said once the rain has stopped")


func test_solo_the_body_says_what_it_needs_to_mend() -> void:
	body.meters.health = 60.0
	body.meters.hunger = 40.0
	var said := _live(15.0)
	assert_eq(hud.why_key(M.HEALTH), MeterWhy.EAT)
	assert_true(said.has(MeterLessons.HUNGRY), str(said))
	assert_almost_eq(body.meters.health, 60.0, 0.01)
	body.meters.hunger = 80.0
	said = _live(20.0)
	assert_eq(hud.why_key(M.HEALTH), MeterWhy.HEAL)
	assert_eq(hud.why_key(M.HUNGER), MeterWhy.HEAL, "and what it costs")
	assert_true(said.has(MeterLessons.MENDING), str(said))
	assert_gt(body.meters.health, 61.0)
	body.meters.thirst = 30.0
	said = _live(15.0)
	assert_eq(hud.why_key(M.HEALTH), MeterWhy.DRINK)
	assert_true(said.has(MeterLessons.THIRSTY), str(said))


func test_solo_what_it_lacks_is_said_again_on_the_next_island() -> void:
	body.meters.health = 60.0
	body.meters.hunger = 40.0
	assert_true(_live(15.0).has(MeterLessons.HUNGRY))
	assert_false(_live(15.0).has(MeterLessons.HUNGRY), "once here")
	var next := GridTerrain.new()
	session.terrain = next
	body.terrain = next
	assert_true(_live(15.0).has(MeterLessons.HUNGRY), "and once where they land next")


func test_solo_nobody_stops_to_say_it_in_the_water() -> void:
	ground.default_terrain = DataEnums.Terrain.DEEP
	body.meters.energy = 0.0
	assert_false(_live(4.0).has(MeterLessons.SPENT), "in the water it is getting out that matters")


func test_solo_out_of_strength_ashore() -> void:
	body.meters.energy = 0.0
	var said := _live(2.0, Vector2.RIGHT)
	assert_true(said.has(MeterLessons.SPENT), str(said))
	assert_false(_live(3.0, Vector2.RIGHT).has(MeterLessons.SPENT), "once, until there is some again")
	body.global_position = session.to_global(IslandLayout.cell_center(LAND))
	_live(30.0)
	assert_gt(body.meters.energy, MeterLessons.SOME_ENERGY)
	body.meters.energy = 0.0
	assert_true(_live(2.0, Vector2.RIGHT).has(MeterLessons.SPENT), "and again when it happens again")


func test_solo_nobody_talks_in_their_sleep() -> void:
	body.rest_state = PlayerBody.REST_SLEEP
	body.meters.hunger = 45.0
	assert_eq(_live(5.0), [] as Array[StringName])
	body.rest_state = 0
	assert_eq(_live(5.0), [&"hunger_50"] as Array[StringName], "said on waking")


func test_solo_every_lesson_has_its_lines_in_both_languages() -> void:
	var at_sea: Array[StringName] = [&"energy_50_at_sea", &"energy_25_at_sea", &"health_50_at_sea", &"health_25_at_sea", &"morale_50_at_sea", &"morale_25_at_sea", &"bleeding_at_sea", &"bleeding_in_water_at_sea", &"poisoned_at_sea", &"heat_50_at_sea", &"heat_50_at_sea_nublao", &"heat_25_at_sea", &"swim_first_at_sea", &"burnt_at_sea", &"sunstroke_at_sea", &"stung_at_sea"]
	for key: StringName in MeterLessons.KEYS + at_sea:
		assert_gte(voices.lines.count(key), 3, String(key))
		for turn: int in voices.lines.count(key):
			var line: DialogueLineData = voices.lines.line_for(key, 0, turn)
			assert_false(line.text_es.is_empty(), String(line.id))
			assert_false(line.text_en.is_empty(), String(line.id))
			assert_ne(line.text_es, line.text_en, String(line.id))
			assert_lte(line.text_es.length(), 80, String(line.id))
			if at_sea.has(key):
				# Said on a raft, a boat, a board, a turtle and by whoever swims the whole way.
				# And nothing in the bag can be used there: no cure, no meal, no fire is sent for.
				for word: String in ["balsa", "bordo", "bote", "raft", "aboard", "sábila", "aloe", "noni", "candela", "fire"]:
					assert_false((line.text_es + line.text_en).to_lower().contains(word), "%s: %s" % [line.id, word])
