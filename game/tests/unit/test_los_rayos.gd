extends GutTest
## los-rayos (weather-daynight "Lightning comes with the storm key's storms", "A strike seeks the tallest
## point near a player out in the storm", "A strike is marked before it falls", "Stay low";
## survival-meters "The lightning's harm"): the lightning is a weather in data with its tuning; only a
## chain family it lists gets a keeper; it strikes from 30 s before the storm until it passes, 9 to 15 s
## apart on the run seed's dice; a strike goes to the casuarinas near the player, else to the player,
## else (nobody out) to the grove or open land far from everyone; the bolt falls 1.5 s after the mark
## and takes 20 health with the cause `lightning` from whoever stands within a tile in the open,
## nobody crouched, sheltered or downed.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const NOTICE_SCENE: PackedScene = preload("res://scenes/ui/hud_notice.tscn")
const T := DataEnums.Terrain
const TILE: float = 16.0
const STORM: StringName = &"storm_family"
const INDEX: int = 5
const STEP_S: float = 0.1
## The hurricane's warning and storm (weather/huracan.tres).
const WARNING_S: float = 150.0
const STORM_S: float = 240.0
## A roofed block of the test ground.
const ROOF := Rect2i(30, 2, 3, 3)

var session: CoopSession
var me: PlayerBody
var grid: GridTerrain
var sky: WorldSky
## Each mark and fall heard: {t, point, strike}.
var marks: Array[Dictionary] = []
var falls: Array[Dictionary] = []
var _clock_s: float = 0.0


## A sound service that only writes down what it is asked to play.
class AudioSink:
	extends Node
	var played: Array[Array] = []
	var bank: SoundBank = null

	func play_sfx(id: StringName, db_offset: float = 0.0) -> void:
		played.append([id, db_offset])


func before_each() -> void:
	LightningKeeper.enabled = true
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	# Open scrub 40 tiles by 30 on deep water, with a roofed block in its north-east.
	grid = GridTerrain.new()
	grid.default_terrain = T.DEEP
	grid.fill_rect(Rect2i(0, 0, 40, 30), T.SCRUB)
	grid.set_shaded(ROOF)
	session.terrain = grid
	me.terrain = grid
	me.position = _at(Vector2i(10, 10))
	sky = session.sky if session.sky != null else WeatherManager.sky
	marks.clear()
	falls.clear()
	_clock_s = 0.0


func after_each() -> void:
	LightningKeeper.enabled = true
	WeatherManager.stop()
	NetManager.leave()


static func _at(cell: Vector2i) -> Vector2:
	return IslandLayout.cell_center(cell)


func _rayos() -> WeatherData:
	return GameState.content.get_entry(&"weather", &"rayos") as WeatherData


# A keeper of the test ground's lightning, its dice seeded by hand and its clock turned by the test.
func _keeper(rods: Array[Vector2] = [], dice: int = 11) -> LightningKeeper:
	var keeper := LightningKeeper.new()
	keeper.name = LightningKeeper.NAME
	session.add_child(keeper)
	keeper.setup(session, _rayos(), rods, Vector2i(40, 30), INDEX, sky)
	keeper.set_process(false)
	keeper.view.set_process(false)
	keeper.gap_dice.seed = dice
	keeper.pick_dice.seed = dice + 1
	keeper.seeded = true
	keeper.marked.connect(func(point: Vector2, strike: int) -> void: marks.append({"t": _clock_s, "point": point, "strike": strike}))
	keeper.fell.connect(func(point: Vector2, strike: int) -> void: falls.append({"t": _clock_s, "point": point, "strike": strike}))
	return keeper


# `seconds` of the sky and the keeper together, a tenth at a time.
func _run(keeper: LightningKeeper, seconds: float) -> void:
	var left: float = seconds
	while left > 0.0001:
		var step: float = minf(STEP_S, left)
		sky.advance(step)
		keeper.step(step)
		if keeper.view != null:
			keeper.view.step(step)
		_clock_s += step
		left -= step


func _crouch(body: PlayerBody, low: bool) -> void:
	body.intent = MoveIntent.create(Vector2.ZERO, false, low, false)


# --- data ----------------------------------------------------------------------------------------

func test_lightning_is_a_weather_in_data_with_its_tuning() -> void:
	var data := _rayos()
	assert_not_null(data)
	if data == null:
		return
	assert_true(LightningKeeper.is_lightning(data))
	assert_eq(data.kind, WeatherData.Kind.HAZARD)
	assert_eq(data.context, DataEnums.SceneContext.ISLAND)
	assert_eq(data.trigger, WeatherData.Trigger.DURING_STATE)
	assert_eq(data.requires_weather_ids, [&"huracan", &"squall"] as Array[StringName])
	assert_eq(data.chain_families, [DataEnums.ChainFamily.STORM] as Array[DataEnums.ChainFamily])
	assert_eq(data.chance, 1.0)
	assert_eq(data.chance_scope, WeatherData.ChanceScope.PER_PARENT_STATE)
	assert_eq(data.hazard, WeatherData.Hazard.STRIKE_TALLEST)
	assert_eq(data.hazard_damage, 20)
	assert_eq(data.hazard_interval_s, 12.0)
	assert_eq(data.tell, WeatherData.Tell.WARNING_MARKER)
	assert_eq(data.warning_lead_s, 1.5, "the mark before the bolt")
	assert_false(data.hint_es.is_empty())
	assert_false(data.hint_en.is_empty())
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.begins_with("weather/rayos"), line)
	var tuning := LightningTuning.standard()
	assert_eq(tuning.lead_s, 30.0)
	assert_eq(tuning.interval_spread, 0.25)
	assert_eq(tuning.rod_reach_tiles, 3.0)
	assert_eq(tuning.splash_tiles, 1.0)
	assert_eq(tuning.show_clear_tiles, 6.0)
	assert_eq(tuning.near_line_tiles, 6.0)
	assert_eq(tuning.near_line("es"), "¡Ñó, cayó cerquita! Pa'l piso, pa'l piso.")
	assert_eq(tuning.near_line("en"), "Ñó, that one landed close! Get down, get down.")


func test_only_the_storm_key_gets_lightning() -> void:
	var catalog := GameState.content
	assert_eq(LightningKeeper.weather_for(catalog.get_entry(&"chains", STORM) as ChainData), _rayos())
	for chain_id: StringName in catalog.list_ids(&"chains"):
		if chain_id == STORM:
			continue
		var chain := catalog.get_entry(&"chains", chain_id) as ChainData
		assert_null(LightningKeeper.weather_for(chain), "%s has no lightning" % chain_id)
	assert_null(LightningKeeper.furnish(session, null, Vector2i(40, 30), INDEX, catalog.get_entry(&"chains", &"reef_traps") as ChainData), "no keeper on a reef")
	assert_null(LightningKeeper.of(session))
	var keeper := LightningKeeper.furnish(session, null, Vector2i(40, 30), INDEX, catalog.get_entry(&"chains", STORM) as ChainData)
	assert_not_null(keeper, "the storm key's keeper")
	assert_eq(LightningKeeper.of(session), keeper)


func test_the_casuarinas_alone_draw_lightning() -> void:
	var drawing: Array[StringName] = []
	for poi_id: StringName in GameState.content.list_ids(&"pois"):
		var poi := GameState.content.get_entry(&"pois", poi_id) as PoiData
		if poi != null and poi.draws_lightning:
			drawing.append(poi_id)
	assert_eq(drawing, [&"casuarinas"] as Array[StringName])
	var chain := GameState.content.get_entry(&"chains", STORM) as ChainData
	for seed_value: int in [1, 2, 7]:
		var island := IslandGenerator.generate(seed_value, INDEX, chain)
		var rods: Array[Vector2] = LightningKeeper.rods_of(island.layout)
		assert_eq(rods, [IslandLayout.cell_center(island.layout.poi_cells[&"casuarinas"])] as Array[Vector2], "seed %d: the grove" % seed_value)


func test_the_cause_is_el_rayo() -> void:
	assert_eq(DeathCause.LIGHTNING, &"lightning")
	assert_true(DeathCause.FIXED.has(DeathCause.LIGHTNING))
	assert_eq(DeathCause.label(DeathCause.LIGHTNING, GameState.content), "el rayo")


func test_the_sky_never_makes_lightning_its_weather() -> void:
	for day: int in 10:
		for phase: int in 4:
			sky.weather.on_phase_started(phase as DataEnums.DayPhase, day)
			assert_ne(sky.weather.current.id, &"rayos")
			assert_true(sky.weather.pending == null or sky.weather.pending.id != &"rayos")
	sky.weather.warn_weather(&"squall")
	var seen: Array[StringName] = []
	for second: int in 400:
		sky.advance(1.0)
		if not seen.has(sky.weather.current.id):
			seen.append(sky.weather.current.id)
	assert_false(seen.has(&"rayos"), "the squall runs its course with no lightning as the weather: %s" % [seen])


# --- when it strikes -----------------------------------------------------------------------------

func test_strikes_from_thirty_seconds_before_the_hurricane_until_it_passes() -> void:
	me.position = _at(Vector2i(31, 3))  # under the roof: the strikes fall for the show
	var keeper := _keeper([_at(Vector2i(5, 25))])
	sky.weather.warn_weather(&"huracan")
	_run(keeper, WARNING_S - 30.0 - STEP_S)
	assert_false(keeper.is_active(), "not before the last 30 s of the warning")
	assert_eq(marks.size(), 0, "no strike in the first 120 s of the warning")
	_run(keeper, 30.0 + STORM_S + 1.0)
	assert_gt(marks.size(), 10, "strikes all through: %d" % marks.size())
	var opened: float = WARNING_S - 30.0
	var first: float = float(marks[0]["t"]) - opened
	assert_between(first, 9.0 - STEP_S, 15.0 + STEP_S, "the first between 9 and 15 s after they begin: %.1f" % first)
	for k: int in range(1, marks.size()):
		var gap: float = float(marks[k]["t"]) - float(marks[k - 1]["t"])
		assert_between(gap, 9.0 - STEP_S, 15.0 + STEP_S, "gap %d: %.1f s" % [k, gap])
	assert_eq(sky.weather.current.id, &"brisa", "the hurricane has passed")
	var made: int = marks.size()
	_run(keeper, 60.0)
	assert_eq(marks.size(), made, "no strike after it passes")
	assert_eq(falls.size(), marks.size(), "every strike marked fell")
	assert_false(keeper.is_active())


func test_the_same_run_seed_strikes_at_the_same_seconds() -> void:
	var a := _keeper([], 0)
	var b := _keeper([], 0)
	var c := _keeper([], 0)
	for keeper: LightningKeeper in [a, b, c]:
		keeper.seeded = false
	session.world_state["run_seed"] = 4242
	var gaps_a: Array[float] = []
	var gaps_b: Array[float] = []
	for k: int in 20:
		gaps_a.append(a.next_gap())
		gaps_b.append(b.next_gap())
	assert_eq(gaps_a, gaps_b, "the same seed, the same gaps")
	session.world_state["run_seed"] = 4243
	var gaps_c: Array[float] = []
	for k: int in 20:
		gaps_c.append(c.next_gap())
	assert_ne(gaps_a, gaps_c, "another seed, other gaps")
	for gap: float in gaps_a + gaps_c:
		assert_between(gap, 9.0, 15.0)


func test_a_squall_on_the_storm_key_brings_it_too() -> void:
	me.position = _at(Vector2i(31, 3))
	var keeper := _keeper()
	sky.weather.warn_weather(&"squall")
	_run(keeper, 29.0)
	assert_false(keeper.is_active(), "60 s ahead, nothing")
	_run(keeper, 2.0)
	assert_true(keeper.is_active(), "30 s before the squall")
	_run(keeper, 30.0 + 120.0)
	assert_gt(marks.size(), 8)
	_run(keeper, 2.0)
	assert_false(keeper.is_active(), "the squall passed")


func test_switched_off_for_the_bot_table_nothing_is_marked() -> void:
	var keeper := _keeper()
	LightningKeeper.enabled = false
	sky.weather.warn_weather(&"huracan")
	_run(keeper, WARNING_S + 60.0)
	assert_eq(marks.size(), 0)
	LightningKeeper.enabled = true


# --- where it strikes ----------------------------------------------------------------------------

func test_a_player_in_the_open_is_the_tallest_point() -> void:
	var keeper := _keeper([_at(Vector2i(25, 10))])
	assert_eq(keeper.aim(), me.position, "the grove is 15 tiles away")


func test_the_grove_within_three_tiles_draws_the_bolt() -> void:
	var grove: Vector2 = _at(Vector2i(12, 10))
	var keeper := _keeper([_at(Vector2i(10, 25)), grove])
	assert_eq(keeper.aim(), grove, "2 tiles away, the grove takes it")
	me.position = _at(Vector2i(16, 10))
	assert_eq(keeper.aim(), me.position, "4 tiles away it does not")


func test_nobody_out_puts_it_on_the_grove_or_far_from_everyone() -> void:
	var grove: Vector2 = _at(Vector2i(20, 20))
	var keeper := _keeper([grove])
	_crouch(me, true)
	assert_eq(keeper.aim(), grove, "crouched: not picked, the grove takes the show")
	_crouch(me, false)
	me.position = _at(Vector2i(31, 3))
	assert_eq(keeper.aim(), grove, "under the roof: not picked")
	me.position = _at(Vector2i(10, 10))
	me.downed = true
	assert_eq(keeper.aim(), grove, "downed: not picked")
	me.downed = false
	var bare := _keeper([])
	_crouch(me, true)
	for k: int in 30:
		var point: Vector2 = bare.aim()
		assert_ne(point, Vector2.INF, "a spot was found")
		assert_gte(point.distance_to(me.position), 6.0 * TILE, "6 tiles or more from everyone")
		assert_false(TerrainQuery.is_water(grid.terrain_at(Vector2i(floori(point.x / TILE), floori(point.y / TILE)))), "on land")


# --- the fall ------------------------------------------------------------------------------------

func test_standing_under_the_mark_takes_twenty() -> void:
	var keeper := _keeper()
	keeper.mark_now()
	assert_eq(marks.size(), 1)
	assert_eq(marks[0]["point"], me.position, "marked at the player's feet")
	_run(keeper, 1.4)
	assert_eq(falls.size(), 0, "not yet at 1.4 s")
	assert_eq(me.meters.health, 100.0)
	_run(keeper, 0.1)
	assert_eq(falls.size(), 1, "fallen by 1.5 s")
	assert_almost_eq(me.meters.health, 80.0, 0.001, "20 health")
	assert_eq(me.meters._last_harm, DeathCause.LIGHTNING)
	assert_eq(keeper.hits, 1)


func test_crouching_stepping_away_or_sheltering_keeps_the_health() -> void:
	var keeper := _keeper()
	keeper.mark_now()
	_crouch(me, true)
	_run(keeper, 2.0)
	assert_eq(falls.size(), 1)
	assert_eq(me.meters.health, 100.0, "crouched under the mark")
	_crouch(me, false)
	keeper.mark_now()
	me.position += Vector2(2.0 * TILE, 0.0)
	_run(keeper, 2.0)
	assert_eq(me.meters.health, 100.0, "2 tiles away")
	me.position = _at(Vector2i(31, 3))
	keeper.mark_now()
	keeper.falling[0]["point"] = me.position
	_run(keeper, 2.0)
	assert_eq(me.meters.health, 100.0, "under the roof, whatever falls on it")
	assert_eq(keeper.hits, 0)


func test_beside_the_grove_when_it_is_struck() -> void:
	var grove: Vector2 = _at(Vector2i(12, 10))
	var keeper := _keeper([grove])
	me.position = grove + Vector2(0.5 * TILE, 0.0)
	keeper.mark_now()
	assert_eq(marks[0]["point"], grove)
	_run(keeper, 2.0)
	assert_almost_eq(me.meters.health, 80.0, 0.001, "under the trees")


func test_a_mark_made_as_the_storm_ends_still_falls() -> void:
	me.position = _at(Vector2i(31, 3))
	var keeper := _keeper()
	sky.weather.start_weather(&"huracan")
	_run(keeper, STORM_S - 0.5)
	keeper.mark_now()
	var made: int = marks.size()
	_run(keeper, 2.0)
	assert_false(keeper.is_active(), "the storm is over")
	assert_eq(falls.size(), made, "and the last mark fell")


func test_killed_by_the_bolt() -> void:
	var keeper := _keeper()
	me.meters.health = 15.0
	keeper.mark_now()
	_run(keeper, 2.0)
	assert_true(me.meters.health <= 0.0 or me.meters.last_stand or me.meters.dead, "down to nothing")
	assert_eq(me.meters._last_harm, DeathCause.LIGHTNING)


# --- seen, heard and said ------------------------------------------------------------------------

func test_the_crackle_until_the_fall_then_the_bolt_for_a_fifth_of_a_second() -> void:
	var keeper := _keeper()
	var view: LightningView = keeper.view
	var sink := AudioSink.new()
	add_child_autofree(sink)
	view.audio = sink
	view.reduce_override = 0
	keeper.mark_now()
	assert_true(view.crackling(), "the crackle at the spot")
	assert_eq(view.marks.size(), 1)
	_run(keeper, 1.4)
	assert_true(view.crackling(), "all through the tell")
	assert_eq(view.bolts.size(), 0)
	_run(keeper, 0.1)
	assert_false(view.crackling(), "the crackle ends when the bolt falls")
	assert_eq(view.bolts.size(), 1, "the bolt")
	assert_eq(view.flashes, 1, "the flash")
	assert_eq(sink.played, [[&"thunder", 0.0]], "the thunder at full beside the viewed player")
	# The step the bolt fell in already ran a tenth of its fifth.
	_run(keeper, 0.05)
	assert_eq(view.flash_left_s, 0.0, "the flash is gone within a tenth")
	assert_eq(view.bolts.size(), 1, "the bolt still")
	_run(keeper, 0.1)
	assert_eq(view.bolts.size(), 0, "and gone after a fifth of a second")
	assert_false(view.crackling())


func test_every_peer_draws_the_same_bolt() -> void:
	var foot := Vector2(203.0, 517.0)
	var seed_value: int = LightningView.bolt_seed(INDEX, 3)
	assert_eq(seed_value, LightningView.bolt_seed(INDEX, 3))
	assert_ne(seed_value, LightningView.bolt_seed(INDEX, 4))
	var a: PackedVector2Array = LightningView.jags(foot, 300.0, seed_value)
	assert_eq(a, LightningView.jags(foot, 300.0, seed_value), "the same jags")
	assert_eq(a[a.size() - 1], foot, "down to the spot")
	assert_lte(a[0].y, 300.0, "from the top of the view")
	for k: int in range(1, a.size()):
		var rise: float = a[k].y - a[k - 1].y
		var lean: float = absf(a[k].x - a[k - 1].x)
		assert_lte(rise, 10.0)
		assert_between(lean, 1.0, 3.0)
	var taller: PackedVector2Array = LightningView.jags(foot, 100.0, seed_value)
	assert_gt(taller.size(), a.size())
	for k: int in range(1, a.size()):
		assert_eq(taller[taller.size() - k], a[a.size() - k], "a taller view draws the same bolt where they meet (%d)" % k)
	assert_ne(LightningView.jags(foot, 300.0, LightningView.bolt_seed(INDEX, 4)), a, "another strike, other jags")


func test_a_bolt_above_the_view_is_drawn_without_an_error() -> void:
	var keeper := _keeper()
	var sink := AudioSink.new()
	add_child_autofree(sink)
	keeper.view.audio = sink
	var top_y: float = -1000.0
	var high := Vector2(me.position.x, top_y - 500.0)
	assert_eq(LightningView.jags(high, top_y, 1).size(), 1, "no jags above the top: a lone point")
	assert_gte(LightningView.jags(Vector2(0.0, 0.0), top_y, 1).size(), 2, "below it, the jags to the top")
	keeper.view._on_fell(Vector2(me.position.x, -100000.0), 1)
	await wait_process_frames(3)
	assert_true(keeper.view.bolts.has(1), "the bolt is drawn (off the view) with no error")


func test_reduced_flashes_keep_the_bolt_and_the_thunder() -> void:
	var keeper := _keeper()
	var view: LightningView = keeper.view
	var sink := AudioSink.new()
	add_child_autofree(sink)
	view.audio = sink
	view.reduce_override = 1
	keeper.mark_now()
	_run(keeper, 1.6)
	assert_eq(view.flashes, 0, "no full-screen white")
	assert_eq(view.flash_left_s, 0.0)
	assert_eq(view.bolts.size(), 1, "the bolt is drawn")
	assert_eq(sink.played.size(), 1, "the thunder plays")


# --- el-tiempo-se-ve-venir: the crackle that closes, the two strokes, the burnt ground ---------------

func test_solo_the_crackle_closes_on_the_spot_and_climbs_the_same_on_every_peer() -> void:
	var tell: float = _rayos().warning_lead_s
	assert_eq(BoltArt.stage(0.0, tell), 0)
	assert_eq(BoltArt.stage(tell * 0.5, tell), 1)
	assert_eq(BoltArt.stage(tell * 0.99, tell), 2)
	assert_eq(BoltArt.stage(tell * 3.0, tell), 2, "a late fall keeps the last look")
	var reach: Array[float] = []
	for now: int in 3:
		var arcs: Array[PackedVector2Array] = BoltArt.arcs(5, 3, now)
		assert_eq(arcs, BoltArt.arcs(5, 3, now), "the same strike and step, the same sparks")
		assert_ne(arcs, BoltArt.arcs(5, 4, now), "they jump each step")
		assert_ne(arcs, BoltArt.arcs(6, 3, now), "and are another strike's elsewhere")
		assert_eq(arcs.size(), [3, 5, 7][now], "more and more of them")
		var widest: float = 0.0
		for index: int in arcs.size():
			for point: Vector2 in arcs[index]:
				assert_eq(point, point.round(), "whole pixels")
			widest = maxf(widest, absf(arcs[index][0].x))
		reach.append(widest)
	assert_gt(reach[0], reach[2], "nearer and nearer the spot")
	var leader: PackedVector2Array = BoltArt.arcs(5, 3, 2)[0]
	assert_lt(leader[2].y, -7.0, "the last ones climb, where the bolt will fall")


func test_solo_the_bolt_is_crooked_and_forked_and_still_ends_on_its_spot() -> void:
	var foot := Vector2(203.0, 517.0)
	var line: PackedVector2Array = LightningView.jags(foot, 200.0, 77)
	var crooked: PackedVector2Array = BoltArt.crooked(line, 4)
	assert_eq(crooked, BoltArt.crooked(line, 4))
	assert_eq(crooked[crooked.size() - 1], foot, "down to the spot")
	assert_eq(crooked.size(), line.size() * 2 - 1, "a kink in the middle of each jag")
	var taller: PackedVector2Array = BoltArt.crooked(LightningView.jags(foot, 100.0, 77), 4)
	for k: int in range(1, crooked.size() - 1):
		assert_eq(taller[taller.size() - k], crooked[crooked.size() - k], "the same kinks in a taller view")
	var branches: Array[PackedVector2Array] = BoltArt.branches(line, 4)
	assert_gt(branches.size(), 0, "it forks")
	for branch: PackedVector2Array in branches:
		assert_true(line.has(branch[0]), "off the trunk")
		assert_gt(branch[branch.size() - 1].y, branch[0].y, "and down")


func test_solo_a_bolt_on_land_flashes_with_its_fall_glows_and_burns_the_ground() -> void:
	var keeper := _keeper()
	var view: LightningView = keeper.view
	var sink := AudioSink.new()
	add_child_autofree(sink)
	view.audio = sink
	view.reduce_override = 0
	watch_signals(view.scorches)
	var spot: Vector2 = _at(Vector2i(20, 20))
	view._on_fell(spot, 3)
	assert_true(view._flash.visible, "the flash is in the frame of the bolt")
	assert_almost_eq(view._flash.color.a, view.tuning.flash_alpha, 0.001)
	assert_signal_emit_count(view.scorches, "ground_scorched", 1)
	assert_eq(view.scorches.spots.size(), 1, "a burnt spot where it fell")
	assert_eq(view.scorches.spots[0]["point"], spot)
	view.step(view.tuning.bolt_s + 0.05)
	assert_false(view._flash.visible)
	assert_true(view.bolts.is_empty(), "the bolt is over")
	assert_true(view.embers.has(3), "its glow hangs on")
	view.step(1.0)
	assert_true(view.embers.is_empty())
	assert_eq(view.scorches.alpha(1.0), 1.0)
	view.scorches.step(view.tuning.scorch_s - 3.0)
	assert_eq(view.scorches.spots.size(), 1, "the ground stays burnt")
	assert_lt(view.scorches.alpha(view.tuning.scorch_s - 1.0), 0.5, "and wears away")
	view.scorches.step(3.0)
	assert_true(view.scorches.spots.is_empty(), "and is gone")
	assert_eq(me.meters.health, 100.0, "it hurt nobody and burnt nothing else")


func test_solo_a_bolt_in_the_water_burns_nothing() -> void:
	var keeper := _keeper()
	var sink := AudioSink.new()
	add_child_autofree(sink)
	keeper.view.audio = sink
	keeper.view._on_fell(_at(Vector2i(60, 60)), 1)
	assert_true(keeper.view.scorches.spots.is_empty(), "deep water keeps no mark")
	assert_true(keeper.view.bolts.has(1), "the bolt is seen all the same")
	await wait_process_frames(2)


func test_solo_every_look_of_a_strike_is_drawn_without_an_error() -> void:
	var keeper := _keeper()
	var sink := AudioSink.new()
	add_child_autofree(sink)
	keeper.view.audio = sink
	for calm: int in [0, 1]:
		keeper.view.reduce_override = calm
		keeper.mark_now()
		for index: int in 30:
			_run(keeper, 0.1)
			await wait_process_frames(1)
	assert_eq(falls.size(), 2)


func test_the_thunder_is_softer_far_from_the_viewed_player() -> void:
	var keeper := _keeper()
	var view: LightningView = keeper.view
	var sink := AudioSink.new()
	add_child_autofree(sink)
	view.audio = sink
	me.position = _at(Vector2i(31, 3))
	keeper.mark_now()
	keeper.falling[0]["point"] = _at(Vector2i(31, 20))
	_run(keeper, 2.0)
	assert_eq(sink.played, [[&"thunder", 0.0]], "17 tiles is still near (20 tiles round the player)")
	me.position = _at(Vector2i(1, 1))
	keeper.mark_now()
	keeper.falling[0]["point"] = _at(Vector2i(38, 28))
	_run(keeper, 2.0)
	assert_eq(sink.played.size(), 2)
	if sink.played.size() == 2:
		assert_eq(sink.played[1], [&"thunder", view.bank.thunder_far_db], "far off, at the bank's far level")
	assert_eq(view.bank.thunder_far_db, -12.0)


func test_the_line_once_on_an_island_when_a_bolt_falls_close() -> void:
	var keeper := _keeper()
	var watch := LightningWatch.new()
	add_child_autofree(watch)
	watch.set_process(false)
	watch.bind(session, CoopSession.HOST_ID, null)
	watch.step()
	keeper.mark_now()
	keeper.falling[0]["point"] = me.position + Vector2(10.0 * TILE, 0.0)
	_run(keeper, 2.0)
	assert_eq(watch.said, 0, "10 tiles away: nothing")
	for k: int in 3:
		keeper.mark_now()
		keeper.falling[0]["point"] = me.position + Vector2(5.0 * TILE, 0.0)
		_run(keeper, 2.0)
	assert_eq(watch.said, 1, "three close bolts, the line once")
	assert_eq(watch.last_line, "¡Ñó, cayó cerquita! Pa'l piso, pa'l piso.")
	# A new island starts it over.
	keeper.free()
	var next := _keeper()
	watch.step()
	next.mark_now()
	next.falling[0]["point"] = me.position + Vector2(5.0 * TILE, 0.0)
	_run(next, 2.0)
	assert_eq(watch.said, 2, "once more on the next island")


# la-tropa-entera: whoever is dead has no body to throw down.
func test_a_bolt_beside_a_dead_body_says_nothing_to_whoever_left_it() -> void:
	var keeper := _keeper()
	var notice := NOTICE_SCENE.instantiate() as HudNotice
	add_child_autofree(notice)
	var watch := LightningWatch.new()
	add_child_autofree(watch)
	watch.set_process(false)
	watch.bind(session, CoopSession.HOST_ID, notice)
	watch.step()
	me.meters.set_block_signals(true)
	me.meters.dead = true
	me.meters.set_block_signals(false)
	keeper.mark_now()
	keeper.falling[0]["point"] = me.position + Vector2(4.0 * TILE, 0.0)
	_run(keeper, 1.6)
	assert_eq(watch.said, 0)
	assert_eq(notice.shown_text(), "")


func test_a_player_who_cannot_speak_reads_the_line_on_the_notice_row() -> void:
	var keeper := _keeper()
	var notice := NOTICE_SCENE.instantiate() as HudNotice
	add_child_autofree(notice)
	var watch := LightningWatch.new()
	add_child_autofree(watch)
	watch.set_process(false)
	watch.bind(session, CoopSession.HOST_ID, notice)
	watch.step()
	me.meters.last_stand = true
	assert_false(ConditionCheck.can_speak(me), "in a last stand, no voice")
	keeper.mark_now()
	keeper.falling[0]["point"] = me.position + Vector2(4.0 * TILE, 0.0)
	_run(keeper, 1.6)
	assert_eq(watch.said, 1)
	assert_eq(notice.shown_text(), "¡Ñó, cayó cerquita! Pa'l piso, pa'l piso.", "on the notice row")
