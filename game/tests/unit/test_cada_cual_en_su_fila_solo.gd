extends GutTest
## cada-cual-en-su-fila (inventory-hud "A fire underfoot is seen"; art-pass "A raft ashore is underfoot" and "What is won
## flies to the hands") with exactly 1 player, offline (no hosting, no port, no second peer): a fire they stand on, with
## the sticks and the pot over it, is before them and behind whatever stands in front of them both; every fitting of the
## raft on the sand is before who stands behind it and behind who stands in front; and what they take again while it still
## flies to its place is one thing at every moment. Looks and flights are stepped by hand, in frames as long as a slow
## machine's too.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const RACK_SCENE: PackedScene = preload("res://scenes/structures/tendedero.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const HOST: int = CoopSession.HOST_ID
const STEP_S: float = 1.0 / 30.0
const FRAMES_S: Array[float] = [1.0 / 60.0, STEP_S, 0.2]
const TILE: float = 16.0
const FISH: StringName = &"fish_raw"
const LAMP: StringName = &"raft_farol"
## What stands up on the raft; the rest of it lies on the deck, or stands behind it, under everybody.
const STANDING: Array[StringName] = [&"raft_cajon", &"raft_fogon", LAMP]

var session: CoopSession = null
var body: PlayerBody = null
var look: PlayerLook = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _take_hold() -> void:
	body = session.body(HOST)
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	look = body.get_node(^"Look") as PlayerLook
	look.set_process(false)


func _on_the_sand() -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	var grid := GridTerrain.new()
	grid.default_terrain = DataEnums.Terrain.BEACH
	session.terrain = grid
	add_child_autofree(session)
	session.start()
	_take_hold()
	body.position = IslandLayout.cell_center(Vector2i(12, 12))


# A lit fire at `at`, stepped by hand, with a fish on its sticks if `cooks`.
func _fire(at: Vector2, cooks: bool = true) -> Fire:
	var fire := FIRE_SCENE.instantiate() as Fire
	session.entities.add_child(fire)
	fire.set_physics_process(false)
	fire.roast.set_physics_process(false)
	fire.pot.set_physics_process(false)
	_look_of(fire).set_process(false)
	fire.global_position = at
	fire.light()
	if cooks:
		fire.roast.item_id = FISH
		fire.roast.count = 1
	return fire


func _look_of(thing: Node) -> StructureLook:
	return thing.get_node(NodePath(String(StructureLook.NODE_NAME))) as StructureLook


# The flame, what roasts over it and the pot on it.
func _drawn(fire: Fire) -> Array[Node2D]:
	return [_look_of(fire), fire.roast, fire.pot] as Array[Node2D]


func _hold(id: StringName) -> void:
	body.inventory.add(id, 1)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index


func _empty_hands() -> void:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].is_empty():
			body.held_slot = index
			return


# --- 1: the fire ---------------------------------------------------------------------------------------

func test_solo_round_a_fire_it_is_before_them_or_behind_them_all_of_it_and_turns_once() -> void:
	_on_the_sand()
	var fire := _fire(body.global_position)
	for frame_s: float in FRAMES_S:
		for x: float in [-9.0, 0.0, 9.0, 14.0]:
			var turns: int = 0
			var was: bool = true
			for y: int in range(-20, 26):
				if y == 0:
					continue
				body.global_position = fire.global_position + Vector2(x, y)
				_look_of(fire).step(frame_s)
				var at: String = "%s px, %d px below, %.3f s a frame" % [x, y, frame_s]
				var before: bool = DrawOrder.drawn_after(_look_of(fire), body)
				for part: Node2D in _drawn(fire):
					assert_eq(DrawOrder.drawn_after(part, body), before, "%s: %s with the flame" % [at, part.name])
				assert_eq(before, y < 0 or (y < 10 and x < 10.0), at)
				turns += 1 if before != was else 0
				was = before
			assert_eq(turns, 1, "%s px: once from behind it to before it" % x)


func test_solo_what_stands_in_front_of_them_and_of_their_fire_stays_in_front() -> void:
	_on_the_sand()
	var at: Vector2 = body.global_position
	var fire := _fire(at)
	var below := _fire(at + Vector2(3.0, TILE))
	for y: float in [1.0, 2.5, 4.0, 5.49, 9.0]:
		body.global_position = at + Vector2(1.0, y)
		_look_of(fire).step(STEP_S)
		_look_of(below).step(STEP_S)
		for part: Node2D in _drawn(fire):
			assert_true(DrawOrder.drawn_after(part, body), "%.2f px: its %s before them" % [y, part.name])
			assert_true(DrawOrder.drawn_after(_look_of(below), part), "%.2f px: the fire a tile below before its %s" % [y, part.name])
		assert_true(DrawOrder.drawn_after(_look_of(below), body))


func test_solo_only_its_order_changes_and_nothing_of_a_fire_moves() -> void:
	_on_the_sand()
	var fire := _fire(body.global_position)
	_look_of(fire).step(STEP_S)
	var stood: Array[Vector2] = [fire.global_position]
	for part: Node2D in _drawn(fire) + ([fire.roast.interactable, fire.pot.interactable] as Array[Node2D]):
		stood.append(part.global_position)
	body.global_position = fire.global_position + Vector2(0.0, 6.0)
	_look_of(fire).step(STEP_S)
	assert_eq(_look_of(fire).row(), fire.global_position.y + 7.0, "one row past their feet")
	var stands: Array[Vector2] = [fire.global_position]
	for part: Node2D in _drawn(fire) + ([fire.roast.interactable, fire.pot.interactable] as Array[Node2D]):
		stands.append(part.global_position)
		assert_eq(part.z_index, 0, "%s: at everybody's own level" % part.name)
	assert_eq(stands, stood)


func test_solo_a_fire_they_stood_on_is_on_its_own_row_when_they_are_gone_or_it_comes_back() -> void:
	_on_the_sand()
	var fire := _fire(body.global_position)
	var drawn := _look_of(fire)
	body.global_position = fire.global_position + Vector2(0.0, 6.0)
	drawn.step(0.2)
	assert_gt(drawn.row(), body.global_position.y)
	# Out of the tree and back, as when an island is laid again: its pictures hang from it again.
	session.entities.remove_child(fire)
	session.entities.add_child(fire)
	assert_eq(drawn.row(), fire.global_position.y)
	drawn.step(0.2)
	assert_gt(drawn.row(), body.global_position.y, "and they still stand on it")
	body.free()
	drawn.step(0.2)
	assert_eq(drawn.row(), fire.global_position.y, "nobody does")
	fire.free()


# --- 2: the raft on the sand ---------------------------------------------------------------------------

func _raft() -> Raft:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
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
	island.beach_raft(70.0)
	_take_hold()
	return session.get_node(^"Raft") as Raft


# Every fitting there is.
func _fittings() -> Array[RecipeData]:
	var all: Array[RecipeData] = []
	for id: StringName in GameState.content.list_ids(&"recipes"):
		var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
		if recipe != null and recipe.output_kind == RecipeData.OutputKind.VESSEL_UPGRADE:
			all.append(recipe)
	return all


# Whoever stands behind `part`, whose foot is drawn at `foot` (global pixels), is behind it, and whoever stands before it before it.
func _on_its_row(part: Node2D, foot: Vector2, named: String) -> void:
	for off: float in [2.0, 4.0, 8.0, 13.0, 16.0]:
		body.global_position = foot + Vector2(0.0, -off)
		assert_true(DrawOrder.drawn_after(part, body), "%s: before who stands %.0f px behind it" % [named, off])
		body.global_position = foot + Vector2(0.0, off)
		assert_true(DrawOrder.drawn_after(body, part), "%s: behind who stands %.0f px in front of it" % [named, off])


func test_solo_every_fitting_of_the_raft_is_on_its_own_row_or_under_everybody() -> void:
	var raft := _raft()
	var fittings: Array[RecipeData] = _fittings()
	var ids: Array[StringName] = []
	for recipe: RecipeData in fittings:
		ids.append(recipe.id)
	for id: StringName in STANDING:
		assert_has(ids, id)
	# Each as it is built: its frame stands where it will.
	for recipe: RecipeData in fittings:
		raft._open_job(recipe.id)
		_look_of(raft.job).step(STEP_S)
		_on_its_row(raft.job, raft.global_position + raft.job_offset(recipe), "%s under way" % recipe.id)
		raft._close_job()
		await wait_process_frames(1)
	raft.refit(ids)
	raft.tied = true
	session.climate.phase = DataEnums.DayPhase.NIGHT
	LightKeeper.of(session).step(STEP_S)
	await wait_process_frames(2)
	var lamp := raft.get_node_or_null(^"LaidLight") as LaidLight
	assert_not_null(lamp, "its lamp burns at night")
	if lamp == null:
		return
	# Where its picture stands (StructureLook), and on it the lamp's foot, a pixel under the flame.
	var cell: Vector2i = SitePlacer.cell_at(raft.position)
	var side: int = StructureArt.land_side(session.terrain, cell)
	var leans: Vector2 = StructureArtData.standard().look_offset(StructureArt.KIND_RAFT, side) + Vector2(0.0, StructureArt.land_drop(session.terrain, cell, side))
	var foot: Vector2 = raft.global_position + leans + LightTuning.standard().raft_kind.flame_at + Vector2(0.0, 1.0)
	_on_its_row(lamp, foot, "the lamp")
	_on_its_row(raft.locker, raft.locker.global_position, "the box")
	_on_its_row(raft.stove, raft.stove.global_position, "the stove")
	# All the rest of her lies under everybody, wherever they stand.
	var under: Dictionary[StringName, bool] = {}
	var standing: Array[Node] = [lamp, raft.locker, raft.stove]
	for node: Node in raft.find_children("*", "CanvasItem", true, false):
		var part := node as CanvasItem
		if not part.is_visible_in_tree() or part is Interactable or standing.any(func(up: Node) -> bool: return up == part or up.is_ancestor_of(part)):
			continue
		under[part.name] = true
		assert_lt(DrawOrder.absolute_z(part), DrawOrder.absolute_z(body), "%s lies under everybody" % raft.get_path_to(part))
	assert_has(under, RaftFittingsLook.NODE_NAME)
	assert_has(under, StructureLook.NODE_NAME)
	assert_gt(raft._fittings_look.sprite_count(), 5, "with all that is drawn on her deck")


func test_solo_the_lamp_burns_on_the_pixels_it_burned_on() -> void:
	_on_the_sand()
	var spot := LightSpot.new()
	spot.source = LightSpot.Source.RAFT
	spot.use_kind(LightTuning.standard().raft_kind)
	session.add_child(spot)
	var raft := Node2D.new()
	raft.position = IslandLayout.cell_center(Vector2i(12, 12))
	session.add_child(raft)
	var lamp := LaidLight.of(spot)
	raft.add_child(lamp)
	var side: int = StructureArt.land_side(session.terrain, Vector2i(12, 12))
	var leans: Vector2 = StructureArtData.standard().look_offset(StructureArt.KIND_RAFT, side) + Vector2(0.0, StructureArt.land_drop(session.terrain, Vector2i(12, 12), side))
	assert_eq(lamp.position - LaidLight.FOOT, leans + spot.kind.flame_at, "its flame, from its foot")
	raft.free()
	spot.free()


# --- 9: taken again on the way -------------------------------------------------------------------------

func _puts() -> Array[PutFly]:
	var found: Array[PutFly] = []
	for node: Node in get_tree().get_nodes_in_group(PutFly.GROUP):
		if not node.is_queued_for_deletion():
			node.set_process(false)
			found.append(node as PutFly)
	return found


func _takes() -> Array[TakeFly]:
	var found: Array[TakeFly] = []
	for child: Node in session.get_children():
		if child is TakeFly and not child.is_queued_for_deletion():
			child.set_process(false)
			found.append(child as TakeFly)
	return found


# How many of it are seen: in the air, and where it lies.
func _seen(thing: Node2D) -> int:
	thing.call(&"_physics_process", 0.0)
	var lies: int = (1 if (thing as Caldero)._seen_on else 0) if thing is Caldero else int(thing.get(&"_seen"))
	return lies + _takes().size() + _puts().filter(func(fly: PutFly) -> bool: return fly.visible).size()


# The sticks, the rack or the pot, and what is put there.
func _places() -> Array[Array]:
	var fire := _fire(body.global_position + Vector2(14.0, 0.0), false)
	var rack := RACK_SCENE.instantiate() as Tendedero
	session.entities.add_child(rack)
	rack.set_physics_process(false)
	rack.set_process(false)
	rack.global_position = body.global_position + Vector2(-14.0, 0.0)
	return [[fire.roast, FISH], [rack, FISH], [fire.pot, fire.pot.table.pot_item_id]]


func test_solo_what_they_take_again_while_it_still_flies_is_one_thing_at_every_moment() -> void:
	for frame_s: float in FRAMES_S:
		for frames: int in 4:
			_on_the_sand()
			for place: Array in _places():
				var thing: Node2D = place[0]
				var id: StringName = place[1]
				var named: String = "%s, %d frames of %.3f s on its way" % [thing.name, frames, frame_s]
				_hold(id)
				(thing.get(&"interactable") as Interactable).use(body)
				assert_eq(body.inventory.count_id(id), 0, "%s: it is out of the bag" % named)
				var fly: PutFly = _puts()[0]
				for i: int in frames:
					if fly.progress() < 1.0:
						fly.step(frame_s)
				if fly.progress() >= 1.0:
					fly.free()
				else:
					assert_eq(_seen(thing), 1 if frames > 0 else 0, "%s: it is seen on its way" % named)
				var was: Vector2 = fly._at if is_instance_valid(fly) and frames > 0 else Vector2.INF
				_empty_hands()
				(thing.get(&"interactable") as Interactable).use(body)
				assert_eq(body.inventory.count_id(id), 1, "%s: and in the bag again" % named)
				assert_eq(_seen(thing), 1, "%s: one goes back" % named)
				var take: TakeFly = _takes()[0]
				if was.is_finite():
					assert_eq(take.from, was, "%s: from where it was in the air" % named)
				# To the end of both ways.
				for i: int in ceili(0.6 / frame_s):
					for one: PutFly in _puts():
						one.step(frame_s)
					for one: TakeFly in _takes():
						one.step(frame_s)
					assert_eq(_seen(thing), _takes().size(), "%s: nothing goes on to its place, and nothing leaves it" % named)
				assert_eq(_seen(thing), 0, named)
				assert_eq(_puts().size(), 0, named)
				body.inventory.from_net([])
				# All on one tick here, and a kind flies to them once a tick (CoopSession.took_now).
				session._took.clear()
			session.free()


func test_solo_what_has_not_left_their_hands_yet_stays_in_them_with_no_bend() -> void:
	_on_the_sand()
	var fire := _fire(body.global_position + Vector2(14.0, 0.0), false)
	fire.roast.item_id = FISH
	fire.roast.count = 1
	# The second of two kinds, which waits for the first.
	PutFly.tell_all(fire.roast, body, {FISH: 0} as Dictionary[StringName, int], {FISH: 1} as Dictionary[StringName, int])
	var fly: PutFly = _puts()[0]
	fly.wait_s = PutFly.NEXT_S
	fly.step(STEP_S)
	assert_false(fly.flying())
	_empty_hands()
	fire.roast.interactable.use(body)
	assert_eq(_takes().size(), 1)
	assert_lt(_takes()[0].from.distance_to(body.global_position + PutFly.HANDS[Vector2i.DOWN]), 12.0, "from their hands")
	for i: int in 30:
		if is_instance_valid(fly) and not fly.is_queued_for_deletion():
			fly.step(STEP_S)
			assert_false(fly.visible)
	assert_true(fly.is_queued_for_deletion(), "and its way there is over")


func test_solo_what_hangs_when_they_take_it_comes_from_the_bar_as_before() -> void:
	_on_the_sand()
	var fire := _fire(body.global_position + Vector2(14.0, 0.0))
	_empty_hands()
	fire.roast.interactable.use(body)
	assert_eq(_takes().size(), 1)
	assert_eq(_takes()[0].from, fire.roast.global_position + Vector2(0.0, Asador.ART_RISE_PX))


func test_solo_another_fire_s_fish_goes_on_its_way() -> void:
	_on_the_sand()
	var fire := _fire(body.global_position + Vector2(14.0, 0.0), false)
	var other := _fire(body.global_position + Vector2(-14.0, 0.0))
	_hold(FISH)
	assert_true(fire.roast.put_from(body))
	var fly: PutFly = _puts()[0]
	fly.step(STEP_S)
	_empty_hands()
	other.roast.interactable.use(body)
	assert_eq(_takes().size(), 1)
	assert_true(fly.visible and not fly.is_taken, "that one was not taken")
	fly.step(PutFly.LONG_S)
	fire.roast._physics_process(0.0)
	assert_eq(fire.roast._seen, 1, "and hangs")
