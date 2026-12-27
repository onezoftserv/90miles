extends GutTest
## de-la-mano-al-sitio (art-pass "What is put in goes out of the hands", "Raft site and raft", "Body gestures";
## crafting-inventory "A finished build puffs and lands", "Setting a stack down"; escape-routes "Raft jobs are
## shared") with exactly 1 player, offline (no hosting, no port, no second peer): what they put into a site, onto a
## fire or into the raft's locker leaves their hands and is seen there only once it has come; they look at the raft
## they work on; what the work makes lands where it was worked; what they let go of goes down on the side they face;
## and they work with their hands exactly as long as the work goes on. Looks and flights are stepped by hand.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const HOST: int = CoopSession.HOST_ID
const STEP_S: float = 1.0 / 30.0
const BOARD: StringName = &"driftwood"
const ROPE: StringName = &"rope"
const TUBE: StringName = &"inner_tube"
const FISH: StringName = &"fish_raw"

var island: SandbarIsland = null
var session: CoopSession = null
var body: PlayerBody = null
var look: PlayerLook = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	HurtCues.reduce_flashes = false


func after_each() -> void:
	HurtCues.reduce_flashes = false
	WeatherManager.stop()
	NetManager.leave()


# The first island, or the coast cay with a raft beached at `integrity`; nobody moves by themselves.
func _ashore(integrity: float = 0.0) -> void:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	if integrity > 0.0:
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
	if integrity > 0.0:
		island.beach_raft(integrity)
	_take_hold()


func _take_hold() -> void:
	body = session.body(HOST)
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	look = body.get_node(^"Look") as PlayerLook
	look.set_process(false)


func _site() -> BuildSite:
	return session.get_node(^"RaftSite") as BuildSite


func _look_of(thing: Node) -> StructureLook:
	var drawn := thing.get_node(NodePath(String(StructureLook.NODE_NAME))) as StructureLook
	drawn.set_process(false)
	return drawn


func _raft() -> Raft:
	return session.get_node(^"Raft") as Raft


func _recipe(id: StringName) -> RecipeData:
	return GameState.content.get_entry(&"recipes", id) as RecipeData


# The flights under way, each stepped by the test from here on.
func _flies() -> Array[PutFly]:
	var found: Array[PutFly] = []
	for node: Node in get_tree().get_nodes_in_group(PutFly.GROUP):
		node.set_process(false)
		found.append(node as PutFly)
	return found


func _of(flies: Array[PutFly], id: StringName) -> PutFly:
	for fly: PutFly in flies:
		if is_instance_valid(fly) and fly.item_id == id:
			return fly
	return null


func _step(flies: Array[PutFly], seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		for fly: PutFly in flies:
			if is_instance_valid(fly) and not fly.is_queued_for_deletion():
				fly.step(STEP_S)


func _count(parent: Node, kind: Variant) -> int:
	return parent.get_children().filter(func(child: Node) -> bool: return is_instance_of(child, kind) and not child.is_queued_for_deletion()).size()


func _puffs(parent: Node) -> Array[BuildPuff]:
	var found: Array[BuildPuff] = []
	for child: Node in parent.get_children():
		if child is BuildPuff and not child.is_queued_for_deletion():
			child.set_process(false)
			found.append(child as BuildPuff)
	return found


func _lying(tubes: int, boards: int, ropes: int) -> Dictionary[StringName, int]:
	return {TUBE: tubes, BOARD: boards, ROPE: ropes}


# In the morning, out of the noon's heat.
func _by_day() -> void:
	island.climate.phase = DataEnums.DayPhase.DAY
	island.climate.time_of_day_s = 0.0
	island.climate.midday = false


func _stand(at: Vector2) -> void:
	body.global_position = at
	look.facing.halt()


# --- into a site -----------------------------------------------------------------------------------

func test_solo_each_kind_goes_from_the_hands_to_its_place_in_the_site_and_is_seen_there_then() -> void:
	_ashore()
	var site := _site()
	var drawn := _look_of(site)
	drawn.step()
	_stand(site.global_position + Vector2(40.0, 34.0))
	for row: Array in [[BOARD, 2], [ROPE, 1], [TUBE, 1]]:
		body.inventory.add(row[0], row[1])
	assert_eq(site.deposit(body), 4, "it is in at once: the rules wait for no picture")
	assert_eq(site.deposited[BOARD], 2)
	var flies: Array[PutFly] = _flies()
	assert_eq(flies.size(), 3, "one picture a kind")
	drawn.step()
	assert_eq(drawn.pieces.lying, _lying(0, 0, 0), "but nothing is seen in it while it is on its way")
	var waits: Array = flies.map(func(fly: PutFly) -> float: return fly.wait_s)
	waits.sort()
	assert_almost_eq(waits[1] - waits[0], PutFly.NEXT_S, 0.001, "one after the other")
	assert_almost_eq(waits[2] - waits[1], PutFly.NEXT_S, 0.001)
	# The first leaves the hands: the body bends to the raft, which lies above it.
	_step(flies, STEP_S)
	assert_eq(flies.filter(func(fly: PutFly) -> bool: return fly.flying()).size(), 1)
	look.step(STEP_S)
	assert_eq(look.gesture.now, BodyGesture.TAKE, "with the bend of taking")
	assert_eq(look.facing_way(), Vector2.UP, "turned to where it goes")
	for fly: PutFly in flies:
		if fly.flying():
			assert_lt(fly.from.distance_to(body.global_position), 16.0, "out of the hands")
	var first: PutFly = flies.filter(func(fly: PutFly) -> bool: return fly.flying())[0]
	var first_id: StringName = first.item_id
	var where: Vector2 = first.place
	assert_eq(where, drawn.piece_spot(first_id, 0, site.deposited[first_id]), "to its own place in the site")
	_step([first], PutFly.LONG_S)
	drawn.step()
	assert_eq(drawn.pieces.lying[first_id], site.deposited[first_id], "there it lies")
	for id: StringName in [TUBE, BOARD, ROPE]:
		if id != first_id:
			assert_eq(drawn.pieces.lying[id], 0, "%s has not come yet" % id)
	assert_eq(_count(session, PropPop), 1, "with a small puff")
	_step(flies, PutFly.LONG_S + PutFly.NEXT_S * 3.0)
	drawn.step()
	assert_eq(drawn.pieces.lying, _lying(1, 2, 1), "all of it, and only what was brought")
	assert_eq(_flies().size(), 0)


func test_solo_what_lay_there_stays_while_more_of_it_is_on_its_way() -> void:
	_ashore()
	var site := _site()
	var drawn := _look_of(site)
	site.put_in({BOARD: 2})
	drawn.step()
	assert_eq(drawn.pieces.lying, _lying(0, 2, 0), "what nobody's hands brought lies there at once")
	body.inventory.add(BOARD, 1)
	site.deposit(body)
	drawn.step()
	assert_eq(drawn.pieces.lying, _lying(0, 2, 0))
	var flies: Array[PutFly] = _flies()
	_step(flies, 1.0)
	drawn.step()
	assert_eq(drawn.pieces.lying, _lying(0, 3, 0))
	# Taken back while it flies: no more than there is.
	body.inventory.add(ROPE, 1)
	site.deposit(body)
	site.take_back_deposits()
	drawn.step()
	assert_eq(drawn.pieces.lying, _lying(0, 0, 0))
	# Its site gone, it goes too, and nothing breaks.
	flies = _flies()
	site.free()
	_step(flies, STEP_S)
	assert_true(flies[0].is_queued_for_deletion())


func test_solo_a_heavy_find_goes_in_from_where_it_lay() -> void:
	_ashore()
	var site := _site()
	_look_of(site).step()
	_stand(site.global_position + Vector2(20.0, 30.0))
	var lay: Vector2 = body.global_position + Vector2(-14.0, 6.0)
	assert_true(site.take_unit(TUBE, body, lay))
	var flies: Array[PutFly] = _flies()
	assert_eq(flies.size(), 1)
	_step(flies, STEP_S)
	assert_eq(flies[0].from, lay, "it was never in the hands")


func test_solo_what_goes_into_a_camp_build_lands_by_its_stakes() -> void:
	_ashore()
	_stand(session.to_global(session.spawn_points[0]))
	var site := body.crafter.place_site(_recipe(&"fire"), body.position + Vector2(16.0, 0.0), session.entities)
	body.inventory.add(BOARD, 1)
	site.deposit(body)
	var flies: Array[PutFly] = _flies()
	assert_eq(flies.size(), 1)
	assert_eq(flies[0].place, site.global_position + BuildSite.STAKES_PX)


# --- turned to what they work on --------------------------------------------------------------------

func test_solo_whoever_works_on_the_raft_looks_at_it_from_every_side() -> void:
	_ashore()
	var site := _site()
	site.finish_whole()
	site.built = false
	site.deposited = {TUBE: 2, BOARD: 6, ROPE: 3}
	var cell := SitePlacer.cell_at(site.position)
	var bed: Array[Vector2i] = RaftBed.under(session.terrain, cell)
	var whole := Rect2(IslandLayout.cell_center(bed[0]), Vector2.ZERO)
	for one: Vector2i in bed:
		whole = whole.expand(IslandLayout.cell_center(one))
	whole = whole.grow(8.0)
	var middle: Vector2 = whole.get_center()
	for row: Array in [
		[Vector2(whole.position.x + 12.0, whole.end.y + 10.0), Vector2.UP], [Vector2(whole.end.x - 12.0, whole.end.y + 10.0), Vector2.UP],
		[Vector2(whole.position.x + 12.0, whole.position.y - 6.0), Vector2.DOWN], [Vector2(whole.end.x - 12.0, whole.position.y - 6.0), Vector2.DOWN],
		[Vector2(whole.position.x - 10.0, middle.y), Vector2.RIGHT], [Vector2(whole.end.x + 10.0, middle.y), Vector2.LEFT],
	]:
		_stand(session.to_global(row[0]))
		body.work_shown.take([BodyTask.SITE, site.global_position, 0.0, 1.0])
		var task: BodyTask = BodyTask.of(body)
		assert_not_null(task)
		assert_eq(Vector2(Facing.way_of(task.at - body.global_position)), row[1], "from %s of the raft at %s" % [row[0], whole])
		assert_true(whole.grow(1.0).has_point(session.to_local(task.at)), "a point of the raft")


func test_solo_a_small_thing_is_looked_at_where_it_stands() -> void:
	_ashore()
	var at: Vector2 = body.global_position + Vector2(16.0, 0.0)
	body.work_shown.take([BodyTask.SITE, at, 0.0, 1.0])
	assert_eq(BodyTask.of(body).at, at)


# What they look at is not where the site stands, so whoever asks what they work on must not ask it there.
func test_solo_the_meters_say_that_the_raft_s_work_costs_them_from_every_side_of_it() -> void:
	_ashore()
	_by_day()
	var site := _site()
	site.put_in({TUBE: 2, BOARD: 6, ROPE: 3})
	var bed: Rect2 = RaftBed.deck(session.terrain, SitePlacer.cell_at(site.position))
	for at: Vector2 in [Vector2(bed.position.x + 8.0, bed.end.y + 8.0), Vector2(bed.get_center().x, bed.end.y + 8.0), Vector2(bed.end.x + 8.0, bed.get_center().y)]:
		_stand(session.to_global(at))
		assert_true(body.crafter.start_work(site), str(at))
		var why := MeterWhy.of(body.meters, body)
		assert_true(why.job_thirst_per_s > 0.0 and why.tiring_work, "at %s of %s" % [at, bed])
		body.crafter.cancel()
		why = MeterWhy.of(body.meters, body)
		assert_false(why.job_thirst_per_s > 0.0 or why.tiring_work, "with their hands off it")


func test_solo_the_word_beside_the_meters_is_the_work_while_the_raft_is_built() -> void:
	_ashore()
	_by_day()
	var site := _site()
	site.put_in({TUBE: 2, BOARD: 6, ROPE: 3})
	var bed: Rect2 = RaftBed.deck(session.terrain, SitePlacer.cell_at(site.position))
	_stand(session.to_global(Vector2(bed.get_center().x, bed.end.y + 8.0)))
	var hud := HUD_SCENE.instantiate() as MetersHud
	add_child_autofree(hud)
	hud.set_process(false)
	hud.bind(body.meters)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	assert_true(body.crafter.start_work(site))
	var said: Dictionary[StringName, bool] = {}
	for i: int in 100:
		# The body's own step works the site too.
		body._tick_meters(0.1)
		hud.step(0.1)
		said[hud.why_key(DataEnums.Meter.THIRST)] = true
		said[hud.why_key(DataEnums.Meter.ENERGY)] = true
	assert_gt(site.progress(), 0.0)
	assert_eq(hud.why_key(DataEnums.Meter.THIRST), MeterWhy.WORK)
	assert_eq(hud.why_key(DataEnums.Meter.ENERGY), MeterWhy.WORK)
	assert_false(said.has(MeterWhy.SALT), "and it is never the sea's")


func test_solo_papo_who_helps_looks_at_the_raft_too() -> void:
	var rig := PeopleRig.new(self, "test_de_la_mano_al_sitio_solo")
	rig.before()
	var shell := rig.shell()
	session = shell.session
	body = session.body(HOST)
	body.auto_advance = false
	body.set_physics_process(false)
	var site := _site()
	var keeper := CompanionKeeper.of(session)
	keeper.join_later(&"papo", site.global_position)
	await wait_physics_frames(3)
	keeper.set_physics_process(false)
	var papo := keeper.body_of(&"papo")
	assert_not_null(papo)
	if papo == null:
		rig.after()
		return
	papo.look.set_process(false)
	site.put_in({TUBE: 2, BOARD: 6, ROPE: 3})
	var bed: Rect2 = RaftBed.deck(session.terrain, SitePlacer.cell_at(site.position))
	var seen: int = 0
	var at_the_end: int = 0
	# quien-cae-suelta: and at the raft's far end, five tiles from the cell it is built from.
	var far: float = bed.end.x - site.position.x if bed.get_center().x > site.position.x else bed.position.x - site.position.x
	for off: Vector2 in [Vector2(40.0, 28.0), Vector2(24.0, 28.0), Vector2(-24.0, 28.0), Vector2(-40.0, 28.0), Vector2(0.0, -28.0), Vector2(-24.0, -28.0), Vector2(24.0, -28.0), Vector2(far, 28.0), Vector2(far, -28.0)]:
		var at: Vector2 = session.to_global(Vector2(site.position.x, bed.get_center().y) + off)
		if not GroundLook.is_dry(papo, at):
			continue
		seen += 1
		papo.global_position = at
		body.global_position = at
		assert_true(body.crafter.start_work(site), "%s: the player works it from there" % off)
		for i: int in 40:
			site.work(0.0001)
			papo.look.step(STEP_S)
		assert_true(String(papo.look.life.animation).begins_with("work"), "%s: his hands on it" % off)
		var drawn: Vector2 = at + papo.look.apart
		assert_eq(PersonLife.way(papo.look.life.facing.dir), Vector2(Facing.way_of(site.aim_from(drawn) - drawn)), "%s: turned to the raft" % off)
		if absf(off.x) > HelpingHand.NEAR_TILES * 16.0:
			at_the_end += 1
	assert_gte(seen, 3, "dry places about the raft within his reach")
	assert_gt(at_the_end, 0, "one of them at its far end")
	# The player at the other end, farther off than his skill reaches: it makes nothing faster, and he is not at it.
	var here: Vector2 = body.global_position
	body.global_position = papo.global_position - Vector2(signf(far) * 100.0, 0.0)
	assert_eq(CompanionSkill.work_factor_at(body, site.recipe), 1.0)
	for i: int in 40:
		site.work(0.0001)
		papo.look.step(STEP_S)
	assert_false(String(papo.look.life.animation).begins_with("work"), "too far from who works")
	body.global_position = here
	for i: int in 40:
		site.work(0.0001)
		papo.look.step(STEP_S)
	assert_true(String(papo.look.life.animation).begins_with("work"), "and at it again")
	# Done, it is gone from under his hands: he does not turn to its bare corner for that.
	var last: Facing.Dir = papo.look.life.facing.dir
	site.finish_whole()
	papo.look.step(STEP_S)
	await wait_process_frames(1)
	papo.look.step(STEP_S)
	assert_eq(papo.look.life.facing.dir, last)
	rig.after()


# --- half a raft, and the shadow ---------------------------------------------------------------------

func test_solo_the_half_built_raft_lands_with_a_puff_and_its_shadow_under_it() -> void:
	_ashore()
	var site := _site()
	var drawn := _look_of(site)
	site.put_in({TUBE: 2, BOARD: 6, ROPE: 3})
	drawn.step()
	assert_false(drawn.shadow.visible, "a heap has none")
	var before: Vector2 = drawn.shadow.position
	assert_eq(_puffs(session).size(), 0)
	site.work(0.55)
	drawn.step()
	assert_eq(drawn.sprite.animation, StructureArt.SITE_HALF_BUILT)
	var puffs: Array[BuildPuff] = _puffs(session)
	assert_eq(puffs.size(), 1, "it lands as a finished one does")
	assert_ne(drawn.scale, Vector2.ONE)
	assert_true(drawn.shadow.visible)
	assert_eq(drawn.shadow.position, before, "a wobble that began on the heap puts the shadow back where it goes")
	var picture: Vector2 = drawn.sprite.sprite_frames.get_frame_texture(drawn.sprite.animation, 0).get_size()
	assert_almost_eq(puffs[0].position.x, site.position.x + drawn.sprite.offset.x + picture.x / 2.0, 1.0, "under the picture's middle")
	for i: int in 30:
		puffs[0].step(STEP_S)
	assert_eq(drawn.scale, Vector2.ONE)
	assert_eq(drawn.position, Vector2.ZERO)
	drawn.step()
	site.work(0.1)
	drawn.step()
	assert_eq(_puffs(session).size(), 0, "once")


func test_solo_a_raft_already_half_built_when_it_is_first_seen_has_no_puff() -> void:
	_ashore()
	var site := _site()
	site.put_in({TUBE: 2, BOARD: 6, ROPE: 3})
	site.work(0.55)
	_look_of(site).step()
	assert_eq(_puffs(session).size(), 0)


# --- a job on the raft --------------------------------------------------------------------------------

# Every job the beached raft offers, opened and done: the frame, the puff and the thing.
func test_solo_a_job_s_frame_puff_and_thing_are_in_one_spot() -> void:
	_ashore(70.0)
	var raft := _raft()
	_stand(raft.work_point.global_position)
	var seen: int = 0
	for id: StringName in GameState.content.list_ids(&"recipes"):
		var recipe := _recipe(id)
		if not Raft.is_job_recipe(recipe):
			continue
		if not raft.open_job_for(body, recipe):
			continue
		seen += 1
		var frame: Vector2 = raft.job.position
		var feet: Array[Vector2] = raft._fittings_look.feet_of(id)
		assert_true(raft.job.interactable.distance_from(raft.work_point.global_position) < 1.0, "%s is worked from the work point as well" % id)
		raft.end_job()
		for puff: BuildPuff in _puffs(session):
			puff.free()
		raft.job_worked(recipe)
		var puffs: Array[BuildPuff] = _puffs(session)
		if not feet.is_empty():
			assert_true(feet.has(frame), "%s: its frame stands where the thing will" % id)
			assert_eq(puffs.size(), feet.size(), "%s: a puff at each place it shows" % id)
		else:
			assert_eq(puffs.size(), 1, String(id))
		assert_true(puffs.any(func(puff: BuildPuff) -> bool: return puff.position == raft.position + frame), "%s: its puff where its frame stood" % id)
	assert_gte(seen, 8, "the locker, the stove, the awning, the fenders, a mend…")


func test_solo_the_locker_and_the_stove_land_where_their_frames_stood() -> void:
	_ashore(70.0)
	var raft := _raft()
	_stand(raft.work_point.global_position)
	for id: StringName in [&"raft_cajon", &"raft_fogon"]:
		for input: StringName in _recipe(id).inputs:
			body.inventory.add(input, _recipe(id).inputs[input])
		assert_true(session.craft_for(HOST, id, session.get_path_to(raft)), String(id))
		var frame: Vector2 = raft.job.position
		raft.job.deposit(body)
		assert_true(body.crafter.start_work(raft.job), String(id))
		body.crafter.advance(60.0)
		assert_null(raft.job, "%s is done" % id)
		var made: Node2D = raft.locker if id == &"raft_cajon" else raft.stove
		assert_not_null(made, String(id))
		if made == null:
			return
		assert_eq(made.position, frame, "%s stands where its frame stood" % id)
		var puffs: Array[BuildPuff] = _puffs(session).filter(func(puff: BuildPuff) -> bool: return puff.position == raft.position + frame)
		assert_eq(puffs.size(), 1, "with its puff there")
		assert_eq(puffs[0].look, made.get_node(^"Look"), "and it lands in it")
		_step(_flies(), 2.0)


func test_solo_a_job_beside_the_locker_keeps_the_press_of_who_stands_at_the_work_point() -> void:
	_ashore(70.0)
	var raft := _raft()
	raft.refit([&"raft_cajon"] as Array[StringName])
	_stand(raft.work_point.global_position)
	assert_true(raft.open_job_for(body, _recipe(&"raft_fogon")))
	var all: Array[Interactable] = [raft.interactable, raft.work_point, raft.job.interactable, raft.locker.interactable]
	assert_eq(InteractionPicker.pick(body.global_position, all, body), raft.job.interactable)


# The frame of a deck fitting stands three tiles from the work point; the knock is still theirs who work it.
func test_solo_each_knock_on_a_raft_job_is_the_beat_of_whoever_works_it() -> void:
	_ashore(70.0)
	var raft := _raft()
	_stand(raft.work_point.global_position)
	var fx := WorkFx.new()
	add_child_autofree(fx)
	fx.set_process(false)
	fx.bind(session, HOST)
	var seen: int = 0
	for id: StringName in GameState.content.list_ids(&"recipes"):
		var recipe := _recipe(id)
		if not Raft.is_job_recipe(recipe) or not raft.open_job_for(body, recipe):
			continue
		seen += 1
		raft.job.put_in(recipe.inputs)
		for tag: int in recipe.input_tags:
			raft.job.tags_deposited[tag] = recipe.input_tags[tag]
		assert_true(body.crafter.start_work(raft.job), String(id))
		assert_eq(fx.workers_of(raft.job), [body] as Array[PlayerBody], "%s: it bends them" % id)
		body.crafter.cancel()
		_stand(raft.job.global_position)
		assert_eq(fx.workers_of(raft.job), [] as Array[PlayerBody], "%s: and nobody who only stands by the frame" % id)
		_stand(raft.work_point.global_position)
		raft.end_job()
	assert_gte(seen, 8)


# --- hands at work while the work goes on --------------------------------------------------------------

func test_solo_the_hands_follow_the_job_not_the_button() -> void:
	_ashore(70.0)
	var raft := _raft()
	_stand(raft.work_point.global_position + Vector2(0.0, 4.0))
	assert_true(session.craft_for(HOST, &"raft_toldo", session.get_path_to(raft)))
	var job: RaftJob = raft.job
	assert_true(body.crafter.start_work(job), "a press starts them on it")
	body.crafter.advance(0.1)
	look.step(STEP_S)
	assert_ne(look.gesture.now, BodyGesture.WORK, "with nothing in it there is nothing to strike")
	assert_eq(WorkShown.craft_to_net(body.crafter), [], "nor do the others see it")
	for input: StringName in job.recipe.inputs:
		body.inventory.add(input, job.recipe.inputs[input])
	job.deposit(body)
	body.crafter.start_work(job)
	_step(_flies(), 2.0)
	# Nobody holds the button.
	body.intent = MoveIntent.create()
	for i: int in 20:
		body.crafter.advance(0.1)
		look.step(0.1)
	assert_true(is_instance_valid(raft.job) and raft.job.progress() > 0.0, "it goes on")
	assert_eq(look.gesture.now, BodyGesture.WORK, "and so do the hands")
	assert_eq(WorkShown.craft_to_net(body.crafter)[0], BodyTask.SITE)
	body.crafter.advance(120.0)
	look.step(STEP_S)
	assert_null(raft.job, "it is done")
	assert_ne(look.gesture.now, BodyGesture.WORK, "and they rest")


# --- food and wood ------------------------------------------------------------------------------------

func _fire() -> Fire:
	session = CrossingRig.make_session(self, 1)
	_take_hold()
	var fire := FIRE_SCENE.instantiate() as Fire
	session.add_child(fire)
	fire.set_physics_process(false)
	fire.global_position = body.global_position + Vector2(14.0, 0.0)
	fire.roast.set_physics_process(false)
	fire.light()
	return fire


func _hold(id: StringName, count: int) -> void:
	body.inventory.add(id, count)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index


func test_solo_a_fish_goes_from_the_hands_to_the_sticks_and_hangs_there_then() -> void:
	var fire := _fire()
	_hold(FISH, 1)
	assert_true(fire.roast.put_from(body))
	assert_eq(fire.roast.count, 1, "it roasts from now on")
	var flies: Array[PutFly] = _flies()
	assert_eq(flies.size(), 1)
	fire.roast._physics_process(0.0)
	assert_eq(fire.roast._seen, 0, "but is not seen on the sticks yet")
	_step(flies, STEP_S)
	look.step(STEP_S)
	assert_eq(look.gesture.now, BodyGesture.TAKE)
	assert_eq(look.facing_way(), Vector2.RIGHT, "bent to the fire beside them, however high the sticks are")
	assert_almost_eq(flies[0].place.y, fire.roast.global_position.y + Asador.ART_RISE_PX, 1.0)
	_step(flies, PutFly.LONG_S)
	fire.roast._physics_process(0.0)
	assert_eq(fire.roast._seen, 1, "there it hangs")


func test_solo_the_pot_the_rack_and_the_wood_get_theirs_from_the_hands() -> void:
	var fire := _fire()
	_hold(BOARD, 1)
	fire.low = true
	assert_true(fire.feed(body))
	assert_eq(_flies().size(), 1, "wood on the fire")
	_step(_flies(), 1.0)
	var pot: Caldero = fire.pot
	pot.set_physics_process(false)
	_hold(pot.table.pot_item_id, 1)
	assert_true(pot.mount(body))
	pot._physics_process(0.0)
	assert_false(pot._seen_on, "the pot is on its way to the fire")
	_step(_flies(), 1.0)
	pot._physics_process(0.0)
	assert_true(pot._seen_on)
	_hold(FISH, 1)
	assert_true(pot.add_from(body))
	assert_eq(_flies().size(), 1)
	pot._physics_process(0.0)
	assert_eq(pot._seen_in, 0, "and the fish on its way into it")
	_step(_flies(), 1.0)
	pot._physics_process(0.0)
	assert_eq(pot._seen_in, 1)


func test_solo_what_is_stowed_and_the_stove_s_wood_go_from_the_hands() -> void:
	_ashore(70.0)
	var raft := _raft()
	raft.refit([&"raft_cajon", &"raft_fogon"] as Array[StringName])
	_stand(raft.work_point.global_position)
	_hold(BOARD, 1)
	assert_eq(raft.locker.put_from(body, ToolVerbs.held_slot(body)), 1)
	var flies: Array[PutFly] = _flies()
	assert_eq(flies.size(), 1)
	assert_eq(flies[0].into, raft.locker)
	_step(flies, 1.0)
	body.inventory.add(BOARD, 1)
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := GameState.content.get_entry(&"items", id) as ItemData
		if item.tags.has(raft.stove.tuning.stove_tinder_tag):
			body.inventory.add(id, 1)
			break
	var drawn := _look_of(raft.stove)
	assert_true(raft.stove.light_by(body))
	flies = _flies()
	assert_eq(flies.size(), 1)
	drawn.step()
	assert_eq(drawn.sprite.animation, StructureArt.stove_frame(false), "it catches with the wood in it")
	_step(flies, 1.0)
	drawn.step()
	assert_eq(drawn.sprite.animation, StructureArt.stove_frame(true))


func test_solo_a_low_fire_leaps_when_the_wood_lands_in_it() -> void:
	for frame_s: float in [1.0 / 60.0, STEP_S, 0.2]:
		var fire := _fire()
		var drawn := _look_of(fire)
		fire.burn_left_s = fire.tuning.fire_low_s - 0.1
		fire.low = true
		fire.pot.mounted = true
		for i: int in 60:
			drawn.step(STEP_S)
		assert_eq(drawn.flames.life.stage, FireLife.Stage.LOW)
		_hold(BOARD, 1)
		assert_true(fire.feed(body))
		assert_false(fire.low, "the rules have it at once")
		var flies: Array[PutFly] = _flies()
		var frames: int = 0
		while flies[0].progress() < 1.0 and frames < 60:
			drawn.step(frame_s)
			fire.pot._physics_process(0.0)
			assert_eq(drawn.flames.life.stage, FireLife.Stage.LOW, "it burns low until then, %.3f s a frame" % frame_s)
			assert_eq(drawn.flames.picture(), &"flame_low")
			assert_true(fire.pot._boil._lit and fire.pot._boil._low, "round its pot as well")
			flies[0].step(frame_s)
			frames += 1
		assert_gte(frames, 2)
		drawn.step(frame_s)
		assert_eq(drawn.flames.life.stage, FireLife.Stage.FED, "and then it leaps")
		flies[0].free()
		session.free()


func test_solo_the_stove_s_flames_come_round_its_pot_with_the_wood() -> void:
	_ashore(70.0)
	var raft := _raft()
	raft.refit([&"raft_fogon"] as Array[StringName])
	_stand(raft.work_point.global_position)
	var stove: RaftStove = raft.stove
	stove.pot.mounted = true
	stove.pot.set_physics_process(false)
	body.inventory.add(BOARD, 1)
	for id: StringName in GameState.content.list_ids(&"items"):
		if (GameState.content.get_entry(&"items", id) as ItemData).tags.has(stove.tuning.stove_tinder_tag):
			body.inventory.add(id, 1)
			break
	assert_true(stove.light_by(body))
	stove.pot._physics_process(0.0)
	assert_true(stove.pot.fire_lit(), "it burns by the rules")
	assert_false(stove.pot._boil._lit, "but no flame shows before the wood is in")
	_step(_flies(), 1.0)
	stove.pot._physics_process(0.0)
	assert_true(stove.pot._boil._lit)


# Who cooks from below has the fire beyond them: the thing goes out from behind them, and over the fire.
func test_solo_from_below_a_fire_what_goes_on_it_is_never_behind_it() -> void:
	for below: float in [5.0, 8.0, 14.0, 20.0, 26.0]:
		for on_pot: bool in [false, true]:
			var fire := _fire()
			fire.global_position = body.global_position + Vector2(3.0, -below)
			fire.pot.mounted = on_pot
			var drawn := _look_of(fire)
			drawn.step(STEP_S)
			_hold(FISH, 1)
			assert_true(fire.pot.add_from(body) if on_pot else fire.roast.put_from(body))
			var fly: PutFly = _flies()[0]
			var hidden: int = 0
			while fly.progress() < 1.0:
				fly.step(STEP_S)
				hidden += int(fly.z_index < drawn.z_index or (fly.z_index == drawn.z_index and fly.global_position.y <= drawn.row()))
				# cada-cual-en-su-fila: on the fire its row is past theirs.
				if drawn.row() < body.global_position.y:
					assert_true(fly.z_index == 0 and fly.global_position.y < body.global_position.y, "%.0f px below: from behind their back" % below)
			assert_eq(hidden, 0, "%.0f px below, %s" % [below, "into the pot" if on_pot else "onto the sticks"])
			fly.free()
			session.free()


# A locker, a stove and a job stand beside the raft, each drawn in its own row (que-se-vea-el-pescao).
func test_solo_from_below_what_goes_into_a_part_of_the_raft_is_not_behind_it() -> void:
	_ashore(70.0)
	var raft := _raft()
	raft.refit([&"raft_cajon"] as Array[StringName])
	_stand(raft.work_point.global_position)
	assert_true(raft.open_job_for(body, _recipe(&"raft_toldo")))
	for into: Node2D in [raft.job, raft.locker]:
		into.position = Vector2(8.0, -30.0)
		_stand(raft.global_position + Vector2(8.0, 12.0))
		PutFly.tell(into, body, BOARD, 0)
		var fly: PutFly = _flies()[0]
		while fly.progress() < 1.0:
			fly.step(STEP_S)
			assert_eq(fly.z_index, 0)
			assert_gt(fly.global_position.y, into.global_position.y, "before %s" % into.name)
			assert_lt(fly.global_position.y, body.global_position.y, "and behind the giver")
		fly.free()


func test_solo_a_trap_shows_its_bait_once_it_lies_in_it() -> void:
	for was: Nasa.State in [Nasa.State.EMPTY, Nasa.State.ROBBED]:
		_on_open_ground()
		var trap := Nasa.new()
		trap.state = was
		session.entities.add_child(trap)
		trap.set_physics_process(false)
		trap.position = body.position + Vector2(14.0, 0.0)
		trap._physics_process(0.0)
		var before: StringName = trap.look()
		assert_eq(trap.seen(), before)
		_hold(FISH, 1)
		trap._on_interacted(body)
		assert_eq(trap.state, Nasa.State.BAITED, "it is baited from now on")
		var bait := session.pickups.get_child(0) as WorldItem
		bait.set_process(false)
		assert_gt(bait.fly_left_s, 0.0)
		while bait.fly_left_s > 0.0:
			trap._physics_process(0.0)
			assert_eq(trap.seen(), before, "but the bait is still coming down, and there is one of it")
			bait.step(STEP_S)
		trap._physics_process(0.0)
		assert_eq(trap.seen(), &"baited")
		session.free()


func test_solo_a_bait_taken_out_as_it_falls_leaves_the_trap_empty() -> void:
	_on_open_ground()
	var trap := Nasa.new()
	trap.state = Nasa.State.ROBBED
	session.entities.add_child(trap)
	trap.set_physics_process(false)
	trap.position = body.position + Vector2(14.0, 0.0)
	trap._physics_process(0.0)
	_hold(FISH, 1)
	trap._on_interacted(body)
	trap._physics_process(0.0)
	trap._on_interacted(body)
	assert_eq(trap.state, Nasa.State.EMPTY)
	trap._physics_process(0.0)
	assert_eq(trap.seen(), &"empty")


# --- let go of ----------------------------------------------------------------------------------------

func _on_open_ground() -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	add_child_autofree(session)
	session.start()
	_take_hold()
	body.position = IslandLayout.cell_center(Vector2i(3, 3))


func test_solo_a_thing_let_go_of_goes_down_from_the_low_hand_on_the_side_they_face() -> void:
	_on_open_ground()
	var light := LightKeeper.of(session)
	assert_not_null(light)
	for way: Vector2i in [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP]:
		light.set_facing(body, Vector2(way))
		look.facing.turn(Vector2(way))
		body.inventory.add(BOARD, 3)
		var laid: WorldItem = session.set_down_for(HOST, 0)
		assert_not_null(laid, str(way))
		if laid == null:
			return
		laid.set_process(false)
		var off: Vector2 = laid.position - body.position
		var hand: Vector2 = laid.low_hand - body.position
		assert_true(laid.low_hand.is_finite(), "%s: it leaves a hand" % way)
		if way == Vector2i.DOWN:
			assert_gt(off.y, 0.0, "before the feet")
			assert_between(hand.x, -3.0, 3.0)
		else:
			assert_gt(off.dot(Vector2(way)), 0.0, "%s: on the side they face, %s" % [way, off])
			assert_gt(hand.dot(Vector2(way)), 0.0, "%s: from the hand there, %s" % [way, hand])
		if way == Vector2i.UP:
			assert_ne(off.x, 0.0, "not all of it behind their back")
		assert_gt(hand.y, -14.0, "a low one: the body is bent")
		assert_eq(laid.fly_offset().round(), (laid.low_hand - laid.position).round(), "there it starts")
		assert_eq(laid.flight_s(), WorldItem.LAY_S)
		look.step(STEP_S)
		assert_eq(look.gesture.now, BodyGesture.TAKE, "%s: and they bend" % way)
		assert_eq(look.facing_way(), Vector2(way), "without turning")
		look._process(1.0)
		laid.free()


# Work turns the figure and not the host's idea of the way they face, which says where the thing lies.
func test_solo_what_is_set_down_after_work_leaves_the_hand_on_the_side_it_lies_on() -> void:
	const U := Vector2i.UP
	const D := Vector2i.DOWN
	const L := Vector2i.LEFT
	const R := Vector2i.RIGHT
	for crouched: bool in [false, true]:
		# Which way they last walked, which way their work has turned them, and which way they lay it.
		for row: Array in [[R, L, R], [L, R, L], [L, U, L], [R, U, R], [U, D, R], [L, D, D], [R, D, D], [D, U, R], [D, L, L], [D, R, R], [R, R, R], [U, U, U]]:
			_on_open_ground()
			body.movement_state = MovementStep.Move.CROUCH if crouched else MovementStep.Move.WALK
			LightKeeper.of(session).set_facing(body, Vector2(row[0]))
			look.facing.turn(Vector2(row[1]))
			body.inventory.add(BOARD, 3)
			var laid: WorldItem = session.set_down_for(HOST, 0)
			assert_not_null(laid)
			if laid == null:
				return
			var named: String = "walked %s, turned %s, lies %s, crouched %s" % [row[0], row[1], laid.position - body.position, crouched]
			assert_eq(laid.low_hand, body.position + PutFly.HANDS[row[2]] + Vector2(0.0, 3.0), named)
			look.step(STEP_S)
			assert_eq(look.facing_way(), Vector2(row[2]), "%s: and they turn to it" % named)
			session.free()


# A client has them some pixels from where the host does: that alone turns nobody.
func test_solo_a_hair_to_the_side_is_no_side() -> void:
	_on_open_ground()
	look.facing.turn(Vector2.RIGHT)
	assert_eq(PutFly.down_way(body, body.position + Vector2(-0.4, 2.0)), Vector2i.RIGHT)
	look.facing.turn(Vector2.DOWN)
	assert_eq(PutFly.down_way(body, body.position + Vector2(3.0, 11.0)), Vector2i.DOWN)


func test_solo_what_a_full_bag_cannot_hold_goes_down_from_the_hands_too() -> void:
	_on_open_ground()
	look.facing.turn(Vector2.RIGHT)
	body.inventory.overflowed.emit(BOARD, 2, -1, -1.0)
	var laid: WorldItem = null
	for node: Node in session.pickups.get_children():
		laid = node as WorldItem
	assert_not_null(laid)
	if laid == null:
		return
	assert_true(laid.low_hand.is_finite())
	assert_gt(laid.low_hand.x, body.position.x, "from the hand on the side they face")
	look.step(STEP_S)
	assert_eq(look.gesture.now, BodyGesture.TAKE)


func test_solo_what_nobody_let_go_of_lies_there_or_flies_as_it_did() -> void:
	_on_open_ground()
	var found: WorldItem = session.spawn_pickup(BOARD, 1, body.position + Vector2(20.0, 0.0))
	assert_false(found.low_hand.is_finite())
	assert_eq(found.fly_left_s, 0.0)
	var loot: WorldItem = session.spawn_pickup(BOARD, 1, body.position + Vector2(20.0, 0.0), 0.0, body.position)
	assert_false(loot.low_hand.is_finite())
	assert_eq(loot.flight_s(), WorldItem.FLY_S)
	look.step(STEP_S)
	assert_ne(look.gesture.now, BodyGesture.TAKE)
