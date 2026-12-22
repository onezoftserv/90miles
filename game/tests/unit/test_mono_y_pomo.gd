extends GutTest
## mono-y-pomo (art-pass "Companions read as themselves"): El Chino wears a tracksuit of his own and
## Papo carries his dented flask (el pomo) at his left hip, the first part on the item layer. The
## tracksuit is the soldiers' uniform cut, recoloured by tools/art/companions.py to the clothing key
## ramp with white trim and white sneakers, so it takes his purple and keeps no olive. Both show in
## every pose a companion is drawn in: standing (also the portrait), seated on the deck, swimming,
## downed and dead. Nobody else wears them. Drawing only; the solo cases are in
## test_mono_y_pomo_solo.gd.

## Standing (also the portrait), seated on the deck and swimming (a-bordo's two poses), downed and dead.
const POSES: Array[StringName] = [&"idle_down", &"crouch_down", &"swim_down", &"downed", &"dead"]
const ROOT: String = "res://assets/art/characters"
const PLAYER_LOOKS: String = "res://assets/art/characters/looks/"
const NPC_LOOKS: String = "res://scenes/npc/looks/"
const CELL: Vector2i = Vector2i(32, 32)
const CHINO: StringName = &"el_chino"
const PAPO: StringName = &"papo"
const TRACKSUIT: StringName = &"outfit_tracksuit"
const FLASK: StringName = &"item_flask_papo"
const UNIFORM: StringName = &"outfit_uniform"
const OVERALLS: StringName = &"outfit_mono"
const TEE: StringName = &"outfit_tee_shorts"
## Of the tracksuit's coloured pixels in a pose, at least this share differs from a soldier's frame
## at the same place: the cut is the uniform's, the colours are not.
const APART_FROM_SOLDIERS_MIN: float = 0.9
## The uniform's olive greens (art-guardacostas D2). Its boots' navy, #222034, is also the line of
## most clothing ramps (El Chino's included) and of his cap's band, so it is not the uniform's own.
const OLIVE: PackedStringArray = ["8f974a", "4b692f", "524b24", "323c39"]
## PaletteSwap writes a ramp colour through floats, so a swapped channel may land 1/255 off.
const SWAP_TOLERANCE: float = 1.5 / 255.0


func before_each() -> void:
	LookComposer.clear_cache()


func after_all() -> void:
	LookComposer.clear_cache()


func _image(texture: Texture2D) -> Image:
	var image: Image = texture.get_image()
	if image.get_format() != Image.FORMAT_RGBA8:
		image.convert(Image.FORMAT_RGBA8)
	return image


func _catalog() -> ContentCatalog:
	return ContentCatalog.new(ROOT, {&"parts": LookPart})


func _part(id: StringName) -> LookPart:
	return _catalog().get_entry(&"parts", id) as LookPart


# The template's region of frame 0 of `animation` (the same cells for every look).
func _region(animation: StringName) -> Rect2i:
	var atlas := BodyArt.standard().frames.get_frame_texture(animation, 0) as AtlasTexture
	return Rect2i(atlas.region)


# The opaque pixels of `part` in frame 0 of `animation`, as frame-local positions with colours.
func _part_pixels(part: StringName, animation: StringName) -> Dictionary[Vector2i, Color]:
	var sheet: Image = _image(_part(part).sheet)
	var region: Rect2i = _region(animation)
	var pixels: Dictionary[Vector2i, Color] = {}
	for y: int in region.size.y:
		for x: int in region.size.x:
			var texel: Color = sheet.get_pixel(region.position.x + x, region.position.y + y)
			if texel.a8 > 0:
				pixels[Vector2i(x, y)] = texel
	return pixels


# The same NPC look with other parts, for the before-and-after comparison.
func _with(look: NpcLookData, outfit: StringName, item: StringName) -> NpcLookData:
	var other := look.duplicate() as NpcLookData
	other.look = look.look.duplicate() as PlayerLookData
	other.look.outfit_id = outfit
	other.look.item_id = item
	return other


func _near(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) <= SWAP_TOLERANCE and absf(a.g - b.g) <= SWAP_TOLERANCE and absf(a.b - b.b) <= SWAP_TOLERANCE and a.a8 == b.a8


# The clothing key ramp mapped to `look`'s own shades.
func _swap(look: NpcLookData) -> Dictionary[int, Color]:
	var key: Image = ArtTuning.standard().player_ramps.get_image()
	var swap: Dictionary[int, Color] = {}
	for shade: int in PaletteSwap.SHADES:
		swap[PaletteSwap.rgb_key(key.get_pixel(shade, PaletteSwap.KEY_ROW))] = look.clothing[shade]
	return swap


func _colours(image: Image) -> Dictionary[int, bool]:
	var keys: Dictionary[int, bool] = {}
	for y: int in image.get_height():
		for x: int in image.get_width():
			if image.get_pixel(x, y).a8 > 0:
				keys[PaletteSwap.rgb_key(image.get_pixel(x, y))] = true
	return keys


func _looks_in(folder: String) -> Dictionary[String, Resource]:
	var found: Dictionary[String, Resource] = {}
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".tres"):
			found[file] = load(folder.path_join(file))
	return found


func test_el_chino_wears_the_tracksuit_and_papo_carries_the_flask() -> void:
	var chino := NpcLookData.of(CHINO)
	var papo := NpcLookData.of(PAPO)
	assert_eq(chino.look.outfit_id, TRACKSUIT, "El Chino wears his tracksuit")
	assert_eq(chino.look.hair_id, &"hair_el_chino", "under his own cap")
	assert_eq(chino.look.item_id, &"", "and carries nothing")
	assert_eq(papo.look.item_id, FLASK, "Papo carries his flask")
	assert_eq(papo.look.outfit_id, OVERALLS, "in his mechanic's overalls (cada-cual-con-lo-suyo)")
	assert_eq(papo.look.hair_id, &"hair_papo")
	for look: NpcLookData in [chino, papo]:
		assert_eq(LookComposer.compose(look.look).fallbacks, PackedStringArray(), "%s composes with every part" % look.look.id)
	assert_eq(_part(TRACKSUIT).layer, LookPart.Layer.OUTFIT)
	assert_eq(_part(FLASK).layer, LookPart.Layer.ITEM, "the first part on the item layer")
	for id: StringName in [TRACKSUIT, FLASK]:
		assert_eq(_part(id).problems(), PackedStringArray(), "%s has a frame in every pose" % id)
		assert_false(_part(id).name_es.is_empty() or _part(id).name_en.is_empty(), "%s is named in both languages" % id)


func test_every_pose_shows_papos_whole_flask() -> void:
	var papo := NpcLookData.of(PAPO)
	var without: NpcLookData = _with(papo, papo.look.outfit_id, &"")
	for animation: StringName in POSES:
		var image: Image = _image(NpcLookData.pose_frame_of(PAPO, animation))
		var pixels: Dictionary[Vector2i, Color] = _part_pixels(FLASK, animation)
		assert_gt(pixels.size(), 0, "the flask is drawn in %s" % animation)
		var wrong: int = 0
		for at: Vector2i in pixels:
			if image.get_pixelv(at) != pixels[at]:
				wrong += 1
		assert_eq(wrong, 0, "%s shows every pixel of the flask, in its own colours" % animation)
		assert_false(image.get_data() == _image(without.frame(animation)).get_data(), "%s differs from Papo without it" % animation)


func test_every_pose_shows_el_chinos_tracksuit_in_his_colours() -> void:
	var chino := NpcLookData.of(CHINO)
	var swap: Dictionary[int, Color] = _swap(chino)
	var before: NpcLookData = _with(chino, TEE, &"")
	for animation: StringName in POSES:
		var image: Image = _image(NpcLookData.pose_frame_of(CHINO, animation))
		var suit: Dictionary[Vector2i, Color] = _part_pixels(TRACKSUIT, animation)
		var head: Dictionary[Vector2i, Color] = _part_pixels(&"hair_el_chino", animation)
		assert_gt(suit.size(), 0, "the tracksuit is drawn in %s" % animation)
		var shown: int = 0
		var wrong: int = 0
		var white: int = 0
		for at: Vector2i in suit:
			if head.has(at):
				continue
			shown += 1
			var key: int = PaletteSwap.rgb_key(suit[at])
			var expected: Color = swap[key] if swap.has(key) else suit[at]
			if not _near(image.get_pixelv(at), expected):
				wrong += 1
			if image.get_pixelv(at) == Color.WHITE:
				white += 1
		assert_gt(shown, 0, animation)
		assert_eq(wrong, 0, "%s shows the tracksuit in his own shades wherever his cap leaves it" % animation)
		assert_gt(white, 0, "%s shows the white trim or sneakers" % animation)
		assert_false(image.get_data() == _image(before.frame(animation)).get_data(), "%s differs from his old tee and shorts" % animation)


func test_the_tracksuit_keeps_no_olive_and_reads_apart_from_the_soldiers() -> void:
	var uniform: Dictionary[int, bool] = _colours(_image(_part(UNIFORM).sheet))
	var olive: Dictionary[int, bool] = {}
	for hex: String in OLIVE:
		olive[PaletteSwap.rgb_key(Color.html(hex))] = true
		assert_true(uniform.has(PaletteSwap.rgb_key(Color.html(hex))), "#%s is a colour of the uniform" % hex)
	var key: Image = ArtTuning.standard().player_ramps.get_image()
	var keys: Dictionary[int, bool] = {}
	for shade: int in PaletteSwap.SHADES:
		keys[PaletteSwap.rgb_key(key.get_pixel(shade, PaletteSwap.KEY_ROW))] = true
	var soldiers: Array[PlayerLookData] = GuardacostasArt.standard().soldier_looks
	assert_eq(soldiers.size(), 3, "three soldiers")
	for animation: StringName in POSES:
		var image: Image = _image(NpcLookData.pose_frame_of(CHINO, animation))
		for colour: int in _colours(image):
			assert_false(olive.has(colour), "%s keeps no colour of the uniform" % animation)
			assert_false(keys.has(colour), "%s keeps no key-ramp colour" % animation)
		var suit: Dictionary[Vector2i, Color] = _part_pixels(TRACKSUIT, animation)
		for soldier: PlayerLookData in soldiers:
			var other: Image = _image(LookComposer.compose(soldier).frames.get_frame_texture(animation, 0))
			var coloured: int = 0
			var differing: int = 0
			for at: Vector2i in suit:
				if suit[at] == Color.BLACK:
					continue
				coloured += 1
				if image.get_pixelv(at) != other.get_pixelv(at):
					differing += 1
			var share: float = float(differing) / float(maxi(coloured, 1))
			assert_gte(share, APART_FROM_SOLDIERS_MIN, "%s and %s in %s: %.2f of the suit differs" % [CHINO, soldier.id, animation, share])


func test_no_one_else_wears_the_tracksuit_or_the_flask() -> void:
	var looks: Dictionary[String, Resource] = _looks_in(PLAYER_LOOKS)
	assert_gt(looks.size(), 0, "player and soldier looks found")
	for file: String in looks:
		var look := looks[file] as PlayerLookData
		assert_ne(look.outfit_id, TRACKSUIT, "%s keeps its own clothes" % file)
		assert_ne(look.item_id, FLASK, "%s carries no flask" % file)
	var npcs: Dictionary[String, Resource] = _looks_in(NPC_LOOKS)
	assert_gt(npcs.size(), 2, "other NPC looks found")
	for file: String in npcs:
		var npc := npcs[file] as NpcLookData
		var owner: StringName = StringName(file.get_basename())
		if owner != CHINO:
			assert_ne(npc.look.outfit_id, TRACKSUIT, "%s keeps its own clothes" % file)
		if owner != PAPO:
			assert_ne(npc.look.item_id, FLASK, "%s carries no flask" % file)


func test_the_flask_hangs_at_his_left_hip_below_the_hands() -> void:
	# From the front his left hip is on the viewer's right; the flask starts under the hands' row
	# and ends above the feet, so it never covers his head, his hands or his shoes.
	var standing: Dictionary[Vector2i, Color] = _part_pixels(FLASK, &"idle_down")
	var body: Dictionary[Vector2i, Color] = _part_pixels(&"body_man", &"idle_down")
	var feet: int = 0
	for at: Vector2i in body:
		feet = maxi(feet, at.y)
	for at: Vector2i in standing:
		assert_gt(at.x, CELL.x / 2, "on the viewer's right from the front")
		assert_true(at.y >= 23 and at.y < feet - 2, "at the hip: %s" % at)
