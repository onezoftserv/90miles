extends GutTest
## cada-uno-en-su-sitio (art-pass "The grave's look", "The party keeps apart", "Whoever lies over water lies in it") with
## exactly 1 player, offline (no hosting, no port, no second peer), unless a test brings riders: bodies added to the same
## session. A companion's pit is never under the body, and goes to the side with the better ground; a body lies
## at its own place whoever comes near; whoever floats shows nothing of their legs, however shallow it is; on a row of
## boards whoever lies between two is over neither; and who died on a deck lies in the sea once there is no deck.
## The looks are stepped by hand, so the times are exact.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const STEP_S: float = 1.0 / 60.0
const CELL: int = 32
const DOWNED := Rect2i(0, 3 * CELL, CELL, CELL)
const T := DataEnums.Terrain
const PAPO: StringName = &"papo"
const MARISOL: StringName = &"marisol"
const TANIA: StringName = &"tania"

var session: CoopSession = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	SetPieceSites.hold_off()
	FixtureRoutes.put_in()


func after_each() -> void:
	SetPieceSites.hold_off()
	WeatherManager.stop()
	NetManager.leave()
	FixtureRoutes.take_out()


func _start(ground: GridTerrain) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	add_child_autofree(session)
	session.start()
	assert_false(NetManager.is_online(), "one player, offline")
	_hold(session.body(CoopSession.HOST_ID))


func _hold(body: PlayerBody) -> void:
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	body.get_node(^"Look").set_process(false)


static func _ground(kind: DataEnums.Terrain) -> GridTerrain:
	var ground := GridTerrain.new()
	for x: int in 40:
		for y: int in 20:
			ground.cells[Vector2i(x, y)] = kind
	return ground


func _companion(id: StringName, at: Vector2, left: bool = false) -> CompanionBody:
	var made := CompanionBody.make(id, String(id), at, GameState.content)
	session.add_child(made)
	made.set_process(false)
	made.look.set_process(false)
	made.facing_left = left
	return made


func _lets(who: CompanionBody, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		who.look.step(STEP_S)


# --- the grave --------------------------------------------------------------------------------------

func _pit(at: Vector2) -> Rect2:
	var pit: Rect2 = PropLook.rect_of(Sepultura.PIT_ART, Sepultura.PIT_LOOK, Sepultura.PIT_FOOT_PX)
	return Rect2(pit.position + at, pit.size)


func test_every_dead_companion_fits_the_room_they_are_given() -> void:
	var seen: int = 0
	for id: StringName in GameState.content.list_ids(&"npcs"):
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		if npc.companion == null:
			continue
		seen += 1
		var used: Rect2 = Rect2(NpcLookData.pose_frame_of(npc.id, Sepultura.FIGURE_LOOK).get_image().get_used_rect())
		var lies := Rect2(PlayerPose.sprite_offset(PlayerPose.Pose.DEAD) + used.position, used.size)
		var other := Rect2(-lies.end.x, lies.position.y, lies.size.x, lies.size.y)
		assert_true(Sepultura.BODY_BOX.encloses(lies) and Sepultura.BODY_BOX.encloses(other), "%s: %s in %s" % [npc.id, lies, Sepultura.BODY_BOX])
	assert_gt(seen, 8)


func test_the_pit_is_never_under_the_body_and_goes_where_the_ground_is_better() -> void:
	var sea_east := func(off: Vector2) -> bool: return off.x < 8.0
	var sea_west := func(off: Vector2) -> bool: return off.x > -8.0
	var sea := func(_off: Vector2) -> bool: return false
	# From the far side of the next cell to that of the one across.
	for x: int in range(-40, 41):
		for y: int in [-7, 0, 8]:
			var body := Vector2(x, y)
			var box := Rect2(Sepultura.BODY_BOX.position + body, Sepultura.BODY_BOX.size)
			for takes: Callable in [Callable(), sea_east, sea_west, sea]:
				var pit: Rect2 = _pit(Sepultura.pit_beside(body, takes))
				assert_false(pit.intersects(box), "a body %s off its grave, the pit at %s" % [body, pit])
				# Anywhere on the grave's tile there is a whole side of sand.
				if absi(x) <= 8 and takes.is_valid() and takes != sea:
					assert_true(bool(takes.call(pit.position + Vector2(0.5, 0.0))) and bool(takes.call(pit.end - Vector2(0.5, 0.0))), "a body %s off its grave, the pit in the sea at %s" % [body, pit])
	assert_eq(Sepultura.pit_beside(Vector2.ZERO, sea_west).x, Sepultura.PIT_BY_BODY_PX)
	assert_eq(Sepultura.pit_beside(Vector2.ZERO, Callable()).x, Sepultura.PIT_BY_BODY_PX, "to the right when both are as good")
	assert_eq(Sepultura.pit_beside(Vector2(0.0, 48.0), sea), Vector2.ZERO, "who died on the rocks is buried where the grave is")
	# Two tiles of sand between the sea and the rocks: on the rocks before it is in the sea.
	var narrow := func(off: Vector2) -> int: return 1 if off.x >= 8.0 else (2 if off.x >= -24.0 else 0)
	for x: int in range(-8, 7):
		assert_eq(Sepultura.pit_beside(Vector2(x, 0.0), narrow).x, x + Sepultura.PIT_BY_BODY_PX, "%d px from the middle of a narrow beach" % x)


func test_solo_a_pit_by_the_water_is_dug_in_the_sand() -> void:
	var built := IslandLayout.build(COAST_CAY)
	_start(built.terrain)
	var funeral := Entierro.furnish(session, built, 2)
	funeral.set_physics_process(false)
	# Sand under it and to one side, and none to the other.
	for beach: String in ["xxxx~~~", "~~~xxxx"]:
		var inland: float = -1.0 if beach.begins_with("x") else 1.0
		var seen: int = 0
		for cell: Vector2i in _cells_like(beach, funeral, built):
			seen += 1
			var at: Vector2 = IslandLayout.cell_center(cell)
			var grave := funeral.place(MARISOL, at, true)
			assert_eq(grave.pit_at(), Vector2(inland * Sepultura.PIT_BY_BODY_PX, 0.0), "at %s, washed up" % cell)
			assert_eq(grave.figure_place().x.x, -inland, "their head to the side where the pit is not")
			grave.free()
			var papo := _companion(PAPO, at)
			papo.alive = false
			grave = funeral.place(PAPO, at, false)
			for x: int in range(-8, 8, 3):
				papo.position = at + Vector2(x, 3.0)
				assert_eq(grave.pit_at(), Vector2(x + inland * Sepultura.PIT_BY_BODY_PX, 0.0), "at %s, fallen %d px from the middle" % [cell, x])
			grave.free()
			papo.free()
		assert_gt(seen, 3, "beaches looked at: %s" % beach)
	var narrow: Array[Vector2i] = _cells_like("~~xxrrr", funeral, built)
	assert_gt(narrow.size(), 3, "narrow beaches by the rocks")
	for cell: Vector2i in narrow:
		var grave := funeral.place(MARISOL, IslandLayout.cell_center(cell), true)
		assert_eq(grave.pit_at().x, Sepultura.PIT_BY_BODY_PX, "at %s, on the rocks and not in the sea" % cell)
		grave.free()


# Up to twelve cells of `built` whose row, three to each side, is as `row` says: `x` takes a shovel, `r` is dry and does
# not, `~` is water.
func _cells_like(row: String, funeral: Entierro, built: IslandLayout) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	for y: int in built.size.y:
		for x: int in range(3, built.size.x - 3):
			var here: String = ""
			var takes: Callable = funeral.shovel_ground(IslandLayout.cell_center(Vector2i(x, y)))
			for step: int in range(-3, 4):
				here += "~rx"[int(takes.call(Vector2(step * 16.0, 0.0)))]
			if here == row and found.size() < 12:
				found.append(Vector2i(x, y))
	return found


func test_who_joins_puts_the_pit_by_the_island_and_not_by_the_first_one() -> void:
	var first := IslandLayout.build(SANDBAR)
	var built := IslandLayout.build(COAST_CAY)
	_start(first.terrain)
	var before := Entierro.furnish(session, first, 1)
	before.set_physics_process(false)
	var differ: int = 0
	var after := Entierro.new()
	after.set_physics_process(false)
	after._built = built
	var cells: Array[Vector2i] = _cells_like("xxxx~~~", after, built)
	after.free()
	var graves: Array[Sepultura] = []
	var wrong: Array[Vector2] = []
	for cell: Vector2i in cells:
		graves.append(before.place(MARISOL, IslandLayout.cell_center(cell), true))
		wrong.append(graves[-1].pit_at())
	await get_tree().process_frame
	await get_tree().process_frame
	var drawn: Array[int] = []
	for index: int in graves.size():
		graves[index].draw.connect(func() -> void: drawn.append(index))
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(drawn.size(), 0, "a grave that nothing happens to is not drawn again")
	before.free()
	Entierro.furnish(session, built, 2).set_physics_process(false)
	await get_tree().process_frame
	await get_tree().process_frame
	for index: int in graves.size():
		assert_true(drawn.has(index), "%s: drawn again with its island" % cells[index])
		differ += int(graves[index].pit_at() != wrong[index])
		assert_eq(graves[index].pit_at().x, -Sepultura.PIT_BY_BODY_PX, "%s: the island it is on" % cells[index])
	assert_gt(differ, 0, "the first island would have said another thing")


# --- a body stays where it fell ---------------------------------------------------------------------

func test_a_dead_companion_does_not_step_aside() -> void:
	_start(_ground(T.BEACH))
	session.body(CoopSession.HOST_ID).position = Vector2(32.0, 32.0)
	var at := Vector2(320.0, 160.0)
	var tania := _companion(TANIA, at)
	var papo := _companion(PAPO, at + Vector2(200.0, 0.0))
	_lets(tania, 0.5)
	assert_eq(tania.look.apart, Vector2.ZERO)
	papo.position = at
	_lets(tania, 1.0)
	var stood: Vector2 = tania.look.apart
	assert_ne(stood, Vector2.ZERO, "alive, they step aside")
	tania.alive = false
	var last: Vector2 = stood
	for i: int in 60:
		_lets(tania, STEP_S)
		assert_lt(tania.look.apart.distance_to(last), 2.0, "they fall back to their own place, with no jump")
		last = tania.look.apart
	assert_eq(tania.look.apart, Vector2.ZERO, "where who joins later sees them")
	assert_eq(tania.sprite.position, Vector2.ZERO)
	papo.position = at + Vector2(200.0, 0.0)
	_lets(tania, 1.0)
	papo.position = at
	for i: int in 60:
		_lets(tania, STEP_S)
		assert_eq(tania.look.apart, Vector2.ZERO, "whoever comes near moves no body")


func test_who_dies_in_the_shallows_lies_in_them_though_they_stood_on_the_sand() -> void:
	var ground := _ground(T.BEACH)
	for y: int in 20:
		for x: int in range(20, 40):
			ground.cells[Vector2i(x, y)] = T.SHALLOWS
	_start(ground)
	session.body(CoopSession.HOST_ID).position = Vector2(32.0, 32.0)
	var at := Vector2(328.0, 160.0)
	var tania := _companion(TANIA, at)
	_companion(PAPO, at)
	_lets(tania, 1.0)
	assert_eq(ground.terrain_at(CreatureNav.cell_of(at + tania.look.apart)), T.BEACH, "drawn on the sand beside the other")
	tania.alive = false
	_lets(tania, 2.0)
	assert_eq(tania.sprite.position, Vector2.ZERO, "in the water with the water round them")
	assert_false((tania.get_node(^"Shadow") as DropShadow).visible)


# --- in the water -----------------------------------------------------------------------------------

func test_solo_who_floats_in_the_shallows_shows_nothing_of_their_legs() -> void:
	var ground := _ground(T.SHALLOWS)
	for y: int in 20:
		for x: int in 10:
			ground.cells[Vector2i(x, y)] = T.BEACH
	_start(ground)
	var me := session.body(CoopSession.HOST_ID)
	var look := me.get_node(^"Look") as PlayerLook
	var frame: Image = (look.sprite.sprite_frames.get_frame_texture(look.sprite.animation, 0) as AtlasTexture).atlas.get_image()
	var depths: Dictionary[int, bool] = {}
	for from_shore: int in range(1, 24):
		me.downed = false
		me.position = Vector2(160.0 + from_shore, 160.0)
		look.step(STEP_S)
		me.downed = true
		for i: int in 60:
			look.step(STEP_S)
		if not look.water.lying.floats():
			continue
		depths[roundi(look.water.lying.depth)] = true
		var material := look.sprite.material as ShaderMaterial
		for i: int in 60:
			look.step(STEP_S)
			var over: int = _legs_over(frame, look, material)
			if over > 0:
				fail_test("%d px from the sand, %d deep: %d px of legs over the water" % [from_shore, roundi(look.water.lying.depth), over])
				return
	assert_gt(depths.size(), 1, "seen at more than one depth: %s" % [depths.keys()])
	assert_true(depths.keys().min() < LyingWater.FULL)


# The pixels of the legs that the shader leaves, counted as it counts them.
func _legs_over(sheet: Image, look: PlayerLook, material: ShaderMaterial) -> int:
	var line: float = material.get_shader_parameter(&"water_line_y")
	var cuts: Vector3 = material.get_shader_parameter(&"lying_water")
	if cuts.z >= _shader_number("LYING_LEGS_GONE"):
		return 0
	var over: int = 0
	for x: int in roundi(_shader_number("LYING_CHEST_X")) + CELL / 2:
		for y: int in CELL:
			if sheet.get_pixel(DOWNED.position.x + x, DOWNED.position.y + y).a > 0.5 and look.sprite.offset.y + y + 0.5 < line - cuts.z:
				over += 1
	return over


func _shader_number(of: String) -> float:
	var found: RegExMatch = RegEx.create_from_string("const float %s = (-?[0-9.]+);" % of).search(FileAccess.get_file_as_string("res://scenes/art/player_look.gdshader"))
	assert_not_null(found, of)
	return float(found.get_string(1)) if found != null else 0.0


# --- a row of boards --------------------------------------------------------------------------------

func _sail(crossing: Crossing, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		crossing.advance(STEP_S)
		CrossingRide.of(crossing).step(STEP_S)
		for peer: int in crossing.peers():
			(crossing.body_of(peer).get_node(^"Look") as PlayerLook).step(STEP_S)


func _launch(route: StringName, riders: int) -> Crossing:
	var crossing := CrossingRig.make(self, route, riders, 100.0, 900.0)
	crossing.set_physics_process(false)
	CrossingRide.of(crossing).set_process(false)
	for peer: int in crossing.peers():
		_hold(crossing.body_of(peer))
	_sail(crossing, 0.2)
	return crossing


func test_who_lies_between_two_boards_is_over_neither() -> void:
	var crossing := _launch(&"test_board", 3)
	var ride := CrossingRide.of(crossing)
	crossing.throw_in(1, 1.0)
	_sail(crossing, 0.2)
	var me := crossing.body_of(1)
	me.downed = true
	_sail(crossing, 1.0)
	assert_true((me.get_node(^"Look") as PlayerLook).water.lying.floats())
	var y: float = crossing.deck_rect_of(1).get_center().y
	var hulls: Array[Rect2] = []
	for peer: int in crossing.peers():
		hulls.append(CrossingRide.hull_rect(crossing, crossing.peers().find(peer)))
	# None, the one in the middle, and one at the end too.
	for broken: int in [0, 2, 1]:
		if broken > 0:
			crossing.vessel_of(broken).hit(1000.0)
			assert_false(crossing.vessel_of(broken).intact())
		var last: float = NAN
		for px: int in range(int(hulls[0].position.x) - 60, int(hulls[2].end.x) + 60):
			var at := Vector2(px, y)
			var drawn: float = px + CrossingRide.beside(crossing, 1, at).x
			if not is_nan(last):
				assert_between(drawn - last, -0.5, 5.5, "no jump at %d" % px)
			last = drawn
			var swims: bool = true
			for index: int in 3:
				swims = swims and not (crossing.vessel_of(crossing.peers()[index]).intact() and hulls[index].has_point(at))
			if not swims:
				continue
			for index: int in 3:
				if crossing.vessel_of(crossing.peers()[index]).intact():
					assert_gte(absf(drawn - hulls[index].get_center().x), hulls[index].size.x / 2.0 + 15.0, "at %d they are over board %d, %d broken" % [px, index, broken])
			if broken == 0 and px > hulls[0].end.x and px < hulls[2].position.x:
				assert_almost_eq(absf(drawn - hulls[1].get_center().x), 24.0, 1.0, "at %d, in the middle between two" % px)
	assert_eq(ride._lies[1], 1.0)


func test_a_board_that_breaks_lets_go_of_them_little_by_little() -> void:
	for swims: bool in [true, false]:
		# One's own board, a friend's, and the raft.
		for breaks: int in [1, 2, 0]:
			var crossing := _launch(&"test_board" if breaks > 0 else &"raft", 2)
			crossing.throw_in(1, 1.0)
			var me := crossing.body_of(1)
			var look := me.get_node(^"Look") as PlayerLook
			me.global_position = Vector2(crossing.deck_rect_of(2).position.x - 1.0 if breaks == 2 else crossing.deck_rect_of(1).end.x + 1.0, crossing.deck_rect_of(1).get_center().y)
			me.downed = not swims
			_sail(crossing, 1.5)
			var last: Vector2 = look.beside_px
			assert_ne(last, Vector2.ZERO)
			crossing.vessel_of(maxi(breaks, 1)).hit(1000.0)
			for i: int in 90:
				_sail(crossing, STEP_S)
				assert_lt(look.beside_px.distance_to(last), 3.0, "no jump, board %d, %s" % [breaks, "swimming" if swims else "down"])
				last = look.beside_px
			assert_eq(look.beside_px, CrossingRide._beside(crossing, 1, me.global_position, 0.0 if swims else 1.0).round())


func test_a_friend_who_comes_back_is_drawn_where_they_were() -> void:
	var crossing := _launch(&"raft", 2)
	crossing.throw_in(2, 1.0)
	var friend := crossing.body_of(2)
	friend.global_position = Vector2(crossing.deck_rect_of(2).end.x + 1.0, crossing.deck_rect_of(2).get_center().y)
	friend.downed = true
	_sail(crossing, 1.5)
	var look := friend.get_node(^"Look") as PlayerLook
	var before: Vector2 = look.beside_px
	assert_gt(before.x, 20.0, "drifted out from the raft")
	(crossing.get_parent() as CoopSession)._rebind_body(2, 42)
	assert_eq(crossing.body_of(42), friend)
	_sail(crossing, STEP_S)
	assert_eq(look.beside_px, before)


# --- who died aboard --------------------------------------------------------------------------------

func test_who_died_on_a_deck_lies_in_the_sea_once_it_has_broken() -> void:
	for route: StringName in [&"raft", &"test_board"]:
		var crossing := _launch(route, 2)
		var body := crossing.body_of(1)
		var look := body.get_node(^"Look") as PlayerLook
		body.meters.dead = true
		_sail(crossing, 1.0)
		assert_eq(crossing.rider_state(1), Crossing.Rider.DEAD)
		assert_false(look.water.lying.wet(), "%s: dry on the deck" % route)
		assert_true(look.shadow.visible)
		crossing.vessel_of(1).hit(1000.0)
		assert_false(crossing.vessel_of(1).intact())
		_sail(crossing, 1.0)
		assert_true(look.water.lying.floats(), "%s: there is no deck under them" % route)
		assert_false(look.shadow.visible)
		assert_true(look.water.lying.visible)
		# Somebody who joins now has never seen them dry.
		var late := LyingWater.new()
		late.step(STEP_S, body, crossing, true)
		assert_true(late.floats(), "%s: nor for who joins late" % route)
		assert_false(late.splashed)
		late.free()
		if route == &"raft":
			assert_true(crossing.integrity.refloat(30.0))
			_sail(crossing, 1.0)
			assert_false(look.water.lying.wet(), "and dry again on the raft that floats again")


func test_a_raft_that_floats_again_comes_up_under_who_died_there() -> void:
	var crossing := _launch(&"raft", 3)
	crossing.integrity.hit(1000.0)
	_sail(crossing, 0.2)
	var under := crossing.body_of(1)
	var beside := crossing.body_of(2)
	assert_true(crossing.deck_rect().has_point(under.global_position), "in the water where the deck was")
	beside.global_position = Vector2(crossing.deck_rect().end.x + 1.0, crossing.deck_rect().get_center().y)
	for body: PlayerBody in [under, beside]:
		body.meters.dead = true
	_sail(crossing, 1.0)
	for body: PlayerBody in [under, beside]:
		assert_true((body.get_node(^"Look") as PlayerLook).water.lying.floats())
	assert_true(crossing.integrity.refloat(30.0))
	_sail(crossing, 1.0)
	for body: PlayerBody in [under, beside]:
		var look := body.get_node(^"Look") as PlayerLook
		var late := LyingWater.new()
		late.step(STEP_S, body, crossing, true)
		assert_eq(late.floats(), look.water.lying.floats(), "whoever joins now sees the same")
		late.free()
	assert_false((under.get_node(^"Look") as PlayerLook).water.lying.wet(), "dry on the planks")
	assert_eq((under.get_node(^"Look") as PlayerLook).beside_px, Vector2.ZERO)
	assert_true((beside.get_node(^"Look") as PlayerLook).water.lying.floats(), "beside it, in the water")
	assert_gt((beside.get_node(^"Look") as PlayerLook).beside_px.x, 20.0, "and off its side")
