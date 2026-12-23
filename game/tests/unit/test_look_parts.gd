extends GutTest
## art-pass "Layered player look" and "Frame budget" on the shipped part sheets (task 5.3), with
## only `LookPart` and the rules of design.md C1 copied into `PoseRules`, never the composer, so it
## passes once the parts are made (task 5.6). Every part is on the 320x128 frame layout with a frame
## in every pose it is not hidden in; a part missing one is refused, naming the part and the pose;
## the bodies share one alpha mask and draw skin only in skin row 0; the clothing key colours are
## only in outfits; each part has at most 48 unique frames; and every rule-made cell keeps the
## invariant of C1 ("The invariant the tests check"). These sheets draw the solo player too.

const ROOT: String = "res://assets/art/characters"
const FIXTURE_ROOT: String = "res://tests/fixtures/art/look"
## caras-conocidas: hair_dayana, hair_el_chino and hair_papo are the companions' own heads
## (tools/art/companions.py), hairs like the rest. mono-y-pomo: item_flask_papo is Papo's flask, the
## first part on the item layer, and outfit_tracksuit is El Chino's tracksuit, the uniform recoloured.
## caras-propias: hair_alfredo, hair_marisol, hair_tania, hair_tomas, hair_yunior and hair_yusnavy are
## the other six companions' own heads, from the same tool. el-chama: body_boy and
## outfit_tee_shorts_boy are the boy's figure (Yunior's), body_man and outfit_tee_shorts shrunk by
## three torso rows, and hair_yunior is drawn on it. la-panza: body_woman_panza and
## outfit_tee_shorts_panza are the panza figure (Marisol's, seven months pregnant), body_woman and
## outfit_tee_shorts with the recipe's belly laid on, and hair_marisol is drawn on it.
## la-farera: hair_caridad is Caridad's grey bun, Dayana's rows in a grey ramp.
## pelos-ganados: hair_barba, hair_cinta_roja, hair_espendru, hair_gorra_roja and hair_yarey are won in a run.
## cada-cual-con-lo-suyo: hair_ramon to hair_novio and every outfit but the first five are what the people
## of the cays wear, drawn or cut by tools/art/companions.py.
## se-ve-el-cambio: outfit_tee_saya is what a player's woman wears, outfit_tee_shorts cut to her.
const SHIPPED: Array[String] = [
	"body_boy", "body_man", "body_woman", "body_woman_panza", "hair_0", "hair_1", "hair_2", "hair_3", "hair_4",
	"hair_5", "hair_6", "hair_7", "hair_alfredo", "hair_barba", "hair_cap", "hair_caridad", "hair_cinta_roja",
	"hair_dayana", "hair_el_chino", "hair_el_loco", "hair_espendru", "hair_eusebio", "hair_fefa", "hair_garrido",
	"hair_gorra_roja", "hair_lanchero", "hair_lanchero_rojo", "hair_marisol", "hair_mirta", "hair_novia",
	"hair_novio", "hair_papo", "hair_ramon", "hair_rosita", "hair_senora_del_cayo", "hair_suset", "hair_tania",
	"hair_tito", "hair_tomas", "hair_turista", "hair_yamile", "hair_yarey", "hair_yoyo", "hair_yunior",
	"hair_yusnavy", "item_flask_papo", "outfit_bata", "outfit_delantal", "outfit_delantal_azul", "outfit_enfermera", "outfit_farera",
	"outfit_futbol", "outfit_guayabera", "outfit_harapos", "outfit_hawaiana", "outfit_inspector", "outfit_jean",
	"outfit_lanchero", "outfit_marinera", "outfit_merolico", "outfit_mono", "outfit_novia", "outfit_pelota",
	"outfit_pescador", "outfit_sayon", "outfit_tee_saya", "outfit_tee_shorts", "outfit_tee_shorts_boy", "outfit_tee_shorts_panza",
	"outfit_tracksuit", "outfit_traje", "outfit_uniform", "outfit_vestido",
]
const BODIES: Array[String] = ["body_boy", "body_man", "body_woman", "body_woman_panza"]
## The grown bodies, which share one alpha mask.
const GROWN_BODIES: Array[String] = ["body_man", "body_woman"]
## The body every grown overlay is rimmed over (look_parts.json "over"); both grown bodies share its mask.
const OVER: String = "body_man"
## el-chama: the parts drawn on the boy's figure, and the body his overlays are rimmed over.
const BOY_PARTS: Array[String] = ["body_boy", "hair_yunior", "outfit_tee_shorts_boy"]
const BOY_OVER: String = "body_boy"
## Each boy part and the grown part it is shrunk from.
const SHRUNK_FROM: Dictionary[String, String] = {"body_boy": "body_man", "outfit_tee_shorts_boy": "outfit_tee_shorts"}
## la-panza: the parts drawn on the panza figure, the body its overlays are rimmed over, each panza part
## and the grown part its belly is laid on, and the grown body the "around" belly leaves room for.
const PANZA_PARTS: Array[String] = ["body_woman_panza", "hair_marisol", "outfit_tee_shorts_panza"]
const PANZA_OVER: String = "body_woman_panza"
const BUMPED_FROM: Dictionary[String, String] = {"body_woman_panza": "body_woman", "outfit_tee_shorts_panza": "outfit_tee_shorts"}
const PANZA_GROWN_BODY: String = "body_woman"
## Frame 0's rows where the belly stands out furthest in profile, and how far.
const BELLY_ROWS: Array[int] = [22, 23, 24]
const BELLY_PX: int = 2
const CELL: Vector2i = Vector2i(32, 32)
const SKIN_ROW_REFERENCE: int = 0
## Body colours that are never skin (design.md C1 D7): pupils and outline, whites, underwear and
## top shading.
const NOT_SKIN: PackedStringArray = ["000000", "ffffff", "9badb7", "595652"]


func _catalog(root: String = ROOT) -> ContentCatalog:
	return ContentCatalog.new(root, {&"parts": LookPart})


func _part(id: String, root: String = ROOT) -> LookPart:
	return _catalog(root).get_entry(&"parts", StringName(id)) as LookPart


func _image(part: LookPart) -> Image:
	var image: Image = part.sheet.get_image()
	if image.get_format() != Image.FORMAT_RGBA8:
		image.convert(Image.FORMAT_RGBA8)
	return image


func _tuning() -> ArtTuning:
	return ArtTuning.standard()


func _ramp_row(ramps: Texture2D, row: int) -> Dictionary:
	var image: Image = ArtChecks.read_png(ramps.resource_path)
	var keys: Dictionary = {}
	for shade: int in image.get_width():
		keys[ArtChecks.rgb_key(image.get_pixel(shade, row))] = true
	return keys


func _colours(image: Image) -> Dictionary:
	var keys: Dictionary = {}
	for y: int in image.get_height():
		for x: int in image.get_width():
			var color: Color = image.get_pixel(x, y)
			if color.a8 > 0:
				keys[ArtChecks.rgb_key(color)] = true
	return keys


func test_the_shipped_parts_are_four_bodies_forty_one_hairs_an_item_and_twenty_five_outfits() -> void:
	var ids: Array[String] = []
	for id: StringName in _catalog().list_ids(&"parts"):
		ids.append(String(id))
	assert_eq(ids, SHIPPED)


func test_each_part_is_a_frame_layout_sheet_with_a_frame_in_every_pose() -> void:
	for id: String in SHIPPED:
		var part: LookPart = _part(id)
		assert_not_null(part, id)
		if part == null:
			continue
		assert_eq(String(part.id), id, "%s: its id is its file name" % id)
		assert_false(part.name_es.is_empty(), "%s has a Spanish name" % id)
		assert_eq(part.sheet.get_size(), Vector2(320.0, 128.0), id)
		assert_eq(part.hidden_in, [] as Array[StringName], "%s: no part ships hidden in a pose" % id)
		assert_eq(part.problems(), PackedStringArray(), id)
		var image: Image = _image(part)
		for family: StringName in PoseRules.FAMILIES:
			for cell: Vector2i in PoseRules.cells(family):
				assert_false(image.get_region(Rect2i(cell * CELL, CELL)).is_invisible(), "%s: %s cell %s has a frame" % [id, family, cell])


func test_the_layers_are_body_outfit_hair_and_item() -> void:
	for id: String in SHIPPED:
		var part: LookPart = _part(id)
		var expected: LookPart.Layer = LookPart.Layer.HAIR
		if id.begins_with("body_"):
			expected = LookPart.Layer.BODY
		elif id.begins_with("outfit_"):
			expected = LookPart.Layer.OUTFIT
		elif id.begins_with("item_"):
			expected = LookPart.Layer.ITEM
		assert_eq(part.layer, expected, id)


func test_a_hair_with_an_empty_crouch_cell_is_refused_naming_the_part_and_the_pose() -> void:
	var holes: LookPart = _part("hair_holes", FIXTURE_ROOT)
	assert_not_null(holes)
	var problems: PackedStringArray = holes.problems()
	assert_eq(problems.size(), 1, str(problems))
	if problems.size() > 0:
		assert_string_contains(problems[0], "hair_holes")
		assert_string_contains(problems[0], "crouch")
	assert_eq(_part("hair_0", FIXTURE_ROOT).problems(), PackedStringArray(), "the whole fixture hair passes")


func test_a_part_hidden_in_a_pose_must_leave_those_cells_empty() -> void:
	var hair: LookPart = _part("hair_0", FIXTURE_ROOT).duplicate() as LookPart
	hair.hidden_in = [&"swim"] as Array[StringName]
	var problems: PackedStringArray = hair.problems()
	assert_eq(problems.size(), 1, str(problems))
	if problems.size() > 0:
		assert_string_contains(problems[0], "hair_0")
		assert_string_contains(problems[0], "swim")


func test_the_grown_bodies_share_one_alpha_mask() -> void:
	var man: Image = _image(_part(GROWN_BODIES[0]))
	var woman: Image = _image(_part(GROWN_BODIES[1]))
	var differing: Array[Vector2i] = []
	for y: int in man.get_height():
		for x: int in man.get_width():
			if (man.get_pixel(x, y).a8 > 0) != (woman.get_pixel(x, y).a8 > 0):
				differing.append(Vector2i(x, y))
	assert_eq(differing.size(), 0, "first differing pixels: %s" % str(differing.slice(0, 5)))


func test_the_bodies_draw_skin_only_in_skin_row_0() -> void:
	var tuning: ArtTuning = _tuning()
	var reference: Dictionary = _ramp_row(tuning.skin_ramps, SKIN_ROW_REFERENCE)
	var allowed: Dictionary = reference.duplicate()
	for hex: String in NOT_SKIN:
		allowed[ArtChecks.rgb_key(Color.html(hex))] = true
	for id: String in BODIES:
		var colours: Dictionary = _colours(_image(_part(id)))
		var stray: PackedStringArray = []
		for key: int in colours:
			if not allowed.has(key):
				stray.append(ArtChecks.hex(ArtChecks.key_color(key)))
		assert_eq(stray, PackedStringArray(), "%s: colours outside skin row 0 and the non-skin set" % id)
		for key: int in reference:
			assert_true(colours.has(key), "%s draws skin row 0's %s" % [id, ArtChecks.hex(ArtChecks.key_color(key))])


func test_the_clothing_key_colours_appear_only_in_outfits() -> void:
	var key: Dictionary = _ramp_row(_tuning().player_ramps, PaletteSwap.KEY_ROW)
	for id: String in SHIPPED:
		var colours: Dictionary = _colours(_image(_part(id)))
		var keyed: int = 0
		for colour: int in colours:
			if key.has(colour):
				keyed += 1
		# art-guardacostas D2: the soldiers' uniform is drawn in palette olives, with no slot to colour.
		if id == "outfit_uniform":
			assert_eq(keyed, 0, "%s is drawn in olives, not the key ramp" % id)
		elif id.begins_with("outfit_"):
			assert_gt(keyed, 0, "%s draws its clothing in the key ramp" % id)
		else:
			assert_eq(keyed, 0, "%s has no key colour" % id)


func test_each_part_has_at_most_48_unique_frames() -> void:
	var budget: int = _tuning().max_character_frames
	for id: String in SHIPPED:
		var count: int = ArtChecks.unique_cells(_image(_part(id)), CELL)
		assert_lte(count, budget, "%s has %d unique frames" % [id, count])
		assert_gt(count, 0, id)


func test_every_made_cell_keeps_the_pose_invariant() -> void:
	var outline: Dictionary = ArtChecks.palette_from_colors(_tuning().outline_colors)
	var body: Image = _image(_part(OVER))
	var boy_body: Image = _image(_part(BOY_OVER))
	var panza_body: Image = _image(_part(PANZA_OVER))
	for id: String in SHIPPED:
		var part: LookPart = _part(id)
		var figure_body: Image = boy_body if part.figure == LookPart.BOY else (panza_body if part.figure == LookPart.PANZA else body)
		var over: Image = null if part.layer == LookPart.Layer.BODY else figure_body
		var exempt: Dictionary = PoseRules.fix_pixels(id) if part.layer == LookPart.Layer.BODY else {}
		var problems: PackedStringArray = PoseRules.invariant_problems(_image(part), id, outline, over, exempt, part.figure)
		assert_eq(problems.size(), 0, "%s: %s" % [id, str(problems.slice(0, 4))])


func test_each_part_names_its_figure() -> void:
	for id: String in SHIPPED:
		var expected: StringName = LookPart.BOY if BOY_PARTS.has(id) else (LookPart.PANZA if PANZA_PARTS.has(id) else &"")
		assert_eq(_part(id).figure, expected, "%s is drawn on figure \"%s\"" % [id, expected])


func test_the_boy_parts_are_the_grown_ones_shrunk() -> void:
	var outline: Dictionary = ArtChecks.palette_from_colors(_tuning().outline_colors)
	var boy_body: Image = _image(_part(BOY_OVER))
	for id: String in SHRUNK_FROM:
		var over: Image = null if _part(id).layer == LookPart.Layer.BODY else boy_body
		var problems: PackedStringArray = PoseRules.shrink_problems(_image(_part(id)), _image(_part(SHRUNK_FROM[id])), id, outline, over)
		assert_eq(problems.size(), 0, "%s from %s: %s" % [id, SHRUNK_FROM[id], str(problems.slice(0, 4))])


func test_the_boy_stands_three_rows_shorter_on_the_same_feet() -> void:
	var boy: Image = _image(_part(BOY_OVER))
	var man: Image = _image(_part(OVER))
	for row: int in 3:
		for column: int in 6:
			var cell: Vector2i = Vector2i(column, row) * CELL
			var boy_rows: Vector2i = _opaque_rows(boy.get_region(Rect2i(cell, CELL)))
			var man_rows: Vector2i = _opaque_rows(man.get_region(Rect2i(cell, CELL)))
			assert_eq(boy_rows.x, man_rows.x + PoseRules.BOY_SHRINK_ROWS.size(), "walk cell %s: his head starts 3 rows lower" % Vector2i(column, row))
			assert_eq(boy_rows.y, man_rows.y, "walk cell %s: on the same feet" % Vector2i(column, row))


func test_the_invariant_tells_the_figures_apart() -> void:
	var outline: Dictionary = ArtChecks.palette_from_colors(_tuning().outline_colors)
	var grown_on_boy: PackedStringArray = PoseRules.invariant_problems(_image(_part("hair_0")), "hair_0", outline, _image(_part(BOY_OVER)), {}, LookPart.BOY)
	assert_gt(grown_on_boy.size(), 0, "a grown hair breaks the boy's rules")
	var boy_on_grown: PackedStringArray = PoseRules.invariant_problems(_image(_part("hair_yunior")), "hair_yunior", outline, _image(_part(OVER)))
	assert_gt(boy_on_grown.size(), 0, "the boy's head breaks the grown rules")
	var exempt: Dictionary = PoseRules.fix_pixels(PANZA_OVER)
	var panza_on_grown: PackedStringArray = PoseRules.invariant_problems(_image(_part(PANZA_OVER)), PANZA_OVER, outline, null, exempt)
	assert_gt(panza_on_grown.size(), 0, "the panza body breaks the grown crouch")
	var grown_on_panza: PackedStringArray = PoseRules.invariant_problems(_image(_part("body_woman")), "body_woman", outline, null, PoseRules.fix_pixels("body_woman"), LookPart.PANZA)
	assert_gt(grown_on_panza.size(), 0, "a grown body breaks the panza crouch")


func test_the_panza_parts_are_the_grown_ones_with_the_recipes_belly() -> void:
	var outline: Dictionary = ArtChecks.palette_from_colors(_tuning().outline_colors)
	var grown_body: Image = _image(_part(PANZA_GROWN_BODY))
	for id: String in BUMPED_FROM:
		var bump: Dictionary = PoseRules.bump_of(id)
		assert_true(bump.has(1), "%s: the recipe lays a belly in profile" % id)
		var problems: PackedStringArray = PoseRules.bump_problems(_image(_part(id)), _image(_part(BUMPED_FROM[id])), grown_body, id, outline, bump)
		assert_eq(problems.size(), 0, "%s on %s: %s" % [id, BUMPED_FROM[id], str(problems.slice(0, 4))])


func test_the_belly_stands_out_in_front_of_her_in_profile() -> void:
	var panza: Image = _image(_part(PANZA_OVER))
	var woman: Image = _image(_part(PANZA_GROWN_BODY))
	for column: int in [0, 3]:
		var cell: Vector2i = Vector2i(column, 1) * CELL
		for y: int in BELLY_ROWS:
			assert_eq(_front(panza, cell, y), _front(woman, cell, y) + BELLY_PX, "walk cell %s row %d: the belly %d px out in front" % [Vector2i(column, 1), y, BELLY_PX])
		var panza_rows: Vector2i = _opaque_rows(panza.get_region(Rect2i(cell, CELL)))
		var woman_rows: Vector2i = _opaque_rows(woman.get_region(Rect2i(cell, CELL)))
		assert_eq(panza_rows, woman_rows, "walk cell %s: the same head and feet" % Vector2i(column, 1))
	var back: Rect2i = Rect2i(Vector2i(0, 2) * CELL, Vector2i(6, 1) * CELL)
	assert_eq(panza.get_region(back).get_data(), woman.get_region(back).get_data(), "from behind she is the grown woman")


# The rightmost opaque column of row `y` of the cell at `cell` (the front, facing right); -1 for none.
func _front(image: Image, cell: Vector2i, y: int) -> int:
	for x: int in range(CELL.x - 1, -1, -1):
		if image.get_pixel(cell.x + x, cell.y + y).a8 > 0:
			return x
	return -1


# The first and last rows (y) holding an opaque pixel of a cell.
func _opaque_rows(image: Image) -> Vector2i:
	var first: int = -1
	var last: int = -1
	for y: int in image.get_height():
		for x: int in image.get_width():
			if image.get_pixel(x, y).a8 > 0:
				if first < 0:
					first = y
				last = y
				break
	return Vector2i(first, last)


func test_the_invariant_catches_a_broken_cell() -> void:
	# The check can fail: a made crouch cell with one pixel moved off the rule's mask.
	var outline: Dictionary = ArtChecks.palette_from_colors(_tuning().outline_colors)
	var image: Image = _image(_part("hair_0"))
	var broken: Image = image.duplicate() as Image
	var cell: Vector2i = Vector2i(6, 0) * CELL
	broken.set_pixelv(cell + Vector2i(0, 0), Color.BLACK)
	var problems: PackedStringArray = PoseRules.invariant_problems(broken, "hair_0", outline, _image(_part(OVER)))
	assert_gt(problems.size(), 0)
	if problems.size() > 0:
		assert_string_contains(problems[0], "hair_0")
		assert_string_contains(problems[0], "(6, 0)")
