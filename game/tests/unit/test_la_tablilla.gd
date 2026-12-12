extends GutTest
## la-tablilla (art-pass "A companion's status drawn on its figure"): a companion status may name an
## overlay frame, drawn over the companion's standing figure while the status holds. Dayana's broken
## ankle (`tobillo`) draws her splint: a driftwood slat along her right shin and a rag round her
## ankle, in master palette colours, on her leg rows, keeping her figure's black outline closed. The
## companion body draws it from its synced statuses (so every peer draws the same), takes it off on
## the cure, flips it with her and lays it down with her when she dies; her standing figure shows it
## before she joins. Drawing only. The 1-player shell case is test_la_tablilla_solo.gd, the client
## case test_la_tablilla_net.gd.

const NPC_SCENE: PackedScene = preload("res://scenes/npc/npc.tscn")
const DAYANA: StringName = &"dayana"
const PAPO: StringName = &"papo"
const TOBILLO: StringName = &"tobillo"
const SPLINT_PATH: String = "res://assets/art/characters/status/splint_dayana.png"
const ROOT: String = "res://assets/art/characters"
const CELL: Vector2i = Vector2i(32, 32)
## The rows of her standing frame the splint may draw on: her shins, ankles and the row under them.
const FIRST_ROW: int = 26
const LAST_ROW: int = 30
## Her right leg in the image (the image's left half).
const LAST_COLUMN: int = 15


func _npc(id: StringName) -> NpcData:
	return GameState.content.get_entry(&"npcs", id) as NpcData


func _status(id: StringName, status_id: StringName) -> CompanionStatusData:
	for status: CompanionStatusData in _npc(id).companion.statuses:
		if status.id == status_id:
			return status
	return null


# A texture's image in RGBA8.
func _image(texture: Texture2D) -> Image:
	var image: Image = texture.get_image()
	if image.get_format() != Image.FORMAT_RGBA8:
		image.convert(Image.FORMAT_RGBA8)
	return image


# `under` with every opaque pixel of `over` laid on it, as the overlay sprite draws.
func _laid(under: Image, over: Image) -> Image:
	var out: Image = under.duplicate() as Image
	for y: int in over.get_height():
		for x: int in over.get_width():
			if over.get_pixel(x, y).a8 > 0:
				out.set_pixel(x, y, over.get_pixel(x, y))
	return out


func _opaque(image: Image) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	for y: int in image.get_height():
		for x: int in image.get_width():
			if image.get_pixel(x, y).a8 > 0:
				found.append(Vector2i(x, y))
	return found


func _body(id: StringName) -> CompanionBody:
	var body := CompanionBody.make(id, String(id).capitalize(), Vector2.ZERO, GameState.content)
	add_child_autofree(body)
	return body


func test_her_broken_ankle_names_the_splint() -> void:
	var tobillo := _status(DAYANA, TOBILLO)
	assert_not_null(tobillo, "Dayana's broken ankle")
	if tobillo == null:
		return
	assert_not_null(tobillo.overlay, "draws an overlay")
	if tobillo.overlay != null:
		assert_eq(tobillo.overlay.resource_path, SPLINT_PATH)
		assert_eq(Vector2i(tobillo.overlay.get_size()), CELL, "a frame the size of her standing frame")
	assert_true(_npc(DAYANA).companion.initial_status_ids.has(TOBILLO), "she joins with it")
	# Every status that draws, in any NPC, draws a frame the size of a figure's cell.
	for id: StringName in GameState.content.list_ids(&"npcs"):
		var npc := _npc(id)
		if npc == null or npc.companion == null:
			continue
		for status: CompanionStatusData in npc.companion.statuses:
			if status.overlay != null:
				assert_eq(Vector2i(status.overlay.get_size()), CELL, "%s %s" % [id, status.id])


func test_the_splint_lies_on_her_legs_in_palette_colours_and_keeps_her_outline_closed() -> void:
	var frame: Image = _image(NpcLookData.frame_of(DAYANA))
	var splint: Image = ArtChecks.read_png(SPLINT_PATH)
	assert_not_null(splint)
	if splint == null:
		return
	assert_eq(splint.get_size(), frame.get_size(), "laid on her standing frame cell for cell")
	var drawn: Array[Vector2i] = _opaque(splint)
	assert_eq(drawn.size(), 13, "a slat, its edge and a rag")
	var away: Array[Vector2i] = []
	for at: Vector2i in drawn:
		var touches: bool = frame.get_pixelv(at).a8 > 0
		for step: Vector2i in ArtChecks.NEIGHBOURS:
			var next: Vector2i = at + step
			if Rect2i(Vector2i.ZERO, frame.get_size()).has_point(next) and frame.get_pixelv(next).a8 > 0:
				touches = true
		if not touches or at.y < FIRST_ROW or at.y > LAST_ROW or at.x > LAST_COLUMN:
			away.append(at)
	assert_eq(away, [] as Array[Vector2i], "every pixel on her right leg's rows, touching her figure")
	var tuning: ArtTuning = ArtTuning.standard()
	var palette: Dictionary = ArtChecks.palette_from_image(ArtChecks.read_png(tuning.master_palette.resource_path))
	assert_eq(ArtChecks.check_palette(SPLINT_PATH, splint, palette), PackedStringArray())
	assert_eq(ArtChecks.check_alpha(SPLINT_PATH, splint, palette), PackedStringArray())
	var laid: Image = _laid(frame, splint)
	var outline: Dictionary = ArtChecks.family_outline(ROOT.path_join("look.png"), tuning.outline_colors)
	assert_eq(ArtChecks.check_outline("dayana splinted", laid, outline, CELL, ArtChecks.family_rule(ROOT.path_join("look.png"))), PackedStringArray(),
			"her splinted figure keeps a closed black outline")
	var changed: int = 0
	for at: Vector2i in drawn:
		if laid.get_pixelv(at) != frame.get_pixelv(at):
			changed += 1
	assert_eq(changed, drawn.size(), "every pixel it draws shows")


func test_a_companion_body_shows_the_splint_while_the_status_holds() -> void:
	var body := _body(DAYANA)
	assert_not_null(body.sprite)
	if body.sprite == null:
		return
	assert_true(StatusOverlays.shows(body.sprite, TOBILLO), "she joins with the splint on")
	var layer := StatusOverlays.layer_of(body.sprite, TOBILLO)
	assert_same(layer.texture, _status(DAYANA, TOBILLO).overlay)
	assert_eq(layer.offset, body.sprite.offset, "laid on her frame")
	assert_eq(layer.centered, body.sprite.centered)
	assert_eq(layer.texture_filter, body.sprite.texture_filter, "pixel-exact like her")
	assert_eq(layer.position, Vector2.ZERO)
	body.statuses = PackedStringArray()
	assert_false(StatusOverlays.shows(body.sprite, TOBILLO), "cured, it comes off")
	assert_same(StatusOverlays.layer_of(body.sprite, TOBILLO), layer, "kept, hidden")
	body.statuses = PackedStringArray([String(TOBILLO)])
	assert_true(StatusOverlays.shows(body.sprite, TOBILLO), "and back if the status is back")
	assert_eq(body.sprite.get_child_count(), 1, "one overlay, never doubled")


func test_the_splint_turns_and_falls_with_her() -> void:
	var body := _body(DAYANA)
	if body.sprite == null:
		fail_test("no figure")
		return
	var layer := StatusOverlays.layer_of(body.sprite, TOBILLO)
	body.facing_left = true
	assert_true(body.sprite.flip_h)
	assert_true(layer.flip_h, "flipped with her")
	body.facing_left = false
	assert_false(layer.flip_h)
	body.alive = false
	assert_almost_eq(layer.get_global_transform().get_rotation(), -PI / 2.0, 0.001, "dead, it lies on its side with her")
	assert_eq(layer.get_parent(), body.sprite, "and greys with her figure")
	assert_ne(body.sprite.modulate, Color.WHITE)


func test_a_status_without_an_overlay_draws_nothing() -> void:
	var papo := _body(PAPO)
	if papo.sprite != null:
		assert_eq(papo.sprite.get_child_count(), 0, "Papo draws nothing over his figure")
	var plain := CompanionStatusData.new()
	plain.id = &"plain"
	var sprite := Sprite2D.new()
	add_child_autofree(sprite)
	StatusOverlays.draw(sprite, [plain] as Array[CompanionStatusData], PackedStringArray(["plain"]))
	assert_eq(sprite.get_child_count(), 0, "a status with no overlay")
	var drawn := CompanionStatusData.new()
	drawn.id = &"drawn"
	drawn.overlay = _status(DAYANA, TOBILLO).overlay
	StatusOverlays.draw(sprite, [drawn] as Array[CompanionStatusData], PackedStringArray())
	assert_eq(sprite.get_child_count(), 0, "an inactive status makes no sprite")
	StatusOverlays.draw(null, [drawn] as Array[CompanionStatusData], PackedStringArray(["drawn"]))
	assert_false(StatusOverlays.shows(null, &"drawn"), "no figure, nothing drawn")


func test_her_standing_figure_shows_the_splint_before_she_joins() -> void:
	var standing := NPC_SCENE.instantiate() as NpcBody
	standing.setup(_npc(DAYANA), null)
	add_child_autofree(standing)
	assert_not_null(standing.sprite)
	if standing.sprite != null:
		assert_true(StatusOverlays.shows(standing.sprite, TOBILLO), "found splinting her own ankle")
	var papo := NPC_SCENE.instantiate() as NpcBody
	papo.setup(_npc(PAPO), null)
	add_child_autofree(papo)
	if papo.sprite != null:
		assert_eq(papo.sprite.get_child_count(), 0, "Papo stands as he is")
