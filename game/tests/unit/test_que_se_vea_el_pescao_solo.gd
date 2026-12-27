extends GutTest
## que-se-vea-el-pescao (art-pass "What is put in goes out of the hands", "What is won flies to the hands", "A raft
## ashore is underfoot"; crafting-inventory "Setting a stack down"; inventory-hud "The prompt never covers a player")
## with exactly 1 player, offline (no hosting, no port, no second peer): what cooks on a fire is on the side of the
## flame, for who stands on it as for who stands by it; what they take off comes from where it hung; what they set
## down on the way goes down by their feet and never over their face; the box on the raft and who stands before it are
## each on their own row, and what goes in is seen going in; and no prompt lies on what cooks. Looks and flights are
## stepped by hand, in frames as long as a slow machine's too.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const HOST: int = CoopSession.HOST_ID
const STEP_S: float = 1.0 / 30.0
const FRAMES_S: Array[float] = [1.0 / 60.0, STEP_S, 0.2]
const WAYS: Array[Vector2i] = [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP]
const WALK_PX_S: float = 64.0
const FISH: StringName = &"fish_raw"
const COCO: StringName = &"coco"
## A figure's head, from its feet.
const HEAD: Rect2 = Rect2(-6.0, -28.0, 12.0, 15.0)
## An icon over the head: from its middle down to where it still shows whole over the hair.
const ICON_LOW_PX: float = 4.0
const OPEN_SAND: Vector2i = Vector2i(50, 18)

var settings_path: String = UserTmp.path("test_que_se_vea_el_pescao_solo.cfg")
var session: CoopSession = null
var body: PlayerBody = null
var look: PlayerLook = null


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	Letra.size = Letra.Size.NORMAL
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _take_hold() -> void:
	body = session.body(HOST)
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	look = body.get_node(^"Look") as PlayerLook
	look.set_process(false)


# `ground` everywhere, with a strip of dry sand along the way `along` a tile and a half from where they are.
func _on(ground: DataEnums.Terrain, along: Vector2i = Vector2i.DOWN) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	var grid := GridTerrain.new()
	grid.default_terrain = ground
	for i: int in range(0, 25):
		grid.cells[Vector2i(i, 10) if along.y == 0 else Vector2i(10, i)] = DataEnums.Terrain.BEACH
	session.terrain = grid
	add_child_autofree(session)
	session.start()
	_take_hold()
	body.position = IslandLayout.cell_center(Vector2i(12, 12))


func _fire() -> Fire:
	_on(DataEnums.Terrain.BEACH)
	var fire := FIRE_SCENE.instantiate() as Fire
	session.add_child(fire)
	fire.set_physics_process(false)
	fire.roast.set_physics_process(false)
	fire.pot.set_physics_process(false)
	fire.global_position = body.global_position
	fire.light()
	return fire


func _look_of(thing: Node) -> StructureLook:
	var drawn := thing.get_node(NodePath(String(StructureLook.NODE_NAME))) as StructureLook
	drawn.set_process(false)
	return drawn


func _hold(id: StringName, count: int = 1) -> void:
	body.inventory.add(id, count)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index


func _empty_hands() -> void:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].is_empty():
			body.held_slot = index
			return


func _fly() -> PutFly:
	var found: PutFly = null
	for node: Node in get_tree().get_nodes_in_group(PutFly.GROUP):
		if not node.is_queued_for_deletion():
			node.set_process(false)
			found = node as PutFly
	return found


func _takes() -> Array[TakeFly]:
	var found: Array[TakeFly] = []
	for child: Node in session.get_children():
		if child is TakeFly and not child.is_queued_for_deletion():
			child.set_process(false)
			found.append(child as TakeFly)
	return found


# Where `thing` comes in the drawing: its level, and in that the row it is sorted on, its own or that of what it is a
# part of (cada-cual-en-su-fila: a fire says its row itself, StructureLook.row). The greater is drawn over the other.
func _order(thing: Node2D) -> Vector2:
	var level: int = thing.z_index
	var row: Node2D = thing
	var is_sorted: bool = false
	var over: Node = thing.get_parent()
	while over is Node2D:
		level += (over as Node2D).z_index
		is_sorted = is_sorted or (over as Node2D).y_sort_enabled
		if not is_sorted:
			row = over as Node2D
		over = over.get_parent()
	var drawn := row.get_node_or_null(^"Look") as StructureLook
	return Vector2(level, drawn.row() if drawn != null else row.global_position.y)


# --- 1: on the fire ------------------------------------------------------------------------------------

func test_solo_what_cooks_is_on_the_flames_side_of_whoever_stands_on_the_fire() -> void:
	var fire := _fire()
	var drawn := _look_of(fire)
	fire.roast.item_id = FISH
	fire.roast.count = 1
	for at: Vector2 in [Vector2(0.0, 2.0), Vector2(3.0, 5.0), Vector2(0.0, 20.0), Vector2(0.0, -12.0), Vector2(0.0, 2.0)]:
		body.global_position = fire.global_position + at
		drawn.step(STEP_S)
		var is_on_it: bool = at.y > 0.0 and at.y < 10.0
		assert_eq(drawn.row() > body.global_position.y, is_on_it or at.y < 0.0, "%s: on it or not" % at)
		for over: Node2D in [fire.roast, fire.pot]:
			assert_eq(_order(over) > _order(body), _order(drawn) > _order(body), "%s: %s is where the flame is" % [at, over.name])
			assert_eq(_order(over) > _order(body), is_on_it or at.y < 0.0, "%s: %s before them" % [at, over.name])


func test_solo_what_goes_on_a_fire_is_seen_when_they_walk_onto_it_or_off_it_meanwhile() -> void:
	for frame_s: float in FRAMES_S:
		for off: bool in [false, true]:
			for on_pot: bool in [false, true]:
				var fire := _fire()
				var drawn := _look_of(fire)
				var on_it := fire.global_position + Vector2(0.0, 3.0)
				var below := fire.global_position + Vector2(0.0, 22.0)
				fire.pot.mounted = on_pot
				body.global_position = on_it if off else below
				look.facing.turn(Vector2.UP)
				drawn.step(frame_s)
				_hold(FISH)
				assert_true(fire.pot.add_from(body) if on_pot else fire.roast.put_from(body))
				var fly: PutFly = _fly()
				fly.step(frame_s)
				body.global_position = below if off else on_it
				drawn.step(frame_s)
				fly.step(0.0)
				if fly.progress() < 1.0:
					assert_eq(_order(fly) > _order(body), not off, "%.3f s a frame, %s" % [frame_s, "off it" if off else "onto it"])
					assert_gt(_order(fly), _order(fire.pot if on_pot else fire.roast), "and never behind what it goes on")
				session.free()


# --- 5: off the fire -----------------------------------------------------------------------------------

func test_solo_what_they_take_off_the_sticks_comes_from_the_bar() -> void:
	var fire := _fire()
	body.global_position = fire.global_position + Vector2(0.0, 18.0)
	fire.roast.item_id = FISH
	fire.roast.count = 2
	_empty_hands()
	fire.roast.interactable.use(body)
	assert_eq(body.inventory.count_id(FISH), 2)
	var takes: Array[TakeFly] = _takes()
	assert_eq(takes.size(), 1)
	assert_eq(takes[0].from, fire.roast.global_position + Vector2(0.0, Asador.ART_RISE_PX), "from the middle of the bar, not from the logs")
	assert_eq(takes[0].global_position, takes[0].from, "seen there first")
	# The next frame, however long, it has not been down at the logs.
	for frame_s: float in FRAMES_S:
		takes[0].step(frame_s)
		if not takes[0].is_queued_for_deletion():
			assert_lt(takes[0].global_position.y, fire.roast.global_position.y - 4.0)


func test_solo_what_they_take_out_of_the_pot_and_the_pot_come_from_where_they_were() -> void:
	var fire := _fire()
	body.global_position = fire.global_position + Vector2(0.0, 18.0)
	fire.pot.mounted = true
	_hold(FISH)
	assert_true(fire.pot.add_from(body))
	_fly().free()
	_empty_hands()
	assert_eq(fire.pot.point_prompt(body), Caldero.PROMPT_TAKE)
	fire.pot.interactable.use(body)
	assert_false(fire.pot.mounted)
	var from: Dictionary[Vector2, bool] = {}
	for take: TakeFly in _takes():
		from[take.from - fire.pot.global_position] = true
	assert_eq(from, {Caldero.MOUTH_PX: true, Caldero.MIDDLE_PX: true} as Dictionary[Vector2, bool], "the fish from its mouth, the pot from where it sat")


# --- 2: set down on the way ----------------------------------------------------------------------------

func _walk(way: Vector2, seconds: float) -> void:
	body.position += way * WALK_PX_S * seconds
	look.step(seconds)


# They walk `way`, let go of a fish and walk on: how often its picture lay on their head, drawn over them.
func _over_the_face(way: Vector2i, frame_s: float) -> int:
	LightKeeper.of(session).set_facing(body, Vector2(way))
	look.facing.turn(Vector2(way))
	for i: int in ceili(0.4 / frame_s):
		_walk(Vector2(way), frame_s)
	body.inventory.add(FISH, 1)
	var laid: WorldItem = session.set_down_for(HOST, 0)
	assert_not_null(laid, str(way))
	if laid == null:
		return 0
	laid.set_process(false)
	var sprite := laid.look.get_node(^"Icon") as Sprite2D
	var drawn := Rect2(sprite.texture.get_image().get_used_rect())
	drawn.position += sprite.position + sprite.get_rect().position
	var rests: Vector2 = laid.position
	var named: String = "%s, %.3f s a frame" % [way, frame_s]
	assert_lt((laid.position + laid.fly_offset()).distance_to(PutFly.low_hand_of(body, laid.giver_way)), 1.5, "%s: it leaves the low hand" % named)
	var over: int = 0
	for i: int in ceili(1.2 / frame_s):
		_walk(Vector2(way), frame_s)
		laid.step(frame_s)
		if laid.giver != null and laid.fly_left_s > 0.0:
			assert_almost_eq(laid.low_hand.x, PutFly.low_hand_of(body, laid.giver_way).x, 1.0, "%s: the hand goes on with them" % named)
		var head := Rect2(body.position + HEAD.position + Vector2(0.0, look.hands_drop()), HEAD.size)
		var icon := Rect2(laid.position + laid.look.position + drawn.position, drawn.size)
		if _order(laid.look) > _order(body) and head.intersects(icon):
			over += 1
	assert_eq(laid.position, rests, "%s: it lies where the host put it" % named)
	assert_eq(laid.look.position, Vector2.ZERO, named)
	assert_eq(laid.look.z_index, 0, named)
	assert_null(laid.giver, named)
	laid.free()
	return over


func test_solo_what_they_set_down_on_the_way_goes_with_the_hand_and_never_over_the_face() -> void:
	for ground: DataEnums.Terrain in [DataEnums.Terrain.BEACH, DataEnums.Terrain.SHALLOWS]:
		for way: Vector2i in WAYS:
			for frame_s: float in FRAMES_S:
				_on(ground, way)
				if ground == DataEnums.Terrain.SHALLOWS:
					body.movement_state = MovementStep.Move.SWIM
					for i: int in 30:
						look.step(STEP_S)
					assert_true(look.water.passage.wading(), "on their feet in the water")
					assert_gt(look.hands_drop(), 4.0)
				assert_eq(_over_the_face(way, frame_s), 0, "%s, %s, %.3f s a frame" % [DataEnums.Terrain.keys()[ground], way, frame_s])
				session.free()


func test_solo_a_thing_whose_giver_is_gone_half_way_goes_down_all_the_same() -> void:
	_on(DataEnums.Terrain.SHALLOWS)
	body.movement_state = MovementStep.Move.SWIM
	look.facing.turn(Vector2.DOWN)
	for i: int in 12:
		_walk(Vector2.DOWN, STEP_S)
	body.inventory.add(FISH, 1)
	var laid: WorldItem = session.set_down_for(HOST, 0)
	laid.set_process(false)
	for i: int in 4:
		_walk(Vector2.DOWN, STEP_S)
		laid.step(STEP_S)
	assert_not_null(laid.giver)
	body.free()
	for i: int in 30:
		laid.step(STEP_S)
	assert_null(laid.giver)
	assert_eq(laid.look.z_index, 0)
	assert_eq(laid.look.position, Vector2.ZERO)


# --- 3: the raft's box ---------------------------------------------------------------------------------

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
	var raft := session.get_node(^"Raft") as Raft
	raft.refit([&"raft_cajon", &"raft_fogon"] as Array[StringName])
	return raft


func test_solo_who_stands_below_the_box_is_before_it_and_the_deck_lies_under_all() -> void:
	var raft := _raft()
	var deck := _look_of(raft)
	deck.step(STEP_S)
	for part: Node2D in [raft.locker, raft.stove]:
		for below: float in [3.0, 9.0, 16.0]:
			body.global_position = part.global_position + Vector2(0.0, below)
			assert_gt(_order(body), _order(part), "%s, %.0f px below" % [part.name, below])
			assert_gt(_order(body), _order(deck), "the deck is underfoot")
			body.global_position = part.global_position - Vector2(0.0, below)
			assert_lt(_order(body), _order(part), "%s, %.0f px above" % [part.name, below])
			assert_gt(_order(body), _order(deck))
		assert_gt(_order(part), _order(deck), "it stands on the deck")
	assert_gt(_order(raft._fittings_look), _order(deck), "and what is built on the deck is drawn on it")


func test_solo_the_box_opens_round_whoever_is_behind_it() -> void:
	var raft := _raft()
	var drawn := _look_of(raft.locker)
	drawn.step(STEP_S)
	drawn.step(STEP_S)
	assert_not_null(drawn.sprite.material, "as the other tall things do")
	var through: Array[Node] = drawn.sprite.get_children().filter(func(child: Node) -> bool: return child is SeeThrough)
	assert_eq(through.size(), 1, "once")
	# cada-cual-en-su-fila: and it does open: round who is behind it, and round nobody before it.
	var opens := through[0] as SeeThrough
	body.global_position = raft.locker.global_position + Vector2(0.0, -8.0)
	assert_eq(opens.points_behind(), PackedVector3Array([Vector3(body.global_position.x, body.global_position.y, GrowthView.PLAYER_RADIUS)]), "round who is behind it")
	body.global_position = raft.locker.global_position + Vector2(0.0, 8.0)
	assert_eq(opens.points_behind(), PackedVector3Array(), "whole for who stands before it")


func test_solo_what_goes_into_the_box_from_below_is_seen_going_in() -> void:
	var raft := _raft()
	var locker: RaftLocker = raft.locker
	for frame_s: float in FRAMES_S:
		for aside: float in [0.0, 4.0]:
			body.global_position = locker.global_position + Vector2(aside, 7.0)
			look.facing.turn(Vector2.UP)
			body.inventory.add(COCO, 1)
			assert_eq(locker.put_from(body, 0), 1)
			var fly: PutFly = _fly()
			var seen_s: float = 0.0
			var last := Vector2.INF
			while fly.progress() < 1.0:
				fly.step(frame_s)
				last = fly._at
				# Over the box; and over them, or clear of their head.
				assert_gt(_order(fly), _order(locker), "in front of what it goes into")
				if _order(fly) > _order(body) or fly._at.y + ICON_LOW_PX <= body.global_position.y + HEAD.position.y:
					seen_s += frame_s
			assert_gte(seen_s, 0.08, "%.3f s a frame, %.0f px aside: seen on its way" % [frame_s, aside])
			assert_eq(last, (locker.global_position + RaftLocker.MOUTH_PX).round(), "and in at the mouth")
			assert_lte(fly.flight_s(), PutFly.LONG_S)
			fly.free()


func test_solo_nothing_goes_over_the_head_that_is_seen_without_it() -> void:
	var fire := _fire()
	# Beside it, before it, and on it.
	for row: Array in [[Vector2(-14.0, 0.0), Vector2.RIGHT], [Vector2(0.0, -12.0), Vector2.DOWN], [Vector2(0.0, 3.0), Vector2.UP]]:
		body.global_position = fire.global_position + (row[0] as Vector2)
		look.facing.turn(row[1])
		_look_of(fire).step(STEP_S)
		PutFly.tell(fire.roast, body, FISH, 0)
		var fly: PutFly = _fly()
		fly.step(STEP_S)
		assert_gt(_order(fly), _order(body), str(row))
		assert_lte(fly.height_px(), PutFly.HOP_MAX_PX, str(row))
		fly.free()


# --- 4: the prompt -------------------------------------------------------------------------------------

func _in_hud(shell: GameShell, of: Node2D, rect: Rect2) -> Rect2:
	var canvas: Transform2D = shell.world_view.get_global_transform() * of.get_global_transform_with_canvas()
	return Rect2(canvas * rect.position, canvas * rect.end - canvas * rect.position)


# A run as the player sees it, large letters or not, with no window of the HUD in the way but `page`.
func _shell(page: Array[Rect2], large: bool = false) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	_take_hold()
	Letra.size = Letra.Size.LARGE if large else Letra.Size.NORMAL
	shell.hud.prompt.set_physics_process(false)
	# The page the run opens with is still up there.
	shell.hud.prompt.avoid = func() -> Array[Rect2]: return page
	return shell


# A lit fire on the open sand, `off` from the middle of it.
func _open_fire(off: Vector2 = Vector2.ZERO) -> Fire:
	var fire := session.spawn_structure(GameState.content.get_entry(&"recipes", &"fire") as RecipeData, IslandLayout.cell_center(OPEN_SAND) + off) as Fire
	fire.set_physics_process(false)
	fire.roast.set_physics_process(false)
	fire.pot.set_physics_process(false)
	fire.light()
	return fire


func _read_from(prompt: InteractPrompt, at: Vector2) -> void:
	body.global_position = at
	body.camera.reset_smoothing()
	body.camera.force_update_scroll()
	prompt.tick(0.1)


func test_solo_the_prompt_is_clear_of_what_cooks() -> void:
	# Without a page first, and then with one that ends right over the fire.
	var page: Array[Rect2] = []
	var shell := _shell(page)
	var prompt: InteractPrompt = shell.hud.prompt
	var fire := _open_fire()
	var read: int = 0
	for on_pot: bool in [false, true]:
		fire.roast.count = 0
		fire.pot.mounted = on_pot
		_hold(FISH, 4)
		var over: Node2D = fire.pot if on_pot else fire.roast
		var stood: Dictionary[Vector2, float] = {}
		for cooks: bool in [false, true]:
			if cooks:
				assert_true(fire.pot.add_from(body) if on_pot else fire.roast.put_from(body), over.name)
			for at: Vector2 in [Vector2(0.0, 8.0), Vector2(0.0, 14.0), Vector2(3.0, 18.0), Vector2(-4.0, 22.0), Vector2(0.0, 2.0), Vector2(14.0, 4.0), Vector2(0.0, -12.0)]:
				_read_from(prompt, fire.global_position + at)
				if not prompt.visible or prompt.target.get_parent() != over:
					continue
				read += 1
				var named: String = "%s, %s, from %s: %s" % [over.name, "cooking" if cooks else "offered", at, prompt.prompt_rect()]
				var picture: Rect2 = _in_hud(shell, over, over.call(&"picture_rect"))
				assert_false(prompt.prompt_rect().intersects(picture), "%s clear of what cooks at %s" % [named, picture])
				assert_false(prompt.prompt_rect().intersects(prompt.body_rect(body)), "%s and of the body" % named)
				assert_eq(prompt.prompt_rect().end.y, stood.get(at, prompt.prompt_rect().end.y), "%s where it stood before" % named)
				stood[at] = prompt.prompt_rect().end.y
				page.append(Rect2(0.0, 0.0, 640.0, picture.position.y - 6.0))
				prompt.tick(0.1)
				page.clear()
				assert_false(prompt.prompt_rect().intersects(picture), "%s, no room over it: clear of what cooks at %s" % [prompt.prompt_rect(), picture])
				assert_false(prompt.prompt_rect().intersects(prompt.body_rect(body)), "%s and of the body" % prompt.prompt_rect())
				prompt.tick(0.1)
				if cooks and prompt.mark_position() != InteractPrompt.NO_MARK:
					assert_false(picture.has_point(prompt.mark_position()), "%s and no mark on it" % named)
	assert_gt(read, 16, "it was offered from every side")


func test_solo_the_words_that_gave_way_to_what_cooks_still_mark_what_they_name() -> void:
	for large: bool in [false, true]:
		for on_pot: bool in [false, true]:
			var shell := _shell([] as Array[Rect2], large)
			var prompt: InteractPrompt = shell.hud.prompt
			var fire := _open_fire()
			var over: Node2D = fire.pot if on_pot else fire.roast
			fire.pot.mounted = on_pot
			fire.roast.item_id = FISH
			fire.roast.count = 0 if on_pot else 2
			var gave_way: int = 0
			for lies: Vector2 in [Vector2(0.0, 6.0), Vector2(0.0, 12.0), Vector2(8.0, 12.0), Vector2(0.0, 14.0), Vector2(-24.0, 12.0), Vector2(-48.0, 12.0), Vector2(-80.0, 12.0)]:
				var wood: WorldItem = session.spawn_pickup(&"driftwood", 1, fire.global_position + lies)
				# They walk up to it from below, a pixel at a time.
				var marked: PackedInt32Array = []
				for below: int in range(23, 2, -1):
					_read_from(prompt, wood.global_position + Vector2(0.0, below))
					if not prompt.visible or prompt.target.get_parent() != wood:
						continue
					var spot: Vector2 = _in_hud(shell, wood, Rect2(Vector2.ZERO, Vector2.ONE)).position.round()
					var named: String = "%s, large letters %s, wood at %s, feet %d px below it: %s" % [over.name, large, lies, below, prompt.prompt_rect()]
					assert_false(prompt.prompt_rect().intersects(_in_hud(shell, over, over.call(&"picture_rect"))), "%s clear of what cooks" % named)
					if prompt.prompt_rect().end.y >= spot.y - InteractPrompt.RISE_PX:
						continue
					gave_way += 1
					var tip := spot - Vector2(0.0, InteractPrompt.MARK_RISE_PX)
					var on_them: bool = prompt.body_rect(body).grow(-1.0).has_point(tip)
					assert_eq(prompt.mark_position(), InteractPrompt.NO_MARK if on_them else tip, "%s marks it at %s" % [named, tip])
					var shows: int = 0 if on_them else 1
					if marked.is_empty() or marked[-1] != shows:
						marked.append(shows)
				assert_lte(marked.size(), 2, "%s, wood at %s: the mark goes once at most, under their head: %s" % [over.name, lies, marked])
				wood.free()
			assert_gt(gave_way, 8, "%s: the words were off the wood" % over.name)
			shell.free()


func test_solo_with_another_fire_near_the_words_go_over_all_that_cooks() -> void:
	for large: bool in [false, true]:
		var page: Array[Rect2] = []
		var shell := _shell(page, large)
		var prompt: InteractPrompt = shell.hud.prompt
		var fire := _open_fire()
		fire.roast.item_id = FISH
		fire.roast.count = 1
		for off: Vector2 in [Vector2(32.0, -16.0), Vector2(-32.0, -16.0), Vector2(16.0, -32.0), Vector2(32.0, 0.0)]:
			var other := _open_fire(off)
			other.pot.mounted = true
			for id: StringName in [&"", FISH, &"driftwood"]:
				body.inventory.slots[0].clear()
				if not id.is_empty():
					_hold(id, 2)
				var last: float = 0.0
				for below: int in range(20, 6, -1):
					_read_from(prompt, fire.global_position + Vector2(0.0, below))
					assert_true(prompt.visible and fire.is_ancestor_of(prompt.target), "it is of the near fire")
					var named: String = "another at %s, large letters %s, %s in hand, feet %d px below: %s" % [off, large, id, below, prompt.prompt_rect()]
					var fish: Rect2 = _in_hud(shell, fire.roast, fire.roast.picture_rect())
					var pot: Rect2 = _in_hud(shell, other.pot, other.pot.picture_rect())
					assert_false(prompt.prompt_rect().intersects(fish) or prompt.prompt_rect().intersects(pot), "%s clear of the fish and the pot" % named)
					assert_lt(prompt.prompt_rect().end.y, prompt.body_rect(body).position.y, "%s over the head" % named)
					var over_fire: float = _in_hud(shell, fire, Rect2()).position.y - prompt.prompt_rect().end.y
					if last > 0.0:
						assert_almost_eq(over_fire, last, InteractPrompt.PLAYER_GAP_PX, "%s and in one place while they walk up" % named)
					last = over_fire
					# With no room up there for all of it, under them.
					page.append(Rect2(0.0, 0.0, 640.0, minf(fish.position.y, pot.position.y) - 6.0))
					prompt.tick(0.1)
					page.clear()
					assert_gt(prompt.prompt_rect().position.y, prompt.body_rect(body).end.y, "%s no room up there: under the feet" % prompt.prompt_rect())
					prompt.tick(0.1)
			other.free()
		shell.free()
