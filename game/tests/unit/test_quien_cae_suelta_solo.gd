extends GutTest
## quien-cae-suelta (crafting-inventory "Whoever goes down lets go of the work", "What carries a player turns nobody
## round"; art-pass "Companions work beside you"; escape-routes "The lamp's frame stands where the lamp burns"; audio
## "Two knocks say a build is done") with exactly 1 player, offline (no hosting, no port, no second peer): a mend stops
## where it was under whoever falls beside it, and goes on when they are up; Papo stays at a mend while they do something
## else beside it, and steps up to the raft and not along it; in the hurricane a player who stands still faces the way
## they walked and can watch an animal, and one the current or a friend carries faces the way they swam or walked; the
## lamp's frame stands where the lamp will burn; and the half-built raft lands without the knocks of a finished one.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const HOST: int = CoopSession.HOST_ID
const STEP_S: float = 1.0 / 30.0
const MEND: StringName = &"raft_mend"
const LAMP: StringName = &"raft_farol"
const PAPO: StringName = &"papo"
const APUNTES: ApuntesTable = preload("res://resources/apuntes.tres")

var island: SandbarIsland = null
var session: CoopSession = null
var body: PlayerBody = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	Letra.size = Letra.Size.NORMAL
	WeatherManager.stop()
	NetManager.leave()


# The coast cay with a raft beached at 50; nobody moves by themselves.
func _ashore() -> void:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = COAST_CAY
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	island.beach_raft(50.0)
	body = session.body(HOST)
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()


func _raft() -> Raft:
	return session.get_node(^"Raft") as Raft


func _recipe(id: StringName) -> RecipeData:
	return GameState.content.get_entry(&"recipes", id) as RecipeData


# The player beside the raft with a job of `id` open, all in, and their hands on it.
func _at_work(id: StringName) -> RaftJob:
	var raft := _raft()
	body.global_position = raft.work_point.global_position
	for input: StringName in _recipe(id).inputs:
		body.inventory.add(input, _recipe(id).inputs[input])
	assert_true(session.craft_for(HOST, id, session.get_path_to(raft)), String(id))
	raft.job.deposit(body)
	assert_true(body.crafter.start_work(raft.job), String(id))
	return raft.job


func test_solo_a_mend_waits_for_whoever_fell_beside_it() -> void:
	for way: StringName in [&"downed", &"captive", &"dead"]:
		_ashore()
		var raft := _raft()
		var job := _at_work(MEND)
		body.crafter.advance(3.0)
		var done: float = job.progress()
		assert_gt(done, 0.0, String(way))
		match way:
			&"downed":
				body.set_downed(true)
			&"captive":
				body.set_captive(true)
			&"dead":
				body.meters.dead = true
		for i: int in 40:
			body.crafter.advance(0.5)
		assert_eq(raft.job, job, "%s: the mend is still open" % way)
		assert_almost_eq(job.progress(), done, 0.0001, "%s: as far as it had come" % way)
		assert_eq(raft.integrity, 50.0, String(way))
		match way:
			&"downed":
				body.set_downed(false)
			&"captive":
				body.set_captive(false)
			&"dead":
				session.free()
				island.free()
				continue
		body.crafter.advance(60.0)
		assert_eq(raft.integrity, 50.0, "%s: up again, it waits for the press" % way)
		assert_true(body.crafter.start_work(job), "%s: and one press goes on with it" % way)
		body.crafter.advance(60.0)
		assert_null(raft.job, String(way))
		assert_eq(raft.integrity, 50.0 + _recipe(MEND).integrity_delta, String(way))
		session.free()
		island.free()


func test_solo_in_the_hurricane_who_stands_still_faces_the_way_they_walked() -> void:
	_ashore()
	var keeper := LightKeeper.of(session)
	keeper.set_process(false)
	# Out in the open, with room to walk.
	var open: Vector2i = Vector2i.ZERO
	for cell: Vector2i in _cells():
		if _is_open(cell):
			open = cell
			break
	body.global_position = session.to_global(IslandLayout.cell_center(open))
	session.climate.wind_push = Vector2(-1.0, 0.0)
	body.climate = session.climate
	body.intent = MoveIntent.create(Vector2.RIGHT, false, false, false)
	for i: int in 5:
		body.advance(STEP_S)
		keeper.step(STEP_S)
	assert_eq(keeper.facing_of(body), Vector2.RIGHT)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	for i: int in 5:
		body.advance(STEP_S)
		keeper.step(STEP_S)
	assert_lt(body.velocity.x, 0.0, "the wind has them")
	assert_eq(keeper.facing_of(body), Vector2.RIGHT, "and does not turn them round")
	assert_true(ApuntesKeeper.is_quiet(body, APUNTES), "they take no step: they can watch an animal from there")


func test_solo_who_is_carried_by_the_current_or_dragged_faces_the_way_they_went_by_themselves() -> void:
	_ashore()
	var keeper := LightKeeper.of(session)
	keeper.set_process(false)
	var deep: Vector2i = Vector2i(-1, -1)
	for cell: Vector2i in _cells():
		if not TerrainQuery.stands_in(session.terrain.terrain_at(cell)) and TerrainQuery.is_water(session.terrain.terrain_at(cell)):
			deep = cell
			break
	assert_ne(deep, Vector2i(-1, -1), "deep water about the cay")
	body.global_position = session.to_global(IslandLayout.cell_center(deep))
	_go(keeper, Vector2.LEFT)
	assert_eq(keeper.facing_of(body), Vector2.LEFT, "swam left")
	body.meters.energy = 0.0
	_go(keeper, Vector2.ZERO)
	assert_eq(body.movement_state, MovementStep.Move.FLOAT)
	assert_gt(body.velocity.x, 0.0, "the current has them")
	assert_eq(keeper.facing_of(body), Vector2.LEFT, "and does not turn them round")
	# Down, and dragged to the right.
	body.set_downed(true)
	var friend := Node2D.new()
	session.add_child(friend)
	friend.global_position = body.global_position + Vector2(200.0, 0.0)
	body.drag_handle.dragger = friend
	_go(keeper, Vector2.ZERO)
	assert_eq(body.movement_state, MovementStep.Move.DRAGGED)
	assert_gt(body.velocity.x, 0.0, "they are dragged")
	assert_eq(keeper.facing_of(body), Vector2.LEFT)
	body.drag_handle.dragger = null


func _go(keeper: LightKeeper, way: Vector2) -> void:
	body.intent = MoveIntent.create(way, false, false, false)
	for i: int in 5:
		body.advance(STEP_S)
		keeper.step(STEP_S)


func _cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y: int in range(2, 60):
		for x: int in range(2, 90):
			cells.append(Vector2i(x, y))
	return cells


# Dry ground with dry ground about it, where the wind has whoever stands on it.
func _is_open(cell: Vector2i) -> bool:
	for dx: int in range(-2, 3):
		if session.terrain.terrain_at(cell + Vector2i(dx, 0)) != DataEnums.Terrain.BEACH:
			return false
	return StormExposure.exposed(session.terrain, cell, true)


func test_solo_the_lamp_s_frame_stands_where_the_lamp_will_burn() -> void:
	_ashore()
	var raft := _raft()
	body.global_position = raft.work_point.global_position
	assert_true(raft.open_job_for(body, _recipe(LAMP)))
	var frame: Vector2 = raft.job.position
	assert_ne(frame, raft.work_offset(), "not on the sand beside the raft")
	assert_lt(raft.job.interactable.distance_from(raft.work_point.global_position), 1.0, "it is worked from the work point as well")
	raft.end_job()
	raft.fittings.append(LAMP)
	var keeper := LightKeeper.of(session)
	session.climate.phase = DataEnums.DayPhase.NIGHT
	keeper.step(STEP_S)
	await wait_process_frames(2)
	var burning := raft.get_node_or_null(^"LaidLight") as LaidLight
	assert_not_null(burning, "it burns at night")
	if burning != null:
		assert_eq(burning.position + burning.spot.kind.flame_at + Raft.LAMP_FOOT, frame)


# Papo at the end of the raft that is farthest from its cell, below its picture, and the player there too.
func _papo_at_the_far_end(raft: Raft) -> CompanionBody:
	var bed: Rect2 = RaftBed.deck(session.terrain, SitePlacer.cell_at(raft.position))
	var far: float = bed.end.x - 8.0 if bed.get_center().x > raft.position.x else bed.position.x + 8.0
	var papo := CompanionBody.make(PAPO, "Papo", Vector2(far, bed.end.y + 24.0), GameState.content)
	session.add_child(papo)
	body.global_position = papo.global_position
	return papo


func test_solo_papo_stays_at_a_mend_while_the_player_holds_something_else() -> void:
	_ashore()
	var raft := _raft()
	var job := _at_work(MEND)
	var papo := _papo_at_the_far_end(raft)
	var help := HelpingHand.new()
	for i: int in 10:
		body.crafter.advance(STEP_S)
		help.step(HelpingHand.ASK_EVERY_S, papo)
	assert_ne(help.at, HelpingHand.NOWHERE, "at it")
	var fire := Interactable.new()
	fire.hold_time_s = 2.0
	session.add_child(fire)
	fire.global_position = body.global_position
	for i: int in 30:
		var before: float = job.progress()
		body.interaction_hold.update(true, STEP_S, body, fire)
		body.crafter.advance(STEP_S)
		help.step(HelpingHand.ASK_EVERY_S, papo)
		assert_gt(job.progress(), before, "the mend goes on by itself")
		assert_ne(help.at, HelpingHand.NOWHERE, "and so does he, step %d" % i)
	assert_false(BodyTask.of(body).is_on(job), "their hands are on the other thing")
	body.interaction_hold.cancel(body)
	body.crafter.cancel()
	for i: int in 10:
		help.step(HelpingHand.ASK_EVERY_S, papo)
	assert_eq(help.at, HelpingHand.NOWHERE, "it stops with the mend")


func test_solo_papo_steps_up_to_the_raft_and_not_along_it_to_a_far_frame() -> void:
	_ashore()
	var raft := _raft()
	var reach: float = 20.0
	for id: StringName in [&"raft_cajon", LAMP, MEND]:
		var job := _at_work(id)
		var papo := _papo_at_the_far_end(raft)
		var help := HelpingHand.new()
		for i: int in 10:
			body.crafter.advance(STEP_S)
			help.step(HelpingHand.ASK_EVERY_S, papo)
		assert_ne(help.at, HelpingHand.NOWHERE, String(id))
		var from: Vector2 = papo.global_position
		var gap: float = job.interactable.distance_from(from)
		var way: Vector2 = help.way_to(from, 0.0)
		assert_gt(gap, 0.0, String(id))
		assert_almost_eq(job.interactable.distance_from(from + way), 0.0, 1.0, "%s: up to its side" % id)
		assert_lt(absf(way.x), absf(way.y), "%s: and not along it" % id)
		assert_lte(way.length(), gap + reach, String(id))
		body.crafter.cancel()
		raft.end_job()
		papo.free()


func test_solo_the_half_built_raft_lands_without_the_knocks_of_a_finished_one() -> void:
	var rig := PeopleRig.new(self, "test_quien_cae_suelta_solo")
	rig.before()
	var shell := rig.shell()
	session = shell.session
	var cues := shell.hud.get_node(^"CreatureSounds") as CreatureSounds
	cues.set_process(false)
	session.body(HOST).global_position = (session.get_node(^"RaftSite") as BuildSite).global_position
	await wait_process_frames(2)
	for half: bool in [true, false]:
		cues.played.clear()
		var puff := BuildPuff.new()
		puff.half = half
		session.add_child(puff)
		puff.global_position = session.body(HOST).global_position
		await wait_process_frames(1)
		assert_eq(cues.played.has(&"build_done"), not half, "half %s" % half)
	# The raft's own: half its work done before the player's eyes.
	var site := session.get_node(^"RaftSite") as BuildSite
	site.put_in(site.recipe.inputs)
	await wait_process_frames(2)
	cues.played.clear()
	site.work(0.6)
	await wait_process_frames(3)
	var half_puffs: Array[Node] = session.get_children().filter(func(child: Node) -> bool: return child is BuildPuff and (child as BuildPuff).half)
	assert_gt(half_puffs.size(), 0, "it lands in its dust")
	assert_does_not_have(cues.played, &"build_done")
	rig.after()
