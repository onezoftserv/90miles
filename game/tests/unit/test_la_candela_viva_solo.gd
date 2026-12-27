extends GutTest
## la-candela-viva (art-pass "Flames are the brightest thing at night", "A fire says how it burns",
## "Smoke tells the truth", "Lights come up and die down", "A light in the hand", "What cooks shows
## its heat", "The power cut is seen") with exactly 1 player, offline (no hosting, no port, no second peer): a fire
## catches, sinks, leaps when it is fed and leaves embers; its column is tall on exactly the cells where the
## patrol's rule sees it, on the real islands and under rain; a light that goes out is out for every rule on
## that frame while its drawing dies down; a torch is held on the side faced and changes hands without a jump; a
## flare flies and falls; the pot boils and the roast hops; the cut stutters, and not with "Reducir destellos";
## the windows light one by one. Looks are stepped by hand, so the times are exact.

# The player's scene first: a test that loads the fire's script before the player's leaks scripts at exit.
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HOUSE: PackedScene = preload("res://scenes/art/casa_farero.tscn")
const ISLANDS: Array[IslandLayoutData] = [preload("res://resources/islands/sandbar.tres"), preload("res://resources/islands/coast_cay.tres")]
const T := DataEnums.Terrain
const DAY := DataEnums.DayPhase.DAY
const NIGHT := DataEnums.DayPhase.NIGHT
const PHASES: Array[DataEnums.DayPhase] = [DAY, NIGHT, DataEnums.DayPhase.DAWN, DataEnums.DayPhase.DUSK]
const S := FireLife.Stage
const TILE: float = 16.0
const STEP_S: float = 1.0 / 30.0
const NIGHT_S: float = 470.0

var session: CoopSession
var me: PlayerBody
var keeper: LightKeeper
var _calm_was: bool = false


func before_each() -> void:
	_calm_was = HurtCues.reduce_flashes
	HurtCues.reduce_flashes = false
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(NIGHT_S)
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	# A 40x40 beach on deep water: the middle is far from the sea, x 1 is one tile from it.
	var grid := GridTerrain.new()
	grid.default_terrain = T.DEEP
	grid.fill_rect(Rect2i(-2, -2, 44, 44), T.DEEP)
	grid.fill_rect(Rect2i(0, 0, 40, 40), T.BEACH)
	session.terrain = grid
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	me.terrain = grid
	me.position = Vector2(20.5, 20.5) * TILE
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()
	session.climate = ClimateState.new()
	session.climate.phase = NIGHT
	session.climate.weather_id = &"calm"
	keeper = LightKeeper.of(session)
	keeper.set_physics_process(false)
	keeper.phase_override = NIGHT


func after_each() -> void:
	HurtCues.reduce_flashes = _calm_was
	WeatherManager.stop()
	NetManager.leave()


func _fire(cell: Vector2i, recipe: StringName = &"fire") -> Fire:
	var fire := session.spawn_structure(GameState.content.get_entry(&"recipes", recipe) as RecipeData, (Vector2(cell) + Vector2(0.5, 0.5)) * TILE) as Fire
	fire.climate = session.climate
	fire.set_physics_process(false)
	return fire


func _look(structure: Node) -> StructureLook:
	for child: Node in structure.get_children():
		if child is StructureLook:
			child.set_process(false)
			return child as StructureLook
	return null


# Steps a fire's look `seconds` on, its smoke with it.
func _burn(fire: Fire, seconds: float) -> FireLook:
	var look: StructureLook = _look(fire)
	for i: int in roundi(seconds / STEP_S):
		look.step(STEP_S)
		look.flames.smoke.step(STEP_S)
	return look.flames


func _hold(item_id: StringName) -> void:
	me.inventory.add(item_id, 1)
	for i: int in me.inventory.slots.size():
		if me.inventory.slots[i].item_id == item_id:
			me.held_slot = i


func _carried() -> LightSpot:
	for spot: LightSpot in LightSpot.all(session):
		if spot.source == LightSpot.Source.CARRIED:
			return spot
	return null


# --- a fire says how it burns ---------------------------------------------------------------------

func test_solo_a_fire_catches_sinks_leaps_and_leaves_embers() -> void:
	var fire := _fire(Vector2i(20, 20))
	var look: StructureLook = _look(fire)
	look.step(STEP_S)
	assert_eq(look.flames.life.stage, S.CATCHING)
	assert_eq(look.flames.picture(), &"flame_low", "a small flame first")
	var first: float = look.fire_light.energy
	_burn(fire, FireLife.CATCH_S + 0.1)
	assert_gt(look.fire_light.energy, first, "its light comes up with it")
	assert_eq(look.flames.life.stage, S.WHOLE)
	assert_eq(look.flames.picture(), &"", "then the fire's own flame")
	assert_eq(look.flames.light(), 1.0)
	watch_signals(look.flames)
	fire.burn_left_s = fire.tuning.fire_low_s - 0.1
	fire.low = true
	_burn(fire, FireLife.SINK_S + 0.1)
	assert_eq(look.flames.picture(), &"flame_low", "its last minute burns low")
	assert_eq(look.flames.light(), FireLife.LOW_LIGHT)
	me.inventory.add(fire.tuning.fire_feed_item_id, 1)
	assert_true(fire.feed(me))
	# de-la-mano-al-sitio: once the wood has flown into it.
	for fly: Node in get_tree().get_nodes_in_group(PutFly.GROUP):
		(fly as PutFly).step(PutFly.LONG_S)
	_burn(fire, 0.2)
	assert_eq(look.flames.life.stage, S.FED)
	assert_eq(look.flames.picture(), &"flame_high", "it leaps at the wood")
	assert_signal_emitted_with_parameters(look.flames, "stage_reached", [S.FED])
	_burn(fire, FireLife.FED_S)
	assert_eq(look.flames.life.stage, S.WHOLE)
	assert_eq(look.flames.glints().size(), 0, "a fire that burns opens its own night by its rule, not as a glint")
	fire.put_out()
	_burn(fire, 0.1)
	assert_eq(look.flames.life.stage, S.EMBERS)
	assert_false(fire.is_in_group(PlayerBody.FIRE_GROUP), "out for every rule at once")
	assert_eq(look.flames.glints().size(), 1, "its embers are found in the dark")
	assert_lte(look.flames.glints()[0].z, FireLook.EMBER_GLOW_PX, "by a small glow, no light")
	_burn(fire, FireLife.EMBERS_S)
	assert_eq(look.flames.life.stage, S.COLD)
	assert_eq(look.flames.glints().size(), 0)


func test_solo_a_look_settled_at_once_has_no_moment_half_way() -> void:
	var fire := _fire(Vector2i(20, 20))
	var look: StructureLook = _look(fire)
	look.step()
	assert_eq(look.flames.life.stage, S.WHOLE)
	fire.put_out()
	look.step()
	assert_eq(look.flames.life.stage, S.COLD)
	assert_false(look.fire_light.visible)


func test_solo_a_ground_fire_leaves_its_burnt_place_and_a_smoke() -> void:
	var fire := _fire(Vector2i(20, 20), &"small_fire")
	var at: Vector2 = fire.position
	await wait_process_frames(4)
	fire.put_out()
	await wait_process_frames(3)
	assert_false(is_instance_valid(fire), "the fogatica is gone, as before")
	var out: FireOut = null
	for child: Node in session.get_children():
		out = child as FireOut if child is FireOut else out
	assert_not_null(out, "and what is seen of its end stands by itself")
	if out == null:
		return
	assert_eq(out.position, at)
	assert_eq(out.scorch_frame(), 0, "a burnt place on the sand")
	for i: int in 240:
		out.step(STEP_S)
		out.smoke.step(STEP_S)
		if is_instance_valid(out.last):
			out.last.step(STEP_S)
	assert_eq(out.scorch_frame(), -1, "gone in a moment")
	assert_true(out.is_queued_for_deletion())


# --- smoke tells the truth -------------------------------------------------------------------------

func test_the_smoke_of_every_cell_is_told_as_the_patrol_reads_it() -> void:
	var patrol: PatrolData = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	assert_eq(PatrolData.new().smoke_shore_tiles_day, patrol.smoke_shore_tiles_day, "the look's numbers are the boat's")
	assert_eq(PatrolData.new().smoke_shore_tiles_night, patrol.smoke_shore_tiles_night)
	for layout: IslandLayoutData in ISLANDS:
		var built := IslandLayout.build(layout)
		var rule := PatrolTriggers.build(built.terrain, built.size, patrol)
		var wrong: int = 0
		var seen: int = 0
		var asked: int = 0
		for y: int in range(0, built.size.y, 3):
			for x: int in range(0, built.size.x, 3):
				var cell := Vector2i(x, y)
				if TerrainQuery.is_water(built.terrain.terrain_at(cell)):
					continue
				for phase: DataEnums.DayPhase in PHASES:
					asked += 1
					var told: bool = SmokeTell.seen_from_sea(built.terrain, cell, phase)
					seen += int(told)
					wrong += int(told != rule.smoke_qualifies(cell, phase))
		assert_gt(asked, 100)
		assert_gt(seen, 0)
		assert_lt(seen, asked)
		assert_eq(wrong, 0, "every fire that gives its people away smokes tall, and no other")


func test_solo_a_column_is_tall_only_where_it_is_seen_from_the_sea() -> void:
	session.climate.phase = DAY
	var near: FireLook = _burn(_fire(Vector2i(3, 20)), 4.0)
	var far: FireLook = _burn(_fire(Vector2i(20, 20)), 4.0)
	assert_eq(near.smoke.height_px, FireLook.SEEN_SMOKE.x)
	assert_gt(near.smoke.reach_px(), 30.0, "a tall column")
	assert_eq(far.smoke.height_px, FireLook.SHORT_SMOKE.x)
	assert_lt(far.smoke.reach_px(), FireLook.SHORT_SMOKE.x + 1.0, "a wisp")
	session.climate.phase = NIGHT
	var fire := near.get_parent().get_parent() as Fire
	_burn(fire, 4.0)
	assert_eq(near.smoke.height_px, FireLook.SHORT_SMOKE.x, "by night three tiles in is not seen")


func test_solo_the_rain_beats_the_flame_down_and_leaves_the_column_that_tells() -> void:
	session.climate.phase = DAY
	var near := _fire(Vector2i(3, 20))
	var far := _fire(Vector2i(20, 20))
	_burn(near, 1.0)
	_burn(far, 1.0)
	session.climate.weather_id = &"squall"
	var needs: float = (GameState.content.get_entry(&"weather", &"squall") as WeatherData).fire_extinguish_s
	assert_gt(needs, 0.0)
	var seen: FireLook = _burn(near, needs * 0.8)
	var hidden: FireLook = _burn(far, needs * 0.8)
	assert_eq(seen.picture(), &"flame_low", "nearly out")
	assert_true(near.lit, "the look puts nothing out")
	assert_true(seen.smoke.feeding, "it still gives them away, and says so")
	assert_false(hidden.smoke.feeding, "a wisp nobody sees is beaten down")


func test_solo_a_column_leans_with_the_wind_and_no_dice_are_rolled() -> void:
	for number: int in 12:
		var still: Vector2 = SmokeColumn.puff_at(0.9, 56.0, number, 0.0)
		var blown: Vector2 = SmokeColumn.puff_at(0.9, 56.0, number, 1.0)
		assert_gt(blown.x, still.x + 10.0, "to the wind's side")
		assert_gt(blown.y, still.y, "and lower")
		assert_eq(blown, blown.round(), "whole pixels")
		assert_eq(SmokeColumn.puff_at(0.9, 56.0, number, 1.0), blown, "a function of its number alone")
	var column := SmokeColumn.new()
	add_child_autofree(column)
	column.set_process(false)
	for i: int in 60:
		column.step(0.1)
	assert_between(column.puffs(), 1, column.count + 1)
	column.finish()
	for i: int in 40:
		if not column.is_queued_for_deletion():
			column.step(0.1)
	assert_true(column.is_queued_for_deletion(), "it thins from the ground up and is gone")


func test_solo_scrub_smokes_thin_until_it_flares_and_leaves_its_last_smoke() -> void:
	session.climate.phase = DAY
	keeper.phase_override = DAY
	var patch: SmoulderPatch = keeper.start_smoke(Vector2i(3, 20))
	patch.set_process(false)
	for i: int in 30:
		patch._process(0.1)
		patch._smoke.step(0.1)
	assert_eq(patch._smoke.tone, SmokeColumn.Tone.PALE)
	assert_lte(patch._smoke.reach_px(), SmoulderPatch.THIN.x, "a thin smoke, no sign to a boat")
	patch.flared = true
	for i: int in 40:
		patch._process(0.1)
		patch._smoke.step(0.1)
	assert_eq(patch._smoke.tone, SmokeColumn.Tone.DARK)
	assert_gt(patch._smoke.reach_px(), 40.0, "thick and tall where a boat sees it")
	var column: SmokeColumn = patch._smoke
	keeper.end_smoke(&"stamped")
	assert_eq(column.get_parent(), keeper, "its last smoke climbs out")
	assert_false(column.feeding)
	var again: SmoulderPatch = keeper.start_smoke(Vector2i(20, 20))
	var gone: SmokeColumn = again._smoke
	keeper.end_smoke(&"travel")
	assert_eq(gone.get_parent(), again, "the island left behind leaves none")


# --- lights come up and die down ----------------------------------------------------------------------

func test_solo_a_light_out_is_out_for_the_rules_while_its_drawing_dies_down() -> void:
	_hold(&"torch")
	keeper.step(0.0)
	var spot: LightSpot = _carried()
	assert_not_null(spot)
	var pool := spot.get_node(^"Look") as LightLook
	pool.set_process(false)
	pool.step(0.05)
	var first: float = pool.energy
	pool.step(1.0)
	assert_gt(pool.energy, first, "it comes up")
	me.held_slot = -1
	keeper.step(0.0)
	assert_eq(LightSpot.all(session).size(), 0, "no rule reads it from this frame on")
	assert_eq(LightSpot.seen_tiles_at(session, me.global_position), 0.0)
	assert_false(LightSpot.carried_by(me))
	assert_true(is_instance_valid(spot) and spot.dying)
	pool.step(0.1)
	assert_true(pool.visible, "its pool still dies down")
	pool.step(1.0)
	assert_false(pool.visible)


func test_solo_the_night_opens_and_closes_and_never_wider_than_the_rule() -> void:
	var night := NightDarkness.new()
	night.session = session
	add_child_autofree(night)
	night.set_process(false)
	var fire := _fire(Vector2i(24, 20))
	var there := Vector2(fire.global_position.x, fire.global_position.y)
	var whole: float = 0.0
	for light: Vector3 in night.world_lights(me):
		whole = light.z if Vector2(light.x, light.y) == there else whole
	assert_gt(whole, 0.0)
	var before: float = -1.0
	for i: int in 40:
		var drawn: float = _drawn_at(night, there)
		assert_lte(drawn, whole, "never wider than the light")
		if i < 8:
			assert_gte(drawn, before - 2.0, "it opens, its edge breathing")
		before = drawn
	assert_gte(before, whole - 2.0, "open, its edge breathing by two pixels at most")
	fire.put_out()
	var lights: Array[Vector3] = night.world_lights(me)
	assert_eq(lights.filter(func(light: Vector3) -> bool: return Vector2(light.x, light.y) == there).size(), 0, "clear no more by the rule of the drawing")
	assert_gt(_drawn_at(night, there), 0.0, "closing still")
	for i: int in 30:
		_drawn_at(night, there)
	assert_eq(_drawn_at(night, there), 0.0, "and dark")


func _drawn_at(night: NightDarkness, there: Vector2) -> float:
	for light: Vector3 in night.drawn_lights(STEP_S, me):
		if Vector2(light.x, light.y) == there:
			return light.z
	return 0.0


func test_solo_reduced_flashes_hold_every_light_steady() -> void:
	HurtCues.reduce_flashes = true
	_hold(&"torch")
	keeper.step(0.0)
	var pool := _carried().get_node(^"Look") as LightLook
	pool.set_process(false)
	pool.step(1.0)
	var steady: float = pool.energy
	var house := HOUSE.instantiate() as Sprite2D
	add_child_autofree(house)
	var windows := house.get_node(^"WindowLights") as WindowLights
	windows._process(1.0)
	var breath: float = windows.breath()
	for i: int in 30:
		pool.step(STEP_S)
		windows._process(STEP_S)
		assert_eq(pool.energy, steady)
		assert_eq(windows.breath(), breath)
	var fixture := LightSpot.new()
	fixture.beats = GeneratorLook.BROWN_OUT
	assert_eq(fixture.beat(), 1.0, "no stutter")
	fixture.free()


# --- a light in the hand --------------------------------------------------------------------------------

func test_solo_a_torch_is_held_on_the_side_faced_and_its_flame_trails() -> void:
	_hold(&"torch")
	keeper.step(0.0)
	var held := HeldLight.give(_carried(), me)
	assert_not_null(held, "the body has a look to hold it")
	held.set_process(false)
	var look := me.get_node(^"Look") as PlayerLook
	look.set_process(false)
	var hands: Dictionary[Vector2i, Vector2] = {}
	for way: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
		look.facing.turn(Vector2(way))
		held.step(1.0)
		hands[way] = held.hand()
		assert_eq(held.show_behind_parent, way == Vector2i.UP, "behind the body only when it goes away from us")
	assert_gt(hands[Vector2i.RIGHT].x, 0.0)
	assert_eq(hands[Vector2i.LEFT].x, -hands[Vector2i.RIGHT].x, "the same hand mirrored")
	assert_eq(held.blown(), 0, "upright while they stand")
	look.facing.observe(Vector2.ZERO, 0.1)
	look.facing.observe(Vector2(4.0, 0.0), 0.1)
	assert_true(look.facing.moving())
	held.step(STEP_S)
	assert_eq(held.blown(), -1, "it trails as they walk to the right")


func test_solo_a_torch_set_down_burns_on_without_a_jump() -> void:
	_hold(&"torch")
	keeper.step(0.0)
	var spot: LightSpot = _carried()
	var pool := spot.get_node(^"Look") as LightLook
	pool.step(INF)
	await wait_process_frames(2)
	assert_true(keeper.set_down(me, &"torch"))
	keeper.step(0.0)
	assert_true(not is_instance_valid(spot) or spot.is_queued_for_deletion(), "the hand's light is gone at once")
	var lit: Array[LightSpot] = LightSpot.all(session)
	assert_eq(lit.size(), 1)
	assert_eq(lit[0].source, LightSpot.Source.GROUND)
	assert_not_null(lit[0].stands_on.get_node_or_null(^"LaidLight"), "its flame over it where it lies")
	var after := lit[0].get_node(^"Look") as LightLook
	assert_true(after.visible, "and its pool is whole on the same frame")


func test_solo_a_flare_flies_burns_red_and_leaves_its_stick() -> void:
	keeper.set_facing(me, Vector2.RIGHT)
	keeper.throw_flare(me, 6.0, 4.0)
	keeper.step(0.0)
	var flare: LightSpot = null
	for spot: LightSpot in LightSpot.all(session):
		flare = spot if spot.source == LightSpot.Source.FLARE else flare
	assert_not_null(flare)
	if flare == null:
		return
	assert_true(flare.decoy, "a decoy for the patrol from the first frame, as before")
	assert_true(flare.flying() and not flare.shining())
	var look := flare.get_node(^"FlareLook") as FlareLook
	assert_lt(look.to_global(look.at()).distance_to(me.global_position), 16.0, "it leaves the hand")
	watch_signals(look)
	look._process(0.01)
	assert_signal_emit_count(look, "landed", 0)
	flare._process(FlareLook.FLIGHT_S)
	look._process(0.01)
	assert_true(flare.shining())
	assert_signal_emit_count(look, "landed", 1)
	assert_eq(look.smoke.tone, SmokeColumn.Tone.RED)
	assert_true(look.smoke.feeding)
	keeper.step(100.0)
	keeper.step(0.0)
	assert_eq(LightSpot.all(session).size(), 0)
	assert_true(is_instance_valid(flare) and flare.dying, "its stick smokes a moment more")
	look._process(0.01)
	assert_eq(look.smoke.tone, SmokeColumn.Tone.PALE)


# --- what cooks shows its heat -------------------------------------------------------------------------

func test_solo_the_pot_boils_over_a_fire_and_not_over_embers() -> void:
	var fire := _fire(Vector2i(20, 20))
	fire.pot.restore(true, [&"fish_raw"] as Array[StringName], false, [30.0] as Array[float])
	await wait_physics_frames(3)
	var boil: PotBoil = fire.pot.find_child("PotBoil", true, false) as PotBoil
	assert_not_null(boil)
	if boil == null:
		return
	assert_true(boil.boils() and boil.steam.feeding)
	fire.put_out()
	await wait_physics_frames(3)
	assert_false(boil.boils() or boil.steam.feeding, "off the boil with the fire")


func test_solo_a_roast_that_is_done_hops_and_puffs_once() -> void:
	var smoke := RoastSmoke.new()
	add_child_autofree(smoke)
	smoke.set_process(false)
	watch_signals(smoke)
	smoke.show_state(true, false, true)
	assert_true(smoke.smoke.feeding)
	assert_eq(smoke.smoke.tone, SmokeColumn.Tone.PALE)
	assert_eq(smoke.hop(), 0.0)
	smoke.show_state(true, true, true)
	assert_eq(smoke.smoke.tone, SmokeColumn.Tone.WHITE)
	assert_gt(smoke.hop(), 0.0)
	smoke._process(1.0)
	assert_eq(smoke.hop(), 0.0)
	assert_false(smoke.smoke.feeding)
	smoke.show_state(true, true, true)
	assert_eq(smoke.hop(), 0.0, "told once")
	assert_signal_emit_count(smoke, "finished", 1)
	var joined := RoastSmoke.new()
	add_child_autofree(joined)
	joined.show_state(true, true, true)
	assert_eq(joined.hop(), 0.0, "one that was done when this peer came says nothing")


func test_what_hangs_on_a_line_swings_a_pixel() -> void:
	var seen: Dictionary[int, bool] = {}
	for i: int in 4:
		var px: int = LineSwing.swing_px(0, LineSwing.step_at(i * LineSwing.TURN_S / 4.0, 0.0))
		assert_between(px, -1, 1)
		seen[px] = true
	assert_eq(seen.size(), 3, "to both sides")
	assert_eq(LineSwing.step_at(0.0, 1.0).y, 1, "and off the wind")


func test_the_work_at_a_fire_is_seen() -> void:
	var tuning := load("res://resources/work_fx_tuning.tres") as WorkFxTuning
	for prompt: StringName in [Caldero.PROMPT_COOK, &"feed_fire", &"put_out"]:
		assert_not_null(tuning.row_for(prompt), "%s flies something" % prompt)
	assert_eq(tuning.problems(), PackedStringArray())


# --- the power cut -----------------------------------------------------------------------------------------

func test_solo_the_wells_bucket_goes_down_and_comes_up_in_steps() -> void:
	var well := Well.new()
	add_child_autofree(well)
	well.set_physics_process(false)
	well.setup(null, load("res://resources/pois/lighthouse_well.tres") as PoiData)
	assert_eq(_bucket_way(well), [Well.LOOK_UP] as Array[StringName], "it stands on the curb from the first picture")
	well.bucket_up = false
	well.wait_s = 20.0
	assert_eq(_bucket_way(well), [&"up", &"hangs", &"dips", &"down"] as Array[StringName])
	assert_false(well.bucket_up)
	well.bucket_up = true
	assert_eq(_bucket_way(well), [&"down", &"dips", &"hangs", &"up"] as Array[StringName])
	well.broken = true
	assert_eq(_bucket_way(well), [&"up", &"broken"] as Array[StringName], "a rope that breaks is broken at once")
	well.broken = false
	assert_eq(_bucket_way(well), [&"broken", &"dips", &"hangs", &"up"] as Array[StringName], "and a mended one brings its bucket up")


# The pictures it goes through in the next second, one after another.
func _bucket_way(well: Well) -> Array[StringName]:
	var seen: Array[StringName] = []
	for tick: int in 60:
		if not well.is_queued_for_deletion() and well.drawn_look() != &"" and (seen.is_empty() or seen.back() != well.drawn_look()):
			seen.append(well.drawn_look())
		well._physics_process(1.0 / 60.0)
	if seen.is_empty() or seen.back() != well.drawn_look():
		seen.append(well.drawn_look())
	return seen


func test_solo_a_catcher_shows_its_cups_and_the_drops_that_fall_in_it() -> void:
	var catcher := (load("res://scenes/structures/rain_catcher.tscn") as PackedScene).instantiate() as RainCatcher
	var climate := ClimateState.new()
	catcher.climate = climate
	add_child_autofree(catcher)
	catcher.set_physics_process(false)
	var look := catcher.get_node(^"Look") as StructureLook
	look.set_process(false)
	var pools: Array[StringName] = []
	for cups: int in catcher.tuning.rain_max_cups + 1:
		catcher.cups = cups
		look.step(STEP_S)
		assert_false(pools.has(look.sprite.animation), "%d cups look like no other number" % cups)
		pools.append(look.sprite.animation)
	assert_null(look.drops, "dry weather: no drops")
	climate.rain = true
	look.step(STEP_S)
	assert_true(look.drops.visible)
	var picture := Rect2i(0, 0, 32, 32)
	for cups: int in catcher.tuning.rain_max_cups + 1:
		look.drops.cups = cups
		var falling: int = 0
		for step: int in 40:
			for index: int in CatcherRain.DROPS:
				var splash: Vector3i = look.drops.splash_at(index, step)
				falling += 1 if splash.z >= 0 else 0
				assert_true(picture.grow(-3).has_point(Vector2i(splash.x, splash.y)), "in the tarp")
				assert_eq(splash, look.drops.splash_at(index, step))
		assert_gt(falling, 40, "it keeps falling")
	HurtCues.reduce_flashes = true
	look.step(STEP_S)
	assert_false(look.drops.visible)
	HurtCues.reduce_flashes = false
	climate.rain = false
	look.step(STEP_S)
	assert_false(look.drops.visible, "and stops with the rain")
	assert_eq(catcher.cups, catcher.tuning.rain_max_cups, "drawing only")


func test_solo_the_cut_is_a_moment_and_a_joiner_sees_none() -> void:
	var plant := Generator.new()
	session.add_child(plant)
	plant.setup(session, GameState.content.get_entry(&"pois", &"planta_electrica") as PoiData, null, 1)
	var look := plant.get_node(^"GeneratorLook") as GeneratorLook
	look.set_process(false)
	watch_signals(plant)
	plant.fuel_s = 100.0
	plant._set_state(Generator.State.RUNNING, Generator.News.STARTED)
	assert_signal_emitted_with_parameters(plant, "told", [Generator.News.STARTED])
	assert_eq(plant.light_starting(), GeneratorLook.COUGH, "it coughs into life")
	look.step(2.0)
	assert_eq(look.bulb(), 2)
	plant._set_state(Generator.State.CUT, Generator.News.CUT)
	assert_null(plant.light_kind_now(), "no light for any rule at once")
	assert_eq(plant.light_ending(), GeneratorLook.BROWN_OUT)
	var seen: Dictionary[int, bool] = {}
	for i: int in 40:
		seen[look.bulb()] = true
		look.step(STEP_S)
	assert_eq(seen.size(), 3, "it stutters")
	assert_eq(look.bulb(), 0, "and is dark")
	assert_true(look.smoke.feeding, "with its black smoke")
	HurtCues.reduce_flashes = true
	plant._set_state(Generator.State.RUNNING, Generator.News.FIXED)
	look.step(STEP_S)
	assert_eq(look.bulb(), 2, "no stutter with reduced flashes")
	HurtCues.reduce_flashes = false
	plant.told.emit(Generator.News.NONE)
	assert_true(plant.light_starting().is_empty(), "a joiner's is just lit")
	assert_eq(look.bulb(), 2)


# --- somebody's home --------------------------------------------------------------------------------------------

func test_solo_the_houses_light_one_after_another_and_somebody_passes() -> void:
	var from: Dictionary[float, bool] = {}
	var house: Sprite2D = null
	for i: int in 6:
		house = HOUSE.instantiate() as Sprite2D
		house.position = Vector2(float(i) * 96.0, 40.0)
		add_child_autofree(house)
		var lights := house.get_node(^"WindowLights") as WindowLights
		from[lights.lit_from()] = true
		assert_between(lights.lit_from(), WindowLights.LIT_FROM, WindowLights.LIT_FROM + WindowLights.LIT_LATER)
	assert_gt(from.size(), 3, "each in its own moment")
	var windows := house.get_node(^"WindowLights") as WindowLights
	windows._process(0.0)
	assert_true(windows.is_lit())
	assert_false(windows.caught(), "the lamp catches first")
	assert_eq(windows.who_x(), WindowLights.NOBODY)
	var passed: int = 0
	for i: int in 700:
		windows._process(STEP_S)
		passed += int(windows.who_x() != WindowLights.NOBODY)
	assert_true(windows.caught())
	assert_between(passed, 5, 200, "somebody passes now and then")
	assert_eq(multiplayer.get_peers(), PackedInt32Array(), "no second peer")
