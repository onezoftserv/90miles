extends GutTest
## la-candela-viva, what a second reading of it found (design.md D10), with exactly 1 player, offline (no hosting,
## no port, no second peer): a puff keeps the life it was born with, a fire that goes leaves its smoke and its
## light to end by themselves, a low fire never flares up as it dies, a done roast sends its three white puffs at
## once, the smoke tells the truth on the island that is there, a lamp changed for a torch is a torch, a flare
## leaves the hand that threw it, what burns on a thing goes with it, a pot over a low fire says so, and the
## engine shakes behind who stands before it. Looks are stepped by hand, so the times are exact.

# The player's scene first: a test that loads the fire's script before the player's leaks scripts at exit.
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HOUSE: PackedScene = preload("res://scenes/art/casa_farero.tscn")
const T := DataEnums.Terrain
const DAY := DataEnums.DayPhase.DAY
const NIGHT := DataEnums.DayPhase.NIGHT
const S := FireLife.Stage
const TILE: float = 16.0
const STEP_S: float = 1.0 / 30.0
const NIGHT_S: float = 470.0


## What an item on its way from the hand is to its flame.
class Flying:
	extends Node2D
	var off: Vector2 = Vector2(6.0, -12.0)

	func fly_offset() -> Vector2:
		return off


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
	session.terrain = _beach()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	me.terrain = session.terrain
	me.position = Vector2(20.5, 20.5) * TILE
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()
	session.climate = ClimateState.new()
	session.climate.phase = DAY
	session.climate.weather_id = &"calm"
	keeper = LightKeeper.of(session)
	keeper.set_physics_process(false)
	keeper.phase_override = NIGHT


func after_each() -> void:
	HurtCues.reduce_flashes = _calm_was
	WeatherManager.stop()
	NetManager.leave()


# A 40x40 beach on deep water: the middle is far from the sea, x 1 is one tile from it.
func _beach() -> GridTerrain:
	var grid := GridTerrain.new()
	grid.default_terrain = T.DEEP
	grid.fill_rect(Rect2i(-2, -2, 44, 44), T.DEEP)
	grid.fill_rect(Rect2i(0, 0, 40, 40), T.BEACH)
	return grid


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
		look.flames.smoke.set_process(false)
		look.flames.smoke.step(STEP_S)
	return look.flames


func _end_of(at: Vector2, keeps: Node = session) -> FireOut:
	for child: Node in keeps.get_children():
		if child is FireOut and (child as FireOut).position.is_equal_approx(at):
			return child as FireOut
	return null


func _spot(source: LightSpot.Source) -> LightSpot:
	for spot: LightSpot in LightSpot.all(session):
		if spot.source == source:
			return spot
	return null


func _hold(item_id: StringName) -> void:
	me.inventory.add(item_id, 1)
	for i: int in me.inventory.slots.size():
		if me.inventory.slots[i].item_id == item_id:
			me.held_slot = i


# --- smoke ------------------------------------------------------------------------------------------

func test_solo_a_puff_keeps_the_life_it_was_born_with() -> void:
	var column := SmokeColumn.new()
	add_child_autofree(column)
	column.set_process(false)
	column.height_px = FireLook.SEEN_SMOKE.x
	column.count = int(FireLook.SEEN_SMOKE.y)
	column.life_s = FireLook.SEEN_SMOKE.z
	for i: int in 200:
		column.step(STEP_S)
	var puffs: int = column.puffs()
	var high: float = column.reach_px()
	column.height_px = FireLook.SHORT_SMOKE.x
	column.count = int(FireLook.SHORT_SMOKE.y)
	column.life_s = FireLook.SHORT_SMOKE.z
	column.foot = Vector2(0.0, -10.0)
	column.step(0.001)
	assert_between(column.puffs(), puffs - 1, puffs + 1, "a tall column that turns short loses nothing in one frame")
	assert_almost_eq(column.reach_px(), high, 2.0, "nor does what hangs in the air jump")
	for i: int in 100:
		column.step(STEP_S)
	assert_lte(column.reach_px(), FireLook.SHORT_SMOKE.x, "it thins from the ground up")
	assert_lte(column.puffs(), 4)


func test_solo_a_done_roast_sends_three_white_puffs_at_once() -> void:
	for raw_s: float in [0.1, 0.4, 0.74, 0.76, 1.2]:
		var roast := RoastSmoke.new()
		add_child_autofree(roast)
		roast.set_process(false)
		roast.smoke.set_process(false)
		roast.show_state(true, false, true)
		for i: int in roundi(raw_s / 0.01):
			roast._process(0.01)
			roast.smoke.step(0.01)
		roast.show_state(true, true, true)
		roast.smoke.step(0.001)
		assert_eq(_white(roast.smoke), 1, "the first with the hop, after %s s raw" % raw_s)
		for i: int in 80:
			roast._process(0.01)
			roast.smoke.step(0.01)
			roast.show_state(true, true, true)
		assert_eq(_white(roast.smoke), 3, "and three in all")


func _white(column: SmokeColumn) -> int:
	return column._air.filter(func(puff: SmokeColumn.Puff) -> bool: return puff.tone == SmokeColumn.Tone.WHITE).size()


func test_solo_scrub_that_burned_drops_its_flame_and_its_smoke_stays_before_everything() -> void:
	keeper.phase_override = DAY
	for ends: Array in [[&"stamped", false], [&"rain", true], [&"burnt", false]]:
		var patch: SmoulderPatch = keeper.start_smoke(Vector2i(3, 20))
		patch.flared = true
		for i: int in 10:
			patch._process(0.1)
			patch._smoke.step(0.1)
		var column: SmokeColumn = patch._smoke
		var z: int = patch.z_index
		keeper.end_smoke(ends[0] as StringName)
		assert_false(patch.is_in_group(PlayerBody.FIRE_GROUP), "out for every rule on the same frame")
		assert_eq(column.z_index, z, "its last smoke is drawn over what it was drawn over")
		var out: FireOut = _end_of(patch.position + Vector2(0.0, SmoulderPatch.FLAME_FOOT_PX), keeper)
		assert_not_null(out)
		if out == null:
			return
		assert_true(out.flaming, "a patch that flared had a flame to drop")
		assert_eq(out.wet, ends[1], "%s" % ends[0])
		out.free()


func test_solo_the_smoke_is_told_on_the_island_that_is_there() -> void:
	var fire := _fire(Vector2i(3, 20))
	var flames: FireLook = _burn(fire, 0.2)
	assert_true(flames.seen_from_sea(fire), "three tiles from this sea")
	# A peer that joins has the island it started on until the host's comes: here the sea is far.
	var wide := GridTerrain.new()
	wide.default_terrain = T.BEACH
	wide.fill_rect(Rect2i(-60, -60, 160, 160), T.BEACH)
	session.terrain = wide
	assert_false(flames.seen_from_sea(fire), "asked again on other ground")
	session.terrain = _beach()
	assert_true(flames.seen_from_sea(fire))
	# The party sails: the fire left behind keeps its answer, and its end is not seen on the next beach.
	session.island_travel_requested.emit(&"coast_cay", {}, 0.0, 2, "")
	session.terrain = wide
	assert_true(flames.seen_from_sea(fire), "a fire left behind does not smoke by the next island")
	var before: int = session.get_child_count()
	fire.free()
	await wait_process_frames(3)
	assert_eq(session.get_child_count(), before, "nor does it end there")


# --- a fire's end -----------------------------------------------------------------------------------------

func test_solo_a_fogatica_leaves_its_smoke_and_its_light_to_end_by_themselves() -> void:
	session.climate.phase = DAY
	var fire := _fire(Vector2i(3, 20), &"small_fire")
	var at: Vector2 = fire.position
	var flames: FireLook = _burn(fire, 4.0)
	var high: float = flames.smoke.reach_px()
	assert_gt(high, 30.0, "a tall column over it")
	var energy: float = _look(fire).fire_light.energy
	assert_gt(energy, 0.0)
	fire.put_out()
	await wait_process_frames(2)
	assert_false(is_instance_valid(fire))
	var out: FireOut = _end_of(at)
	assert_not_null(out)
	if out == null:
		return
	out.set_process(false)
	assert_not_null(out.last, "the column that stood there")
	assert_gt(out.last.reach_px(), high - 8.0, "as high as it was")
	assert_false(out.last.feeding, "and no more of it")
	assert_not_null(out.pool, "and its light")
	assert_almost_eq(out.pool.energy, energy, energy * 0.35, "no brighter, no gap")
	assert_lte(out.pool.energy, energy + 0.001)
	out.step(0.2)
	assert_between(out.pool.energy, 0.01, energy * 0.9, "dying down")
	out.step(LightEase.CLOSE_S)
	assert_false(out.pool.visible)


func test_solo_a_low_fire_does_not_flare_up_as_it_dies() -> void:
	var fire := _fire(Vector2i(20, 20))
	var look: StructureLook = _look(fire)
	_burn(fire, 1.0)
	fire.low = true
	_burn(fire, 1.0)
	HurtCues.reduce_flashes = true
	look.step(STEP_S)
	var last: float = look.fire_light.energy
	assert_gt(last, 0.0)
	fire.put_out()
	for i: int in 20:
		look.step(STEP_S)
		if not look.fire_light.visible:
			break
		assert_lte(look.fire_light.energy, last + 0.0001, "only ever weaker")
		last = look.fire_light.energy
	assert_false(look.fire_light.visible)
	fire.free()


func test_solo_a_pot_over_a_low_fire_says_that_it_is_low() -> void:
	var fire := _fire(Vector2i(20, 20))
	fire.pot.restore(true, [&"fish_raw"] as Array[StringName], false, [30.0] as Array[float])
	_burn(fire, 1.0)
	await wait_physics_frames(2)
	var boil: PotBoil = fire.pot.find_child("PotBoil", true, false) as PotBoil
	assert_not_null(boil)
	if boil == null:
		return
	assert_true(boil._lit and not boil._low, "the flames come round it")
	fire.low = true
	_burn(fire, 1.0)
	await wait_physics_frames(2)
	assert_true(boil._lit and boil._low, "two small licks at its sides")
	assert_true(boil.boils(), "and it boils on")


# --- lights ------------------------------------------------------------------------------------------------

func test_solo_a_lamp_changed_for_a_torch_in_one_press_is_a_torch() -> void:
	_hold(&"chismosa")
	keeper.step(0.0)
	var lamp: LightSpot = _spot(LightSpot.Source.CARRIED)
	assert_not_null(lamp)
	assert_eq(lamp.kind, keeper.tuning.kind_of(&"chismosa"))
	_hold(&"torch")
	keeper.step(0.0)
	var torch: LightSpot = _spot(LightSpot.Source.CARRIED)
	assert_not_null(torch)
	assert_eq(torch.kind, keeper.tuning.kind_of(&"torch"))
	assert_eq(torch.seen_tiles, keeper.tuning.kind_of(&"torch").seen_tiles, "seen from as far as a torch")
	assert_eq(LightSpot.all(session).size(), 1, "one light, not two")


func test_solo_a_light_is_in_the_hand_from_its_first_frame() -> void:
	_hold(&"torch")
	keeper.step(0.0)
	var held := HeldLight.give(_spot(LightSpot.Source.CARRIED), me)
	assert_not_null(held)
	assert_eq(held.position, held.hand())
	assert_ne(held.position, Vector2.ZERO)
	var gone := Node2D.new()
	add_child(gone)
	var spot := LightSpot.new()
	spot.source = LightSpot.Source.CARRIED
	spot.use_kind(keeper.tuning.kind_of(&"torch"))
	spot.carrier = gone
	session.add_child(spot)
	gone.free()
	spot._process(STEP_S)
	assert_null(spot._hand, "a carrier who is gone holds nothing")
	spot.free()


func test_solo_a_flare_leaves_the_hand_that_threw_it() -> void:
	# Somebody stands where it comes down.
	var other := PLAYER_SCENE.instantiate() as PlayerBody
	other.auto_advance = false
	session.add_child(other)
	other.position = me.position + Vector2(5.0 * TILE, 0.0)
	keeper.set_facing(me, Vector2.RIGHT)
	keeper.throw_flare(me, 6.0, 4.0)
	var flare: LightSpot = _spot(LightSpot.Source.FLARE)
	assert_not_null(flare)
	if flare == null:
		return
	var look := flare.get_node(^"FlareLook") as FlareLook
	assert_true(flare.flying())
	assert_lt(look.to_global(look.at()).distance_to(me.global_position), 16.0, "from the one who threw it")
	assert_lte(FlareLook.TURNS / FlareLook.FLIGHT_S, 12.0, "twelve pictures a second at most")
	var stray := LightSpot.new()
	stray.source = LightSpot.Source.FLARE
	stray.landing_s = FlareLook.FLIGHT_S
	session.add_child(stray)
	stray.dress()
	assert_false(stray.flying(), "thrown by nobody here, it is just burning")
	stray.free()
	other.free()


func test_solo_what_burns_on_a_thing_goes_with_it() -> void:
	var spot := LightSpot.new()
	spot.use_kind(keeper.tuning.kind_of(&"torch"))
	session.add_child(spot)
	var item := Flying.new()
	session.add_child(item)
	var flame := LaidLight.of(spot)
	item.add_child(flame)
	assert_eq(flame.position, item.off, "in the air with the torch")
	item.off = Vector2.ZERO
	flame._process(STEP_S)
	assert_eq(flame.position, Vector2.ZERO, "and down with it")
	item.free()
	# A raft's planks reach from its place towards the land: 64 px of them.
	var beside: float = 0.0
	spot.source = LightSpot.Source.RAFT
	spot.use_kind(keeper.tuning.raft_kind)
	for shore: Array in [[Vector2i(0, 20), 1.0], [Vector2i(39, 20), -1.0]]:
		var raft := Node2D.new()
		raft.position = (Vector2(shore[0] as Vector2i) + Vector2(0.5, 0.5)) * TILE
		session.add_child(raft)
		var lamp := LaidLight.of(spot)
		raft.add_child(lamp)
		var at: float = lamp.position.x
		var middle: float = 24.0 * float(shore[1])
		assert_between(at, middle - 26.0, middle + 26.0, "the lamp stands on the planks of a raft on either shore")
		beside = lamp.position.y
		raft.free()
	# On a shore that looks north the raft lies two rows south of its place (la-balsa-de-verdad), and its lamp too.
	(session.terrain as GridTerrain).fill_rect(Rect2i(10, 10, 21, 10), T.SHALLOWS)
	var north := Node2D.new()
	north.position = Vector2(20.5, 20.5) * TILE
	session.add_child(north)
	var lit := LaidLight.of(spot)
	north.add_child(lit)
	assert_eq(lit.position.y, beside + 32.0, "where its deck is drawn")
	north.free()
	spot.free()


func test_a_small_flame_is_out_of_the_dark_it_opens() -> void:
	var edge: float = (load("res://resources/light_tuning.tres") as LightTuning).edge_tiles * TILE
	for opened: float in [CandleFlame.GLOW_PX, FlameOver.GLOW_PX, GeneratorLook.BULB_PX]:
		assert_gte(opened, edge, "less than the night's own edge leaves even the flame under it")


func test_solo_the_engine_shakes_behind_who_stands_before_it() -> void:
	var plant := Generator.new()
	session.add_child(plant)
	plant.position = me.position + Vector2(0.0, -TILE)
	plant.setup(session, GameState.content.get_entry(&"pois", &"planta_electrica") as PoiData, null, 1)
	var look := plant.get_node(^"GeneratorLook") as GeneratorLook
	var engine := look.get_node(^"Engine") as Node2D
	assert_eq(plant.z_index + look.z_index + engine.z_index, 0, "among the figures")
	assert_true(plant.y_sort_enabled and look.y_sort_enabled, "by its own foot")
	assert_gt(engine.position.y, 0.0, "in front of its shed")
	assert_lt(engine.global_position.y, me.global_position.y, "and behind who stands on the next cell")


func test_solo_somebody_passes_behind_the_panes_in_whole_steps() -> void:
	var house := HOUSE.instantiate() as Sprite2D
	add_child_autofree(house)
	var windows := house.get_node(^"WindowLights") as WindowLights
	windows.set_process(false)
	windows._process(0.0)
	var last: int = windows.who_x()
	var changes: int = 0
	var most: int = 0
	for second: int in 40:
		changes = 0
		for i: int in 60:
			windows._process(1.0 / 60.0)
			changes += int(windows.who_x() != last)
			last = windows.who_x()
		most = maxi(most, changes)
	assert_between(most, 1, 13, "twelve pictures a second")
	assert_eq(multiplayer.get_peers(), PackedInt32Array(), "no second peer")


func test_solo_nothing_that_dies_down_comes_along_to_the_next_island() -> void:
	keeper.set_facing(me, Vector2.RIGHT)
	keeper.throw_flare(me, 6.0, 4.0)
	keeper.step(0.1)
	var flare: LightSpot = _spot(LightSpot.Source.FLARE)
	assert_not_null(flare)
	keeper.step(5.0)
	assert_true(flare.dying, "burnt out, its stick still smokes")
	assert_false(flare.is_queued_for_deletion())
	keeper._on_travel(&"", {}, 1.0, 1, "")
	assert_true(flare.is_queued_for_deletion())
	for child: Node in keeper.get_children():
		assert_true(child.is_queued_for_deletion(), "%s stays behind" % child.name)
