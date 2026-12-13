extends GutTest
## caras-propias (art-pass "Every companion reads as themselves"): the other six companions,
## Yusnavy, Tania, Marisol, Alfredo, Tomás and Yunior, wear heads of their own
## (tools/art/companions.py) instead of the players' pack heads and the soldiers' cap, and the
## clothing of all nine companions reads apart from the four player slots, the soldiers' olive and
## each other. So the figure on an island, the portrait in the talk panel (the standing frame), the
## seated figure on a deck and the swimmer read as that companion and as nobody else. Drawing only:
## a solo player, offline, meets Yunior drawn the same way (the last case).

## Each of the six's own head part.
const HEADS: Dictionary[StringName, StringName] = {
	&"yusnavy": &"hair_yusnavy", &"tania": &"hair_tania", &"marisol": &"hair_marisol",
	&"alfredo": &"hair_alfredo", &"tomas": &"hair_tomas", &"yunior": &"hair_yunior",
}
## The pack heads they wore before this change (hair_cap is the soldiers' olive cap).
const GENERIC_HEADS: Dictionary[StringName, StringName] = {
	&"yusnavy": &"hair_cap", &"tania": &"hair_6", &"marisol": &"hair_2",
	&"alfredo": &"hair_0", &"tomas": &"hair_cap", &"yunior": &"hair_2",
}
## caras-conocidas's three, held to the same rules beside the six.
const EARLIER_HEADS: Dictionary[StringName, StringName] = {&"papo": &"hair_papo", &"dayana": &"hair_dayana", &"el_chino": &"hair_el_chino"}
## Standing (also the portrait), seated on the deck and swimming (a-bordo's two poses), downed and dead.
const POSES: Array[StringName] = [&"idle_down", &"crouch_down", &"swim_down", &"downed", &"dead"]
const ROOT: String = "res://assets/art/characters"
const PLAYER_LOOKS: String = "res://assets/art/characters/looks/"
const NPC_LOOKS: String = "res://scenes/npc/looks/"
const CELL: Vector2i = Vector2i(32, 32)
## Of the pixels a companion's own head part draws in a pose, at least this share differs from any
## other look's frame at the same place (the outline ring around a head is often shared).
const HEAD_APART_MIN: float = 0.5
## Highlight and base: the two shades that make a clothing colour read.
const READING_SHADES: int = 2
const BASE_SHADE: int = 1
const YUNIOR: StringName = &"yunior"

var rig: PeopleRig = PeopleRig.new(self, "test_caras_propias")


func before_each() -> void:
	LookComposer.clear_cache()


func after_each() -> void:
	rig.after()


func after_all() -> void:
	LookComposer.clear_cache()


# Every companion's own head: the six and the earlier three.
func _all_heads() -> Dictionary[StringName, StringName]:
	var all: Dictionary[StringName, StringName] = HEADS.duplicate()
	all.merge(EARLIER_HEADS)
	return all


# A texture's image in RGBA8.
func _image(texture: Texture2D) -> Image:
	var image: Image = texture.get_image()
	if image.get_format() != Image.FORMAT_RGBA8:
		image.convert(Image.FORMAT_RGBA8)
	return image


# The same NPC look with another head part, for the before-and-after comparison.
func _with_head(look: NpcLookData, hair: StringName) -> NpcLookData:
	var other := look.duplicate() as NpcLookData
	other.look = look.look.duplicate() as PlayerLookData
	other.look.hair_id = hair
	return other


# Frame 0 of `animation` for a player look, as the composer draws it (the key ramp unswapped).
func _player_frame(look: PlayerLookData, animation: StringName) -> Image:
	return _image(LookComposer.compose(look).frames.get_frame_texture(animation, 0))


# The template's region of frame 0 of `animation` (the same cells for every look).
func _region(animation: StringName) -> Rect2i:
	var atlas := BodyArt.standard().frames.get_frame_texture(animation, 0) as AtlasTexture
	return Rect2i(atlas.region)


# The opaque pixels of `part` in frame 0 of `animation`, as frame-local positions with colours.
func _part_pixels(part: StringName, animation: StringName) -> Dictionary[Vector2i, Color]:
	var catalog := ContentCatalog.new(ROOT, {&"parts": LookPart})
	var sheet: Image = (catalog.get_entry(&"parts", part) as LookPart).sheet.get_image()
	sheet.convert(Image.FORMAT_RGBA8)
	var region: Rect2i = _region(animation)
	var pixels: Dictionary[Vector2i, Color] = {}
	for y: int in region.size.y:
		for x: int in region.size.x:
			var texel: Color = sheet.get_pixel(region.position.x + x, region.position.y + y)
			if texel.a8 > 0:
				pixels[Vector2i(x, y)] = texel
	return pixels


# The share of `pixels` (a head part's) where `image` differs from `other`.
func _apart(pixels: Dictionary[Vector2i, Color], image: Image, other: Image) -> float:
	var differing: int = 0
	for at: Vector2i in pixels:
		if image.get_pixelv(at) != other.get_pixelv(at):
			differing += 1
	return float(differing) / float(maxi(pixels.size(), 1))


# How many of `pixels` the frame `image` does not show as they are.
func _missing(pixels: Dictionary[Vector2i, Color], image: Image) -> int:
	var wrong: int = 0
	for at: Vector2i in pixels:
		if image.get_pixelv(at) != pixels[at]:
			wrong += 1
	return wrong


# Every look file in `folder`, by file name.
func _looks_in(folder: String) -> Dictionary[String, Resource]:
	var found: Dictionary[String, Resource] = {}
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".tres"):
			found[file] = load(folder.path_join(file))
	return found


func test_each_of_the_six_wears_a_head_of_their_own() -> void:
	for id: StringName in HEADS:
		var look := NpcLookData.of(id)
		assert_not_null(look, "%s has a look file" % id)
		if look == null:
			continue
		assert_eq(look.look.hair_id, HEADS[id], "%s wears %s" % [id, HEADS[id]])
		assert_eq(LookComposer.compose(look.look).fallbacks, PackedStringArray(), "%s composes with every part" % id)
		assert_eq(look.clothing.size(), PaletteSwap.SHADES, "%s has a clothing ramp" % id)
		var part := ContentCatalog.new(ROOT, {&"parts": LookPart}).get_entry(&"parts", HEADS[id]) as LookPart
		assert_eq(part.layer, LookPart.Layer.HAIR, "%s is on the hair layer" % HEADS[id])
		assert_eq(part.problems(), PackedStringArray(), "%s has a frame in every pose" % HEADS[id])
		assert_ne(part.name_es, "", "%s is named" % HEADS[id])


func test_every_pose_draws_the_own_head_and_differs_from_the_generic_one() -> void:
	for id: StringName in HEADS:
		var look := NpcLookData.of(id)
		for animation: StringName in POSES:
			var frame: Texture2D = NpcLookData.pose_frame_of(id, animation)
			assert_not_null(frame, "%s %s" % [id, animation])
			if frame == null:
				continue
			assert_eq(Vector2i(frame.get_size()), CELL)
			var image: Image = _image(frame)
			var pixels: Dictionary[Vector2i, Color] = _part_pixels(HEADS[id], animation)
			assert_gt(pixels.size(), 0, "%s draws a head in %s" % [HEADS[id], animation])
			assert_eq(_missing(pixels, image), 0, "%s %s shows every pixel of %s" % [id, animation, HEADS[id]])
			var generic: Image = _image(_with_head(look, GENERIC_HEADS[id]).frame(animation))
			assert_false(image.get_data() == generic.get_data(), "%s %s differs from the old %s" % [id, animation, GENERIC_HEADS[id]])
		var standing: Image = _image(NpcLookData.frame_of(id))
		assert_true(standing.get_data() == _image(NpcLookData.pose_frame_of(id, NpcLookData.STILL_ANIMATION)).get_data(), "%s: the standing frame (the portrait) is the idle pose" % id)


func test_each_of_the_six_differs_from_every_other_companion() -> void:
	var all: Dictionary[StringName, StringName] = _all_heads()
	for id: StringName in HEADS:
		for animation: StringName in POSES:
			var image: Image = _image(NpcLookData.pose_frame_of(id, animation))
			var pixels: Dictionary[Vector2i, Color] = _part_pixels(HEADS[id], animation)
			for other: StringName in all:
				if other == id:
					continue
				var share: float = _apart(pixels, image, _image(NpcLookData.pose_frame_of(other, animation)))
				assert_gte(share, HEAD_APART_MIN, "%s and %s in %s: %.2f of the head differs" % [id, other, animation, share])


func test_no_one_else_wears_these_heads_and_the_lobby_offers_none() -> void:
	var looks: Dictionary[String, Resource] = _looks_in(PLAYER_LOOKS)
	assert_gt(looks.size(), 0, "player and soldier looks found")
	for file: String in looks:
		var look := looks[file] as PlayerLookData
		assert_false(HEADS.values().has(look.hair_id), "%s keeps its own head" % file)
	var npcs: Dictionary[String, Resource] = _looks_in(NPC_LOOKS)
	assert_gt(npcs.size(), HEADS.size(), "other NPC looks found")
	for file: String in npcs:
		var npc := npcs[file] as NpcLookData
		var owner: StringName = StringName(file.get_basename())
		if HEADS.has(owner):
			continue
		assert_false(HEADS.values().has(npc.look.hair_id), "%s keeps its own head" % file)
	for hair: StringName in HEADS.values():
		assert_false(Pinta.HAIRS.has(hair), "Tu pinta does not offer %s" % hair)


func test_each_head_reads_apart_from_every_player_slot_and_soldier() -> void:
	var others: Array[PlayerLookData] = []
	others.append_array(BodyArt.standard().slot_looks)
	others.append_array(GuardacostasArt.standard().soldier_looks)
	assert_eq(others.size(), 7, "four slots and three soldiers")
	for id: StringName in HEADS:
		for animation: StringName in POSES:
			var image: Image = _image(NpcLookData.pose_frame_of(id, animation))
			var pixels: Dictionary[Vector2i, Color] = _part_pixels(HEADS[id], animation)
			for other: PlayerLookData in others:
				var share: float = _apart(pixels, image, _player_frame(other, animation))
				assert_gte(share, HEAD_APART_MIN, "%s and %s in %s: %.2f of the head differs" % [id, other.id, animation, share])


func test_the_clothing_of_all_nine_reads_apart_from_the_slots_the_olive_and_each_other() -> void:
	var tuning: ArtTuning = ArtTuning.standard()
	var ramps: Image = ArtChecks.read_png(tuning.player_ramps.resource_path)
	var slot_colours: Dictionary[int, bool] = {}
	var slot_mids: Array[Color] = []
	for row: int in range(1, ramps.get_height()):
		for shade: int in PaletteSwap.SHADES:
			slot_colours[PaletteSwap.rgb_key(ramps.get_pixel(shade, row))] = true
		slot_mids.append(ramps.get_pixel(BASE_SHADE, row))
	assert_eq(slot_mids.size(), 4, "the four slots")
	var olive: Dictionary[int, bool] = {}
	var uniform: Image = (ContentCatalog.new(ROOT, {&"parts": LookPart}).get_entry(&"parts", &"outfit_uniform") as LookPart).sheet.get_image()
	uniform.convert(Image.FORMAT_RGBA8)
	for y: int in uniform.get_height():
		for x: int in uniform.get_width():
			if uniform.get_pixel(x, y).a8 > 0:
				olive[PaletteSwap.rgb_key(uniform.get_pixel(x, y))] = true
	var bases: Dictionary[StringName, Color] = {}
	for id: StringName in _all_heads():
		var clothing: PackedColorArray = NpcLookData.of(id).clothing
		for shade: int in READING_SHADES:
			var key: int = PaletteSwap.rgb_key(clothing[shade])
			assert_false(slot_colours.has(key), "%s shade %d %s is not a slot colour" % [id, shade, ArtChecks.hex(clothing[shade])])
			assert_false(olive.has(key), "%s shade %d %s is not the soldiers' uniform" % [id, shade, ArtChecks.hex(clothing[shade])])
		bases[id] = clothing[BASE_SHADE]
		for slot: int in slot_mids.size():
			assert_true(_reads_apart(clothing[BASE_SHADE], slot_mids[slot], tuning), "%s reads apart from slot %d" % [id, slot])
	var ids: Array[StringName] = []
	ids.assign(bases.keys())
	assert_eq(ids.size(), 9, "every companion")
	for a: int in ids.size():
		for b: int in range(a + 1, ids.size()):
			assert_true(_reads_apart(bases[ids[a]], bases[ids[b]], tuning), "%s and %s read apart" % [ids[a], ids[b]])


# The slot rule (art-pass "Four slots read apart"), passed on either measure: the hue at least
# slot_hue_min_deg apart, or the contrast at least slot_contrast_min.
func _reads_apart(a: Color, b: Color, tuning: ArtTuning) -> bool:
	var hue: float = absf(a.h - b.h) * 360.0
	return minf(hue, 360.0 - hue) >= tuning.slot_hue_min_deg or ArtChecks.contrast_ratio(a, b) >= tuning.slot_contrast_min


func test_each_composes_with_closed_black_outlines_and_no_key_colour() -> void:
	var tuning: ArtTuning = ArtTuning.standard()
	var outline: Dictionary = ArtChecks.family_outline(ROOT.path_join("look.png"), tuning.outline_colors)
	var keys: Dictionary[int, bool] = {}
	var ramps: Image = tuning.player_ramps.get_image()
	for shade: int in PaletteSwap.SHADES:
		keys[PaletteSwap.rgb_key(ramps.get_pixel(shade, PaletteSwap.KEY_ROW))] = true
	for id: StringName in HEADS:
		var image: Image = _image(LookComposer.compose(NpcLookData.of(id).look).texture)
		assert_eq(ArtChecks.check_outline(String(id), image, outline, CELL, ArtChecks.family_rule(ROOT.path_join("look.png"))), PackedStringArray())
		for animation: StringName in POSES:
			var frame: Image = _image(NpcLookData.pose_frame_of(id, animation))
			var keyed: int = 0
			for y: int in frame.get_height():
				for x: int in frame.get_width():
					if frame.get_pixel(x, y).a8 > 0 and keys.has(PaletteSwap.rgb_key(frame.get_pixel(x, y))):
						keyed += 1
			assert_eq(keyed, 0, "%s %s keeps no key-ramp colour" % [id, animation])


# --- with exactly 1 player, offline ---------------------------------------------------------------

# A run seed whose own roll stands Yunior on the coast cay (island 2).
func _seed() -> int:
	var npc := GameState.content.get_entry(&"npcs", YUNIOR) as NpcData
	for run_seed: int in range(1, 400):
		if CompanionLot.own_island(run_seed, npc) == 2:
			return run_seed
	return 0


func test_a_solo_player_meets_yunior_drawn_as_himself() -> void:
	rig.before()
	var run_seed: int = _seed()
	assert_gt(run_seed, 0, "a seed whose roll stands him on the coast cay")
	var shell := rig.shell(run_seed)
	await rig.go_to(shell, 2)
	assert_eq(shell.session.peer_ids().size(), 1, "one offline player")
	var standing := NpcKeeper.of(shell.session).body_of(YUNIOR)
	assert_not_null(standing, "Yunior hides on the coast cay")
	if standing == null:
		return
	assert_not_null(standing.sprite, "his figure")
	if standing.sprite != null:
		assert_same(standing.sprite.texture, NpcLookData.frame_of(YUNIOR), "drawn in his own look")
		var pixels: Dictionary[Vector2i, Color] = _part_pixels(&"hair_yunior", NpcLookData.STILL_ANIMATION)
		assert_eq(_missing(pixels, _image(standing.sprite.texture)), 0, "with his own bleached spiky crop")
	var npc := GameState.content.get_entry(&"npcs", YUNIOR) as NpcData
	assert_same(NpcBody.portrait_of(npc), NpcLookData.frame_of(YUNIOR), "the talk panel shows the same figure")
