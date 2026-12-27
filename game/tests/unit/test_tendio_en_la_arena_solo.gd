extends GutTest
## tendio-en-la-arena (art-pass "Lying pose", "Whoever lies over water lies in it", "The grave's look") with exactly 1
## player, offline (no hosting, no port, no second peer): whoever lies, lies on their back, the whole of them, on the
## ground and over their shadow; in water both their eyes stay out of it and nothing of their legs shows; beside a raft
## they lie off its hull, down or dead; a companion who died in water lies in it as they do, and one in their grave lies as
## the dead do, with the pit beside them.
## The looks are stepped by hand, so the times are exact.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const STEP_S: float = 1.0 / 60.0
const CELL: int = 32
const STANDING := Rect2i(0, 0, CELL, CELL)
const DOWNED := Rect2i(0, 3 * CELL, CELL, CELL)
const DEAD := Rect2i(2 * CELL, 3 * CELL, CELL, CELL)
## Where the eyes of a standing figure are looked for: its white pixels in these rows of its body's own sheet.
const FACE_ROWS: Array[int] = [11, 20]
const MARISOL: StringName = &"marisol"
const YUNIOR: StringName = &"yunior"
const PAPO: StringName = &"papo"
const TANIA: StringName = &"tania"
## The bodies a player can have.
const PLAYERS: Array[StringName] = [&"body_man", &"body_woman"]
const LOOK_SHADER: String = "res://scenes/art/player_look.gdshader"

var session: CoopSession = null
var me: PlayerBody = null
var look: PlayerLook = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _start() -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	me.set_physics_process(false)
	look = me.get_node(^"Look") as PlayerLook
	look.set_process(false)


func _over(kind: DataEnums.Terrain) -> void:
	var ground := GridTerrain.new()
	for x: int in 40:
		for y: int in 20:
			ground.cells[Vector2i(x, y)] = kind
	me.terrain = ground
	me.position = Vector2(20.0 * 16.0, 10.0 * 16.0)


func _watch(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		look.step(STEP_S)


func _pixels(image: Image, cell: Rect2i) -> int:
	var found: int = 0
	for x: int in CELL:
		for y: int in CELL:
			if image.get_pixel(cell.position.x + x, cell.position.y + y).a > 0.5:
				found += 1
	return found


func _sheet(id: StringName) -> Image:
	return ArtChecks.read_png("res://assets/art/characters/parts/%s.png" % id)


# The white of the eyes on a body's standing front frame, in its cell.
func _eyes(body: StringName) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	var sheet: Image = _sheet(body)
	for y: int in range(FACE_ROWS[0], FACE_ROWS[1]):
		for x: int in CELL:
			if sheet.get_pixel(x, y).to_html(false) == "ffffff":
				found.append(Vector2i(x, y))
	return found


# Every body there is, as somebody in the game wears it.
func _looks() -> Array[PlayerLookData]:
	var found: Array[PlayerLookData] = [NpcLookData.of(YUNIOR).look, NpcLookData.of(MARISOL).look]
	for slot: int in 4:
		found.append((load("res://assets/art/characters/balsero_art.tres") as BodyArt).look_for_slot(slot))
	return found


func _rule_of(body: StringName) -> PoseRules.Rule:
	return PoseRules.Rule.LIE_BOY if body == &"body_boy" else PoseRules.Rule.LIE


func test_the_whole_figure_lies() -> void:
	var bodies: Dictionary[StringName, bool] = {}
	for worn: PlayerLookData in _looks():
		bodies[worn.body_id] = true
		var image: Image = LookComposer.compose(worn).image
		var stands: int = _pixels(image, STANDING)
		assert_gt(stands, 200)
		assert_eq(_pixels(image, DOWNED), stands, "%s down: nothing of them is left out" % worn.body_id)
		assert_eq(_pixels(image, DEAD), stands, "%s dead: nor here" % worn.body_id)
	assert_gte(bodies.size(), 3)


func test_their_eyes_lie_with_their_face_and_the_dead_shut_them() -> void:
	for body: StringName in [&"body_man", &"body_woman", &"body_boy", &"body_woman_panza"]:
		var sheet: Image = _sheet(body)
		var eyes: Array[Vector2i] = _eyes(body)
		assert_gt(eyes.size(), 1, "%s has two eyes" % body)
		var columns: Dictionary[int, bool] = {}
		for eye: Vector2i in eyes:
			var lies: Vector2i = PoseRules.map_pixel(_rule_of(body), eye)
			columns[lies.x] = true
			assert_eq(sheet.get_pixelv(DOWNED.position + lies).to_html(false), "ffffff", "%s, the eye at %s is open" % [body, eye])
			assert_ne(sheet.get_pixelv(DEAD.position + lies).to_html(false), "ffffff", "%s, the eye at %s is shut" % [body, eye])
			assert_gt(sheet.get_pixelv(DEAD.position + lies).a, 0.5)
		assert_lt(columns.size(), 4, "%s: one eye over the other" % body)


func test_who_is_down_rests_on_the_ground_over_their_shadow() -> void:
	for side: Vector2 in [Vector2.RIGHT, Vector2.LEFT]:
		_start()
		_over(DataEnums.Terrain.BEACH)
		look.facing.turn(side)
		look.facing.turn(Vector2.DOWN)
		_watch(0.1)
		var stands: Rect2 = _drawn()
		me.downed = true
		_watch(1.0)
		assert_false(look.falling())
		var lies: Rect2 = _drawn()
		assert_eq(lies.end.y, stands.end.y, "their head is on the line their feet had")
		assert_eq(lies.size.x, stands.size.y, "as long as they stand tall")
		assert_lt(lies.size.y, stands.size.x + 4.0)
		var shade: Rect2 = look.shadow.transform * look.shadow.get_rect()
		assert_gt(shade.end.y, lies.end.y, "the shadow shows along their near side")
		assert_almost_eq(shade.get_center().x, lies.get_center().x, 2.0, "under the whole of them")
		assert_almost_eq(shade.size.x, lies.size.x, 2.0, "and as long")


# What is drawn of the figure now, round its place.
func _drawn() -> Rect2:
	var frame := look.sprite.sprite_frames.get_frame_texture(look.sprite.animation, look.sprite.frame) as AtlasTexture
	var used: Rect2 = Rect2(frame.atlas.get_image().get_region(Rect2i(frame.region)).get_used_rect())
	if look.sprite.flip_h:
		used.position.x = CELL - used.end.x
	return look.sprite.transform * Rect2(look.sprite.offset + used.position, used.size)


# A number of the shader that cuts the figure.
func _shader_number(of: String) -> float:
	var found: RegExMatch = RegEx.create_from_string("const float %s = (-?[0-9.]+);" % of).search(FileAccess.get_file_as_string(LOOK_SHADER))
	assert_not_null(found, of)
	return float(found.get_string(1)) if found != null else 0.0


# The lines the water cuts the figure at: over its head, its chest and its legs, in the sprite's own px.
func _lines(material: ShaderMaterial) -> Vector3:
	var line: float = material.get_shader_parameter(&"water_line_y")
	var cuts: Vector3 = material.get_shader_parameter(&"lying_water")
	return Vector3(line, line - cuts.y, -INF if cuts.z >= _shader_number("LYING_LEGS_GONE") else line - cuts.z)


# The line over the pixel `x` px from the middle, toward the head.
func _line_at(lines: Vector3, x: float) -> float:
	if x >= _shader_number("LYING_HEAD_X"):
		return lines.x
	return lines.z if x < _shader_number("LYING_CHEST_X") else lines.y


func test_in_deep_water_their_eyes_stay_out_of_it_and_their_legs_are_under_it() -> void:
	_start()
	_over(DataEnums.Terrain.DEEP)
	me.movement_state = MovementStep.Move.SWIM
	_watch(0.5)
	me.downed = true
	_watch(1.0)
	assert_true(look.water.lying.floats())
	var material := look.sprite.material as ShaderMaterial
	assert_gt(_drawn().end.y, _lines(material).x, "the water is over the lowest of them")
	var chest: float = _shader_number("LYING_CHEST_X")
	var legs: Dictionary[StringName, Array] = {}
	for body: StringName in PLAYERS:
		legs[body] = []
	for slot: int in 4:
		var worn: PlayerLookData = (load("res://assets/art/characters/balsero_art.tres") as BodyArt).look_for_slot(slot)
		var image: Image = LookComposer.compose(worn).image
		for x: int in roundi(chest) + CELL / 2:
			for y: int in CELL:
				if image.get_pixel(DOWNED.position.x + x, DOWNED.position.y + y).a > 0.5:
					legs[worn.body_id].append(Vector2(x - CELL / 2 + 0.5, y + 0.5))
	var bobs: Dictionary[bool, bool] = {}
	for i: int in 180:
		look.step(STEP_S)
		bobs[look.water.lying.bobs_up()] = true
		var lines: Vector3 = _lines(material)
		for body: StringName in PLAYERS:
			for eye: Vector2i in _eyes(body):
				var lies: Vector2i = PoseRules.map_pixel(PoseRules.Rule.LIE, eye)
				if look.sprite.offset.y + lies.y + 0.5 > _line_at(lines, lies.x - CELL / 2 + 0.5):
					fail_test("%s: the eye at %s is under water" % [body, eye])
					return
			assert_gt(legs[body].size(), 20)
			for leg: Vector2 in legs[body]:
				if look.sprite.offset.y + leg.y < _line_at(lines, leg.x):
					fail_test("%s: %s of the legs or the skirt sticks out of the water" % [body, leg])
					return
	assert_eq(bobs.size(), 2, "both steps of the bob seen")


# --- beside a raft ----------------------------------------------------------------------------------

func test_beside_a_raft_they_lie_off_its_hull_down_and_dead() -> void:
	for way: float in [1.0, -1.0]:
		var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
		assert_false(NetManager.is_online(), "one player, offline")
		crossing.set_physics_process(false)
		CrossingRide.of(crossing).set_process(false)
		me = crossing.body_of(1)
		me.auto_advance = false
		me.set_physics_process(false)
		look = me.get_node(^"Look") as PlayerLook
		look.set_process(false)
		_sail(crossing, 0.2)
		crossing.throw_in(1, way)
		_sail(crossing, 2.0)
		var holds: float = absf(look.beside_px.x)
		assert_gt(holds, 0.0, "a swimmer holds on to the hull")
		var place: Vector2 = me.global_position
		me.downed = true
		var last: float = holds
		for step: int in 60:
			_sail(crossing, STEP_S)
			assert_lt(absf(absf(look.beside_px.x) - last), 3.0, "they drift out, with no jump")
			last = absf(look.beside_px.x)
		_assert_off_the_hull(crossing, "down")
		me.meters.dead = true
		for step: int in 60:
			_sail(crossing, STEP_S)
			_assert_off_the_hull(crossing, "dead")
		assert_eq(crossing.rider_state(1), Crossing.Rider.DEAD)
		assert_true(look.water.lying.floats())
		assert_eq(me.global_position, place, "and they have not moved")


func test_who_dies_swimming_beside_a_raft_does_not_get_on_it() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	crossing.set_physics_process(false)
	CrossingRide.of(crossing).set_process(false)
	me = crossing.body_of(1)
	me.auto_advance = false
	me.set_physics_process(false)
	look = me.get_node(^"Look") as PlayerLook
	look.set_process(false)
	_sail(crossing, 0.2)
	crossing.throw_in(1, 1.0)
	_sail(crossing, 2.0)
	var holds: float = look.beside_px.x
	me.meters.dead = true
	for step: int in 60:
		_sail(crossing, STEP_S)
		assert_gte(look.beside_px.x, holds, "never nearer the raft than they swam")
	_assert_off_the_hull(crossing, "dead")


func _sail(crossing: Crossing, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		crossing.advance(STEP_S)
		CrossingRide.of(crossing).step(STEP_S)
		look.step(STEP_S)


func _assert_off_the_hull(crossing: Crossing, as_what: String) -> void:
	var hull: Rect2 = CrossingRide.drawn_rect(crossing, 0)
	var lies: Rect2 = look.global_transform * _drawn()
	assert_lte(minf(lies.end.x, hull.end.x) - maxf(lies.position.x, hull.position.x), 0.0, "%s: nothing of them over the hull" % as_what)


# --- companions -------------------------------------------------------------------------------------

func _companion(id: StringName, over: DataEnums.Terrain, left: bool) -> CompanionBody:
	_start()
	var ground := GridTerrain.new()
	for x: int in 40:
		for y: int in 20:
			ground.cells[Vector2i(x, y)] = over
	session.terrain = ground
	me.position = Vector2(2.0 * 16.0, 2.0 * 16.0)
	var made := CompanionBody.make(id, String(id), Vector2(20.0 * 16.0, 10.0 * 16.0), GameState.content)
	session.add_child(made)
	made.set_process(false)
	made.look.set_process(false)
	made.facing_left = left
	return made


func _lets(who: CompanionBody, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		who.look.step(STEP_S)


func test_a_companion_who_dies_in_water_lies_in_it() -> void:
	for left: bool in [false, true]:
		var tania := _companion(TANIA, DataEnums.Terrain.DEEP, left)
		var shadow := tania.get_node(^"Shadow") as DropShadow
		_lets(tania, 0.5)
		assert_false(shadow.visible)
		tania.alive = false
		_lets(tania, 2.0)
		assert_eq(tania.sprite.rotation, 0.0)
		assert_false(shadow.visible, "no shadow lies on the sea")
		var lying := _lying_of(tania)
		assert_true(lying != null and lying.visible, "the foam is round them")
		var material := tania.sprite.material as ShaderMaterial
		assert_not_null(material, "and the water over them")
		if material == null or lying == null:
			return
		assert_eq((material.get_shader_parameter(&"lying_water") as Vector3).x, -1.0 if left else 1.0)
		assert_eq(_lines(material).z, -INF, "nothing of their legs shows")
		# The same line across the world as over a player's: the feet line.
		var bob: float = 1.0 if lying.bobs_up() else 0.0
		assert_eq(tania.sprite.offset.y, PlayerPose.OFFSET.y + PlayerPose.LIE_DROP_PX + LyingWater.CHEEK_PX - bob)
		assert_eq(tania.sprite.position, tania.look.apart)
		assert_eq(_lines(material).x, CompanionLook.FEET_LINE_PX)


func test_a_companion_who_dies_ashore_is_dry_until_the_tide_comes() -> void:
	var tania := _companion(TANIA, DataEnums.Terrain.BEACH, false)
	_lets(tania, 0.5)
	tania.alive = false
	_lets(tania, 2.0)
	assert_null(tania.sprite.material)
	assert_null(_lying_of(tania))
	assert_true((tania.get_node(^"Shadow") as DropShadow).visible)
	# Things are drawn by how far south their place is: whoever stands there to dig is in front of the body.
	assert_eq(tania.sprite.position, tania.look.apart, "lower by their picture's offset, not by their place")
	assert_eq(tania.sprite.offset, PlayerPose.sprite_offset(PlayerPose.Pose.DEAD))
	for x: int in 40:
		for y: int in 20:
			(session.terrain as GridTerrain).cells[Vector2i(x, y)] = DataEnums.Terrain.DEEP
	_lets(tania, 2.0)
	assert_not_null(tania.sprite.material)
	assert_false((tania.get_node(^"Shadow") as DropShadow).visible)


func _lying_of(who: CompanionBody) -> LyingWater:
	for child: Node in who.get_children():
		if child is LyingWater:
			return child as LyingWater
	return null


func test_the_pit_is_dug_beside_the_body_and_never_under_it() -> void:
	for left: bool in [false, true]:
		var papo := _companion(PAPO, DataEnums.Terrain.BEACH, left)
		_lets(papo, 0.5)
		papo.alive = false
		_lets(papo, 2.0)
		var used: Rect2 = Rect2(papo.sprite.texture.get_image().get_used_rect())
		if papo.sprite.flip_h:
			used.position.x = CELL - used.end.x
		used.position += papo.sprite.position - papo.look.apart + papo.sprite.offset
		var pit: Rect2 = Rect2(PropLook.frame_of(Sepultura.PIT_ART, Sepultura.PIT_LOOK).get_image().get_used_rect())
		pit.position += PropLook.rect_of(Sepultura.PIT_ART, Sepultura.PIT_LOOK, Sepultura.PIT_FOOT_PX).position + Sepultura.pit_beside(Vector2.ZERO, Callable())
		assert_false(pit.intersects(used), "head to the %s: %s and %s" % ["left" if left else "right", pit, used])
		assert_lt(pit.position.x - used.end.x, 8.0, "and near them")


func test_a_companion_in_the_grave_lies_as_the_dead_do() -> void:
	var grave := (load("res://scenes/structures/sepultura.tscn") as PackedScene).instantiate() as Sepultura
	grave.npc_id = PAPO
	grave.figure = true
	add_child_autofree(grave)
	var shown: Image = grave._figure_texture.get_image()
	var dead: Image = NpcLookData.frames_of(PAPO).get_frame_texture(&"dead", 0).get_image()
	assert_eq(shown.get_data(), dead.get_data(), "their own dead picture")
	var used: Rect2i = shown.get_used_rect()
	assert_gt(used.size.x, used.size.y, "lying")
	var placed: Transform2D = grave.figure_place()
	assert_eq(placed.y, Vector2.DOWN, "with no turn")
	var drawn: Rect2 = placed * Rect2(PlayerPose.sprite_offset(PlayerPose.Pose.DEAD) + Vector2(used.position), used.size)
	assert_almost_eq(drawn.end.y, CompanionLook.FEET_LINE_PX, 1.0, "on the line of the ground")
	assert_true(Sepultura.BODY_BOX.encloses(drawn))
	assert_eq(grave.pit_at(), Vector2(Sepultura.PIT_BY_BODY_PX, 0.0), "the pit past their feet")
	assert_lt(placed.x.x, 0.0, "and their head away from it")
	assert_lt(Sepultura.FIGURE_TINT.v, 1.0, "greyed")
