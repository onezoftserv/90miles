extends GutTest
## hasta-el-borde (art-pass "The sea takes what it reaches"; weather-daynight "What the storm leaves is uncovered") with
## exactly 1 player, offline: the rising sea takes a pick-up, a lamp and a burnt spot as its drawn edge gets to the place
## where each lies, by the water or by the land in its cell, and not to the middle of the cell; what is still on its way
## from a hand comes down first; and nothing lifts what the sea covers.

const STORM := preload("res://tests/unit/test_el_ciclon_solo.gd")
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const TILE: float = 16.0
const STEP_S: float = 0.1
## Seconds from the storm's coming in to its second ring (hurricane, weather/huracan.tres).
const RING_2_S: float = 80.0
const HOST: int = CoopSession.HOST_ID
## How far in from the water's side of its cell a thing is laid.
const BY_THE_WATER_PX: float = 2.0
const BY_THE_LAND_PX: float = 14.0

var shell: GameShell
var island: SandbarIsland
var session: CoopSession
var sky: WorldSky
# How the shader bends the edge: the numbers of its own line.
var _bends: PackedFloat64Array = PackedFloat64Array()
# The heights that the shader is given, read once.
var _drawn_from: Texture2D = null
var _heights: Image = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	sky = WeatherManager.sky
	sky.weather.rolls_enabled = false
	sky.start_at(0.0)
	HurtCues.reduce_flashes = false


func after_each() -> void:
	get_tree().paused = false
	ChainVariants.unpin_all()
	Journey.use(null)
	sky.weather.rolls_enabled = true
	sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()


# The lone player on the storm key, with the sky's clock and the ground's drawing stepped by hand.
func _on_the_key() -> bool:
	Journey.use(STORM.storm_journey())
	ChainVariants.pin(STORM.CHAIN, &"")
	shell = STORM.SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = UserTmp.path("test_hasta_el_borde_solo_settings.cfg")
	shell.seed_source = func() -> int: return STORM.RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(HOST).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return STORM.on_the_key(shell), STORM.LAND_S)
	assert_true(STORM.on_the_key(shell))
	if not STORM.on_the_key(shell):
		return false
	WeatherManager.stop()
	session = shell.session
	island = shell.island
	session.body(HOST).player_input.enabled = false
	session.body(HOST).auto_advance = false
	return true


# The lone player on the sandbar on a king-tide run, `left_s` before the king tide's turn, with its edge on the way.
func _before_the_king_tide(left_s: float) -> bool:
	sky.start_at(200.0)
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
	session.body(HOST).player_input.enabled = false
	session.body(HOST).auto_advance = false
	session.run_record.set_flag(MareaViva.FLAG)
	var tide := TideKeeper.of(session)
	_hold()
	_at(200.0)
	for i: int in 15:
		await _draw_on(STEP_S)
	_at(tide.viva.from_s - left_s)
	return await _edge_sets_out()


# The sky `seconds` after dawn, and the island's tide at that time.
func _at(seconds: float) -> void:
	sky.start_at(seconds)
	session.climate.time_of_day_s = seconds
	TideKeeper.of(session).step()


func _view() -> TerrainView:
	return island.get_node(^"Terrain") as TerrainView


# Nothing of the drawing moves by itself from here on.
func _hold() -> void:
	_view().set_process(false)
	TideTakes.of(session).set_process(false)


# One step of the drawing: the ground's, then what goes under.
func _draw_on(delta: float) -> void:
	_view()._process(delta)
	if _view().is_working() and _view().creep.way != TideCreep.Way.COVER:
		await wait_process_frames(1)
	TideTakes.of(session).step(delta)


# The ground's new picture is worked out and the edge of the sea is on its way to it, with no time gone by.
func _edge_sets_out() -> bool:
	_view()._asked_s = TerrainView.ASK_EVERY_S
	return await wait_until(func() -> bool:
		_view()._process(0.0)
		return _view().creep.way == TideCreep.Way.COVER, 10.0)


# --- what is drawn --------------------------------------------------------------------------------

# Whether the edge under way is drawn over `point`, worked out from what the shader is given and how it reads it.
func _is_drawn_wet(point: Vector2) -> bool:
	if _bends.is_empty():
		var line: String = TideCreep.SHADER.code.get_slice("vec2 bent = px + floor(", 1).get_slice(";", 0)
		for found: RegExMatch in RegEx.create_from_string("\\d+\\.\\d+").search_all(line):
			_bends.append(found.get_string().to_float())
		assert_eq(_bends.size(), 8, "the shader bends the edge as it did: %s" % line)
	var material: ShaderMaterial = _view().creep._material
	var texture := material.get_shader_parameter(&"heights") as Texture2D
	if texture != _drawn_from:
		_drawn_from = texture
		_heights = texture.get_image()
	var px: Vector2 = point.floor() + Vector2(0.5, 0.5)
	var bend := Vector2(sin(px.y * _bends[1]) + sin(px.y * _bends[2] + _bends[3]), sin(px.x * _bends[4]) + sin(px.x * _bends[5] + _bends[6]))
	var at: Vector2 = (px + (bend * _bends[0] + Vector2.ONE * _bends[7]).floor()) / TILE - Vector2(0.5, 0.5)
	var height: float = 0.0
	for corner: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
		var cell: Vector2i = Vector2i(at.floor()) + corner
		var near := Vector2.ONE - (at - Vector2(cell)).abs()
		height += near.x * near.y * _heights.get_pixelv(cell).r
	return height < float(material.get_shader_parameter(&"cut"))


# Whether any of the ground under a small thing at `point` is drawn dry: at its own point, and as far round it as it lies.
# The ground that this turn leaves dry does not count.
func _is_drawn_dry_under(point: Vector2) -> bool:
	var taken: Array[Vector2i] = _view().creep.cells
	return TideCreep.LIES_ON.any(func(way_out: Vector2) -> bool:
		var there: Vector2 = point + way_out * TideCreep.LIES_PX
		return taken.has(Vector2i((there / TILE).floor())) and not _is_drawn_wet(there))


# Dry cells of the second ring, with the way from each to the sea: on straight shores, in bays and on points.
func _shore(tide: TideKeeper) -> Dictionary[Vector2i, Vector2i]:
	var found: Dictionary[Vector2i, Vector2i] = {}
	for cell: Vector2i in tide.rings:
		if tide.rings[cell] != 2 or tide.live.terrain_at(cell) != DataEnums.Terrain.BEACH:
			continue
		for sea: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if tide.rings.get(cell + sea, 0) == 1 and TerrainQuery.is_water(tide.live.terrain_at(cell + sea)):
				found[cell] = sea
	return found


# --- the thing's own place ------------------------------------------------------------------------

## A rope, a lamp and a burnt spot, by the water and by the land in their cells: each lies whole as long as the ground
## under it is drawn dry, and goes as the edge has passed it, wherever it lies.
func test_solo_the_edge_takes_a_thing_where_it_lies_in_its_cell() -> void:
	if not await _on_the_key():
		return
	var tide := TideKeeper.of(session)
	STORM._turn(shell, STORM.WARNING_S + RING_2_S - 1.0)
	assert_eq(tide.surge_level, 1)
	await wait_process_frames(2)
	_hold()
	for i: int in 60:
		await _draw_on(STEP_S)
	var bolts: LightningView = LightningKeeper.of(session).view
	bolts.set_process(false)
	var shore: Dictionary[Vector2i, Vector2i] = _shore(tide)
	assert_gt(shore.size(), 30, "there is a shore to lay them on")
	var things: Dictionary[WorldItem, String] = {}
	var spots: Dictionary[Vector2, String] = {}
	var laid: Dictionary[String, Vector2] = {}
	var nth: int = 0
	for cell: Vector2i in shore:
		for in_px: float in [BY_THE_WATER_PX, BY_THE_LAND_PX]:
			var at: Vector2 = IslandLayout.cell_center(cell) + Vector2(shore[cell]) * (TILE / 2.0 - in_px)
			var what: String = "%s, %d px in from %s" % [cell, in_px, shore[cell]]
			var kind: String = ["rope", "lamp", "burnt spot"][nth % 3]
			what = "%s at %s" % [kind, what]
			laid[what] = at
			match nth % 3:
				0:
					things[session.spawn_pickup(&"rope", 1, at)] = what
				1:
					things[session.spawn_pickup(&"chismosa", 1, at)] = what
				2:
					bolts.scorches.add(at, at, nth)
					spots[at] = what
		nth += 1
	bolts.step(2.0)
	STORM._turn(shell, 1.5)
	assert_eq(tide.surge_level, 2)
	assert_true(await _edge_sets_out())
	var early: Array[String] = []
	var gone: Dictionary[String, bool] = {}
	var wet_s: Dictionary[String, float] = {}
	for tenth: int in 45:
		await _draw_on(STEP_S)
		bolts.step(STEP_S)
		if _view().creep.way != TideCreep.Way.COVER:
			break
		var whole: Dictionary[String, Vector2] = {}
		for item: WorldItem in things:
			if not item.in_sea():
				whole[things[item]] = item.position
		for spot: Dictionary in bolts.scorches.spots:
			if spots.has(spot["point"]) and bolts.scorches.share(spot) == 1.0:
				whole[spots[spot["point"]]] = spot["point"]
		for what: String in things.values() + spots.values():
			var at: Vector2 = whole.get(what, Vector2.INF)
			if at.is_finite():
				if not _is_drawn_dry_under(at):
					wet_s[what] = wet_s.get(what, 0.0) + STEP_S
			elif not gone.has(what):
				gone[what] = true
				if _is_drawn_dry_under(laid[what]):
					early.append(what)
	assert_gt(gone.size(), things.size() / 2, "the edge has passed most of them before it stands")
	assert_eq(early, [] as Array[String], "nothing goes from ground that is drawn dry")
	var late: Array = wet_s.keys().map(func(what: String) -> String: return "%s: %.1f s" % [what, wet_s[what]])
	assert_eq(late, [], "and nothing lies whole on the open sea")


## What lies at the landward side of the last cells the ring takes: the ground behind it stays, and is not waited for.
## So it has begun to go under before the host takes it, also where this screen stopped for a second in between, and is
## gone by then where the ground's new picture took most of a second to work out.
func test_solo_what_lies_beside_the_ground_that_stays_goes_under_in_time() -> void:
	if not await _on_the_key():
		return
	var tide := TideKeeper.of(session)
	STORM._turn(shell, STORM.WARNING_S + RING_2_S - 1.0)
	await wait_process_frames(2)
	_hold()
	for i: int in 60:
		await _draw_on(STEP_S)
	var shore: Dictionary[Vector2i, Vector2i] = _shore(tide)
	assert_gt(shore.size(), 30, "there is a shore to lay them on")
	var things: Dictionary[WorldItem, float] = {}
	for cell: Vector2i in shore:
		for in_px: float in [12.0, BY_THE_LAND_PX, 15.0]:
			things[session.spawn_pickup(&"rope", 1, IslandLayout.cell_center(cell) + Vector2(shore[cell]) * (TILE / 2.0 - in_px))] = in_px
	STORM._turn(shell, 1.5)
	assert_true(await _edge_sets_out())
	# How long the edge has run by the time the host takes them: it set out 0.2 s after the turn, and of a stop of a second
	# Godot tells the drawing eight steps; or it set out 0.8 s after the turn.
	var after_a_stop_s: float = TideKeeper.TAKES_AFTER_S - 0.2 - 1.0 + 8.0 / 60.0
	var set_out_late_s: float = TideKeeper.TAKES_AFTER_S - 0.8
	var whole: Dictionary[float, int] = {}
	var in_sight: Dictionary[float, int] = {}
	var ran_s: float = 0.0
	while ran_s + 0.05 <= set_out_late_s + 0.001:
		await _draw_on(0.05)
		ran_s += 0.05
		if ran_s <= after_a_stop_s:
			whole.clear()
			for item: WorldItem in things:
				if not item.in_sea():
					whole[things[item]] = whole.get(things[item], 0) + 1
	for item: WorldItem in things:
		if not item.under_sea and things[item] < 15.0:
			in_sight[things[item]] = in_sight.get(things[item], 0) + 1
	assert_eq(whole, {} as Dictionary[float, int], "none is still whole on the sand after a stop (px in from the water: how many)")
	assert_eq(in_sight, {} as Dictionary[float, int], "none is cut off half way down where the edge set out late")


# --- on its way down ------------------------------------------------------------------------------

## What comes down to ground that the edge of the king tide has passed is whole until it lies there, and one that still
## waits for the swing that throws it is not shown before it.
func test_solo_what_is_on_its_way_from_the_hand_is_not_cut_off_in_the_air() -> void:
	if not await _before_the_king_tide(1.0):
		assert_true(false, "the edge is on its way")
		return
	var tide := TideKeeper.of(session)
	var takes := TideTakes.of(session)
	await _draw_on(STEP_S)
	var by_the_sea: Array[Vector2i] = tide.flood.filter(func(cell: Vector2i) -> bool:
		return takes.is_over(IslandLayout.cell_center(cell)) and not TerrainQuery.is_water(tide.live.terrain_at(cell)))
	assert_gt(by_the_sea.size(), 1, "the edge has passed some of it before the turn")
	var at: Vector2 = IslandLayout.cell_center(by_the_sea[0])
	session.body(HOST).position = at + Vector2(0.0, -2.0)
	var laid := session.pickup_spawner.spawn({"name": "Puesto", "item_id": &"rope", "count": 1, "position": at, "set_down": true, "by": HOST}) as WorldItem
	var flung := session.pickup_spawner.spawn({"name": "Tirado", "item_id": &"rope", "count": 1, "position": IslandLayout.cell_center(by_the_sea[1]), "from": at}) as WorldItem
	laid.set_process(false)
	flung.set_process(false)
	# The swing that lets go of it lands in 0.2 s.
	flung._wait_s = 0.2
	var in_the_air: int = 0
	for i: int in 40:
		for item: WorldItem in [laid, flung]:
			item.step(0.025)
		takes.step(0.025)
		if laid.fly_left_s > 0.0:
			in_the_air += 1
			assert_eq(laid.look.get(&"sunk"), 0, "whole on its way down from the hand, step %d" % i)
		if flung._wait_s > 0.0:
			assert_false(flung.look.visible, "not seen before it is let go of, step %d" % i)
		elif flung.fly_left_s > 0.0:
			assert_true(flung.look.visible and flung.look.get(&"sunk") == 0, "and whole as it flies, step %d" % i)
	assert_between(in_the_air, 5, 15)
	assert_true(laid.under_sea and flung.under_sea, "then the sea has both")


# --- nobody lifts what the sea covers -------------------------------------------------------------

func test_solo_nothing_under_the_sea_is_loose() -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var at := Vector2(200.0, 200.0)
	var rope: WorldItem = session.spawn_pickup(&"rope", 1, at)
	assert_same(session.anima.loose_item_near(session, at), rope)
	rope.under_sea = true
	assert_null(session.anima.loose_item_near(session, at), "nobody sees that it is there")
	var cloth: WorldItem = session.spawn_pickup(&"cloth", 1, at + Vector2(12.0, 0.0))
	assert_same(session.anima.loose_item_near(session, at), cloth, "nor is it in the way of what lies beside it")
	rope.under_sea = false
	assert_same(session.anima.loose_item_near(session, at), rope, "until the water has run off it")
