extends GutTest
## creature-tells "La desbandada": ambient wildlife that scatters away from a coming threat. Drawing
## only. Every session here is exactly 1 offline player.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SHARK := CrossingBeat.Kind.SHARK_PASS
const NOBODY: PackedVector2Array = []

var island: SandbarIsland
var session: CoopSession


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _kind(id: StringName) -> WildlifeKind:
	for kind: WildlifeKind in WildlifeTuning.standard().kinds:
		if kind.id == id:
			return kind
	return null


func _critter(id: StringName, at: Vector2, wait_s: float = 0.0) -> WildlifeCritter:
	var critter := WildlifeCritter.make(_kind(id), at, wait_s)
	add_child_autofree(critter)
	return critter


func _threat(at: Vector2, radius_tiles: float) -> PackedVector3Array:
	return PackedVector3Array([Vector3(at.x, at.y, radius_tiles * 16.0)])


func _run(critter: WildlifeCritter, seconds: float, threats: PackedVector3Array, players: PackedVector2Array = NOBODY, out: bool = true) -> void:
	for step: int in roundi(seconds / 0.05):
		critter.step(0.05, threats, players, out)


func _furnish() -> WildlifeView:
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
	var view := island.get_node(^"Wildlife") as WildlifeView
	view.step(0.0)
	return view


func test_the_kinds_are_data_with_frames_for_each_thing_they_do() -> void:
	var tuning := WildlifeTuning.standard()
	assert_gte(tuning.kinds.size(), 2)
	var gull := _kind(&"shore_gull")
	var crab := _kind(&"sand_crab")
	assert_eq(gull.escape, WildlifeKind.Escape.FLY)
	assert_eq(crab.escape, WildlifeKind.Escape.BURROW)
	assert_eq(gull.frames, (GameState.content.get_entry(&"creatures", &"seagull") as CreatureData).sprite_frames)
	# los-bichos-vivos: its own small pictures, at their own size, never the thief's squeezed to half.
	assert_eq(crab.draw_scale, 1.0)
	var small: Vector2 = crab.frames.get_frame_texture(crab.idle_state, 0).get_size()
	var thief: Vector2 = (GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData).sprite_frames.get_frame_texture(&"idle", 0).get_size()
	assert_lte(small.x, thief.x / 2.0, "a small crab, not the thief")
	assert_true(crab.frames.has_animation(WildlifeCritter.BURROW), "it is drawn going into the ground")
	for kind: WildlifeKind in tuning.kinds:
		for facing: Vector2 in [Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
			assert_ne(CreatureAnim.pick(kind.frames.get_animation_names(), kind.idle_state, facing, false), &"", "%s stands" % kind.id)
			assert_ne(CreatureAnim.pick(kind.frames.get_animation_names(), kind.flee_state, facing, true), &"", "%s gets away" % kind.id)


func test_a_gull_lifts_away_from_a_threat_inside_its_radius_and_is_gone() -> void:
	var gull := _critter(&"shore_gull", Vector2(200.0, 200.0), 0.2)
	var threat := Vector2(120.0, 200.0)
	_run(gull, 1.0, _threat(threat, 4.0))
	assert_eq(gull.state, WildlifeCritter.State.IDLE, "5 tiles off a threat that scares 4: it stays")
	assert_eq(gull.position, Vector2(200.0, 200.0))
	gull.step(0.05, _threat(threat, 6.0), NOBODY, true)
	assert_eq(gull.state, WildlifeCritter.State.STARTLED)
	assert_almost_eq(gull.flee_dir.dot(Vector2.RIGHT), 1.0, 0.001, "straight away from the threat")
	_run(gull, 0.3, _threat(threat, 6.0))
	assert_eq(gull.state, WildlifeCritter.State.FLEE, "after its own short wait")
	var before: float = gull.position.x
	var feet: float = gull.sprite.position.y
	_run(gull, 0.5, _threat(threat, 6.0))
	assert_gt(gull.position.x, before + 16.0, "it flies off, away")
	assert_lt(gull.sprite.position.y, feet - 4.0, "and up")
	# los-bichos-vivos: it never melts into the air: whole, it flies on until it is out of the picture.
	var steps: int = 0
	while gull.state == WildlifeCritter.State.FLEE and steps < 200:
		assert_eq(gull.sprite.modulate.a, 1.0)
		assert_true(gull.visible)
		gull.step(0.05, _threat(threat, 6.0), NOBODY, true)
		steps += 1
	assert_eq(gull.state, WildlifeCritter.State.AWAY)
	assert_false(gull.get_viewport_rect().has_point(gull.get_global_transform_with_canvas().origin), "gone from the picture")
	assert_false(gull.visible)
	assert_eq(gull.scatters, 1)


func test_it_stays_away_while_the_threat_is_near_and_comes_back_when_its_spot_is_clear() -> void:
	var gull := _critter(&"shore_gull", Vector2(200.0, 200.0))
	var near := _threat(Vector2(150.0, 200.0), 6.0)
	_run(gull, 6.0, near)
	assert_eq(gull.state, WildlifeCritter.State.AWAY)
	_run(gull, gull.kind.return_s + 5.0, near)
	assert_eq(gull.state, WildlifeCritter.State.AWAY, "the threat has not left")
	_run(gull, gull.kind.return_s - 1.0, PackedVector3Array())
	assert_eq(gull.state, WildlifeCritter.State.AWAY)
	_run(gull, 1.2, PackedVector3Array())
	assert_eq(gull.state, WildlifeCritter.State.RETURN)
	assert_lt(gull.sprite.position.y, gull.kind.foot_px - 16.0, "it comes in over the ground")
	watch_signals(gull)
	_run(gull, 4.0, PackedVector3Array())
	assert_signal_emit_count(gull, "landed", 1)
	assert_eq(gull.state, WildlifeCritter.State.IDLE)
	assert_true(gull.visible)
	assert_eq(gull.position, Vector2(200.0, 200.0), "back on its spot")


func test_a_small_crab_runs_a_few_steps_and_digs_in() -> void:
	var crab := _critter(&"sand_crab", Vector2(200.0, 200.0))
	var threat := _threat(Vector2(200.0, 260.0), 6.0)
	_run(crab, 0.3, threat)
	assert_eq(crab.state, WildlifeCritter.State.FLEE)
	assert_lt(crab.position.y, 200.0, "away from a threat to the south is north")
	assert_almost_eq(crab.position.x, 200.0, 0.01)
	var ran := Vector2.INF
	var seen: Array[int] = []
	watch_signals(crab)
	while crab.state == WildlifeCritter.State.FLEE:
		_run(crab, 0.05, threat)
		if crab.sprite.animation == WildlifeCritter.BURROW and not seen.has(crab.sprite.frame):
			ran = crab.position if ran == Vector2.INF else ran
			seen.append(crab.sprite.frame)
	assert_eq(crab.position, ran, "digging, it no longer runs")
	assert_eq(seen, [0, 1, 2, 3] as Array[int], "it goes into the sand one picture after another")
	assert_eq(crab.sprite.scale, Vector2.ONE, "never squeezed")
	assert_signal_emit_count(crab, "dug_in", 1)
	assert_false(crab.visible)


func test_a_player_walking_up_only_makes_it_sidestep() -> void:
	var gull := _critter(&"shore_gull", Vector2(200.0, 200.0))
	var player := PackedVector2Array([Vector2(190.0, 200.0)])
	_run(gull, 2.0, PackedVector3Array(), player)
	assert_eq(gull.state, WildlifeCritter.State.IDLE)
	assert_eq(gull.scatters, 0, "only a threat scatters it: the scatter stays a warning")
	assert_gt(gull.position.x, 200.0, "a step aside")
	assert_lte(gull.position.distance_to(Vector2(200.0, 200.0)), gull.kind.shy_tiles * 16.0)
	_run(gull, 3.0, PackedVector3Array())
	assert_eq(gull.position, Vector2(200.0, 200.0), "and back")


func test_a_kind_is_out_only_in_its_phases() -> void:
	var gull := _critter(&"shore_gull", Vector2(200.0, 200.0))
	assert_false(gull.kind.phases.has(DataEnums.DayPhase.NIGHT), "gulls sleep at night")
	assert_true(_kind(&"sand_crab").phases.is_empty(), "the small crabs are always out")
	_run(gull, 0.2, PackedVector3Array(), NOBODY, false)
	assert_eq(gull.state, WildlifeCritter.State.ASLEEP)
	assert_false(gull.visible)
	_run(gull, 4.0, PackedVector3Array(), NOBODY, true)
	assert_eq(gull.state, WildlifeCritter.State.IDLE)
	assert_true(gull.visible)


func test_the_scatter_comes_seconds_before_the_threat_does() -> void:
	# A raid crab marching straight at a small crab on the way to the player behind it.
	var raider := GameState.content.get_entry(&"creatures", &"raid_crab") as CreatureData
	var crab := _critter(&"sand_crab", Vector2(400.0, 200.0), WildlifeTuning.standard().react_spread_s)
	var threat_x: float = 100.0
	var scattered_s: float = -1.0
	var arrived_s: float = -1.0
	var clock: float = 0.0
	while arrived_s < 0.0 and clock < 60.0:
		clock += 0.05
		threat_x += raider.speed_tiles_s * 16.0 * 0.05
		crab.step(0.05, _threat(Vector2(threat_x, 200.0), raider.scare_radius_tiles), NOBODY, true)
		if scattered_s < 0.0 and crab.state == WildlifeCritter.State.FLEE:
			scattered_s = clock
		if threat_x >= 400.0:
			arrived_s = clock
	assert_gt(scattered_s, 0.0)
	assert_gte(arrived_s - scattered_s, 1.5, "at least a second and a half of warning from the slowest reactor")
	assert_gt(crab.flee_dir.x, 0.99, "and it points away from where the raid comes from")


func test_solo_an_island_lays_its_wildlife_on_free_ground_the_same_every_time() -> void:
	var view := await _furnish()
	var tuning := WildlifeTuning.standard()
	assert_true(view.is_in_group(&"art_view"))
	assert_gt(view.critters.size(), 0)
	var most: int = 0
	for kind: WildlifeKind in tuning.kinds:
		most += kind.per_island
	assert_lte(view.critters.size(), most)
	var taken: Dictionary[Vector2i, bool] = WildlifeView.taken_cells(island.built)
	var spots := PackedVector2Array()
	for node: Node2D in view.critters:
		var critter := node as WildlifeCritter
		var cell := Vector2i((critter.home / 16.0).floor())
		assert_true(critter.kind.terrains.has(island.built.terrain.terrain_at(cell)), "%s on its ground" % critter.kind.id)
		assert_false(taken.has(cell), "nothing else stands there")
		for other: Vector2 in spots:
			assert_gte(critter.home.distance_to(other), tuning.min_gap_tiles * 16.0)
		spots.append(critter.home)
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(["wildlife", String(island.layout.id)])
	var again := PackedVector2Array()
	var used := PackedVector2Array()
	for kind: WildlifeKind in tuning.kinds:
		again.append_array(WildlifeView.island_spots(island.built, kind, tuning, dice, used))
		dice.randf_range(0.0, 1.0)
	assert_eq(again.size() > 0, true)
	assert_eq(again[0], spots[0], "the layout's own dice: the same spots on every peer")


func test_solo_the_wildlife_is_on_no_simulation() -> void:
	var view := await _furnish()
	assert_eq(session.entities.get_child_count(), 0, "no animal is a creature of the session")
	for node: Node2D in view.critters:
		assert_false(node is Creature)
		assert_false(node.is_in_group(Creature.GROUP))
		assert_true(node.is_in_group(&"art_view"))
	var body := session.body(1)
	var at: Vector2 = body.global_position
	var health: float = body.meters.health
	view.threat_override = PackedVector3Array([Vector3(at.x, at.y, 4000.0)])
	for step: int in 60:
		view.step(0.05)
	assert_eq(body.global_position, at)
	assert_eq(body.meters.health, health)
	var away: int = 0
	for node: Node2D in view.critters:
		away += 1 if (node as WildlifeCritter).scatters > 0 else 0
	assert_eq(away, view.critters.size(), "by day every animal on the island went off")


func test_solo_a_synced_threat_creature_scatters_the_animals_near_it_away_from_it() -> void:
	var view := await _furnish()
	var target := view.critters[0] as WildlifeCritter
	for node: Node2D in view.critters:
		if (node as WildlifeCritter).kind.phases.is_empty():
			target = node as WildlifeCritter
	var raider := GameState.content.get_entry(&"creatures", &"raid_crab") as CreatureData
	var thief := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	assert_eq(thief.scare_radius_tiles, 0.0)
	session.spawn_creature(thief, target.home + Vector2(20.0, 0.0))
	assert_eq(view.threats().size(), 0, "a creature whose file scares nothing is no threat to them")
	var from: Vector2 = target.home + Vector2(-3.0 * 16.0, 0.0)
	var crab := session.spawn_creature(raider, from)
	assert_not_null(crab)
	var seen := view.threats()
	assert_eq(seen.size(), 1)
	assert_almost_eq(seen[0].z, raider.scare_radius_tiles * 16.0, 0.01)
	var gone: int = 0
	for step: int in 20:
		view.step(0.05)
	for node: Node2D in view.critters:
		var critter := node as WildlifeCritter
		var near: bool = critter.home.distance_to(view.to_local(crab.global_position)) <= raider.scare_radius_tiles * 16.0
		if critter.kind.phases.is_empty() or critter.kind.phases.has(WeatherManager.phase()):
			assert_eq(critter.scatters > 0, near, "only those inside its radius")
		gone += 1 if critter.scatters > 0 else 0
	assert_gt(gone, 0)
	assert_gt(target.flee_dir.x, 0.9, "away from the raider")


func test_solo_gulls_beside_the_raft_peel_off_when_a_fin_is_warned_before_it_strikes() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingRig.beat(20.0, SHARK)])
	var view := crossing.get_node(^"Wildlife") as WildlifeView
	view.step(0.0)
	var gulls: int = _kind(&"shore_gull").at_sea
	assert_gt(gulls, 0)
	assert_eq(view.critters.size(), gulls, "only flyers ride along")
	for step: int in 20:
		view.step(0.05)
	for node: Node2D in view.critters:
		assert_eq((node as WildlifeCritter).state, WildlifeCritter.State.IDLE, "nothing near: they keep station")
	var waited: float = 0.0
	while crossing.fins.is_empty() and waited < 20.0:
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		waited += CrossingRig.STEP_S
	assert_false(crossing.fins.is_empty(), "the pass is warned")
	assert_lt(crossing.elapsed_s, 20.0, "and has not struck")
	var fin: Vector2 = view.to_local(crossing.fins.values()[0])
	var places: Array[Vector2] = []
	for node: Node2D in view.critters:
		places.append(node.position)
	for step: int in 12:
		view.step(0.05)
	var went: int = 0
	for index: int in view.critters.size():
		var critter := view.critters[index] as WildlifeCritter
		if critter.scatters > 0:
			went += 1
			assert_gt(critter.flee_dir.dot((places[index] - fin).normalized()), 0.9, "away from the fin")
	assert_gt(went, 0)
	assert_true(crossing.integrity.intact())
	assert_eq(crossing.body_of(1).meters.health, 100.0, "the warning comes before any harm")
