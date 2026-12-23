extends GutTest
## la-candela-y-el-ciclon (audio "A fire is heard", "The hurricane is heard", "Lightning's mark is heard", "The
## island's own small sounds") with exactly 1 player, offline, on a flat test ground: each thing once and from its
## place, the loops that grow and stop, nothing for what an island already held, and nothing changed by
## listening. Sound only.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const PALM_SCENE: PackedScene = preload("res://scenes/levels/palm.tscn")
const TUNING: IslandSoundTuning = preload("res://resources/island_sounds.tres")
const T := DataEnums.Terrain
const P := DataEnums.DayPhase
const TILE: float = 16.0
const STEP_S: float = 0.1

## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var levels: Dictionary[StringName, float] = {}
	var pans: Dictionary[StringName, float] = {}
	## Each one-shot: [id, db, pan, pitch].
	var shots: Array[Array] = []

	func has_loop(id: StringName) -> bool:
		return bank.entry(id) != null and bank.entry(id).loop

	func set_loop_level(id: StringName, level: float) -> void:
		levels[id] = level

	func set_loop_pan(id: StringName, pan: float) -> void:
		pans[id] = pan

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db, 0.0, 1.0])

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, pitch: float = 1.0, _take: int = -1) -> void:
		shots.append([id, db, pan, pitch])

	func ids() -> Array[StringName]:
		var list: Array[StringName] = []
		for shot: Array in shots:
			list.append(shot[0])
		return list


var ground: GridTerrain
var session: CoopSession
var body: PlayerBody
var ear: Ear
var sounds: IslandSounds
## The sky the listener reads: the phase, the weather, the one on its way and the seconds until it is here.
var phase: int = P.DAY
var weather: StringName = &"brisa"
var coming: StringName = &""
var pending_in: float = -1.0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	phase = P.DAY
	weather = &"brisa"
	coming = &""
	pending_in = -1.0
	ground = GridTerrain.new()
	ground.default_terrain = T.BEACH
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.spawn_points = [Vector2(TILE / 2.0, TILE / 2.0)] as Array[Vector2]
	add_child_autofree(session)
	session.start()
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	ear = Ear.new()
	add_child_autofree(ear)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _listen() -> void:
	sounds = IslandSounds.new()
	sounds.out.audio = ear
	sounds.phase_source = func() -> DataEnums.DayPhase: return phase as DataEnums.DayPhase
	sounds.weather_source = func() -> StringName: return weather
	sounds.pending_source = func() -> StringName: return coming
	sounds.pending_in_source = func() -> float: return pending_in
	add_child_autofree(sounds)
	sounds.set_process(false)
	sounds.bind(session, CoopSession.HOST_ID)


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		sounds.step(STEP_S)


# What was heard since the last look.
func _heard() -> Array[StringName]:
	var list: Array[StringName] = ear.ids()
	ear.shots.clear()
	return list


func _level(id: StringName) -> float:
	return ear.levels.get(id, 0.0)


func _at(tiles: float) -> Vector2:
	return body.global_position + Vector2(tiles * TILE, 0.0)


# A fire built `tiles` east of the player by the host's own path, its clock turned by the test.
func _fire(tiles: float) -> Fire:
	var recipe := GameState.content.get_entry(&"recipes", &"fire") as RecipeData
	var fire := session.spawn_structure(recipe, session.to_local(_at(tiles))) as Fire
	fire.set_physics_process(false)
	fire.roast.set_physics_process(false)
	return fire


# --- the data -----------------------------------------------------------------------------------

func test_every_sound_it_names_is_in_the_bank_and_the_numbers_hold() -> void:
	assert_eq(TUNING.problems(), PackedStringArray())
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	var loops: Array[StringName] = [TUNING.fire_id, TUNING.storm_howl_id]
	for property: Dictionary in TUNING.get_property_list():
		if int(property["type"]) != TYPE_STRING_NAME or not String(property["name"]).ends_with("_id"):
			continue
		var id: StringName = TUNING.get(property["name"])
		var entry: SoundData = bank.entry(id)
		assert_not_null(entry, "%s: %s" % [property["name"], id])
		if entry != null:
			assert_eq(entry.loop, loops.has(id), "%s" % id)


func test_a_fire_is_full_beside_you_and_gone_across_the_beach() -> void:
	assert_eq(TUNING.fire_level(0.0), 1.0)
	assert_eq(TUNING.fire_level(TUNING.fire_near_tiles), 1.0)
	assert_eq(TUNING.fire_level(TUNING.fire_hear_tiles), 0.0)
	assert_eq(TUNING.fire_level(INF), 0.0, "no fire at all")
	assert_between(TUNING.fire_level(5.0), 0.1, 0.6)


# --- fires --------------------------------------------------------------------------------------

func test_a_lone_players_fire_catches_crackles_and_is_stamped_out() -> void:
	_listen()
	_run(3.0)
	assert_eq(_heard(), [] as Array[StringName])
	var fire := _fire(2.0)
	_run(0.2)
	assert_eq(_heard(), [&"fire_catch"] as Array[StringName])
	assert_eq(_level(&"fire_crackle"), 1.0, "it burns beside you")
	assert_gt(float(ear.pans[&"fire_crackle"]), 0.0, "on the side it stands")
	body.global_position = fire.global_position + Vector2(-20.0 * TILE, 0.0)
	_run(0.2)
	assert_eq(_level(&"fire_crackle"), 0.0, "out of earshot")
	body.global_position = fire.global_position + Vector2(-2.0 * TILE, 0.0)
	fire.put_out()
	_run(0.2)
	assert_eq(_heard(), [&"fire_stamp"] as Array[StringName])
	assert_eq(_level(&"fire_crackle"), 0.0, "out")
	_run(1.0)
	assert_eq(_heard(), [] as Array[StringName], "once")


func test_a_fire_burning_low_asks_for_wood_and_takes_it() -> void:
	_listen()
	_run(3.0)
	var fire := _fire(1.0)
	_run(0.2)
	_heard()
	fire.advance(fire.burn_left_s - fire.tuning.fire_low_s + 0.5)
	_run(0.2)
	assert_eq(_heard(), [&"fire_low"] as Array[StringName])
	body.inventory.add(fire.tuning.fire_feed_item_id, 1)
	assert_true(fire.feed(body), "fed")
	_run(0.2)
	assert_eq(_heard(), [&"fire_feed"] as Array[StringName])


func test_a_squall_drowns_a_fire() -> void:
	_listen()
	_run(3.0)
	var fire := _fire(1.0)
	_run(0.2)
	_heard()
	weather = &"squall"
	fire.put_out()
	sounds.step(STEP_S)
	assert_true(_heard().has(&"stove_hiss"), "it hisses out")


func test_what_goes_on_the_sticks_and_in_the_pot() -> void:
	_listen()
	_run(3.0)
	var fire := _fire(1.0)
	_run(0.2)
	_heard()
	fire.roast.item_id = &"fish_raw"
	fire.roast.count = 1
	_run(0.2)
	assert_eq(_heard(), [&"sizzle_on"] as Array[StringName])
	fire.roast.cooked = true
	_run(0.2)
	assert_eq(_heard(), [&"roast_ready"] as Array[StringName])
	fire.roast.count = 0
	fire.roast.cooked = false
	fire.pot.stew = "fish_raw"
	_run(0.2)
	assert_eq(_heard(), [&"drop_plop"] as Array[StringName], "a piece into the pot, and the sticks taken off in silence")


func test_a_fire_the_island_already_held_only_crackles() -> void:
	_fire(2.0)
	_listen()
	_run(3.0)
	assert_eq(_heard(), [] as Array[StringName], "nobody lit it now")
	assert_eq(_level(&"fire_crackle"), 1.0)


# --- the storm ----------------------------------------------------------------------------------

func test_the_hurricane_is_warned_howls_and_lets_go() -> void:
	_listen()
	_run(3.0)
	coming = &"huracan"
	pending_in = 150.0
	_run(0.2)
	assert_eq(_heard(), [&"cyclone_warn"] as Array[StringName])
	assert_eq(_level(&"cyclone_howl"), 0.0, "far off yet")
	pending_in = 10.0
	_run(0.2)
	assert_between(_level(&"cyclone_howl"), 0.05, TUNING.storm_near_level, "it is coming")
	coming = &""
	weather = &"huracan"
	_run(0.2)
	assert_eq(_level(&"cyclone_howl"), 1.0, "it is here")
	_run(30.0)
	var gusts: int = _heard().count(&"gust")
	assert_between(gusts, 2, 7, "gusts, with gaps between")
	weather = &"brisa"
	_run(0.2)
	assert_eq(_heard(), [&"cyclone_gone"] as Array[StringName])
	assert_eq(_level(&"cyclone_howl"), 0.0)
	_run(20.0)
	assert_eq(_heard(), [] as Array[StringName], "no more gusts")


# a-su-tiempo: the gust one sees cross the screen is the one heard.
func test_a_gust_that_is_drawn_is_the_one_heard() -> void:
	_listen()
	_run(3.0)
	weather = &"squall"
	_run(TUNING.gust_gap_s.x + 0.2)
	assert_eq(_heard(), [&"gust"] as Array[StringName], "none is drawn yet: the dice blow")
	var storm := StormOverlay.new()
	storm.set_process(false)
	add_child_autofree(storm)
	# From the dice's next gust on: they leave more time to the one after than two drawn ones need between them.
	assert_gt(TUNING.gust_gap_s.x, TUNING.gust_drawn_s.x)
	var waited_s: float = 0.0
	while _heard().is_empty() and waited_s < TUNING.gust_gap_s.y + 1.0:
		_run(0.1)
		waited_s += 0.1
	_run(TUNING.gust_drawn_s.x)
	assert_eq(_heard(), [] as Array[StringName])
	storm.gust_rose.emit(0.6)
	assert_eq(_heard(), [&"gust"] as Array[StringName], "as it is seen")
	storm.gust_rose.emit(0.6)
	assert_eq(_heard(), [] as Array[StringName], "the sky runs while one sleeps: not one on another")
	_run(TUNING.gust_drawn_s.y - 0.5)
	assert_eq(_heard(), [] as Array[StringName], "the dice wait for the next one drawn")
	_run(1.0)
	assert_eq(_heard(), [&"gust"] as Array[StringName], "none came (the flashes turned down): the dice blow again")
	weather = &"brisa"
	_run(0.2)
	storm.gust_rose.emit(0.6)
	assert_eq(_heard(), [] as Array[StringName])


func test_the_bed_under_the_hurricane_is_a_storms_and_the_norte_builds_the_wind() -> void:
	var bank: SoundBank = ear.bank
	assert_true(RunAmbience.is_squall(&"huracan", bank), "wind, rain and thunder")
	var storm: Dictionary[StringName, float] = RunAmbience.levels(false, P.DAY, true, bank)
	assert_eq(storm[&"rain"], bank.rain_level)
	assert_eq(storm[&"birds_day"], 0.0, "no bird sings in it")
	var last: float = RunAmbience.levels(false, P.DAY, false, bank)[&"wind"]
	assert_eq(last, 0.0, "a calm day")
	for level: int in [1, 2, 3]:
		var wind: float = RunAmbience.levels(false, P.DAY, false, bank, false, false, level)[&"wind"]
		assert_gt(wind, last, "norte %d" % level)
		last = wind
	assert_eq(RunAmbience.levels(false, P.DAY, false, bank, false, false, 9)[&"wind"], last, "no level past the last")
	assert_eq(RunAmbience.levels(true, P.DAY, false, bank, false, false, 3)[&"wind"], bank.wind_crossing, "at sea the crossing's own")


# --- lightning ----------------------------------------------------------------------------------

func test_the_ground_crackles_where_the_bolt_will_fall_and_burns_after() -> void:
	var keeper := LightningKeeper.new()
	keeper.name = LightningKeeper.NAME
	session.add_child(keeper)
	keeper.setup(session, GameState.content.get_entry(&"weather", &"rayos") as WeatherData, [] as Array[Vector2], Vector2i(40, 30), 1)
	keeper.set_process(false)
	_listen()
	_run(3.0)
	var point: Vector2 = session.to_local(_at(4.0))
	keeper.marked.emit(point, 1)
	assert_eq(ear.shots.size(), 1)
	assert_eq(ear.shots[0][0], &"ground_crackle")
	assert_gt(float(ear.shots[0][2]), 0.0, "from the side it will fall")
	_heard()
	keeper.fell.emit(point, 1)
	_run(TUNING.scorch_after_s - 0.2)
	assert_eq(_heard(), [] as Array[StringName], "the thunder first")
	_run(0.5)
	assert_eq(_heard(), [&"scorch"] as Array[StringName])
	keeper.marked.emit(session.to_local(_at(60.0)), 2)
	assert_eq(_heard(), [] as Array[StringName], "too far off to hear")


# --- the rest of the island ---------------------------------------------------------------------

func test_a_palm_shakes_before_its_coconut_and_the_coconut_has_its_own_thud() -> void:
	var palm := PALM_SCENE.instantiate() as Palm
	palm.coconuts = 2
	palm.position = session.to_local(_at(3.0))
	session.add_child(palm)
	var keeper := CocoDrops.furnish(session, [palm] as Array[Palm], [Vector2i(3, 0)] as Array[Vector2i], ground, 1)
	keeper.set_physics_process(false)
	_listen()
	_run(3.0)
	keeper.drop_warned.emit(0, session.to_local(_at(2.0)), 1.0)
	assert_eq(_heard(), [&"palm_shake"] as Array[StringName])
	assert_eq(CocoDropTuning.standard().land_sound_id, &"coco_thud")


func test_a_wells_bucket_goes_down_and_comes_up_and_its_rope_is_mended() -> void:
	var well := Well.new()
	well.position = session.to_local(_at(1.0))
	session.add_child(well)
	well.set_physics_process(false)
	well.broken = true
	_listen()
	_run(0.5)
	assert_eq(_heard(), [] as Array[StringName], "found as it was")
	well.broken = false
	_run(0.2)
	assert_eq(_heard(), [&"rope_tie"] as Array[StringName])
	well.bucket_up = false
	_run(0.2)
	assert_eq(_heard(), [&"well_down"] as Array[StringName])
	well.bucket_up = true
	_run(0.2)
	assert_eq(_heard(), [&"well_up"] as Array[StringName])


func test_night_falls_once_a_night_and_not_on_the_moment_you_land() -> void:
	phase = P.NIGHT
	_listen()
	_run(3.0)
	assert_eq(_heard(), [] as Array[StringName], "landed at night")
	phase = P.DAY
	_run(1.0)
	phase = P.NIGHT
	_run(5.0)
	assert_eq(_heard(), [&"night_falls"] as Array[StringName])


func test_the_cave_drips_only_inside_and_the_casuarinas_wait_for_the_wind() -> void:
	var cave: PlaceVoice = (GameState.content.get_entry(&"pois", &"limestone_cave") as PoiData).voice
	var grove: PlaceVoice = (GameState.content.get_entry(&"pois", &"casuarinas") as PoiData).voice
	assert_eq(cave.problems(), PackedStringArray())
	assert_eq(grove.problems(), PackedStringArray())
	assert_eq(cave.reach(1.0), 1.0)
	assert_eq(cave.reach(cave.hear_tiles), 0.0)
	assert_eq(PlaceVoice.new().reach(500.0), 1.0, "any other place as far as any cue")
	var speaker := PlaceSpeaker.make(grove)
	session.add_child(speaker)
	speaker.global_position = _at(1.0)
	var world := WorldSounds.new()
	world.audio = ear
	world.phase_source = func() -> DataEnums.DayPhase: return P.DAY
	world.weather_source = func() -> StringName: return weather
	var norte: Array[int] = [0]
	world.norte_source = func() -> int: return norte[0]
	add_child_autofree(world)
	world.set_process(false)
	world.bind(session, CoopSession.HOST_ID)
	weather = &"calm"
	world.step(STEP_S)
	var calm: float = _level(&"casuarinas")
	weather = &"brisa"
	world.step(STEP_S)
	assert_gt(calm, 0.0, "a whisper in the calm")
	assert_almost_eq(_level(&"casuarinas") / calm, db_to_linear(-grove.calm_db), 0.01, "they sing in the wind")
	weather = &"calm"
	world.step(STEP_S)
	assert_almost_eq(_level(&"casuarinas"), calm, 0.001)
	norte[0] = 1
	world.step(STEP_S)
	assert_almost_eq(_level(&"casuarinas") / calm, db_to_linear(-grove.calm_db), 0.01, "and as the norte comes in")


func test_a_wick_lamp_catches_and_the_lighthouse_lamp_comes_back() -> void:
	var bank: SoundBank = ear.bank
	for pair: Array in [[&"lighthouse_tower", &"great_lamp"], [&"mastil_de_la_boya", &"fire_light"], [&"casco_carguero", &"fire_light"]]:
		var lamp: GeneratorData = (GameState.content.get_entry(&"pois", pair[0]) as PoiData).generator
		assert_eq(lamp.started_id, pair[1], "%s" % pair[0])
		assert_not_null(bank.entry(lamp.started_id))


func test_stirring_and_boiling_are_heard_while_they_are_held() -> void:
	var work: WorkFxTuning = load("res://resources/work_fx_tuning.tres") as WorkFxTuning
	var sound_of: Dictionary[StringName, StringName] = {}
	for row: WorkFxRow in work.rows:
		for prompt: StringName in row.prompt_ids:
			sound_of[prompt] = row.sound_id
	assert_eq(sound_of.get(Caldero.PROMPT_COOK), &"pot_stir")
	assert_eq(sound_of.get(Caldero.PROMPT_DISTIL), &"pot_bubble")
	assert_eq(sound_of.get(&"put_out"), &"work_sand")


func test_listening_changes_nothing_and_goes_quiet_when_it_goes() -> void:
	var fire := _fire(1.0)
	_listen()
	var left: float = fire.burn_left_s
	var health: float = body.meters.health
	weather = &"huracan"
	_run(5.0)
	assert_eq(fire.burn_left_s, left)
	assert_eq(body.meters.health, health)
	assert_gt(_level(&"cyclone_howl"), 0.0)
	sounds.out.hush()
	for id: StringName in ear.levels:
		assert_eq(ear.levels[id], 0.0, "%s" % id)
