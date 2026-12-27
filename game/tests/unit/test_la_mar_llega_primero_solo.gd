extends GutTest
## la-mar-llega-primero (art-pass "The sea takes what it reaches", "Lightning on screen"; weather-daynight "Hurricane
## boss", "The king tide", "Tide pools follow the tide") with exactly 1 player, offline: what lies on a strip that the
## rising sea takes stays there, and theirs to pick up, until the drawn edge of the water gets to it, and goes under in
## a few steps; the sea has it for good a moment later. The same with the king tide, whose edge comes before its turn,
## and with what the high tide takes back from a pool. A lamp that burns there goes out with it, and a burnt spot is
## washed off as the water runs over it.

const STORM := preload("res://tests/unit/test_el_ciclon_solo.gd")
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const ITEM_SCENE: PackedScene = preload("res://scenes/items/world_item.tscn")
const T := DataEnums.Terrain
const STEP_S: float = 0.1
## Seconds from the storm's coming in to its second ring (hurricane, weather/huracan.tres).
const RING_2_S: float = 80.0

var shell: GameShell
var island: SandbarIsland
var session: CoopSession
var sky: WorldSky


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


# The lone player on the storm key, with the sky's clock, the ground's drawing and what goes under stepped by hand.
func _on_the_key() -> bool:
	Journey.use(STORM.storm_journey())
	ChainVariants.pin(STORM.CHAIN, &"")
	shell = STORM.SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = UserTmp.path("test_la_mar_llega_primero_solo_settings.cfg")
	shell.seed_source = func() -> int: return STORM.RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return STORM.on_the_key(shell), STORM.LAND_S)
	assert_true(STORM.on_the_key(shell))
	if not STORM.on_the_key(shell):
		return false
	WeatherManager.stop()
	session = shell.session
	island = shell.island
	session.body(1).player_input.enabled = false
	session.body(1).auto_advance = false
	return true


# The sky `seconds` after dawn, and the island's tide at that time.
func _at(seconds: float) -> void:
	sky.start_at(seconds)
	session.climate.time_of_day_s = seconds
	TideKeeper.of(session).step()


# The lone player on the sandbar, furnished as in a run, at `at_s` of the day.
func _on_the_sandbar(at_s: float) -> void:
	sky.start_at(at_s)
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
	session.body(CoopSession.HOST_ID).auto_advance = false


func _view() -> TerrainView:
	return island.get_node(^"Terrain") as TerrainView


# Nothing of the drawing moves by itself from here on.
func _hold() -> TideTakes:
	var takes := TideTakes.of(session)
	assert_not_null(takes, "the island has the one that draws what the sea takes")
	_view().set_process(false)
	if takes != null:
		takes.set_process(false)
	return takes


# The ground's drawing alone, `tenths` of a second on.
func _draw_ground(view: TerrainView, tenths: int) -> void:
	for i: int in tenths:
		view._process(STEP_S)
		if view.is_working():
			await wait_process_frames(1)


# One step of the drawing: the ground's, then what goes under.
func _draw_on(takes: TideTakes, delta: float) -> void:
	_view()._process(delta)
	if _view().is_working() and _view().creep.way != TideCreep.Way.COVER:
		await wait_process_frames(1)
	takes.step(delta)


# The ground's new picture is worked out and the edge of the sea is on its way to it. No time goes by meanwhile, so the
# ground is made to ask the tide at once (TerrainView.ASK_EVERY_S), however long ago it last did.
func _edge_sets_out() -> bool:
	_view()._asked_s = TerrainView.ASK_EVERY_S
	return await wait_until(func() -> bool:
		_view()._process(0.0)
		return _view().creep.way == TideCreep.Way.COVER, 10.0)


func _lay(id: StringName, cell: Vector2i) -> WorldItem:
	return session.spawn_pickup(id, 1, IslandLayout.cell_center(cell))


static func _gone(item: Variant) -> bool:
	return not is_instance_valid(item) or (item as Node).is_queued_for_deletion()


func _offered(item: WorldItem) -> bool:
	return InteractionPicker.pick(item.global_position, [item.interactable] as Array[Interactable], session.body(CoopSession.HOST_ID)) != null


# The sand of ring `ring` with nothing lying on it.
func _ring(tide: TideKeeper, ring: int) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	for cell: Vector2i in tide.rings:
		if tide.rings[cell] == ring and tide.live.terrain_at(cell) == T.BEACH and session.pickups.get_children().all(func(node: Node2D) -> bool: return CreatureNav.cell_of(node.position) != cell):
			found.append(cell)
	return found


# --- the hurricane's surge -----------------------------------------------------------------------

## ojo3-1: what lies on a ring lies there until the edge of the sea has got to it, then goes under in steps, and is gone.
func test_solo_what_lies_on_a_ring_goes_under_as_the_edge_gets_to_it() -> void:
	if not await _on_the_key():
		return
	var tide := TideKeeper.of(session)
	STORM._turn(shell, STORM.WARNING_S + RING_2_S - 1.0)
	assert_eq(tide.surge_level, 1)
	await wait_process_frames(2)
	await _draw_ground(_view(), 60)
	var takes := _hold()
	if takes == null:
		return
	var cells: Array[Vector2i] = _ring(tide, 2)
	assert_gt(cells.size(), 5)
	var rope := _lay(&"rope", cells[0])
	var bundle := _lay(&"jaba_amarrada", cells[2])
	var inland := _lay(&"rope", _ring(tide, 4)[0])
	var swept: int = tide.swept_count
	STORM._turn(shell, 1.5)
	assert_eq(tide.surge_level, 2)
	assert_eq(tide.live.terrain_at(cells[0]), T.SHALLOWS, "the ground has turned")
	assert_false(_gone(rope), "and what lay there has not gone with it")
	assert_true(await _edge_sets_out())
	var dry: int = 0
	var steps: Array[int] = []
	for tenth: int in 45:
		await _draw_on(takes, STEP_S)
		var over: bool = takes.is_over(rope.position)
		if not over:
			dry += 1
			assert_true(rope.look.visible and rope.look.get(&"sunk") == 0, "whole while the sand under it is dry")
			assert_true(_offered(rope), "and theirs to take")
		elif rope.look.visible and not steps.has(rope.look.get(&"sunk")):
			steps.append(rope.look.get(&"sunk"))
			assert_false((rope.look.get(&"shadow") as Node2D).visible, "no shadow on the water")
		if not rope.look.visible:
			break
	assert_between(dry, 10, 30, "the edge takes a second or two to get there")
	assert_eq(steps, [1, 2, 3], "it goes down step by step")
	assert_false(rope.look.visible, "and is under")
	assert_false(_offered(rope), "nothing is offered of it then")
	assert_true(bundle.look.visible and bundle.look.get(&"sunk") == 0, "what floats is left")
	assert_true(inland.look.visible and inland.look.get(&"sunk") == 0)
	assert_eq(tide.swept_count, swept)
	STORM._turn(shell, 2.0)
	assert_false(_gone(rope), "not before every screen has seen it")
	STORM._turn(shell, 2.0)
	assert_true(_gone(rope), "the sea has it for good")
	assert_gt(tide.swept_count, swept)
	assert_false(_gone(bundle) or _gone(inland))


## Whoever gets to it before the water does has it, and the sea does not take it again.
func test_solo_what_is_picked_up_in_time_is_kept() -> void:
	if not await _on_the_key():
		return
	var tide := TideKeeper.of(session)
	var cell: Vector2i = _ring(tide, 1)[0]
	var rope := _lay(&"rope", cell)
	STORM._turn(shell, STORM.WARNING_S + RING_2_S / 2.0 + 0.5)
	assert_eq(tide.surge_level, 1)
	assert_false(_gone(rope))
	var body := session.body(1)
	var had: int = body.inventory.count_id(&"rope")
	body.global_position = rope.global_position
	rope.interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(&"rope"), had + 1)
	# What they set down there now is on the water by their own hand: it stays, as ever.
	var laid := _lay(&"cloth", cell)
	STORM._turn(shell, 10.0)
	assert_eq(body.inventory.count_id(&"rope"), had + 1)
	assert_false(_gone(laid))


## A lamp and a torch that burn on the ring go out with their first step down: the flame, the pool and the place it opens
## in the night. The rules read them until the host takes them, and nothing of them comes on again on the open sea.
func test_solo_a_lamp_goes_out_as_the_water_gets_to_it() -> void:
	if not await _on_the_key():
		return
	var tide := TideKeeper.of(session)
	STORM._turn(shell, STORM.WARNING_S + RING_2_S - 1.0)
	await wait_process_frames(2)
	await _draw_ground(_view(), 60)
	var takes := _hold()
	if takes == null:
		return
	var lights := LightKeeper.of(session)
	lights.set_physics_process(false)
	lights.phase_override = DataEnums.DayPhase.NIGHT
	var cells: Array[Vector2i] = _ring(tide, 2)
	var lamps: Array[WorldItem] = [_lay(&"chismosa", cells[0]), _lay(&"torch", cells[4])]
	lights.refresh()
	var spots: Array[LightSpot] = []
	for lamp: WorldItem in lamps:
		for spot: LightSpot in LightSpot.all(session):
			if spot.stands_on == lamp:
				spots.append(spot)
	assert_eq(spots.size(), 2, "both burn where they lie")
	var night: NightDarkness = NightDarkness.of(session)
	assert_not_null(night)
	if spots.size() != 2 or night == null:
		return
	assert_eq(_burning(lamps[0], spots[0], night), [true, true, true], "its flame, its pool and the clear place round it")
	STORM._turn(shell, 1.5)
	assert_eq(tide.surge_level, 2)
	assert_true(await _edge_sets_out())
	var wrong: Array[String] = []
	var out: Array[bool] = [false, false]
	for tenth: int in 45:
		await _draw_on(takes, STEP_S)
		for index: int in lamps.size():
			var whole: bool = lamps[index].look.visible and lamps[index].look.get(&"sunk") == 0
			out[index] = not whole
			if _burning(lamps[index], spots[index], night) != [whole, whole, whole]:
				wrong.append("%s, tenth %d, whole %s: %s" % [lamps[index].item_id, tenth, whole, _burning(lamps[index], spots[index], night)])
	assert_eq(wrong, [] as Array[String], "all of it burns while the thing lies whole, and none of it from its first step down")
	assert_eq(out, [true, true], "the water got to both")
	assert_true(LightSpot.all(session).has(spots[0]), "the rules read it until the host takes it")
	# The torch is not taken after all.
	tide._going.erase(lamps[1].get_instance_id())
	takes.step(STEP_S)
	assert_eq(_burning(lamps[1], spots[1], night), [true, true, true], "seen again, it burns")
	STORM._turn(shell, 4.0)
	await wait_process_frames(2)
	assert_true(_gone(lamps[0]))
	assert_true(is_instance_valid(spots[0]) and not spots[0].dying, "the frame before the lights are looked at again")
	assert_false(spots[0].shining(), "it does not come on once more")
	assert_false(_opens(spots[0], night))
	lights.refresh()
	assert_false(spots[0].shining())
	assert_true(spots[1].shining())


# Whether the flame on `lamp`, the pool of its light `spot` and the clear place that it opens in the night are drawn.
func _burning(lamp: WorldItem, spot: LightSpot, night: NightDarkness) -> Array[bool]:
	var flame := lamp.get_node(^"LaidLight") as LaidLight
	flame._process(0.0)
	return [flame._flame.is_visible_in_tree(), spot.shining(), _opens(spot, night)]


func _opens(spot: LightSpot, night: NightDarkness) -> bool:
	return night.world_lights(null).has(Vector3(spot.global_position.x, spot.global_position.y, spot.light_radius_tiles * LightSpot.TILE))


## A clock that runs on in one go leaves nothing half taken: the storm that is over has taken what it reached.
func test_solo_a_storm_that_ends_at_once_has_taken_it() -> void:
	if not await _on_the_key():
		return
	var tide := TideKeeper.of(session)
	var rope := _lay(&"rope", _ring(tide, 1)[0])
	STORM._turn(shell, STORM.WARNING_S + RING_2_S / 2.0 + 0.5)
	assert_false(_gone(rope))
	sky.weather.start_weather(&"brisa")
	tide.step()
	assert_eq(tide.surge_level, 0)
	assert_true(_gone(rope))


# --- the king tide and the pools ------------------------------------------------------------------

## The king tide's edge is there before its turn: what it runs over goes under then, and not all at once at the turn.
func test_solo_the_king_tide_takes_each_thing_as_it_gets_there() -> void:
	await _on_the_sandbar(200.0)
	session.run_record.set_flag(MareaViva.FLAG)
	var tide := TideKeeper.of(session)
	_at(200.0)
	var takes := _hold()
	if takes == null:
		return
	await _draw_ground(_view(), 15)
	var from_s: float = tide.viva.from_s
	_at(from_s - TideCreep.TURN_S - 0.5)
	# One by the water and one well up the sand.
	var by_the_sea: Array[Vector2i] = _flood_by_the_sea(tide)
	var near_it: Vector2i = by_the_sea[0]
	var far: Vector2i = by_the_sea[-1]
	var things: Array[WorldItem] = [_lay(&"rope", near_it), _lay(&"cloth", far)]
	var by_the_palm := _lay(&"rope", island.built.palms[0])
	var bundle := _lay(&"jaba_amarrada", near_it)
	var under_at: Array[float] = [INF, INF]
	while tide.time_s() < from_s + 1.0:
		_at(tide.time_s() + STEP_S)
		await _draw_on(takes, STEP_S)
		for index: int in things.size():
			assert_false(_gone(things[index]), "nothing is gone in one frame")
			if things[index].look.visible and things[index].look.get(&"sunk") == 0:
				assert_false(takes.is_over(things[index].position), "nothing lies whole on the open sea")
			if under_at[index] == INF and not things[index].look.visible:
				under_at[index] = tide.time_s() - from_s
	assert_true(tide.king)
	assert_lt(under_at[0], under_at[1], "the one by the water first")
	assert_lt(under_at[0], -1.0, "well before the turn")
	assert_lt(under_at[1], 1.0)
	assert_true(by_the_palm.look.visible and bundle.look.visible)
	assert_eq(tide.washed_count, 0)
	_at(from_s + TideKeeper.TAKES_AFTER_S + STEP_S)
	assert_true(things.all(func(item: Variant) -> bool: return _gone(item)))
	assert_false(_gone(by_the_palm) or _gone(bundle))
	assert_gte(tide.washed_count, 2)


# The king tide's ground, what the sea gets to first first.
func _flood_by_the_sea(tide: TideKeeper) -> Array[Vector2i]:
	var dry: Array[Vector2i] = []
	dry.assign((tide.flood + tide.band).filter(func(cell: Vector2i) -> bool: return not TerrainQuery.is_water(tide.live.terrain_at(cell))))
	var steps: Dictionary[Vector2i, int] = TideCreep.from_the_sea(dry, tide.live)
	var found: Array[Vector2i] = tide.flood.duplicate()
	found.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return steps[a] < steps[b] if steps[a] != steps[b] else a < b)
	return found


## A king tide that does not come after all gives back what had gone under on the screen.
func test_solo_a_turn_that_never_comes_gives_back_what_went_under() -> void:
	await _on_the_sandbar(200.0)
	session.run_record.set_flag(MareaViva.FLAG)
	var tide := TideKeeper.of(session)
	var takes := _hold()
	if takes == null:
		return
	_at(200.0)
	await _draw_ground(_view(), 15)
	_at(tide.viva.from_s - 1.0)
	var rope := _lay(&"rope", _flood_by_the_sea(tide)[0])
	assert_true(await _edge_sets_out())
	await _draw_on(takes, STEP_S)
	# A long frame half way through it.
	await _draw_on(takes, STEP_S * 2.0)
	assert_true(rope.look.visible)
	assert_eq(rope.look.get(&"sunk"), 2)
	await _draw_on(takes, STEP_S * 4.0)
	assert_false(rope.look.visible)
	session.run_record.clear_flag(MareaViva.FLAG)
	takes.step(STEP_S)
	assert_true(rope.look.visible, "it lies there")
	assert_eq(rope.look.get(&"sunk"), 0, "whole")
	assert_eq(rope.look.get(&"icon").position.y, -rope.look.get(&"_raise"))
	assert_false(_gone(rope))


## The everyday high tide takes back a pool's catch: it goes down in its pool.
func test_solo_the_catch_goes_down_in_its_pool() -> void:
	await _on_the_sandbar(50.0)
	var tide := TideKeeper.of(session)
	tide.roll = func() -> float: return 0.0
	_at(50.0)
	_at(100.0)
	var catches: Array[WorldItem] = []
	for node: Node in session.pickups.get_children():
		if (node as WorldItem).item_id == tide.tuning.pool_catch_id:
			catches.append(node as WorldItem)
	assert_eq(catches.size(), tide.pools.size())
	var takes := _hold()
	if takes == null:
		return
	_at(tide.tuning.turns_s[1] - 1.0)
	takes.step(STEP_S)
	assert_eq(catches[0].look.get(&"sunk"), 0, "not before the turn")
	_at(tide.tuning.turns_s[1] + 0.1)
	assert_false(tide.low)
	takes.step(STEP_S)
	assert_false(_gone(catches[0]))
	assert_eq(catches[0].look.get(&"sunk"), 1)
	takes.step(TideTakes.STEP_S * 4.0)
	assert_false(catches[0].look.visible)
	assert_eq(tide.pool_taken_back_count, 0)
	_at(tide.tuning.turns_s[1] + TideKeeper.TAKES_AFTER_S + 0.1)
	assert_eq(tide.pool_taken_back_count, tide.pools.size())
	assert_true(catches.all(func(item: Variant) -> bool: return _gone(item)))


# --- the burnt spot -------------------------------------------------------------------------------

## ojo3-2: the spot a bolt burnt on a ring stays while its sand is dry and is washed off as the water gets there.
func test_solo_the_sea_washes_a_burnt_spot_off() -> void:
	if not await _on_the_key():
		return
	var tide := TideKeeper.of(session)
	var takes := _hold()
	if takes == null:
		return
	STORM._turn(shell, STORM.WARNING_S + RING_2_S / 2.0 - 2.0)
	await _draw_ground(_view(), 15)
	var view: LightningView = LightningKeeper.of(session).view
	view.audio = Node.new()
	autofree(view.audio)
	view.set_process(false)
	var wet: Vector2 = IslandLayout.cell_center(_ring(tide, 1)[0])
	var dry: Vector2 = IslandLayout.cell_center(_ring(tide, 4)[0])
	view.scorches.add(wet, wet, 1)
	view.scorches.add(dry, dry, 2)
	view.step(2.0)
	STORM._turn(shell, 2.5)
	assert_eq(tide.surge_level, 1)
	assert_true(TerrainQuery.is_water(tide.live.terrain_at(CreatureNav.cell_of(wet))))
	var spot: Dictionary = view.scorches.spots[0]
	assert_true(await _edge_sets_out())
	var shares: Array[float] = []
	var whole: int = 0
	for tenth: int in 45:
		await _draw_on(takes, STEP_S)
		view.step(STEP_S)
		if not takes.is_over(wet):
			whole += 1
			assert_eq(view.scorches.share(spot), 1.0, "burnt as long as the sand is dry")
		elif not shares.has(view.scorches.share(spot)):
			shares.append(view.scorches.share(spot))
	assert_between(whole, 10, 30)
	assert_eq(shares, [0.75, 0.5, 0.25, 0.0], "washed off in steps")
	assert_eq(view.scorches.spots.size(), 1, "one is gone")
	assert_eq(view.scorches.spots[0]["point"], dry, "and the one up the beach is not")
	assert_eq(view.scorches.share(view.scorches.spots[0]), 1.0)


# --- the parts ------------------------------------------------------------------------------------

## The edge that comes in tells what it has run over, from the sea's side on; one that goes out never does.
func test_the_edge_tells_what_it_has_covered() -> void:
	var ground := GridTerrain.new()
	ground.default_terrain = T.BEACH
	ground.fill_rect(Rect2i(0, 0, 2, 5), T.SHALLOWS)
	var taken: Array[Vector2i] = [Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2)]
	var creep := TideCreep.new()
	assert_false(creep.has_covered(IslandLayout.cell_center(taken[0])))
	creep.begin(TideCreep.Way.COVER, taken, ground, Vector2i(8, 5))
	var at: Array[float] = [INF, INF, INF]
	for hundredth: int in 101:
		creep.set_level(hundredth / 100.0)
		for index: int in taken.size():
			if at[index] == INF and creep.has_covered(IslandLayout.cell_center(taken[index])):
				at[index] = creep.level
	assert_gt(at[0], 0.0)
	assert_lt(at[0], at[1], "the seaward one first")
	assert_lt(at[1], at[2])
	assert_lt(at[2], 1.0, "and the last before the edge stands")
	creep.begin(TideCreep.Way.UNCOVER, taken, ground, Vector2i(8, 5))
	assert_false(creep.has_covered(IslandLayout.cell_center(taken[0])))
	creep.finish()


## Going down, an icon keeps its foot on the water line, whole pixels all the way, whatever its size.
func test_an_icon_goes_down_with_its_foot_on_the_water_line() -> void:
	for id: StringName in [&"rope", &"plastic_jug", &"driftwood", &"canned_food"]:
		var item := ITEM_SCENE.instantiate() as WorldItem
		item.item_id = id
		add_child_autofree(item)
		var look := item.look as WorldItemLook
		var icon: Sprite2D = look.icon
		var seen := Rect2(icon.texture.get_image().get_used_rect())
		var foot: float = icon.position.y - icon.texture.get_size().y / 2.0 + seen.end.y
		var was: float = seen.size.y
		for down: int in [1, 2, 3]:
			look.sunk = down
			look._process(0.0)
			assert_eq(icon.position.y + icon.get_rect().end.y, foot, "%s, step %d: its foot" % [id, down])
			assert_eq(fposmod(icon.position.y, 1.0), 0.0, "whole pixels")
			var left: float = icon.region_rect.size.y - seen.position.y
			assert_lt(left, was, "less of it each time")
			assert_gt(left, 0.0)
			was = left
			assert_false(look.shadow.visible)
		look.sunk = 0
		look._process(0.0)
		assert_false(icon.region_enabled)
		assert_true(look.shadow.visible)
