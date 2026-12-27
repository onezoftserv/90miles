extends GutTest
## inventory-hud "Crouch cue" and "Hidden mark" with exactly 1 player, offline (design D1, D9; as
## art-pass changes them, design.md P2, P3, P7): holding crouch draws the body in the crouch pose,
## its head lower, and the walk pose again on release; crouching on brush puts a 7×5 closed-eye mark
## in the HUD layer, centred over the body with its bottom edge 3 px above the crouched head, just
## above the crouch anchor and lower than a standing mark (above the name tag when one shows), and
## it goes once the player steps onto sand; the night tint and the Suave filter do not touch it; a
## submerged diver gets none. The body, its look and the HUD are stepped by hand from the real input
## state.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
var settings_path: String = UserTmp.path("test_body_look_settings.cfg")
const T := DataEnums.Terrain
const TILE: float = 16.0
const STEP_S: float = 0.1
## weather-daynight: 440.1 s after dawn is Noche (test_day_night_tint.gd).
const NIGHT_S: float = 440.1
## Brush west of x = 10, sand from there on.
const BRUSH: Rect2i = Rect2i(0, 0, 10, 12)
const IN_BRUSH: Vector2i = Vector2i(9, 5)
const MARK_SIZE: Vector2 = Vector2(7.0, 5.0)
const HEAD_GAP_PX: float = 3.0
const TEAMMATE: int = 7
const ART_PATH: String = "res://assets/art/characters/balsero_art.tres"

var session: CoopSession
var hud: RunHud


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	for keycode: Key in [KEY_C, KEY_D]:
		_key(keycode, false)
	WeatherManager.stop()
	NetManager.leave()
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	get_tree().root.oversampling = true
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _grid(default_terrain: DataEnums.Terrain = T.BEACH) -> GridTerrain:
	var grid := GridTerrain.new()
	grid.default_terrain = default_terrain
	grid.fill_rect(BRUSH, T.SCRUB)
	return grid


# A solo session on `grid` with its HUD; the test steps the body from the input state itself.
func _solo(grid: GridTerrain, at: Vector2i) -> PlayerBody:
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = grid
	session.spawn_points = [_centre(at)] as Array[Vector2]
	add_child_autofree(session)
	session.start()
	var body := session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	return body


func _centre(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * TILE


func _look(body: PlayerBody) -> BodyLook:
	return body.get_node(^"BodyLook") as BodyLook


func _player_look(body: PlayerBody) -> PlayerLook:
	return body.get_node(^"Look") as PlayerLook


func _sprite(body: PlayerBody) -> AnimatedSprite2D:
	return body.get_node(^"Look/Sprite") as AnimatedSprite2D


# The head anchor of slot 0's look in a pose family, measured on its composite.
func _anchor(family: StringName) -> float:
	var art := load(ART_PATH) as BodyArt
	return float(LookComposer.compose(art.look_for_slot(0)).head_anchor(family))


# One frame: the intent from the input, the body, its looks, the HUD's marks.
func _frame(body: PlayerBody) -> void:
	body.intent = body.player_input.build_intent()
	body.advance(STEP_S)
	_player_look(body).step(STEP_S)
	_look(body)._process(STEP_S)
	hud.marks._process(STEP_S)


func _key(keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.keycode = keycode
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


# Where the mark goes for `body` whose head is `head_y` px above (negative) or below its origin:
# centred on its x at whole pixels, its bottom edge 3 px above that point, in HUD pixels.
func _expected_mark(body: PlayerBody, top_y: float, size: Vector2 = MARK_SIZE) -> Rect2:
	var anchor: Vector2 = hud.world_to_hud(body.get_global_transform_with_canvas().origin)
	var head: Vector2 = hud.world_to_hud(body.get_global_transform_with_canvas() * Vector2(0.0, top_y))
	var bottom: float = roundf(head.y) - HEAD_GAP_PX
	return Rect2(Vector2(roundf(anchor.x - size.x / 2.0), bottom - size.y), size)


func test_holding_crouch_draws_the_crouch_pose_and_letting_go_the_walk_pose() -> void:
	# inventory-hud "Solo crouch".
	var body := _solo(_grid(), Vector2i(20, 5))
	var look := _look(body)
	_frame(body)
	assert_eq(_player_look(body).pose, PlayerPose.Pose.STANDING)
	assert_eq(String(_sprite(body).animation), "idle_down")
	assert_eq(look.head_anchor_y(), _anchor(&"walk"), "the standing head")
	_key(KEY_C, true)
	_frame(body)
	assert_eq(body.movement_state, MovementStep.Move.CROUCH)
	assert_eq(_player_look(body).pose, PlayerPose.Pose.CROUCH, "the crouch pose, not a squash")
	assert_eq(String(_sprite(body).animation), "crouch_down")
	assert_eq(_sprite(body).scale, Vector2.ONE, "never squashed")
	assert_eq(look.head_anchor_y(), _anchor(&"crouch"), "the crouched head")
	assert_gt(look.head_anchor_y(), _anchor(&"walk"), "lower than standing")
	_frame(body)
	assert_eq(String(_sprite(body).animation), "crouch_down", "it stays crouched while crouch is held")
	_key(KEY_C, false)
	_frame(body)
	assert_eq(body.movement_state, MovementStep.Move.WALK)
	assert_has([PlayerPose.Pose.STANDING, PlayerPose.Pose.WALK], _player_look(body).pose, "the walk pose again when they let go")
	assert_has(["idle_down", "walk_down"], String(_sprite(body).animation))
	assert_eq(look.head_anchor_y(), _anchor(&"walk"))
	assert_eq(_sprite(body).texture_filter, CanvasItem.TEXTURE_FILTER_NEAREST, "still nearest-filtered")


func test_hidden_in_brush_the_mark_shows_over_the_head_until_sand() -> void:
	var body := _solo(_grid(), IN_BRUSH)
	_frame(body)
	assert_false(hud.marks.has_mark(body), "no mark standing in the brush")
	_key(KEY_C, true)
	_frame(body)
	assert_eq(body.stealth_state, MovementStep.Stealth.HIDDEN, "crouching on brush hides")
	assert_true(hud.marks.has_mark(body), "the mark shows over a hidden player")
	assert_true(hud.is_ancestor_of(hud.marks), "drawn by the HUD")
	assert_same(hud.marks.get_canvas_layer_node(), hud, "in the HUD's layer, not the world's")
	# inventory-hud "Solo crouch in brush": just above the crouch anchor, lower than standing.
	var head_y: float = _look(body).head_y()
	assert_eq(head_y, _anchor(&"crouch") + 1.0, "the crouched head, 1 px under the crouch anchor")
	var mark: Rect2 = hud.marks.mark_rect(body)
	assert_eq(mark, _expected_mark(body, head_y), "centred, its bottom 3 px above the crouched head")
	assert_gt(mark.end.y, _expected_mark(body, _anchor(&"walk") + 1.0).end.y, "lower than a standing mark")
	assert_eq(hud.marks.mark_rects().size(), 1)
	_key(KEY_D, true)
	for i: int in 20:
		_frame(body)
		if body.cell().x >= BRUSH.end.x:
			break
	assert_true(body.cell().x >= BRUSH.end.x, "walked onto the sand")
	_frame(body)
	assert_eq(body.stealth_state, MovementStep.Stealth.VISIBLE, "crouching on sand does not hide")
	assert_false(hud.marks.has_mark(body), "the mark goes on the sand")
	assert_eq(hud.marks.mark_rects().size(), 0)


# art-guardacostas D7: the plated open eye with its bar is 11×11 (que-se-vea-de-lejos), centred over the head, its bottom 3 px
# above it, and what stacks over a player's mark (marker_rect) is that rect.
func test_the_plated_open_eye_is_11_by_11_centred_over_the_head() -> void:
	var body := _solo(_grid(), Vector2i(20, 5))
	_frame(body)
	# The host's shown fraction, as net_spot brings it: half a meter.
	body.spot_shown = 0.5
	hud.marks.tick()
	assert_true(hud.marks.has_open_eye(body))
	var rect: Rect2 = hud.marks.eye_rect(body)
	assert_eq(rect.size, Vector2(11.0, 11.0), "an 11×7 plate and its bar, 3 px of it filled")
	assert_eq(rect, _expected_mark(body, _look(body).head_y(), Vector2(11.0, 11.0)), "centred, its bottom 3 px above the head")
	assert_eq(hud.marks.marker_rect(body), rect, "the bubble and the prompt stack over the whole mark")


func test_over_a_teammate_whose_name_tag_shows_it_sits_above_the_tag() -> void:
	var body := _solo(_grid(), Vector2i(20, 5))
	session._add_player(TEAMMATE)
	session.roster[TEAMMATE] = "Papo"
	var papo := session.body(TEAMMATE)
	papo.player_input.enabled = false
	papo.global_position = _centre(IN_BRUSH)
	papo.meters.health = 60.0
	var tag := papo.get_node(^"NameTag") as NameTag
	tag.refresh()
	assert_true(tag.visible, "a hurt teammate's tag shows")
	papo.intent = MoveIntent.create(Vector2.ZERO, false, true)
	papo.advance(STEP_S)
	_frame(body)
	assert_eq(papo.stealth_state, MovementStep.Stealth.HIDDEN)
	var tag_top: float = tag.position.y + tag.label.position.y
	var rect := hud.marks.mark_rect(papo)
	assert_eq(rect, _expected_mark(papo, tag_top), "3 px above the name tag's label")
	var label_rect := Rect2(hud.world_to_hud(tag.label.get_global_transform_with_canvas().origin), tag.label.size)
	assert_false(rect.intersects(label_rect), "clear of the tag")
	assert_false(hud.marks.has_mark(body), "the solo player is not hidden")


func test_a_submerged_diver_has_no_mark() -> void:
	var body := _solo(_grid(T.DEEP), Vector2i(20, 5))
	body.meters.energy = 100.0
	_key(KEY_C, true)
	_frame(body)
	assert_eq(body.stealth_state, MovementStep.Stealth.SUBMERGED, "crouch in deep water dives")
	assert_false(hud.marks.has_mark(body), "a diver gets no mark")
	assert_eq(hud.marks.mark_rects().size(), 0)


# --- night and Suave ----------------------------------------------------------------------------

# The colour every CanvasModulate on `item`'s canvas multiplies it by, times its own modulates and
# its CanvasItem parents'.
func _tint_on(item: CanvasItem) -> Color:
	var tint := Color.WHITE
	for node: Node in get_tree().root.find_children("*", "CanvasModulate", true, false):
		var modulate := node as CanvasModulate
		if modulate.is_visible_in_tree() and modulate.get_canvas() == item.get_canvas():
			tint *= modulate.color
	var at: Node = item
	while at is CanvasItem:
		tint *= (at as CanvasItem).modulate
		at = at.get_parent()
	return tint * item.self_modulate


# Whether a material (the Suave shader on the world view) sits on `item` or any CanvasItem above it,
# across viewports.
func _filtered(item: Node) -> bool:
	var at: Node = item
	while at != null:
		var canvas_item := at as CanvasItem
		if canvas_item != null and canvas_item.material != null:
			return true
		at = at.get_parent()
	return false


func _shell_smooth() -> GameShell:
	var settings := GameSettings.new(settings_path)
	settings.pixel_filter = PixelFilter.Mode.SMOOTH
	settings.save()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	return shell


func _brush_cell(terrain: GridTerrain, size: Vector2i) -> Vector2i:
	for y: int in size.y:
		for x: int in size.x:
			if TerrainQuery.is_brush(terrain.terrain_at(Vector2i(x, y))):
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func test_at_noche_with_suave_on_the_mark_keeps_its_colours() -> void:
	var shell := _shell_smooth()
	hud = shell.hud
	session = shell.session
	var body := session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	var cell := _brush_cell(shell.island.terrain, shell.island.built.size)
	assert_ne(cell, Vector2i(-1, -1), "the sandbar has brush")
	body.global_position = _centre(cell)
	_key(KEY_C, true)
	_frame(body)
	assert_eq(body.stealth_state, MovementStep.Stealth.HIDDEN, "hidden in the sandbar's brush")
	assert_true(hud.marks.has_mark(body))
	var by_day: Array[Color] = []
	for colour: Color in hud.marks.mark_colors():
		by_day.append(colour * _tint_on(hud.marks))
	WeatherManager.sky.start_at(NIGHT_S)
	shell.tint._process(0.0)
	_frame(body)
	assert_eq(WeatherManager.phase(), DataEnums.DayPhase.NIGHT, "Noche")
	assert_not_null(shell.world_view.material, "Suave is on")
	var sprite := _sprite(body)
	assert_false(_tint_on(sprite).is_equal_approx(Color.WHITE), "the night tints the world")
	# design.md P7: Look/Sprite carries player_look.gdshader, so _filtered() would always pass on it.
	assert_true(shell.world_view.is_ancestor_of(sprite), "and Suave, on the world view, filters it")
	assert_true(hud.marks.has_mark(body), "still hidden at night")
	assert_false(_filtered(hud.marks), "Suave does not filter the mark")
	assert_false(shell.world_viewport.is_ancestor_of(hud.marks), "the mark is not in the world view")
	var at_night: Array[Color] = []
	for colour: Color in hud.marks.mark_colors():
		at_night.append(colour * _tint_on(hud.marks))
	assert_eq(at_night, by_day, "the same colours as by day")
	assert_eq(by_day.size(), 2, "the outline and the eye")


# The night tint is a CanvasModulate on the world's canvas; the body's Look/Sprite draws through
# player_look.gdshader, which multiplies its colours by the modulate it is given. So the tint reaches
# the clothing through the look's material: the sprite sits under the tint, its own modulates leave it
# alone, and the clothing the shader draws at night is the ramp colour times the tint, not the ramp
# colour. (Task 4.6's capture shows it in a window.)
func test_the_night_tint_reaches_the_clothing_through_the_looks_material() -> void:
	var shell := _shell_smooth()
	session = shell.session
	var body := session.body(CoopSession.HOST_ID)
	var sprite := _sprite(body)
	var material := sprite.material as ShaderMaterial
	assert_not_null(material, "Look/Sprite draws through a shader material")
	if material == null:
		return
	assert_eq(material.shader.resource_path, "res://scenes/art/player_look.gdshader")
	var vertex: String = material.shader.code.substr(material.shader.code.find("void vertex"))
	vertex = vertex.substr(0, vertex.find("}"))
	assert_true(vertex.contains("art_modulate = COLOR"), "the material takes the node's colour into a varying")
	assert_true(material.shader.code.contains("* art_modulate"), "and multiplies what it draws by it")
	WeatherManager.sky.start_at(NIGHT_S)
	shell.tint._process(0.0)
	assert_eq(WeatherManager.phase(), DataEnums.DayPhase.NIGHT, "Noche")
	assert_true(shell.world_view.is_ancestor_of(sprite), "the sprite is in the tinted world")
	var tint: Color = _tint_on(sprite)
	assert_false(tint.is_equal_approx(Color.WHITE), "the night tints the sprite")
	assert_eq(sprite.modulate, Color.WHITE, "nothing on the sprite undoes it")
	assert_eq(sprite.self_modulate, Color.WHITE)
	var ramps := material.get_shader_parameter(&"ramps") as Texture2D
	assert_not_null(ramps, "the clothing ramps are the material's")
	var clothing: Color = ramps.get_image().get_pixel(1, int(material.get_shader_parameter(&"slot_row")))
	assert_false((clothing * tint).is_equal_approx(clothing), "the clothing drawn at night is not the clothing by day")


# Reading the head anchor every frame must not compose again: BodyLook keeps the composed look of
# the slot it last read, and swaps it only when the body's slot changes.
func test_two_reads_of_the_head_anchor_use_one_composed_look_per_slot() -> void:
	var body := _solo(_grid(), Vector2i(20, 5))
	var look := _look(body)
	var first: ComposedLook = look.composed_look()
	assert_not_null(first)
	look.head_anchor_y()
	look.head_anchor_y()
	assert_same(look.composed_look(), first, "the same object after two reads")
	assert_same(first, LookComposer.compose((load(ART_PATH) as BodyArt).look_for_slot(0)), "and the composer's own for slot 0")
	body.look_slot = 1
	var second: ComposedLook = look.composed_look()
	assert_not_same(second, first, "another slot, another composed look")
	look.head_anchor_y()
	assert_same(look.composed_look(), second, "kept again")
