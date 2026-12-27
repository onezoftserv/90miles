extends GutTest
## el-chapuzon (island-generation "The patrol that stops", "Robbing the anchored boat", "The anchor ends
## at dusk"; guardacostas-stealth "A boat at anchor", "The crew in the water sees"; content-data). Its data
## and words; its fit read by the island's own family; one stay in four on dice of its own, never at run
## seed 0 or before island 2; a circle fitted to the water or shrunk. Then on a test world (a small island
## on deep water, no session, the boat's clock and the island clock set by hand, the keeper stepped by
## hand): the boat at anchor (only from its lap, it holds its place and its clock stands, a client keeps
## its synced place, no water watch and no sweep, noise, smoke, a seen launch and a squall end it, the
## music and the motor read it); the keeper (the moment, once a run and once a stay, the swimmers' places
## from the island clock, the crew's sight and its alarm, the theft at the stern all or nothing, dusk and
## its two lines, the next morning after a long sleep, any other end silent). The shell's run with 1
## player is test_el_chapuzon_solo.gd; host and client are test_el_chapuzon_net.gd.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const PIECE: StringName = &"patrol_stops"
const FLAG: StringName = &"set_piece:patrol_stops:anclada"
const ROBBED: StringName = &"set_piece:patrol_stops:robada"
const F := DataEnums.ChainFamily
const DAY := DataEnums.DayPhase.DAY
const NIGHT := DataEnums.DayPhase.NIGHT
const MOVE := MovementStep.Move
const STEALTH := MovementStep.Stealth
const ROLL_SEEDS: int = 2000
const STEP_S: float = 0.1
const TILE: float = 16.0
## Ten in the morning (DayClock: 06:00 at 0 s, 30 s an hour).
const MORNING_S: float = 120.0
const LINES: Array[StringName] = [&"chapuzon_anchor", &"chapuzon_seen", &"chapuzon_taken", &"chapuzon_full", &"chapuzon_over", &"chapuzon_missing"]
const CONTRACTIONS: Array[String] = ["pa'", "'tá", "'toy", "na'", "to'", "'taba"]

var catalog: ContentCatalog
var piece: SetPieceData
var tuning: ChapuzonTuning
var words: HudText = HudText.load_default()
var island: SmallIsland
var world: CreatureWorld
var root: Node2D
var events: WorldEvents
var watch: PatrolWatch
var boat: Creature
var brain: PatrolRoute
var patrol: PatrolData
var climate: ClimateState
var me: PlayerBody


func before_all() -> void:
	catalog = GameState.content


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	SetPieceSites.hold_off()
	piece = catalog.get_entry(&"set_pieces", PIECE) as SetPieceData
	tuning = ChapuzonTuning.standard()
	island = SmallIsland.make(SmallIsland.PLAIN)
	world = CreatureWorld.new()
	world.terrain = island.terrain
	world.nav = CreatureNav.build(island.terrain, island.size)
	world.phase = DAY
	world.weather_override = catalog.get_entry(&"weather", &"calm") as WeatherData
	root = Node2D.new()
	add_child_autofree(root)
	events = WorldEvents.new()
	events.world = world
	root.add_child(events)
	world.events = events
	watch = PatrolWatch.new()
	watch.world = world
	boat = _boat(&"patrol_boat")
	patrol = boat.data.patrol
	climate = ClimateState.new()
	climate.phase = DAY
	climate.time_of_day_s = MORNING_S
	climate.day = 1
	# The lone player on the beach, crouched in cover unless a test says otherwise (the crew sees no one).
	me = _player(Vector2(19, 19))
	me.stealth_state = STEALTH.HIDDEN


func after_each() -> void:
	SetPieceSites.hold_off()
	WeatherManager.stop()


func _boat(id: StringName) -> Creature:
	var made := Creature.make(catalog.get_entry(&"creatures", id) as CreatureData)
	made.world = world
	root.add_child(made)
	brain = made.brain as PatrolRoute
	watch.boats.append(made)
	return made


func _player(cell: Vector2) -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	body.player_input.enabled = false
	body.auto_advance = false
	body.global_position = (cell + Vector2(0.5, 0.5)) * TILE
	return body


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		boat.advance(STEP_S)


# The boat `lap_s` seconds into its lap, settled with a zero-length tick.
func _lap_at(lap_s: float) -> void:
	brain.set_clock(patrol.horizon_warning_s + lap_s)
	boat.advance(0.0)


# The keeper on the test world as island 2: no session, its frames off, the boat and the lone player
# watched, the test's clock and record.
func _keeper() -> Chapuzon:
	var keeper := Chapuzon.new()
	add_child_autofree(keeper)
	keeper.set_physics_process(false)
	keeper.setup(null, 2, island.terrain, island.size)
	keeper.climate = climate
	keeper.record = RunRecord.new()
	keeper.watched_boats.assign([boat])
	keeper.watched_bodies.assign([me])
	return keeper


# The boat on its lap and the keeper anchoring it at once.
func _anchored() -> Chapuzon:
	_lap_at(10.0)
	var keeper := _keeper()
	keeper.step(STEP_S)
	assert_true(keeper.was_anchored(), "anchored on a morning lap")
	return keeper


func _count(id: StringName) -> int:
	return me.inventory.count_id(id)


# --- data and words ------------------------------------------------------------------------------

func test_the_pieces_data_loads() -> void:
	assert_not_null(piece, "the set piece is content")
	if piece == null:
		return
	assert_eq(piece.chain_families, [F.SANDBAR, F.COAST, F.MANGROVE, F.REEF, F.ROCK] as Array[DataEnums.ChainFamily])
	assert_true(piece.chain_ids.is_empty() and piece.distance_bands.is_empty(), "no chain ids, no bands")
	assert_eq(piece.min_island, 2)
	assert_almost_eq(piece.chance, 0.25, 0.0001)
	assert_true(piece.once_per_run, "once a run")
	assert_eq(piece.placement, DataEnums.Placement.OFFSHORE, "out at sea, where the boat stands")
	assert_true(piece.spawns.is_empty() and piece.choices.is_empty(), "it brings no creature and asks nothing")
	var rows: Array[String] = []
	for row: SpawnEntryData in piece.contents:
		rows.append("%s %d %d %d" % [row.ref_id, row.kind, row.count.x, row.count.y])
	assert_eq(rows, ["flare 0 1 1", "life_vest 0 1 1"] as Array[String], "a flare and a life vest at the stern")
	for text: String in [piece.name_es, piece.name_en, piece.description_es, piece.description_en]:
		assert_false(text.strip_edges().is_empty(), "named and described in both languages")
	assert_eq(ContentValidator.validate(catalog), PackedStringArray(), "the content validates")


func test_the_tuning() -> void:
	assert_eq(tuning.piece_id, PIECE)
	assert_eq(tuning.flag, FLAG)
	assert_eq(tuning.robbed_flag, ROBBED)
	assert_eq(SetPieceSites.flag_of(PIECE, &"anclada"), FLAG, "set pieces' flags")
	assert_eq(SetPieceSites.flag_of(PIECE, &"robada"), ROBBED)
	assert_eq(tuning.latest_anchor_s, 240.0, "14:00 on the day clock")
	assert_eq(tuning.crew_radii_tiles, [3.0, 2.5, 2.0] as Array[float])
	assert_eq(tuning.fallback_radius_tiles, 1.0)
	assert_almost_eq(tuning.crew_speed_tiles_s, 0.6, 0.0001)
	assert_almost_eq(tuning.crew_sight_tiles, 3.5, 0.0001)
	assert_almost_eq(tuning.stern_tiles, 2.5, 0.0001)
	assert_almost_eq(tuning.grab_tiles, 1.5, 0.0001)
	assert_almost_eq(tuning.hold_s, 2.0, 0.0001)
	assert_same(Chapuzon.piece_of(tuning), piece, "the tuning names the piece")
	assert_eq(patrol.squad_size, 3, "a crew of three swims")


func test_its_words() -> void:
	for key: StringName in LINES:
		assert_false(words.line(key, "es").strip_edges().is_empty(), "%s in Spanish" % key)
		assert_false(words.line(key, "en").strip_edges().is_empty(), "%s in English" % key)
	var shout: String = words.line(&"chapuzon_seen", "es")
	assert_eq(shout, "¡Capitán, hay un elemento en la zona!", "a soldier's formal shout, true of whoever he saw, wet or dry")
	for contraction: String in CONTRACTIONS:
		assert_false(shout.contains(contraction), "no contraction in a soldier's mouth")
	var taken: String = words.line(&"chapuzon_taken", "es").to_lower()
	for row: SpawnEntryData in piece.contents:
		var item := catalog.get_entry(&"items", row.ref_id) as ItemData
		assert_string_contains(taken, item.name_es.to_lower(), "the theft's line names what lies at the stern")
	assert_string_contains(words.line(&"chapuzon_anchor", "es"), "el capitán")
	assert_false(words.line(&"chapuzon_anchor", "es").contains("Rodríguez"), "nobody has told the player his name yet")
	assert_eq(words.prompt_verbs.get(ChapuzonGrab.PROMPT_ID, PackedStringArray()), PackedStringArray(["Registrar", "Search"]))
	assert_eq(words.prompt_labels.get(ChapuzonGrab.PROMPT_ID, PackedStringArray()), PackedStringArray(["la lancha de la guardia", "the patrol boat"]))


# --- where and how often -------------------------------------------------------------------------

func test_it_fits_by_the_islands_own_family() -> void:
	for family: DataEnums.ChainFamily in [F.SANDBAR, F.COAST, F.MANGROVE, F.REEF, F.ROCK]:
		assert_true(SetPieceSites.fits_family(piece, family), "fits family %d" % family)
	for family: DataEnums.ChainFamily in [F.LIGHTHOUSE, F.STORM, F.SHIPWRECK, F.FINAL]:
		assert_false(SetPieceSites.fits_family(piece, family), "not family %d: no squad lands there" % family)


func test_one_stay_in_four_never_at_seed_0_nor_on_island_1() -> void:
	SetPieceSites.unpin_all()
	var held: int = 0
	for run_seed: int in range(1, ROLL_SEEDS + 1):
		if Chapuzon.stands(piece, F.COAST, run_seed, 3):
			held += 1
		assert_false(SetPieceSites.rolled(piece, run_seed, 1), "never on island 1 (seed %d)" % run_seed)
	var share: float = float(held) / float(ROLL_SEEDS)
	assert_between(share, 0.21, 0.29, "about one stay in four (%.3f)" % share)
	assert_false(Chapuzon.stands(piece, F.COAST, 0, 2), "never at run seed 0")
	assert_false(Chapuzon.stands(piece, F.STORM, 1, 5), "never on the storm key")
	SetPieceSites.hold_off()


func test_a_circle_lies_on_water_or_shrinks() -> void:
	var radii: Array[float] = [3.0, 2.5, 2.0]
	var centre: Vector2 = IslandLayout.cell_center(Vector2i.ZERO)
	var sea: Callable = func(_cell: Vector2i) -> bool: return true
	assert_eq(Chapuzon.fit_radius(centre, 0, radii, 1.0, sea), 3.0, "its own radius on open water")
	assert_eq(Chapuzon.fit_radius(centre, 1, radii, 1.0, sea), 2.5)
	assert_eq(Chapuzon.fit_radius(centre, 2, radii, 1.0, sea), 2.0)
	assert_eq(Chapuzon.fit_radius(centre, 3, radii, 1.0, sea), 3.0, "the list repeats")
	var near: Callable = func(cell: Vector2i) -> bool: return Vector2(cell).length() <= 2.6
	assert_false(Chapuzon.circle_on_water(centre, 3.0, near), "land 3 tiles out")
	assert_eq(Chapuzon.fit_radius(centre, 0, radii, 1.0, near), 2.0, "the smaller radii, largest first")
	var closer: Callable = func(cell: Vector2i) -> bool: return Vector2(cell).length() <= 1.5
	assert_eq(Chapuzon.fit_radius(centre, 0, radii, 1.0, closer), 1.0, "then the fallback")
	var none: Callable = func(cell: Vector2i) -> bool: return cell == Vector2i.ZERO
	assert_eq(Chapuzon.fit_radius(centre, 0, radii, 1.0, none), 0.0, "no circle: at the boat's side")


# --- the boat at anchor --------------------------------------------------------------------------

func test_the_anchored_state_is_in_sight_and_no_alert() -> void:
	assert_eq(PatrolRoute.State.ANCHORED, 7, "appended")
	assert_true(PatrolRoute.is_in_sight_state(PatrolRoute.State.ANCHORED))
	assert_false(PatrolRoute.is_alert_state(PatrolRoute.State.ANCHORED))
	var music := DangerMusicTuning.new()
	music.patrol_near_tiles = 4.0
	music.patrol_far_tiles = 20.0
	assert_eq(DangerMusic.boat_level(PatrolRoute.State.ANCHORED, PatrolRoute.Squad.NONE, 30.0, 20.0, 8.0, music), DangerMusic.boat_level(PatrolRoute.State.LAP, PatrolRoute.Squad.NONE, 30.0, 20.0, 8.0, music), "the music reads it as the lap")
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	assert_eq(PatrolSwell.level(PatrolRoute.State.ANCHORED, 30.0, 20.0, 1.0, bank), 0.0, "the engine is off")
	assert_gt(PatrolSwell.level(PatrolRoute.State.LAP, 30.0, 20.0, 1.0, bank), 0.0, "on the lap it is heard")


func test_a_boat_anchors_only_from_its_lap_and_holds_still() -> void:
	brain.set_clock(0.0)
	boat.advance(0.0)
	assert_eq(boat.state_name(), &"HORIZON")
	assert_false(brain.anchor(), "not from the horizon")
	_lap_at(10.0)
	assert_true(brain.anchor(), "from its lap")
	assert_eq(boat.state_name(), &"ANCHORED")
	assert_eq(boat.state_id, PatrolRoute.State.ANCHORED, "synced at once")
	assert_true(brain.anchored() and brain.in_sight() and not brain.alerting())
	assert_false(brain.anchor(), "once anchored")
	var at: Vector2 = boat.position
	var facing: Vector2 = boat.facing
	var clock: float = brain.clock_s
	_run(5.0)
	assert_eq(boat.state_name(), &"ANCHORED")
	assert_eq(boat.position, at, "it holds its place")
	assert_eq(boat.facing, facing, "and its facing")
	assert_almost_eq(brain.clock_s, clock, 0.0001, "its clock stands")
	assert_almost_eq(boat.route_t, clock, 0.0001, "its synced clock too")
	assert_false(boat.light_on, "no light by day")
	brain.weigh_anchor()
	assert_eq(boat.state_name(), &"LAP", "back on its lap")
	assert_eq(boat.state_id, PatrolRoute.State.LAP)
	_run(1.0)
	assert_almost_eq(brain.clock_s, clock + 1.0, 0.0001, "the lap resumes where it stopped")
	assert_ne(boat.position, at, "and it moves on")
	var dawn: Creature = _boat(&"lancha_de_las_seis")
	dawn.advance(0.0)
	(dawn.brain as PatrolRoute).enter(PatrolRoute.State.LAP)
	assert_false((dawn.brain as PatrolRoute).anchor(), "a boat that passes by never anchors")


func test_a_client_keeps_the_anchored_boats_synced_place() -> void:
	_lap_at(10.0)
	brain.anchor()
	var view: PatrolView = boat.view()
	var at: Vector2 = boat.position
	var clock: float = boat.route_t
	view.step_client(boat, 1.0)
	assert_eq(boat.position, at, "the synced place stands")
	assert_almost_eq(boat.route_t, clock, 0.0001, "the clock does not run")
	boat.state_id = PatrolRoute.State.LAP
	view.step_client(boat, 1.0)
	assert_almost_eq(boat.route_t, clock + 1.0, 0.0001, "on the lap a client runs the clock")


func test_at_anchor_it_keeps_no_water_watch_and_sweeps_nothing() -> void:
	_lap_at(10.0)
	brain.anchor()
	var swimmer: PlayerBody = _player(boat.position / TILE + Vector2(1.5, 0.0) - Vector2(0.5, 0.5))
	swimmer.movement_state = MOVE.SWIM
	watch_signals(boat)
	_run(3.0)
	assert_eq(boat.state_name(), &"ANCHORED", "a swimmer beside it is the crew's to see, not the boat's")
	assert_signal_emit_count(boat, "patrol_alerted", 0)
	swimmer.global_position = me.global_position
	swimmer.movement_state = MOVE.WALK
	world.spawner = func(_data: CreatureData, _at: Vector2) -> Creature: return null
	brain._sweep_due = true
	_run(1.0)
	assert_eq(boat.state_name(), &"ANCHORED", "a sweep that falls due waits for the lap")
	brain.weigh_anchor()
	boat.advance(STEP_S)
	assert_eq(boat.state_name(), &"DOCKED", "back on its lap, it sweeps")
	assert_eq(brain.dock_cause(), &"sweep")


func test_noise_and_smoke_weigh_the_anchor_first() -> void:
	_lap_at(10.0)
	brain.anchor()
	watch_signals(boat)
	events.make_noise(boat.position + Vector2(3.0 * TILE, 0.0), 15.0, &"test")
	assert_false(brain.anchored(), "a noise weighs it")
	assert_eq(boat.state_name(), &"ALERT_SEARCH", "and is answered as on the lap")
	assert_eq((get_signal_parameters(boat, "patrol_alerted", 0) as Array)[0], &"noise")
	_run(patrol.alert_s + 0.5)
	assert_eq(boat.state_name(), &"LAP")
	assert_true(brain.anchor(), "anchored again")
	var fire := Node2D.new()
	fire.position = IslandLayout.cell_center(Vector2i(19, 19))
	root.add_child(fire)
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	_run(1.2)
	assert_false(brain.anchored(), "smoke weighs it")
	assert_eq((get_signal_parameters(boat, "patrol_alerted", 1) as Array)[0], &"smoke")


func test_a_seen_launch_and_a_squall_end_the_anchor() -> void:
	_lap_at(10.0)
	brain.anchor()
	me.stealth_state = STEALTH.VISIBLE
	brain.launch_seen(me)
	assert_false(brain.anchored(), "a seen launch weighs it")
	assert_true(brain.alerting(), "and is a spot")
	boat = _boat(&"patrol_boat")
	_lap_at(10.0)
	assert_true(brain.anchor())
	world.weather_override = catalog.get_entry(&"weather", &"squall") as WeatherData
	_run(0.5)
	assert_eq(boat.state_name(), &"AWAY", "a squall sends it to port")
	assert_false(brain.anchored())


# --- the keeper ----------------------------------------------------------------------------------

func test_the_moment_waits_for_a_morning_lap_with_nobody_ashore() -> void:
	var keeper: Chapuzon = _keeper()
	brain.set_clock(0.0)
	boat.advance(0.0)
	keeper.step(STEP_S)
	assert_false(keeper.was_anchored(), "not while the boat is on the horizon")
	_lap_at(10.0)
	climate.time_of_day_s = 245.0
	keeper.step(STEP_S)
	assert_false(keeper.was_anchored(), "not after 14:00")
	climate.phase = NIGHT
	climate.time_of_day_s = 30.0
	keeper.step(STEP_S)
	assert_false(keeper.was_anchored(), "not by night")
	climate.phase = DAY
	climate.time_of_day_s = MORNING_S
	me.left_island = true
	keeper.step(STEP_S)
	assert_false(keeper.was_anchored(), "not while nobody is on the island")
	me.left_island = false
	boat.dinghy_stolen = true
	keeper.step(STEP_S)
	assert_false(keeper.was_anchored(), "not a boat whose dinghy was stolen")
	boat.dinghy_stolen = false
	var other: Creature = Creature.make(catalog.get_entry(&"creatures", &"patrol_boat") as CreatureData)
	other.world = world
	root.add_child(other)
	other.advance(0.0)
	(other.brain as PatrolRoute).enter(PatrolRoute.State.DOCKED)
	other.squad_state = PatrolRoute.Squad.ASHORE
	keeper.watched_boats.assign([boat, other])
	keeper.step(STEP_S)
	assert_false(keeper.was_anchored(), "not while a squad is ashore on the island")
	assert_false(keeper.done, "still waiting")
	other.squad_state = PatrolRoute.Squad.NONE
	keeper.step(STEP_S)
	assert_true(keeper.was_anchored(), "a morning lap, nobody ashore, a player on the island")
	assert_true(brain.anchored(), "the boat anchors where it stands")
	assert_eq(keeper.boat_name, boat.name)
	assert_eq(keeper.anchor_px, boat.position)
	assert_almost_eq(keeper.stern_px.distance_to(boat.position), tuning.stern_tiles * TILE, 0.001, "the stern behind the centre")
	assert_almost_eq((boat.position - keeper.stern_px).normalized().dot(boat.facing.normalized()), 1.0, 0.0001, "behind it, along its facing")
	assert_eq(keeper.said, [Chapuzon.ANCHOR_LINE] as Array[StringName])
	assert_true(keeper.record.has_flag(FLAG), "the run's flag")
	assert_almost_eq(keeper.dusk_at_s, DayClock.DAY_S + DayClock.DUSK_START_S, 0.001, "dusk of that day")
	assert_true(keeper.point.enabled, "the stern is offered")
	assert_eq(keeper.point.position, keeper.stern_px)


func test_once_a_run_and_once_a_stay() -> void:
	_lap_at(10.0)
	var keeper: Chapuzon = _keeper()
	keeper.record.set_flag(FLAG)
	keeper.step(STEP_S)
	assert_false(keeper.was_anchored(), "a run that saw it anchor never sees it again")
	assert_false(brain.anchored())
	assert_true(keeper.done)
	var fresh: Chapuzon = _keeper()
	fresh.step(STEP_S)
	assert_true(fresh.was_anchored())
	climate.time_of_day_s = DayClock.DUSK_START_S
	fresh.step(STEP_S)
	assert_true(fresh.over, "dusk")
	climate.day = 2
	climate.time_of_day_s = MORNING_S
	_lap_at(20.0)
	fresh.step(STEP_S)
	assert_false(brain.anchored(), "once a stay")


func test_the_swimmers_go_round_their_circles_by_the_island_clock() -> void:
	var keeper: Chapuzon = _anchored()
	assert_eq(keeper.radii, PackedFloat32Array([3.0, 2.5, 2.0]), "open water: every swimmer at its own radius")
	assert_eq(keeper.turns, PackedFloat32Array([1.0, -1.0, 1.0]), "clockwise and back in turn")
	var bow: float = boat.facing.angle()
	var start: float = keeper.started_s
	for i: int in 3:
		assert_almost_eq(keeper.starts[i], bow + TAU * float(i) / 3.0, 0.0001, "120 degrees apart")
		var at: Vector2 = keeper.swimmer_px(i, start)
		assert_almost_eq(at.distance_to(keeper.anchor_px), keeper.radii[i] * TILE, 0.001)
		var later: Vector2 = keeper.swimmer_px(i, start + 10.0)
		var swept: float = (at - keeper.anchor_px).angle_to(later - keeper.anchor_px)
		assert_almost_eq(swept, keeper.turns[i] * tuning.crew_speed_tiles_s / keeper.radii[i] * 10.0, 0.0001, "0.6 tiles a second round its circle")
		for k: int in 60:
			var point: Vector2 = keeper.swimmer_px(i, start + float(k))
			assert_true(TerrainQuery.is_water(island.terrain.terrain_at(CreatureNav.cell_of(point))), "always on water")
	climate.time_of_day_s += 7.0
	assert_almost_eq(keeper.island_clock_s(), DayClock.DAY_S + MORNING_S + 7.0, 0.0001, "the island clock is the day's")
	var copy := Chapuzon.new()
	add_child_autofree(copy)
	copy.set_physics_process(false)
	copy.setup(null, 2)
	copy._anchor_at(keeper.boat_name, keeper.anchor_px, keeper.stern_px, keeper.radii, keeper.starts, keeper.turns, keeper.started_s, false)
	for i: int in 3:
		assert_eq(copy.swimmer_px(i, start + 33.0), keeper.swimmer_px(i, start + 33.0), "another peer places the crew alike")
	assert_true(copy.said.is_empty(), "caught up, no line")


func test_a_swimmer_with_no_circle_stays_at_the_boats_side() -> void:
	var keeper := Chapuzon.new()
	add_child_autofree(keeper)
	keeper.set_physics_process(false)
	keeper.setup(null, 2)
	var at := Vector2(100.0, 100.0)
	var stern := at - Vector2(2.5 * TILE, 0.0)
	keeper._anchor_at(&"Creature1", at, stern, PackedFloat32Array([0.0, 0.0]), PackedFloat32Array([0.0, 0.0]), PackedFloat32Array([1.0, -1.0]), 0.0, false)
	assert_eq(keeper.swimmer_px(0, 50.0), at + Vector2(0.0, TILE), "a tile off its side")
	assert_eq(keeper.swimmer_px(1, 50.0), at - Vector2(0.0, TILE), "the other side")


func test_the_crew_sees_who_is_in_sight_and_not_hidden() -> void:
	var keeper: Chapuzon = _anchored()
	var now: float = keeper.island_clock_s()
	var swimmer: Vector2 = keeper.swimmer_px(0, now)
	var out: Vector2 = (swimmer - keeper.anchor_px).normalized()
	me.stealth_state = STEALTH.VISIBLE
	me.movement_state = MOVE.SWIM
	me.global_position = swimmer + out * 3.4 * TILE
	assert_true(keeper.crew_sees(me, now), "3.4 tiles from a swimmer")
	me.global_position = swimmer + out * 3.7 * TILE
	assert_false(keeper.crew_sees(me, now), "3.7 tiles from the nearest")
	me.global_position = swimmer + out * 1.0 * TILE
	me.stealth_state = STEALTH.SUBMERGED
	assert_false(keeper.crew_sees(me, now), "under the water")
	me.stealth_state = STEALTH.HIDDEN
	assert_false(keeper.crew_sees(me, now), "hidden")
	me.stealth_state = STEALTH.VISIBLE
	me.captive = true
	assert_false(keeper.crew_sees(me, now), "a captive")
	me.captive = false
	me.left_island = true
	assert_false(keeper.crew_sees(me, now), "gone from the island")
	me.left_island = false
	assert_true(keeper.crew_sees(me, now))


func test_the_crews_alarm_ends_the_anchor_and_the_boat_answers() -> void:
	var keeper: Chapuzon = _anchored()
	var now: float = keeper.island_clock_s()
	var swimmer: Vector2 = keeper.swimmer_px(0, now)
	me.stealth_state = STEALTH.VISIBLE
	me.movement_state = MOVE.SWIM
	me.global_position = swimmer + (swimmer - keeper.anchor_px).normalized() * 2.0 * TILE
	watch_signals(boat)
	watch_signals(keeper)
	keeper.step(STEP_S)
	assert_true(keeper.over, "the anchor is over")
	assert_eq(keeper.ending, Chapuzon.ENDED_CREW)
	assert_eq(keeper.said, [Chapuzon.ANCHOR_LINE, Chapuzon.SEEN_LINE] as Array[StringName], "the shout")
	assert_false(brain.anchored(), "the boat weighs anchor")
	assert_eq(boat.state_name(), &"CHASE", "a swimmer in deep water is chased")
	assert_eq((get_signal_parameters(boat, "patrol_alerted", 0) as Array)[0], Chapuzon.CAUSE, "its cause is the crew")
	assert_signal_emitted(keeper, "crew_saw")
	assert_false(keeper.point.enabled, "nothing to rob any more")
	assert_false(keeper.crew_in_water())
	keeper.step(STEP_S)
	assert_eq(keeper.said.size(), 2, "said once")


func test_a_player_ashore_seen_by_the_crew_is_a_spot_on_land() -> void:
	_lap_at(10.0)
	brain.anchor()
	me.stealth_state = STEALTH.VISIBLE
	brain.crew_alarm(me)
	assert_false(brain.anchored())
	assert_eq(boat.state_name(), &"ALERT_LOCK", "locked on the player on the beach (no squad lands on the test world)")
	assert_same(brain.locked, me)


func test_the_theft_from_the_surface_at_the_stern() -> void:
	var keeper: Chapuzon = _anchored()
	me.global_position = keeper.stern_px
	me.movement_state = MOVE.SWIM
	assert_true(keeper.can_rob(me), "a swimmer at the stern")
	assert_true(keeper.point.usable_by(me))
	assert_eq(keeper.point.prompt_id_for(me), &"rob_boat")
	assert_almost_eq(keeper.point.hold_time_s, 2.0, 0.0001)
	me.movement_state = MOVE.FLOAT
	assert_true(keeper.can_rob(me), "floating at the surface")
	me.movement_state = MOVE.DIVE
	assert_false(keeper.can_rob(me), "not from under the water")
	me.movement_state = MOVE.WALK
	assert_false(keeper.can_rob(me), "not on foot")
	me.movement_state = MOVE.SWIM
	me.global_position = keeper.stern_px + Vector2(1.6 * TILE, 0.0)
	assert_false(keeper.can_rob(me), "1.6 tiles off")
	me.global_position = keeper.stern_px + Vector2(1.4 * TILE, 0.0)
	assert_true(keeper.can_rob(me), "1.4 tiles off")
	me.captive = true
	assert_false(keeper.can_rob(me), "a captive")
	me.captive = false
	var flares: int = _count(&"flare")
	var vests: int = _count(&"life_vest")
	watch_signals(keeper)
	keeper.point.use(me)
	assert_eq(_count(&"flare"), flares + 1, "the flare")
	assert_eq(_count(&"life_vest"), vests + 1, "the life vest")
	assert_true(keeper.robbed)
	assert_true(keeper.record.has_flag(ROBBED), "the run's flag")
	assert_false(keeper.point.enabled, "nothing more at the stern")
	assert_eq(keeper.said, [Chapuzon.ANCHOR_LINE, Chapuzon.TAKEN_LINE] as Array[StringName])
	assert_signal_emitted(keeper, "robbed_by")
	assert_false(keeper.can_rob(me), "once")
	keeper.rob(me)
	assert_eq(_count(&"flare"), flares + 1, "taken once")
	assert_true(brain.anchored(), "unseen, the boat stays at anchor")


func test_a_bag_with_no_room_takes_nothing() -> void:
	var keeper: Chapuzon = _anchored()
	me.global_position = keeper.stern_px
	me.movement_state = MOVE.SWIM
	me.inventory.tuning = me.inventory.tuning.duplicate()
	me.inventory.tuning.weight_limit = me.inventory.weight() + 1.0
	assert_eq(me.inventory.room_for(&"flare"), Inventory.Room.ROOM_OK, "the flare would fit")
	assert_eq(me.inventory.room_for(&"life_vest"), Inventory.Room.TOO_HEAVY, "the vest would not")
	var flares: int = _count(&"flare")
	assert_false(keeper.rob(me))
	assert_eq(_count(&"flare"), flares, "all or nothing: the flare goes back")
	assert_eq(_count(&"life_vest"), 0)
	assert_false(keeper.robbed)
	assert_eq(keeper.refusals, 1)
	assert_eq(keeper.said, [Chapuzon.ANCHOR_LINE, Chapuzon.FULL_LINE] as Array[StringName], "the holder reads why")
	assert_true(keeper.point.enabled, "still there to take")
	assert_false(keeper.record.has_flag(ROBBED))


func test_dusk_weighs_the_anchor_with_its_line() -> void:
	var keeper: Chapuzon = _anchored()
	watch_signals(keeper)
	climate.time_of_day_s = DayClock.DUSK_START_S - 1.0
	keeper.step(STEP_S)
	assert_false(keeper.over, "an hour of sun left")
	assert_true(keeper.crew_in_water())
	climate.time_of_day_s = DayClock.DUSK_START_S
	keeper.step(STEP_S)
	assert_true(keeper.over, "dusk")
	assert_eq(keeper.ending, Chapuzon.ENDED_DUSK)
	assert_eq(keeper.said, [Chapuzon.ANCHOR_LINE, Chapuzon.OVER_LINE] as Array[StringName])
	assert_signal_emitted_with_parameters(keeper, "dusk_came", [false])
	assert_eq(boat.state_name(), &"LAP", "the crew aboard, the boat back on its lap")
	assert_false(keeper.crew_in_water())


func test_robbed_at_dusk_rodriguez_counts_the_vests() -> void:
	var keeper: Chapuzon = _anchored()
	me.global_position = keeper.stern_px
	me.movement_state = MOVE.SWIM
	assert_true(keeper.rob(me))
	climate.time_of_day_s = DayClock.DUSK_START_S + 5.0
	keeper.step(STEP_S)
	assert_eq(keeper.said, [Chapuzon.ANCHOR_LINE, Chapuzon.TAKEN_LINE, Chapuzon.MISSING_LINE] as Array[StringName])


func test_after_a_long_sleep_the_next_morning_is_past_its_dusk() -> void:
	var keeper: Chapuzon = _anchored()
	climate.day = 2
	climate.time_of_day_s = 30.0
	keeper.step(STEP_S)
	assert_true(keeper.over, "the day it anchored has ended")
	assert_eq(keeper.ending, Chapuzon.ENDED_DUSK)


func test_any_other_end_is_silent() -> void:
	var keeper: Chapuzon = _anchored()
	events.make_noise(boat.position + Vector2(3.0 * TILE, 0.0), 15.0, &"test")
	keeper.step(STEP_S)
	assert_true(keeper.over)
	assert_eq(keeper.ending, Chapuzon.ENDED_OTHER)
	assert_eq(keeper.said, [Chapuzon.ANCHOR_LINE] as Array[StringName], "no line of its own: the alert has its cues")
	assert_false(keeper.point.enabled)
	assert_false(keeper.crew_in_water(), "the crew is gone from the water")


func test_the_look_faces_the_way_each_swimmer_swims() -> void:
	assert_eq(ChapuzonView.dir_of(Vector2(1.0, 0.2)), Facing.Dir.RIGHT)
	assert_eq(ChapuzonView.dir_of(Vector2(-1.0, 0.9)), Facing.Dir.LEFT)
	assert_eq(ChapuzonView.dir_of(Vector2(0.1, 1.0)), Facing.Dir.DOWN)
	assert_eq(ChapuzonView.dir_of(Vector2(0.1, -1.0)), Facing.Dir.UP)
	assert_eq(ChapuzonView.dir_of(Vector2(1.0, 1.0)), Facing.Dir.RIGHT, "a tie faces sideways")
	var keeper: Chapuzon = _anchored()
	var now: float = keeper.island_clock_s()
	for i: int in 3:
		var heading: Vector2 = keeper.swimmer_heading(i, now)
		var ahead: Vector2 = keeper.swimmer_px(i, now + 0.1) - keeper.swimmer_px(i, now)
		assert_gt(heading.dot(ahead.normalized()), 0.99, "swimmer %d faces the way it swims" % i)
	assert_same(keeper.view.keeper, keeper)
	assert_eq(keeper.view.z_index, ChapuzonView.SWIM_Z, "over the water, under the bodies")
