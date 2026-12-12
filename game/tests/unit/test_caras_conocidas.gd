extends GutTest
## caras-conocidas (art-pass "Companions read as themselves"): Papo, Dayana and El Chino are composed
## like the players, each with a head part of their own (tools/art/companions.py) and clothing
## colours apart from the four slots and the soldiers' olive. So the figure standing on the island,
## the portrait in the talk panel (the standing frame), the seated figure on the crossing's deck and
## the swimmer beside it read as that companion and as nobody else. Drawing only: a solo player,
## offline, meets them drawn the same way (the last case).

## Each companion's own head part.
const HEADS: Dictionary[StringName, StringName] = {&"papo": &"hair_papo", &"dayana": &"hair_dayana", &"el_chino": &"hair_el_chino"}
## The generic pack heads they wore before this change.
const GENERIC_HEADS: Dictionary[StringName, StringName] = {&"papo": &"hair_4", &"dayana": &"hair_5", &"el_chino": &"hair_7"}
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
## The test copy of the sandbar for the solo case: Papo stands by the wreck from island 3.
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COPY_ID: StringName = &"test_sandbar_caras"

var settings_path: String = UserTmp.path("test_caras_conocidas_settings.cfg")
var shell: GameShell


func before_each() -> void:
	LookComposer.clear_cache()


func after_each() -> void:
	if shell == null:
		return
	shell = null
	WeatherManager.stop()
	NetManager.leave()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func after_all() -> void:
	LookComposer.clear_cache()


func _look(id: StringName) -> NpcLookData:
	return NpcLookData.of(id)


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


# Every look file in `folder`, by file name.
func _looks_in(folder: String) -> Dictionary[String, Resource]:
	var found: Dictionary[String, Resource] = {}
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".tres"):
			found[file] = load(folder.path_join(file))
	return found


func test_each_companion_wears_a_head_of_their_own() -> void:
	for id: StringName in HEADS:
		var look := _look(id)
		assert_not_null(look, "%s has a look file" % id)
		if look == null:
			continue
		assert_eq(look.look.hair_id, HEADS[id], "%s wears %s" % [id, HEADS[id]])
		assert_eq(LookComposer.compose(look.look).fallbacks, PackedStringArray(), "%s composes with every part" % id)
		assert_eq(look.clothing.size(), PaletteSwap.SHADES, "%s has a clothing ramp" % id)


func test_every_pose_draws_the_companions_own_head_and_differs_from_the_generic_one() -> void:
	for id: StringName in HEADS:
		var look := _look(id)
		for animation: StringName in POSES:
			var frame: Texture2D = NpcLookData.pose_frame_of(id, animation)
			assert_not_null(frame, "%s %s" % [id, animation])
			if frame == null:
				continue
			assert_eq(Vector2i(frame.get_size()), CELL)
			var image: Image = _image(frame)
			var pixels: Dictionary[Vector2i, Color] = _part_pixels(HEADS[id], animation)
			assert_gt(pixels.size(), 0, "%s draws a head in %s" % [HEADS[id], animation])
			var wrong: int = 0
			for at: Vector2i in pixels:
				if image.get_pixelv(at) != pixels[at]:
					wrong += 1
			assert_eq(wrong, 0, "%s %s shows every pixel of %s" % [id, animation, HEADS[id]])
			var generic: Image = _image(_with_head(look, GENERIC_HEADS[id]).frame(animation))
			assert_false(image.get_data() == generic.get_data(), "%s %s differs from the old %s" % [id, animation, GENERIC_HEADS[id]])
		var standing: Image = _image(NpcLookData.frame_of(id))
		assert_true(standing.get_data() == _image(NpcLookData.pose_frame_of(id, NpcLookData.STILL_ANIMATION)).get_data(), "%s: the standing frame (the portrait) is the idle pose" % id)


func test_the_three_companions_differ_from_each_other() -> void:
	var ids: Array[StringName] = []
	ids.assign(HEADS.keys())
	for animation: StringName in POSES:
		for a: int in ids.size():
			for b: int in range(a + 1, ids.size()):
				var first: Image = _image(NpcLookData.pose_frame_of(ids[a], animation))
				var second: Image = _image(NpcLookData.pose_frame_of(ids[b], animation))
				var pixels: Dictionary[Vector2i, Color] = _part_pixels(HEADS[ids[a]], animation)
				assert_gte(_apart(pixels, first, second), HEAD_APART_MIN, "%s and %s in %s" % [ids[a], ids[b], animation])


func test_no_one_else_wears_a_companion_head() -> void:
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


func test_each_companion_head_reads_apart_from_every_player_slot_and_soldier() -> void:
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


func test_the_clothing_reads_apart_from_the_four_slots_the_olive_and_each_other() -> void:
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
	for id: StringName in HEADS:
		var clothing: PackedColorArray = _look(id).clothing
		for shade: int in READING_SHADES:
			var key: int = PaletteSwap.rgb_key(clothing[shade])
			assert_false(slot_colours.has(key), "%s shade %d %s is not a slot colour" % [id, shade, ArtChecks.hex(clothing[shade])])
			assert_false(olive.has(key), "%s shade %d %s is not the soldiers' uniform" % [id, shade, ArtChecks.hex(clothing[shade])])
		bases[id] = clothing[BASE_SHADE]
		for slot: int in slot_mids.size():
			assert_true(_reads_apart(clothing[BASE_SHADE], slot_mids[slot], tuning), "%s reads apart from slot %d" % [id, slot])
	var ids: Array[StringName] = []
	ids.assign(bases.keys())
	for a: int in ids.size():
		for b: int in range(a + 1, ids.size()):
			assert_true(_reads_apart(bases[ids[a]], bases[ids[b]], tuning), "%s and %s read apart" % [ids[a], ids[b]])


# The slot rule (art-pass "Four slots read apart"), passed on either measure: the hue at least
# slot_hue_min_deg apart, or the contrast at least slot_contrast_min.
func _reads_apart(a: Color, b: Color, tuning: ArtTuning) -> bool:
	var hue: float = absf(a.h - b.h) * 360.0
	return minf(hue, 360.0 - hue) >= tuning.slot_hue_min_deg or ArtChecks.contrast_ratio(a, b) >= tuning.slot_contrast_min


func test_each_companion_composes_with_closed_black_outlines_and_no_key_colour() -> void:
	var tuning: ArtTuning = ArtTuning.standard()
	var outline: Dictionary = ArtChecks.family_outline(ROOT.path_join("look.png"), tuning.outline_colors)
	var keys: Dictionary[int, bool] = {}
	var ramps: Image = tuning.player_ramps.get_image()
	for shade: int in PaletteSwap.SHADES:
		keys[PaletteSwap.rgb_key(ramps.get_pixel(shade, PaletteSwap.KEY_ROW))] = true
	for id: StringName in HEADS:
		var image: Image = _image(LookComposer.compose(_look(id).look).texture)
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

func _copy() -> IslandLayoutData:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = [&"raft", &"wreck_repair"] as Array[StringName]
	return copy


func test_a_solo_player_meets_papo_drawn_as_himself() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	GameState.content._cache["islands/%s" % COPY_ID] = _copy()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.session.travel_to(String(COPY_ID), 3, "", {1: {"health": 100.0, "energy": 100.0}}, 0.0)
	await wait_process_frames(2)
	var standing := NpcKeeper.of(shell.session).body_of(&"papo")
	assert_not_null(standing, "Papo stands by the wreck on island 3")
	if standing != null:
		assert_not_null(standing.sprite, "his figure")
		if standing.sprite != null:
			assert_same(standing.sprite.texture, NpcLookData.frame_of(&"papo"), "drawn in his own look")
			var image: Image = _image(standing.sprite.texture)
			var pixels: Dictionary[Vector2i, Color] = _part_pixels(&"hair_papo", NpcLookData.STILL_ANIMATION)
			var wrong: int = 0
			for at: Vector2i in pixels:
				if image.get_pixelv(at) != pixels[at]:
					wrong += 1
			assert_eq(wrong, 0, "with his own bald head and moustache")
		var npc := GameState.content.get_entry(&"npcs", &"papo") as NpcData
		assert_same(NpcBody.portrait_of(npc), NpcLookData.frame_of(&"papo"), "the talk panel shows the same figure")
