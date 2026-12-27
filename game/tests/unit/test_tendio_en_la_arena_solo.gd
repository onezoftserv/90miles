extends GutTest
## tendio-en-la-arena (art-pass "Lying pose", "Whoever lies over water lies in it", "The grave's look") with exactly 1
## player, offline (no hosting, no port, no second peer): whoever lies, lies on their back, the whole of them, on the
## ground and over their shadow; in water both their eyes stay out of it; a companion in their grave lies as the dead do.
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


func test_in_deep_water_both_their_eyes_stay_out_of_it() -> void:
	_start()
	_over(DataEnums.Terrain.DEEP)
	me.movement_state = MovementStep.Move.SWIM
	_watch(0.5)
	me.downed = true
	_watch(1.0)
	assert_true(look.water.lying.floats())
	var material := look.sprite.material as ShaderMaterial
	var line: float = material.get_shader_parameter(&"water_line_y")
	var head: Rect2 = _drawn()
	assert_gt(head.end.y, line, "the water is over the lowest of them")
	for i: int in 180:
		look.step(STEP_S)
		for body: StringName in [&"body_man", &"body_woman", &"body_boy", &"body_woman_panza"]:
			for eye: Vector2i in _eyes(body):
				var lies: Vector2i = PoseRules.map_pixel(_rule_of(body), eye)
				if look.sprite.offset.y + lies.y + 1.0 > line:
					fail_test("%s: the eye at %s is under water" % [body, eye])
					return
	pass_test("three seconds of water, and every eye over it")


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
