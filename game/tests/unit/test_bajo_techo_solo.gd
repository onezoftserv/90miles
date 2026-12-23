extends GutTest
## bajo-techo with exactly 1 player, offline: whoever is seen inside the hut is under its roof. At noon it cools
## them, they lie down for a siesta, wait for the dark and sleep the night with no fire; the rain does not wet
## them; and the family's house keeps the hurricane off them (survival-meters "The back of the hut's roof is
## shade"). A palm gives no shade, and whoever stands by one as they get hot says so, once a run (ui-shell "A
## palm is no roof").

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TILE: float = 16.0
const STEP_S: float = 0.1
const SIESTA_S: float = 200.0
const N := RestKeeper.Note

var session: CoopSession
var body: PlayerBody
var settings_path: String = UserTmp.path("test_bajo_techo_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _run(chain_id: StringName = &"sandbar", variant: StringName = &"", index: int = 1, run_seed: int = 3) -> SandbarIsland:
	ChainVariants.pin(chain_id, variant)
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = IslandSource.resolve(chain_id, index, run_seed)["layout"]
	island.with_creatures = false
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.furnish(session)
	session.start()
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	return island


# The middle of the hut's back row, `rows` rows behind it: the hut's picture is `island`'s Shelter.
func _behind(island: SandbarIsland, rows: int) -> Vector2i:
	var hut := island.get_node(^"Shelter") as Node2D
	return Vector2i((hut.global_position / TILE).floor()) + Vector2i.UP * rows


func _tick(seconds: float) -> void:
	for _step: int in roundi(seconds / STEP_S):
		body._tick_meters(STEP_S)


func _noon_inside(island: SandbarIsland) -> void:
	var sky: ClimateState = body.climate
	sky.phase = DataEnums.DayPhase.DAY
	sky.midday = true
	sky.heat_factor = 1.0
	sky.time_of_day_s = SIESTA_S
	var rest := session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	var stood: int = 0
	for rows: int in range(1, IslandLayout.HOUSE_ROWS + 1):
		var cell: Vector2i = _behind(island, rows)
		if TerrainQuery.is_water(body.terrain.terrain_at(cell)):
			continue
		stood += 1
		body.global_position = IslandLayout.cell_center(cell)
		body.meters.heat = 40.0
		_tick(5.0)
		assert_lt(body.meters.heat, 40.0, "row %d: the roof they are seen under cools them" % rows)
		assert_eq(rest.refusal_for(body), N.NONE, "row %d: and there is a siesta" % rows)
		assert_false(island.built.hut_cells.has(cell), "no cell of the hut's own")
	assert_gt(stood, 1, "there is ground behind the hut's front")
	# Clear of the drawing the sun is the sun.
	body.global_position = IslandLayout.cell_center(_behind(island, 1)) + Vector2.LEFT * TILE * 5.0
	body.meters.heat = 40.0
	_tick(5.0)
	assert_gt(body.meters.heat, 40.0, "out in the open it burns")
	assert_eq(rest.refusal_for(body), N.NO_SHADE)


func test_solo_at_noon_inside_the_hut_is_out_of_the_sun() -> void:
	_noon_inside(_run())


func test_solo_at_noon_inside_the_twin_bars_hut_is_out_of_the_sun() -> void:
	_noon_inside(_run(&"sandbar", &"gemelos"))


func test_solo_at_noon_inside_the_last_keys_hut_is_out_of_the_sun() -> void:
	_noon_inside(_run(&"cayo_sin_norte", &"", 7))


func test_solo_the_rain_does_not_wet_who_is_inside() -> void:
	var island := _run()
	var sky: ClimateState = body.climate
	sky.phase = DataEnums.DayPhase.DAY
	sky.rain = true
	body.global_position = IslandLayout.cell_center(_behind(island, 2))
	_tick(5.0)
	assert_eq(body.meters.wetness, 0.0, "dry beside the hammock")
	assert_eq(RainOverlay.lands_on(body.terrain, body.cell()), RainOverlay.Lands.ROOF, "a drop there bounces on the roof as drawn")
	# What the storm draws over the one looking out from in here is what it draws on the porch.
	var overlay := StormOverlay.new()
	add_child_autofree(overlay)
	overlay.set_process(false)
	assert_same(get_viewport().get_camera_2d().get_parent(), body, "the lone player is who is looked at")
	assert_true(overlay.sheltered(), "under cover to the storm's picture too")
	body.global_position += Vector2.LEFT * TILE * 5.0
	assert_false(overlay.sheltered())
	_tick(5.0)
	assert_gt(body.meters.wetness, 0.0, "and out there it pours")
	assert_eq(RainOverlay.lands_on(body.terrain, body.cell()), RainOverlay.Lands.GROUND)


func test_solo_a_night_and_a_wait_inside_need_no_fire() -> void:
	var island := _run()
	var rest := session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	rest.wait_source = func() -> bool: return true
	body.climate.phase = DataEnums.DayPhase.DAY
	body.climate.time_of_day_s = 100.0
	body.global_position = IslandLayout.cell_center(_behind(island, 2))
	assert_eq(rest.refusal_for(body), N.NONE, "the wait for the dark")
	body.climate.phase = DataEnums.DayPhase.NIGHT
	assert_eq(rest.refusal_for(body), N.NONE, "the night in the hammock's room")
	body.global_position += Vector2.LEFT * TILE * 5.0
	assert_eq(rest.refusal_for(body), N.NO_FIRE, "outside it takes a fire")


func test_solo_the_house_keeps_the_hurricane_off_who_is_inside() -> void:
	ChainVariants.pin(&"storm_family", &"")
	var built: IslandLayout = IslandLayout.build(IslandSource.resolve(&"storm_family", 5, 3)["layout"])
	var anchor: Vector2i = built.poi_cells[&"casa_de_la_familia"]
	var ground: GridTerrain = built.terrain
	assert_false(ground.indoors.is_empty())
	for rows: int in range(2, 6):
		var cell: Vector2i = anchor + Vector2i.UP * rows
		assert_true(ground.is_sheltered(cell), "%d rows behind the bed is inside the house" % rows)
		assert_false(ground.is_roofed(cell), "though no cell of its own roof")
	# Coming from the dune behind, the way in is the back of the house and not round to its porch.
	assert_eq(ground.nearest_shelter(anchor + Vector2i.UP * 8), anchor + Vector2i.UP * 5)


# Seconds since dawn: the low tide of every noon, and the high one that follows it.
const LOW_S: float = 200.0
const HIGH_S: float = 280.0


# The rental kiosk of this maze stands on the shore: its back is sea at high tide and beach at noon.
func test_solo_at_noon_the_low_tide_leaves_the_kiosk_a_floor_under_its_roof() -> void:
	var island := _run(&"mangrove_maze", &"", 3, 5)
	var tide := TideKeeper.of(session)
	var rest := session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	var back: Array[Vector2i] = []
	for cell: Vector2i in island.built.terrain.indoors:
		if tide.band.has(cell):
			back.append(cell)
	assert_gt(back.size(), 1, "the sea reaches under the kiosk")
	var sky: ClimateState = body.climate
	sky.phase = DataEnums.DayPhase.DAY
	sky.midday = true
	sky.heat_factor = 1.0
	sky.time_of_day_s = LOW_S
	tide.step()
	for cell: Vector2i in back:
		body.global_position = IslandLayout.cell_center(cell)
		body.meters.heat = 40.0
		_tick(5.0)
		assert_lt(body.meters.heat, 40.0, "%s: out of the sun" % cell)
		assert_eq(rest.refusal_for(body), N.NONE, "%s: a siesta" % cell)
		sky.rain = true
		body.meters.wetness = 0.0
		_tick(5.0)
		assert_eq(body.meters.wetness, 0.0, "%s: dry" % cell)
		sky.rain = false
	# The tide comes in on whoever lies there: they get up, and there is no roof over the sea.
	rest.wait_source = func() -> bool: return true
	assert_eq(rest.rest_for(1), N.NONE)
	sky.midday = false
	sky.time_of_day_s = HIGH_S
	rest.step(STEP_S)
	assert_eq(rest.state_of(1), RestKeeper.State.WAIT, "dry yet, they wait for the dark")
	tide.step()
	assert_false(body.terrain.is_indoors(body.cell()), "water is never inside")
	rest.step(STEP_S)
	assert_eq(rest.state_of(1), RestKeeper.State.AWAKE, "the sea gets them up")
	assert_eq(rest.refusal_for(body), N.WET)


# The family's house on this cay has its back rooms within the surge.
func test_solo_the_surge_takes_the_back_of_the_house_and_the_wait_there() -> void:
	var island := _run(&"storm_family", &"", 5, 28)
	var tide := TideKeeper.of(session)
	var rest := session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	rest.blowing_source = func() -> bool: return true
	body.climate.phase = DataEnums.DayPhase.DAY
	body.climate.time_of_day_s = 60.0
	tide.rings = TideKeeper.rings_of(island.built)
	var taken: Array[Vector2i] = []
	for cell: Vector2i in island.built.terrain.indoors:
		if tide.rings.get(cell, 99) <= 3:
			taken.append(cell)
	assert_gt(taken.size(), 0, "a back room within three rings of the sea")
	for by_night: bool in [false, true]:
		tide._surge_to(0)
		body.climate.phase = DataEnums.DayPhase.NIGHT if by_night else DataEnums.DayPhase.DAY
		body.global_position = IslandLayout.cell_center(taken[0])
		assert_eq(rest.rest_for(1), N.NONE, "inside the house they lie down")
		assert_eq(rest.state_of(1), RestKeeper.State.SLEEP if by_night else RestKeeper.State.WAIT)
		tide._surge_to(3)
		assert_false(body.terrain.is_sheltered(taken[0]), "the sea has taken the room")
		var next: Vector2i = body.terrain.nearest_shelter(taken[0])
		assert_true(next != taken[0] and body.terrain.is_sheltered(next) and not TerrainQuery.is_water(body.terrain.terrain_at(next)), "the way is to a dry one")
		rest.step(STEP_S)
		assert_eq(rest.state_of(1), RestKeeper.State.AWAKE, "and it gets them up")


# Beside the hut and past the corners of its roof they are drawn out in the open.
func test_solo_beside_the_hut_is_outside() -> void:
	var island := _run()
	var sky: ClimateState = body.climate
	sky.phase = DataEnums.DayPhase.DAY
	sky.midday = true
	sky.heat_factor = 1.0
	var west: int = 1 << 20
	for cell: Vector2i in island.built.shelter_cells:
		west = mini(west, cell.x)
	for rows: int in range(1, IslandLayout.HOUSE_ROWS + 1):
		var cell := Vector2i(west - 1, _behind(island, rows).y)
		assert_false(TerrainQuery.is_water(body.terrain.terrain_at(cell)), "row %d has ground there" % rows)
		body.global_position = IslandLayout.cell_center(cell)
		body.meters.heat = 40.0
		_tick(5.0)
		assert_gt(body.meters.heat, 40.0, "row %d: beside it the sun is the sun" % rows)


# --- a palm is no roof ---------------------------------------------------------------------------

func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	ChainVariants.pin(&"sandbar", &"")
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.set_physics_process(false)
	return shell


# What `voices` says as the lone player's Calor climbs to `heat`: the line set's key, "" for nothing.
func _says(voices: MeterVoices, heat: float) -> StringName:
	var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME))
	if bubble != null:
		bubble.free()
	var heard: Array[StringName] = []
	var note := func(_peer: int, key: StringName, _line: StringName) -> void: heard.append(key)
	voices.line_spoken.connect(note)
	body.meters.heat = heat
	voices.tick(voices.tuning.repeat_s)
	voices.line_spoken.disconnect(note)
	return heard[0] if not heard.is_empty() else &""


func _by_a_palm(shell: GameShell, tiles: float) -> void:
	var palm: Palm = shell.island.palms[0]
	body.global_position = palm.global_position + Vector2(0.0, tiles * TILE)


func test_solo_by_a_palm_the_heat_line_says_a_palm_is_no_roof_once() -> void:
	var shell := _shell()
	var voices := shell.hud.meter_voices
	voices.set_process(false)
	_by_a_palm(shell, 2.0)
	assert_false(body.terrain.is_shaded(body.cell()), "a palm gives no shade")
	voices.tick(voices.tuning.settle_s + 0.1)
	assert_eq(_says(voices, 60.0), MeterVoices.PALM_KEY)
	assert_eq(_says(voices, 80.0), &"heat_25", "the once was enough: the usual lines from then on")


func test_solo_far_from_a_palm_or_in_the_water_the_usual_line_is_said() -> void:
	var shell := _shell()
	var voices := shell.hud.meter_voices
	voices.set_process(false)
	var open: Vector2 = IslandLayout.cell_center(shell.island.built.workbench) + Vector2(0.0, TILE * 3.0)
	body.global_position = open
	for palm: Palm in shell.island.palms:
		assert_gt(palm.global_position.distance_to(open), voices.tuning.palm_tiles * TILE, "no palm by it")
	voices.tick(voices.tuning.settle_s + 0.1)
	assert_eq(_says(voices, 60.0), &"heat_50")
	_by_a_palm(shell, 2.0)
	assert_eq(_says(voices, 80.0), MeterVoices.PALM_KEY, "said the first time they wait by one")


func test_the_palm_lines_name_the_way_out() -> void:
	var lines := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
	assert_gt(lines.count(MeterVoices.PALM_KEY), 1)
	for nth: int in lines.count(MeterVoices.PALM_KEY):
		var line := lines.line_for(MeterVoices.PALM_KEY, 0, nth)
		assert_true(line.text_es.contains("techo") and line.text_es.contains("agua"), line.text_es)
		assert_true(line.text_en.contains("roof") and line.text_en.contains("water"), line.text_en)
	# Where there is no roof either, the water alone.
	var bare := StringName(MeterVoices.PALM_KEY + MeterVoices.NO_SHADE_SUFFIX)
	assert_gt(lines.count(bare), 0)
	for nth: int in lines.count(bare):
		assert_true(lines.line_for(bare, 0, nth).text_es.contains("agua"))
