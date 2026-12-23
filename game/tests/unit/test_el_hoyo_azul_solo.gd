extends GutTest
## el-hoyo-azul with exactly 1 player, offline, through the game shell (island-generation "The blue
## hole", "Diving for the outboard"; creatures-ai "The lionfish"; crossing "The outboard on the
## raft"). On a line of the sandbar and a reef pinned to the blue hole: the lone player says the
## hole's line once and the map page names it; the hole's sign reads its two lines; three dives at the
## middle raise the outboard onto the rim, the notice row telling each; brought to the raft and fitted
## with two ropes, it is spent as the next crossing starts; lionfish stand round the ring, one stings
## the lone swimmer who brushes it, and a spear blow from a tile and a half kills one and lays a raw
## fish. Nothing needs a teammate.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MAP_PAGE_SCENE: PackedScene = preload("res://scenes/shell/map_page.tscn")
const T := DataEnums.Terrain
const CHAIN: StringName = &"reef_traps"
const HOLE: StringName = &"hoyo"
const POI: StringName = &"hoyo_azul"
const LIONFISH: StringName = &"pez_leon"
const MOTOR: StringName = &"wreck_motor"
const FITTING: StringName = &"raft_fuera_borda"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const STEP_S: float = 0.1

var settings_path: String = UserTmp.path("test_el_hoyo_azul_solo_settings.cfg")
var hole: ChainVariantData


func before_all() -> void:
	var chain := GameState.content.get_entry(&"chains", CHAIN) as ChainData
	hole = chain.variant(HOLE)


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(reef_journey())
	ChainVariants.pin(CHAIN, HOLE)


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


## A journey of the sandbar and the reef.
static func reef_journey() -> JourneyData:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 70])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	return journey


static func on_the_hole(shell: GameShell) -> bool:
	return shell.travel != null and shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN)


# A solo shell on the blue hole, its creatures standing (`with_creatures`) and stepped by the test as
# the host's frames would, the lone player's input and frames off. Null when the travel did not land.
func _on_the_hole(with_creatures: bool = false) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = with_creatures
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return on_the_hole(shell), LAND_S)
	if not on_the_hole(shell):
		return null
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	for creature: Creature in _lionfish(shell):
		creature.set_physics_process(false)
	return shell


static func _dive_keeper(shell: GameShell) -> HoleDive:
	return shell.session.get_node_or_null(NodePath(HoleDive.NAME_PREFIX + String(POI))) as HoleDive


static func _lionfish(shell: GameShell) -> Array[Creature]:
	var found: Array[Creature] = []
	var spawner := shell.session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	if spawner == null:
		return found
	for creature: Creature in spawner.creatures():
		if is_instance_valid(creature) and creature.data != null and creature.data.id == LIONFISH:
			found.append(creature)
	return found


static func _hole_sign(shell: GameShell) -> IslandSign:
	var at: Vector2i = shell.island.layout.poi_cells.get(POI, Vector2i(-1, -1))
	for node: Node in shell.session.get_children():
		var sign_node := node as IslandSign
		if sign_node != null and CreatureNav.cell_of(sign_node.position) == at:
			return sign_node
	return null


# The first of the four directions from which `to` is reached over dry ground for `px`, or ZERO.
static func _dry_approach(shell: GameShell, to: Vector2, px: float) -> Vector2:
	for way: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]:
		var dry: bool = true
		for k: int in range(0, int(px) + 1, 4):
			var kind: DataEnums.Terrain = shell.session.terrain.terrain_at(CreatureNav.cell_of(to - way * float(k)))
			if TerrainQuery.is_water(kind) or not IslandLayout.WALKABLE.has(kind):
				dry = false
				break
		if dry:
			return way
	return Vector2.ZERO


# `seconds` of the lone player holding crouch at the hole's middle (a dive), stepped with the keeper
# as the host's frames would, then a step back at the surface.
func _dive(shell: GameShell, dive: HoleDive, seconds: float) -> void:
	var body := shell.session.body(1)
	var bodies: Array[PlayerBody] = [body]
	body.global_position = IslandLayout.cell_center(dive.middle_cell)
	body.velocity = Vector2.ZERO
	body.intent = MoveIntent.create(Vector2.ZERO, false, true)
	for i: int in roundi(seconds / STEP_S):
		body.advance(STEP_S)
		dive.watch(bodies, STEP_S)
	body.intent = MoveIntent.create()
	body.advance(STEP_S)
	dive.watch(bodies, STEP_S)


func test_the_lone_player_says_the_holes_line_once_and_the_map_names_it() -> void:
	var shell: GameShell = await _on_the_hole()
	assert_not_null(shell, "the lone player lands on the blue hole")
	if shell == null:
		return
	assert_eq(ChainVariants.variant_id(shell.island.layout), HOLE, "the blue hole")
	var watch: VariantWatch = shell.hud.variant_watch
	assert_not_null(watch, "the run HUD watches the island's variant")
	if watch == null:
		return
	# el-parte-del-ciclon: the line waits for whatever they are saying (an animal's sight line, here).
	var earlier: Node = shell.session.body(1).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME))
	if earlier != null:
		watch.step(VariantWatch.DELAY_S + 0.1)
		assert_eq(watch.told.size(), 0, "not over their own words")
		earlier.free()
	watch.step(VariantWatch.DELAY_S + 0.1)
	assert_eq(watch.told, [HOLE] as Array[StringName], "told once")
	assert_eq(watch.last_line, hole.landing_line_es.replace(VariantWatch.HEADING, "este"), "with the way it lies on this seed")
	watch.step(60.0)
	assert_eq(watch.told.size(), 1, "once only")
	# The map's keeper looks every quarter second; one look now, so the page reads the island landed
	# on and not the travel's empty frame.
	MapKeeper.of(shell.session).step()
	var page := MAP_PAGE_SCENE.instantiate() as MapPage
	add_child_autofree(page)
	page.bind(shell.session)
	assert_true(page.where_line().begins_with("El hoyo azul · "), "the map page names it: %s" % page.where_line())
	var sign_node := _hole_sign(shell)
	assert_not_null(sign_node, "the hole's sign stands on its rim")
	if sign_node != null:
		assert_string_contains(sign_node.line_es, "CUIDAO: HOYO AZUL")
		assert_string_contains(sign_node.line_en, "BLUE HOLE")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_three_dives_raise_the_outboard_and_the_raft_spends_it_on_the_next_crossing() -> void:
	var shell: GameShell = await _on_the_hole()
	assert_not_null(shell)
	if shell == null:
		return
	var dive := _dive_keeper(shell)
	assert_not_null(dive, "the hole keeps its dives")
	if dive == null:
		return
	dive.set_physics_process(false)
	var lines: DiveWatch = shell.hud.dive_watch
	lines.step()
	var keeper := HeavyLoads.of(shell.session)
	var before: int = keeper.loads.size()
	var body := shell.session.body(1)
	body.meters.energy = 100.0
	_dive(shell, dive, 3.5)
	assert_eq(dive.count, 1, "one dive at the bottom")
	assert_eq(lines.last_line, "Un tirón más al motor de Chicho (1/3).", "the notice row tells it")
	body.meters.energy = 100.0
	_dive(shell, dive, 3.5)
	body.meters.energy = 100.0
	_dive(shell, dive, 3.5)
	assert_eq(dive.count, 3, "three dives")
	assert_eq(lines.last_line, "¡Salió el motor! Quedó en el borde del hoyo.")
	assert_eq(keeper.loads.size(), before + 1, "the outboard is up")
	if keeper.loads.size() != before + 1:
		return
	var outboard: HeavyLoad = keeper.loads[before]
	assert_eq(outboard.item_id, MOTOR)
	assert_eq(shell.island.built.terrain.terrain_at(CreatureNav.cell_of(outboard.position)), T.ROCK, "on the hole's rim")
	# The raft, then its fitting: two ropes in, the outboard brought to the job, the work.
	var site := shell.session.get_node(NodePath(SandbarIsland.RAFT_SITE_NAME)) as BuildSite
	body.global_position = site.global_position
	for id: StringName in site.recipe.inputs:
		body.inventory.add(id, site.recipe.inputs[id])
	site.deposit(body)
	site.work(1.0)
	var raft := shell.session.get_node_or_null("Raft") as Raft
	assert_not_null(raft, "the lone player's raft")
	if raft == null:
		return
	body.global_position = raft.work_point.global_position
	body.inventory.add(&"rope", 2)
	assert_true(shell.session.craft_for(CoopSession.HOST_ID, FITTING, shell.session.get_path_to(raft)), "the fitting opens")
	raft.job.deposit(body)
	assert_eq(raft.job.missing_items(), {MOTOR: 1} as Dictionary[StringName, int], "the ropes are in")
	# Brought from the rim (lo-pesao rolls a find the same on any ground): laid on dry ground short of
	# the job, then pulled the last stretch by the lone player.
	var way: Vector2 = _dry_approach(shell, raft.job.global_position, 56.0)
	assert_ne(way, Vector2.ZERO, "dry ground up to the job")
	outboard.position = keeper.to_local(raft.job.global_position - way * 48.0)
	body.global_position = outboard.global_position + way * 6.0
	# The flotsam's driftwood can lie there: loose pick-ups out of reach, so the press takes the outboard.
	for node: Node in shell.session.pickups.get_children():
		var other := node as WorldItem
		if other != null and other.global_position.distance_to(outboard.global_position) <= InteractionPicker.REACH_PX * 3.0:
			other.queue_free()
	await wait_process_frames(1)
	body.intent = MoveIntent.create()
	body.advance(STEP_S)
	keeper.advance(STEP_S)
	body.intent = MoveIntent.create(way, false, false, true)
	for i: int in 120:
		body.advance(STEP_S)
		keeper.advance(STEP_S)
		if outboard.consumed:
			break
	assert_true(outboard.consumed, "the outboard goes into the job")
	body.intent = MoveIntent.create()
	body.advance(STEP_S)
	body.global_position = raft.work_point.global_position
	assert_true(body.crafter.start_work(raft.job))
	body.crafter.advance(30.0)
	assert_true(raft.fittings.has(FITTING), "the outboard on the stern")
	# The launch: the crossing starts without it.
	body.global_position = raft.global_position
	assert_true(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "the raft launches")
	if shell.crossings.is_empty():
		return
	var crossing := shell.crossings[0] as Crossing
	assert_false(crossing.fittings.has(FITTING), "its jug of fuel is spent as the crossing starts")
	assert_gte(crossing.plan.length_s, CrossingTuning.standard().motor_min_left_s, "never shorter than the floor")
	# lo-que-dice-la-mar: the same sea without the motor, and the Strait's stretch the last crossing adds.
	var left: int = IslandTravel.of(shell.session).journey_index()
	var uncut: float = CrossingRig.rolled(&"raft", left, crossing.sea_seed).length_s
	var stretch: float = EstrechoTuning.standard().extra_s if Journey.is_last(left) else 0.0
	assert_almost_eq(crossing.plan.length_s, uncut * 0.65 + stretch, 0.01, "its first stretch went by under power")


func test_lionfish_ring_the_hole_sting_a_swimmer_and_a_spear_kills_one() -> void:
	var shell: GameShell = await _on_the_hole(true)
	assert_not_null(shell)
	if shell == null:
		return
	var fish: Array[Creature] = _lionfish(shell)
	assert_between(fish.size(), 5, 7, "five to seven lionfish")
	for creature: Creature in fish:
		assert_eq(shell.island.built.terrain.terrain_at(CreatureNav.cell_of(creature.position)), T.BRACKISH, "on the ring")
	if fish.size() < 2:
		return
	var body := shell.session.body(1)
	var first: Creature = fish[0]
	body.global_position = first.position
	body.velocity = Vector2.ZERO
	body.intent = MoveIntent.create()
	body.advance(STEP_S)
	assert_true(TerrainQuery.is_water(shell.session.terrain.terrain_at(CreatureNav.cell_of(body.global_position))), "the lone player swims")
	var health: float = body.meters.health
	first.advance(STEP_S)
	assert_eq((first.brain as StaticHazard).pricks, 1, "brushing it, they are stung")
	assert_almost_eq(body.meters.health, health - 15.0, 0.001)
	assert_eq(body.meters.drain_boost(DataEnums.Meter.THIRST), 1.5, "and thirst drains faster")
	var second: Creature = fish[1]
	var at: Vector2 = second.position
	body.global_position = at + Vector2(24.0, 0.0)
	body.inventory.add(&"spear", 1)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == &"spear":
			body.held_slot = index
	var candidates: Array[Node] = [second]
	assert_eq(Pelea.new().swing(body, candidates, 0.0), Pelea.Outcome.KILLED, "one spear blow from a tile and a half")
	await wait_physics_frames(2)
	var fish_laid: int = 0
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == &"fish_raw" and item.global_position.distance_to(at) < 2.0 * CreatureNav.TILE:
			fish_laid += item.count
	assert_eq(fish_laid, 1, "a raw fish where it died")
