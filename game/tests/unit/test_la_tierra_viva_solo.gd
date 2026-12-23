extends GutTest
## la-tierra-viva (art-pass "What grows answers the wind", "Small life on an island", "A cloud's shadow
## crosses the ground", "Water rings what stands in it", "The tide creeps", "An item catches the light",
## "A sighting comes and goes", "A coconut falls from its crown"; creature-tells "La desbandada"), with
## exactly 1 player, offline. All of it is drawing: it is the same for the same island and hour, it goes with
## its hours and its weather, it is on no list of the simulation, and the ground, the creatures, the items
## and the clock are what they were.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const ITEM_SCENE: PackedScene = preload("res://scenes/items/world_item.tscn")
const WIND_SHADER: String = "res://scenes/art/wind/land_wind.gdshaderinc"
const NOON_S: float = 200.0
const MORNING_S: float = 70.0
const NIGHT_S: float = 500.0
const STEP_S: float = 0.1

var island: SandbarIsland
var session: CoopSession
var sky: WorldSky


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	sky = WeatherManager.sky
	sky.weather.rolls_enabled = false
	sky.start_at(MORNING_S)
	HurtCues.reduce_flashes = false


func after_each() -> void:
	HurtCues.reduce_flashes = false
	sky.weather.rolls_enabled = true
	sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()


func _furnish() -> void:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	await get_tree().process_frame
	session.body(CoopSession.HOST_ID).player_input.enabled = false


func _life() -> SmallLife:
	var life := island.get_node(^"SmallLife") as SmallLife
	life.set_process(false)
	life.step(0.0)
	return life


# What a part answers to: the whole island in view, one player far away, a calm morning.
func _seen(life: SmallLife) -> LifeSeen:
	life.step(0.0)
	var seen: LifeSeen = life.seen
	seen.view = Rect2(Vector2.ZERO, Vector2(island.built.size) * 16.0)
	seen.players = PackedVector2Array()
	return seen


# --- the wind over what grows ---------------------------------------------------------------------

func test_solo_the_wind_over_the_ground_is_the_palms_wind_and_a_hot_days_puffs() -> void:
	var tuning := ArtTuning.standard()
	assert_string_contains(FileAccess.get_file_as_string(WIND_SHADER), "WIND_COLUMNS = %d;" % LandWind.COLUMNS, "one number on both sides")
	sky.weather.start_weather(&"calm")
	assert_gt(LandWind.breath(sky.weather), 0.0, "a calm day breathes")
	var columns: PackedVector2Array = LandWind.columns(sky.weather, 0.0, 30.0, tuning, LandWind.breath(sky.weather))
	assert_eq(columns, LandWind.columns(sky.weather, 0.0, 30.0, tuning, LandWind.breath(sky.weather)), "the same sky, hour and place: the same wind")
	assert_eq(LandWind.puff(0.0, 40.0), LandWind.puff(DayClock.DAY_S, 40.0), "and no jump at the day's turn")
	assert_eq(PalmWind.blow(sky.weather, 0.0, 30.0, tuning), 0.0, "no puff moves a palm: an upright palm means no sailing")
	sky.weather.start_weather(&"brisa")
	for seconds: int in 10:
		sky.advance(1.0)
	assert_gt(LandWind.columns(sky.weather, 0.0, 30.0, tuning, 0.0)[3].x, 0.0, "the trade wind bends the grass the way it leans the palms")
	sky.weather.start_weather(&"caloron")
	assert_eq(LandWind.breath(sky.weather), 0.0, "dead air is dead")
	sky.weather.start_weather(&"calm")
	sky.weather.warn_weather(&"huracan")
	assert_eq(LandWind.breath(sky.weather), 0.0, "and so is the air before a hurricane")


func test_solo_a_gust_is_the_same_front_over_the_grass_as_over_the_palms() -> void:
	var tuning := ArtTuning.standard()
	sky.weather.start_weather(&"squall")
	for seconds: int in 30:
		sky.advance(1.0)
	var time_s: float = sky.clock.time_of_day_s
	var columns: PackedVector2Array = LandWind.columns(sky.weather, 64.0, time_s, tuning, 0.0)
	for index: int in LandWind.COLUMNS:
		assert_almost_eq(columns[index].x, PalmWind.blow(sky.weather, 64.0 + float(index) * LandWind.EVERY_PX, time_s, tuning), 0.0001)


func test_solo_a_rag_on_a_pole_hangs_stirs_and_flies_with_the_same_wind() -> void:
	var look := (load("res://scenes/art/la_que_no_salio_look.tscn") as PackedScene).instantiate() as SetPieceProp
	add_child_autofree(look)
	var rag: RagLook = look.rag
	assert_not_null(rag, "a raft with a rag at its masthead")
	assert_eq(rag.position, look.get_rect().position + look.rags[0])
	look.show_state(&"vela")
	assert_eq(rag.position, look.get_rect().position + look.rags[1], "and on a pole once it is in pieces")
	sky.weather.start_weather(&"caloron")
	rag.step()
	assert_eq(rag.frame, RagLook.HANGS, "dead air")
	sky.weather.start_weather(&"calm")
	var seen: Dictionary[int, bool] = {}
	for tick: int in 200:
		sky.clock.time_of_day_s = 200.0 + float(tick) * 0.1
		rag.step()
		seen[rag.frame] = true
		assert_false(rag.flip_h, "a puff goes to the east")
	assert_true(seen.has(RagLook.HANGS) and seen.has(RagLook.STIRS.x), "a hot day's puffs only stir it: %s" % seen)
	for wind: Array in [[&"brisa", false], [&"squall", true]]:
		sky.weather.start_weather(wind[0] as StringName)
		sky.weather.current_left_s /= 2.0
		seen.clear()
		for tick: int in 40:
			sky.clock.time_of_day_s = 230.0 + float(tick) * 0.05
			rag.step()
			seen[rag.frame] = true
			assert_eq(rag.flip_h, wind[1] as bool, "%s: it flies away from the wind" % wind[0])
		assert_eq(seen.size(), RagLook.FLIES.y, "%s: all four of its pictures" % wind[0])
		assert_true(seen.keys().min() >= RagLook.FLIES.x)
	var before: float = sky.weather.current_left_s
	rag.step()
	assert_eq(sky.weather.current_left_s, before, "it only reads the sky")


func test_solo_the_casuarinas_bend_with_the_trees_and_stand_still_in_dead_air() -> void:
	var bent: Array[StringName] = []
	for look: DecorLook in (load("res://assets/art/structures/decor_art.tres") as DecorArtData).looks:
		if look.bends_px <= 0.0:
			continue
		bent.append(look.decor_id)
		assert_true(look.upright and look.scene == null, "%s: a picture that stands by itself" % look.decor_id)
		assert_lt(look.bends_px * WindBend.HARDEST * (1.0 + WindBend.SWINGS), 16.0, "%s: it stays inside the shader's room" % look.decor_id)
		assert_lt(look.bends_apart.y, look.texture.get_size().x, "each tree of it is in it")
	assert_true(bent.has(&"casuarinas"))
	var trees := Sprite2D.new()
	trees.texture = load("res://assets/art/structures/casuarinas.png") as Texture2D
	var bend: WindBend = WindBend.on(trees, 4.0, Vector2(33.0, 63.0))
	add_child_autofree(trees)
	SeeThrough.over(trees)
	assert_eq((trees.material as ShaderMaterial).shader, WindBend.SHADER, "one material that bends and opens")
	bend.set_process(false)
	sky.weather.start_weather(&"caloron")
	_blown(bend, 200.0)
	assert_eq(Vector2(bend.lean_px, bend.swing_px), Vector2.ZERO, "dead air")
	sky.weather.start_weather(&"brisa")
	sky.weather.current_left_s /= 2.0
	_blown(bend, 230.0)
	assert_gt(bend.lean_px, 0.5, "the trade wind leans it to the east")
	assert_gt(bend.swing_px, 0.0, "and swings it")
	sky.weather.start_weather(&"squall")
	sky.weather.current_left_s /= 2.0
	_blown(bend, 260.0)
	assert_lt(bend.lean_px, -0.5, "a storm to the west")
	HurtCues.reduce_flashes = true
	_blown(bend, 261.0)
	assert_lt(bend.lean_px, -0.5)
	assert_eq(bend.swing_px, 0.0, "with reduced flashes it only leans")


func _blown(bend: WindBend, at_s: float) -> void:
	sky.clock.time_of_day_s = at_s
	bend.step()


# --- the shore's animals --------------------------------------------------------------------------

func test_solo_two_gulls_left_alone_are_never_in_step_and_never_leave_their_spots() -> void:
	var kind: WildlifeKind = WildlifeTuning.standard().kinds[0]
	var first := WildlifeCritter.make(kind, Vector2(200.0, 100.0), 0.0)
	var second := WildlifeCritter.make(kind, Vector2(232.0, 100.0), 0.0)
	add_child_autofree(first)
	add_child_autofree(second)
	var apart: int = 0
	var acts: Dictionary[int, bool] = {}
	for step: int in 600:
		for one: WildlifeCritter in [first, second]:
			one.step(STEP_S, PackedVector3Array(), PackedVector2Array(), true)
			assert_eq(one.position, one.home, "where it is for a threat does not move")
			assert_lte(absf(one.beats.place.x), CritterBeats.REACH.x)
			assert_lte(absf(one.beats.place.y), CritterBeats.REACH.y)
		acts[first.beats.act] = true
		apart += 1 if first.beats.act != second.beats.act or first.beats.place != second.beats.place else 0
	assert_gt(apart, 300, "each in its own time")
	assert_eq(acts.size(), 4, "it stands, looks, pecks and walks")


func test_solo_an_animal_with_somebody_at_its_spot_waits_aside_and_never_flickers() -> void:
	for kind: WildlifeKind in WildlifeTuning.standard().kinds:
		var one := WildlifeCritter.make(kind, Vector2(200.0, 100.0), 0.0)
		add_child_autofree(one)
		var by := PackedVector2Array([Vector2(206.0, 100.0)])
		for step: int in 120:
			one.step(1.0 / 60.0, PackedVector3Array(), by, true)
		var turned: int = 0
		var was: bool = one.sprite.flip_h
		for step: int in 180:
			one.step(1.0 / 60.0, PackedVector3Array(), by, true)
			turned += 1 if one.sprite.flip_h != was else 0
			was = one.sprite.flip_h
		assert_lte(turned, 3, "%s: it looks about, no more" % kind.resource_path)
		assert_gt(one.position.distance_to(one.home), 4.0, "it waits beside them")
		for step: int in 120:
			one.step(1.0 / 60.0, PackedVector3Array(), PackedVector2Array(), true)
		assert_eq(one.position, one.home, "and goes back once they have gone")


# --- the small life -------------------------------------------------------------------------------

func test_solo_the_same_island_has_the_same_small_life_and_the_simulation_none_of_it() -> void:
	await _furnish()
	var life: SmallLife = _life()
	var paint: TerrainPaint = (island.get_node(^"Terrain") as TerrainView).paint
	var ground: LifeGround = LifeGround.of(island.built, paint)
	var again: LifeGround = LifeGround.of(island.built, paint)
	assert_eq(ground.key, again.key)
	assert_eq(ground.scatter(ground.shallows, 9, 0.75, 1), again.scatter(again.shallows, 9, 0.75, 1), "the same on every peer")
	var shoals := life.get_node(^"Shoals") as Shoals
	assert_gt(shoals.shoals.size(), 0, "there are fish in the shallows")
	var blocks: Vector2i = island.built.size / life.tuning.shoal_block_tiles + Vector2i(2, 2)
	assert_lte(shoals.shoals.size(), blocks.x * blocks.y, "a shoal a block at most")
	for shoal: Shoals.Shoal in shoals.shoals:
		assert_true(ground.is_shallow(shoal.home), "in open shallows")
		assert_between(shoal.fish.size(), life.tuning.shoal_fish.x, life.tuning.shoal_fish.y)
	for part: LifePart in life.parts:
		assert_true(part.is_in_group(&"art_view"), "%s is drawing" % part.name)
		for group: StringName in part.get_groups():
			assert_eq(group, &"art_view", "%s is on no other list" % part.name)
	for node: Node in session.entities.get_children() + session.pickups.get_children():
		assert_false(node is LifePart, "nothing of it is an entity or a pick-up")


func test_solo_each_small_thing_keeps_its_hours_and_hides_from_a_storm() -> void:
	await _furnish()
	var life: SmallLife = _life()
	var seen: LifeSeen = _seen(life)
	var flutters := life.get_node(^"Flutters") as Flutters
	var cocuyos := life.get_node(^"Cocuyos") as Cocuyos
	var flock := life.get_node(^"PassingFlock") as PassingFlock
	var shoals := life.get_node(^"Shoals") as Shoals
	assert_true(flutters.wanted(seen), "butterflies in the morning")
	assert_false(cocuyos.wanted(seen), "and no cocuyo")
	assert_true(flock.wanted(seen))
	sky.start_at(NIGHT_S)
	seen = _seen(life)
	assert_false(flutters.wanted(seen), "nothing on the flowers at night")
	assert_true(cocuyos.wanted(seen), "the cocuyos then")
	assert_false(flock.wanted(seen), "and no bird passes")
	sky.weather.warn_weather(&"squall")
	seen = _seen(life)
	assert_false(cocuyos.wanted(seen), "a warned storm sends them in")
	assert_true(shoals.wanted(seen), "the fish stay until it blows")
	sky.weather.start_weather(&"squall")
	assert_false(shoals.wanted(_seen(life)))
	sky.weather.start_weather(&"calm")
	sky.start_at(MORNING_S)


func test_solo_butterflies_and_dragonflies_each_fade_with_their_own_hours() -> void:
	await _furnish()
	var life: SmallLife = _life()
	var seen: LifeSeen = _seen(life)
	var butterflies := life.get_node(^"Flutters") as Flutters
	var dragonflies := life.get_node(^"Dragonflies") as Flutters
	assert_true(dragonflies.dragon and not butterflies.dragon)
	for part: Flutters in [butterflies, dragonflies]:
		var hours: Array[DataEnums.DayPhase] = life.tuning.dragonfly_phases if part.dragon else life.tuning.butterfly_phases
		for phase: int in DataEnums.DayPhase.values():
			seen.phase = phase as DataEnums.DayPhase
			assert_eq(part.wanted(seen), hours.has(seen.phase), "%s at %d" % [part.name, phase])
	seen.phase = DataEnums.DayPhase.DUSK
	butterflies.share = LifePart.SHARES
	butterflies.tick(butterflies.share_s, seen)
	assert_eq(butterflies.share, LifePart.SHARES - 1, "a step at a time, not all at once")


func test_solo_a_flock_goes_on_until_it_is_out_of_the_picture() -> void:
	await _furnish()
	var life: SmallLife = _life()
	var seen: LifeSeen = _seen(life)
	seen.view = Rect2(0.0, 0.0, 640.0, 360.0)
	var flock := life.get_node(^"PassingFlock") as PassingFlock
	flock.share = LifePart.SHARES
	flock.next_in_s = 0.0
	flock.advance(0.1, seen)
	assert_true(flock.passing)
	# The player runs the way it flies, so the picture goes along with it.
	for step: int in 200:
		seen.view.position.x += flock.way.x * 60.0 * STEP_S
		flock.advance(STEP_S, seen)
		assert_true(flock.passing, "still over the picture")
	for step: int in 200:
		flock.advance(STEP_S, seen)
	assert_false(flock.passing)
	assert_false(seen.view.grow(PassingFlock.OUT_PX).has_point(flock.lead), "gone once it is out")


func test_solo_nothing_of_the_island_follows_the_camera_out_to_sea_and_who_was_taken_is_not_there() -> void:
	await _furnish()
	var life: SmallLife = _life()
	assert_true(life.visible)
	var port: Viewport = life.get_viewport()
	var was: Transform2D = port.canvas_transform
	port.canvas_transform = Transform2D(0.0, Vector2(0.0, 4096.0))
	life.step(0.1)
	assert_false(life.visible, "no cloud and no bird of the island over the raft")
	port.canvas_transform = was
	life.step(0.1)
	assert_true(life.visible)
	assert_eq(life.seen.players.size(), 1)
	session.body(CoopSession.HOST_ID).taken = true
	life.step(0.1)
	assert_eq(life.seen.players.size(), 0, "the squad has them: no fish starts at where they were")
	session.body(CoopSession.HOST_ID).taken = false


func test_solo_fish_scatter_from_a_wading_player_and_never_from_a_creature() -> void:
	await _furnish()
	var life: SmallLife = _life()
	var seen: LifeSeen = _seen(life)
	var shoals := life.get_node(^"Shoals") as Shoals
	watch_signals(shoals)
	for step: int in 20:
		shoals.tick(STEP_S, seen)
	assert_signal_not_emitted(shoals, "scattered", "left alone they drift")
	var shoal: Shoals.Shoal = shoals.shoals[0]
	var home: Vector2 = shoal.at
	seen.players = PackedVector2Array([home + Vector2(10.0, 0.0)])
	shoals.tick(0.2, seen)
	assert_signal_emitted(shoals, "scattered")
	assert_eq(shoal.mood, Shoals.Mood.DART)
	var ground: LifeGround = LifeGround.of(island.built, (island.get_node(^"Terrain") as TerrainView).paint)
	assert_true(ground.is_shallow(Vector2i((shoal.at / 16.0).floor())), "they gather again in open water")
	for field: Dictionary in seen.get_property_list():
		assert_false(String(field["name"]).contains("creature") or String(field["name"]).contains("threat"), "what they answer to holds no creature")


## A friend can scare them at the very edge of the picture, and the picture can jump to somebody else.
func test_solo_what_is_seen_is_drawn_wherever_it_is_going() -> void:
	await _furnish()
	var life: SmallLife = _life()
	var seen: LifeSeen = _seen(life)
	var shoals := life.get_node(^"Shoals") as Shoals
	var shoal: Shoals.Shoal = shoals.shoals[0]
	shoals.tick(STEP_S, seen)
	seen.view = Rect2(shoal.fish[0] - Vector2(8.0, 8.0), Vector2(16.0, 16.0))
	shoal.at += Vector2(300.0, 0.0)
	shoals.advance(0.01, seen)
	assert_true(shoals._shown.has(shoal), "its fish are still in the picture")
	var butterflies := life.get_node(^"Flutters") as Flutters
	assert_gt(butterflies.flyers.size(), 1)
	for flyer: Flutters.Flyer in butterflies.flyers:
		flyer.flying = false
		flyer.clock_s = 0.0
		flyer.lasts_s = 60.0
		flyer.at = Vector2(-9000.0, 0.0)
	butterflies.flyers[0].at = Vector2(100.0, 100.0)
	butterflies.flyers[1].at = Vector2(2000.0, 100.0)
	seen.view = Rect2(80.0, 80.0, 40.0, 40.0)
	butterflies.advance(0.01, seen)
	butterflies.advance(0.01, seen)
	assert_false(butterflies.advance(0.01, seen), "at rest nothing is drawn again")
	seen.view = Rect2(1980.0, 80.0, 40.0, 40.0)
	assert_true(butterflies.advance(0.01, seen), "one for one, and still another picture")


func test_solo_reduced_flashes_keeps_the_cocuyos_steady() -> void:
	await _furnish()
	sky.start_at(NIGHT_S)
	var life: SmallLife = _life()
	var seen: LifeSeen = _seen(life)
	var cocuyos := life.get_node(^"Cocuyos") as Cocuyos
	assert_gt(cocuyos.cocuyos.size(), 0)
	seen.still = true
	cocuyos.settle(seen)
	for step: int in 60:
		cocuyos.tick(STEP_S, seen)
		for one: Cocuyos.Cocuyo in cocuyos.cocuyos:
			assert_eq(one.glow, 1, "a dim point that only drifts")


# --- the clouds, the water ------------------------------------------------------------------------

func test_solo_clouds_cross_in_fair_weather_and_never_in_the_heavy_sun() -> void:
	var rules := SmallLifeTuning.standard()
	var day := DataEnums.DayPhase.DAY
	sky.weather.start_weather(&"calm")
	assert_gt(CloudShadows.thickness(rules, sky.weather, day, MORNING_S), 0.0, "a few on a calm morning")
	assert_eq(CloudShadows.thickness(rules, sky.weather, day, NOON_S), 0.0, "none at the hour the sun burns")
	assert_eq(CloudShadows.thickness(rules, sky.weather, DataEnums.DayPhase.NIGHT, NIGHT_S), 0.0)
	sky.weather.start_weather(&"brisa")
	assert_gt(CloudShadows.thickness(rules, sky.weather, day, NOON_S), CloudShadows.thickness(rules, sky.weather, DataEnums.DayPhase.NIGHT, NOON_S), "the trade wind brings them all day")
	for id: StringName in [&"caloron", &"squall", &"huracan", &"neblina"]:
		sky.weather.start_weather(id)
		assert_eq(CloudShadows.thickness(rules, sky.weather, day, MORNING_S), 0.0, "%s has none" % id)
	assert_eq(fposmod(DayClock.DAY_S * rules.cloud_px_s, rules.cloud_block_px.x), 0.0, "the day's turn moves no cloud")
	assert_lte(rules.cloud_alpha, 0.2, "faint: it is no shade to rest in")
	sky.weather.start_weather(&"calm")


func test_solo_only_what_stands_in_water_is_ringed() -> void:
	var ground := GridTerrain.new()
	ground.cells[Vector2i(2, 2)] = DataEnums.Terrain.SHALLOWS
	ground.cells[Vector2i(3, 2)] = DataEnums.Terrain.BEACH
	assert_true(WaterMarks.is_wet(ground, Vector2(40.0, 40.0)))
	assert_false(WaterMarks.is_wet(ground, Vector2(56.0, 40.0)), "the tide left it dry")
	for name_of: String in ["muelle_faro", "muelle_pescadores"]:
		var dock := (load("res://scenes/art/%s.tscn" % name_of) as PackedScene).instantiate() as Pier
		add_child_autofree(dock)
		assert_gt(dock.pile_feet().size(), 0, "%s stands on its piles" % name_of)


# --- the tide -------------------------------------------------------------------------------------

func test_solo_the_seas_edge_runs_over_the_sand_before_the_turn_and_the_ground_turns_at_once() -> void:
	var tuning := TideTuning.standard()
	await _furnish()
	var keeper := session.get_node(^"Tide") as TideKeeper
	var view := island.get_node(^"Terrain") as TerrainView
	keeper.set_physics_process(false)
	view.set_process(false)
	var turn_s: float = 270.0
	assert_true(Tide.is_low(tuning, turn_s - 1.0) and not Tide.is_low(tuning, turn_s + 1.0), "the sea comes in at this hour")
	_tide_at(keeper, view, turn_s - TideCreep.TURN_S - 4.0)
	view.settle()
	view.creep.finish()
	view._process(TerrainView.ASK_EVERY_S)
	assert_eq(view.creep.way, TideCreep.Way.NONE, "nothing moves before its time")
	var last: float = -1.0
	var revision: int = (island.terrain as GridTerrain).revision
	for left: float in [5.0, 4.0, 3.0, 2.0, 1.0, 0.2]:
		_tide_at(keeper, view, turn_s - left)
		assert_eq(view.creep.way, TideCreep.Way.COVER, "%.1f s before the turn the edge is on its way" % left)
		assert_gt(view.creep.level, last, "always inward")
		last = view.creep.level
		assert_eq((island.terrain as GridTerrain).revision, revision, "the ground they walk on has not turned")
	var band: Vector2i = keeper.band[0]
	assert_false(TerrainQuery.is_water(island.terrain.terrain_at(band)))
	_tide_at(keeper, view, turn_s + 0.1)
	assert_true(TerrainQuery.is_water(island.terrain.terrain_at(band)), "it turns whole, when it did")
	view.settle()
	assert_eq(view.creep.way, TideCreep.Way.NONE, "and the sea is where the tiles say")


## A filmed bot run steps the game by hand and holds the keeper: its tide never turns.
func test_solo_the_sea_does_not_run_up_for_a_tide_that_is_held() -> void:
	await _furnish()
	var keeper := session.get_node(^"Tide") as TideKeeper
	var view := island.get_node(^"Terrain") as TerrainView
	view.set_process(false)
	view._here_s = TerrainView.HERE_S + 1.0
	_tide_at(keeper, view, 260.0)
	view.settle()
	view.creep.finish()
	keeper.process_mode = Node.PROCESS_MODE_DISABLED
	_tide_at(keeper, view, 267.0)
	assert_false(keeper.coming_flood(TideCreep.TURN_S).is_empty(), "the clock says it comes")
	assert_eq(view.creep.way, TideCreep.Way.NONE, "and nobody turns it")
	keeper.process_mode = Node.PROCESS_MODE_INHERIT
	_tide_at(keeper, view, 267.0)
	assert_eq(view.creep.way, TideCreep.Way.COVER)


## A joined copy's clock can be some seconds behind the host's, or be set back over the turn.
func test_solo_an_edge_caught_half_way_by_its_turn_runs_on() -> void:
	await _furnish()
	var keeper := session.get_node(^"Tide") as TideKeeper
	var view := island.get_node(^"Terrain") as TerrainView
	keeper.set_physics_process(false)
	view.set_process(false)
	view._here_s = TerrainView.HERE_S + 1.0
	_tide_at(keeper, view, 260.0)
	view.settle()
	view.creep.finish()
	_tide_at(keeper, view, 267.0)
	assert_almost_eq(view.creep.level, 0.5, 0.05)
	var half: float = view.creep.level
	_tide_at(keeper, view, 270.1)
	await _paint_of(view)
	assert_eq(view.creep.way, TideCreep.Way.COVER, "not thrown away with half its way to go")
	assert_between(view.creep.level, half, half + 0.1, "on from where it is")
	for step: int in 40:
		view._creep_on(0.05)
	assert_eq(view.creep.way, TideCreep.Way.NONE)
	assert_false(view.is_working(), "and the sea is where the tiles say")
	_tide_at(keeper, view, 269.9)
	await _paint_of(view)
	assert_eq(view.creep.way, TideCreep.Way.UNCOVER, "the clock was put back")
	view._creep_on(0.05)
	_tide_at(keeper, view, 270.1)
	await _paint_of(view)
	assert_true(view.creep.way != TideCreep.Way.COVER or view.creep.level > 0.9, "nobody sees the sea come in twice")
	view.settle()


# Waits for the ground being painted anew and lets the view take it.
func _paint_of(view: TerrainView) -> void:
	for wait: int in 600:
		if view._task < 0 or WorkerThreadPool.is_task_completed(view._task):
			break
		await get_tree().process_frame
	if view._task >= 0:
		view._follow()


func test_solo_whoever_lands_sees_the_tide_as_it_stands() -> void:
	sky.start_at(150.0)
	await _furnish()
	session.climate.time_of_day_s = 150.0
	var keeper := session.get_node(^"Tide") as TideKeeper
	var view := island.get_node(^"Terrain") as TerrainView
	keeper.step()
	view.set_process(false)
	view._process(STEP_S)
	view.settle()
	assert_true(keeper.low)
	assert_eq(view.creep.way, TideCreep.Way.NONE, "the sea went out long before they came")


func test_solo_the_king_tide_is_told_with_the_turn_it_comes_with() -> void:
	await _furnish()
	var keeper := session.get_node(^"Tide") as TideKeeper
	keeper.set_physics_process(false)
	assert_gt(keeper.flood.size(), 0, "the sandbar is the king tide's")
	session.climate.time_of_day_s = keeper.viva.from_s - 3.0
	keeper.step()
	var plain: Array[Vector2i] = keeper.coming_flood(TideCreep.TURN_S)["cells"]
	session.run_record.set_flag(MareaViva.FLAG)
	keeper.step()
	var coming: Dictionary = keeper.coming_flood(TideCreep.TURN_S)
	var cells: Array[Vector2i] = coming["cells"]
	assert_almost_eq(float(coming["in_s"]), 3.0, 0.01)
	assert_gt(cells.size(), plain.size(), "all it takes, not the band alone")
	assert_false(keeper._bare, "and no wet speck floats on what comes in")
	session.climate.time_of_day_s = keeper.viva.from_s + 0.5
	keeper.step()
	assert_true(keeper.king)
	for cell: Vector2i in cells:
		assert_true(TerrainQuery.is_water(keeper.live.terrain_at(cell)))


func test_solo_only_the_seas_own_doing_moves_its_edge() -> void:
	var before := GridTerrain.new()
	for x: int in 6:
		before.set_cell(Vector2i(x, 0), DataEnums.Terrain.BEACH)
	before.set_cell(Vector2i(0, 0), DataEnums.Terrain.ROTTEN_DECK)
	before.set_cell(Vector2i(1, 0), DataEnums.Terrain.DEEP)
	before.set_cell(Vector2i(2, 0), DataEnums.Terrain.SHALLOWS)
	var after := GridTerrain.new()
	after.cells = before.cells.duplicate()
	after.set_cell(Vector2i(0, 0), DataEnums.Terrain.SHALLOWS)
	after.set_cell(Vector2i(1, 0), DataEnums.Terrain.ROCK)
	after.set_cell(Vector2i(2, 0), DataEnums.Terrain.BEACH)
	after.set_cell(Vector2i(4, 0), DataEnums.Terrain.SHALLOWS)
	var old := TerrainPaint.new()
	old.grid = before
	var new := TerrainPaint.new()
	new.grid = after
	new._reached(old)
	assert_eq(new.sunk, [Vector2i(4, 0)] as Array[Vector2i], "a plate that gave way is no tide")
	assert_eq(new.risen, [Vector2i(2, 0)] as Array[Vector2i], "nor is a chamber that falls dry")


func _tide_at(keeper: TideKeeper, view: TerrainView, seconds: float) -> void:
	sky.start_at(seconds)
	session.climate.time_of_day_s = seconds
	keeper.step()
	view._process(TerrainView.ASK_EVERY_S)


func test_solo_what_comes_out_of_the_sea_is_wet_and_dries() -> void:
	var ground := GridTerrain.new()
	for x: int in 4:
		ground.cells[Vector2i(x, 0)] = DataEnums.Terrain.SHALLOWS if x == 0 else DataEnums.Terrain.BEACH
	var layer: TileMapLayer = autofree(TileMapLayer.new())
	add_child(layer)
	var creep := TideCreep.new([layer], [])
	var band: Array[Vector2i] = [Vector2i(1, 0), Vector2i(2, 0)]
	assert_eq(TideCreep.from_the_sea(band, ground), {Vector2i(1, 0): 1, Vector2i(2, 0): 2} as Dictionary[Vector2i, int], "counted from the water")
	creep.begin(TideCreep.Way.UNCOVER, band, ground, Vector2i(4, 1))
	assert_not_null(layer.material)
	var last: float = creep.level
	for step: int in roundi(TideCreep.TURN_S / STEP_S) + 1:
		creep.advance(STEP_S)
		assert_lte(creep.level, last, "always outward")
		last = creep.level
	assert_eq(creep.way, TideCreep.Way.DRY)
	assert_true(creep.advance(TideCreep.DRY_S), "then it dries")
	assert_null(layer.material, "and the layer is as it was")


func test_solo_a_bush_goes_under_as_the_edge_passes_and_the_next_one_stands() -> void:
	var ground := GridTerrain.new()
	for x: int in 4:
		ground.cells[Vector2i(x, 0)] = DataEnums.Terrain.SHALLOWS if x == 0 else DataEnums.Terrain.BEACH
	var source := TileSetAtlasSource.new()
	var picture := PlaceholderTexture2D.new()
	picture.size = Vector2(16.0, 16.0)
	source.texture = picture
	source.create_tile(Vector2i.ZERO)
	var brush: TileMapLayer = autofree(TileMapLayer.new())
	brush.tile_set = TileSet.new()
	brush.tile_set.add_source(source, 0)
	add_child(brush)
	for x: int in range(1, 4):
		brush.set_cell(Vector2i(x, 0), 0, Vector2i.ZERO)
	var creep := TideCreep.new([], [], brush)
	creep.begin(TideCreep.Way.COVER, [Vector2i(1, 0), Vector2i(2, 0)] as Array[Vector2i], ground, Vector2i(4, 1))
	assert_eq(brush.get_used_cells().size(), 3, "all three stand while the edge is at the water")
	creep.set_level(0.3)
	assert_eq(brush.get_used_cells(), [Vector2i(2, 0), Vector2i(3, 0)] as Array[Vector2i], "the edge is over the first")
	creep.set_level(1.0)
	assert_eq(brush.get_used_cells(), [Vector2i(3, 0)] as Array[Vector2i], "the bush on ground that stays never blinks")
	creep.finish()
	assert_eq(brush.get_used_cells().size(), 3, "every tile is what the ground says")
	assert_eq(brush.get_cell_atlas_coords(Vector2i(1, 0)), Vector2i.ZERO)


# --- items, carriers, coconuts --------------------------------------------------------------------

func test_solo_an_item_catches_the_light_now_and_then_in_its_own_time() -> void:
	var shown: int = 0
	for step: int in roundi(ItemSparkle.PERIOD_S / 0.05):
		shown += 1 if ItemSparkle.frame(float(step) * 0.05 + 0.001, 0.0) >= 0 else 0
	assert_almost_eq(float(shown) * 0.05, ItemSparkle.STEP_S * float(ItemSparkle.FRAMES), 0.051, "a moment every few seconds")
	assert_gt(absf(ItemSparkle.phase_of("Pickup5") - ItemSparkle.phase_of("Pickup6")), 0.5, "two laid together do not shine together")
	var item := ITEM_SCENE.instantiate() as WorldItem
	item.item_id = &"water_jug" if GameState.content.get_entry(&"items", &"water_jug") != null else &"coco"
	add_child_autofree(item)
	var look := item.look as WorldItemLook
	look.set_process(false)
	var seen: Dictionary[int, bool] = {}
	for step: int in roundi(ItemSparkle.PERIOD_S / 0.05):
		look._process(0.05)
		seen[look.sparkle_frame()] = true
	assert_eq(seen.size(), ItemSparkle.FRAMES + 1, "its three steps, and nothing between")
	look.concealed = true
	for step: int in roundi(ItemSparkle.PERIOD_S / 0.05):
		look._process(0.05)
		assert_eq(look.sparkle_frame(), -1, "a hidden thing never gives itself away")
	look.concealed = false
	HurtCues.reduce_flashes = true
	for step: int in roundi(ItemSparkle.PERIOD_S / 0.05):
		look._process(0.05)
		assert_eq(look.sparkle_frame(), -1, "nor anything with Reducir destellos")


func test_solo_a_boat_slides_in_to_its_place_and_off_again() -> void:
	var arrival := SightingArrival.new()
	assert_eq(arrival.offset(), Vector2.ZERO, "in its place for whoever lands in the middle of its hour")
	assert_eq(arrival.alpha(), 1.0)
	arrival.come(Vector2.LEFT)
	assert_eq(arrival.offset(), Vector2(-SightingArrival.FAR_PX, 0.0))
	var last: float = arrival.away_px()
	for step: int in roundi(SightingArrival.IN_S / STEP_S) + 1:
		arrival.advance(STEP_S)
		assert_lte(arrival.away_px(), last)
		assert_eq(arrival.offset(), arrival.offset().round(), "in whole pixels")
		assert_eq(fposmod(arrival.alpha() * float(SightingArrival.FADES), 1.0), 0.0, "and its strength in steps")
		last = arrival.away_px()
	assert_eq(arrival.offset(), Vector2.ZERO)
	assert_false(arrival.over())
	arrival.leave(Vector2.RIGHT)
	for step: int in roundi(SightingArrival.OUT_S / STEP_S) + 1:
		arrival.advance(STEP_S)
	assert_true(arrival.over())


func test_solo_the_pods_dolphins_come_up_one_after_another_and_leave_by_staying_under() -> void:
	var pod := SightingPod.new()
	autofree(pod)
	pod.come(true)
	var most: int = 0
	var seen: Dictionary[int, bool] = {}
	for step: int in 200:
		pod.advance(0.05)
		var up: int = 0
		for index: int in SightingPod.LANES.size():
			var one: Vector3 = pod.dolphin(index)
			up += 1 if one.z != 0.0 and absf(one.z) <= 3.0 else 0
			assert_between(one.x, -24.0, 24.0)
			assert_between(one.y, -8.0, 8.0)
			seen[absi(roundi(one.z))] = true
		most = maxi(most, up)
	assert_eq(seen.size(), 7, "three poses, three rings, and under")
	assert_lte(most, 2, "never the whole pod at once")
	pod.leave()
	for step: int in 40:
		pod.advance(0.05)
	assert_true(pod.over())


func test_solo_a_dolphin_of_the_pod_is_drawn_whole() -> void:
	var sheet: SpriteFrames = SightingArt.standard().dolphin_pod
	for pose: int in SightingPod.POSES:
		var picture: Image = sheet.get_frame_texture(SightingArt.POD_SWIM, pose).get_image()
		assert_eq(picture.get_height(), roundi(SightingPod.CELL.y), "the sheet's own height")
		var one: Image = picture.get_region(Rect2i(Vector2i.ZERO, Vector2i(SightingPod.CELL)))
		assert_gte(one.get_used_rect().size.x, 18, "pose %d is a body, not a scrap" % pose)


func test_solo_a_coconut_leaves_its_crown_and_lands_where_its_shadow_is() -> void:
	var from := Vector2(300.0, 617.0)
	var to := Vector2(280.0, 664.0)
	assert_eq(CocoFall.place(from, to, 0.0), from)
	assert_eq(CocoFall.place(from, to, 1.0), to, "to the cell it was told")
	assert_lt(CocoFall.place(from, to, 0.5).y - from.y, (to.y - from.y) * 0.5, "faster and faster")
	await _furnish()
	var keeper := session.get_node(NodePath(CocoDrops.NAME)) as CocoDrops
	keeper.set_physics_process(false)
	keeper.gust_override = 0
	var body: PlayerBody = session.body(CoopSession.HOST_ID)
	var index: int = -1
	for each: int in keeper.palms.size():
		if index < 0 and keeper.palms[each].coconuts > 0 and not keeper.landing_cells(each).is_empty():
			index = each
		elif keeper.palms[each].coconuts > 0:
			keeper.palms[each].coconuts = 0
	var palm: Palm = keeper.palms[index]
	palm.coconuts = 2
	body.position = IslandLayout.cell_center(keeper.palm_cells[index] + Vector2i(0, 4))
	var look := palm.get_node(NodePath(StructureLook.NODE_NAME)) as StructureLook
	look.set_process(false)
	look.step()
	assert_eq(look.coconuts_drawn(), 2)
	assert_eq(keeper.shake(), index)
	look.step()
	assert_eq(look.coconuts_drawn(), 2, "it hangs while the shadow grows")
	keeper.step(keeper.tuning.warn_s - keeper.tuning.fall_s + 0.01)
	look.step()
	assert_eq(look.coconuts_drawn(), 1, "then the crown has one fewer")
	assert_eq(palm.coconuts, 2, "and the palm still has it until it lands")
	keeper.step(keeper.tuning.fall_s)
	look.step()
	assert_eq(palm.coconuts, 1)
	assert_eq(look.coconuts_drawn(), palm.coconuts, "what is drawn is what it has")
