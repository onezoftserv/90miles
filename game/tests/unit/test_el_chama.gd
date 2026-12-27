extends GutTest
## el-chama (art-pass "Yunior is drawn as a boy"): Yunior is twelve, and he is drawn on the boy's
## figure, the grown MetroCity figure with three torso rows taken out of every walk frame, his own
## pose rules moving the grown ones to his rows. His head sits 3 px lower over the same feet when he
## walks, swims or stands for the talk panel's portrait, 1 px lower crouched, and lying his feet
## are where a grown one's are and his head 3 px nearer them. His body, his T-shirt and shorts and his head are all drawn
## on that figure, nobody else wears them, and a look that mixes figures says so. Drawing only: a
## solo player, offline, meets him drawn that way (the last case).

const YUNIOR: StringName = &"yunior"
const BOY_BODY: StringName = &"body_boy"
const BOY_OUTFIT: StringName = &"outfit_tee_shorts_boy"
const BOY_HEAD: StringName = &"hair_yunior"
const BOY_PARTS: Array[StringName] = [BOY_BODY, BOY_OUTFIT, BOY_HEAD]
const ROOT: String = "res://assets/art/characters"
const PLAYER_LOOKS: String = "res://assets/art/characters/looks/"
const NPC_LOOKS: String = "res://scenes/npc/looks/"
const CELL: Vector2i = Vector2i(32, 32)
## How much lower the top of his body sits in each pose family's cells than a grown body's (design.md D2).
const DROPS: Dictionary[StringName, int] = {&"walk": 3, &"swim": 3, &"crouch": 1, &"downed": 0, &"dead": 0}

var rig: PeopleRig = PeopleRig.new(self, "test_el_chama")


func before_each() -> void:
	LookComposer.clear_cache()


func after_each() -> void:
	rig.after()


func after_all() -> void:
	LookComposer.clear_cache()


func _catalog() -> ContentCatalog:
	return ContentCatalog.new(ROOT, {&"parts": LookPart})


# A part's sheet (RGBA8).
func _sheet(id: StringName) -> Image:
	var image: Image = (_catalog().get_entry(&"parts", id) as LookPart).sheet.get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image


# One cell of a sheet.
func _cell(sheet: Image, cell: Vector2i) -> Image:
	return sheet.get_region(Rect2i(cell * CELL, CELL))


func _image(texture: Texture2D) -> Image:
	var image: Image = texture.get_image()
	if image.get_format() != Image.FORMAT_RGBA8:
		image.convert(Image.FORMAT_RGBA8)
	return image


# The first and last opaque rows of an image.
func _rows(image: Image) -> Vector2i:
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


func _looks_in(folder: String) -> Dictionary[String, Resource]:
	var found: Dictionary[String, Resource] = {}
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".tres"):
			found[file] = load(folder.path_join(file))
	return found


func test_yunior_is_drawn_on_the_boys_figure_with_every_part() -> void:
	var look := NpcLookData.of(YUNIOR)
	assert_not_null(look)
	if look == null:
		return
	assert_eq(look.look.body_id, BOY_BODY)
	assert_eq(look.look.outfit_id, BOY_OUTFIT)
	assert_eq(look.look.hair_id, BOY_HEAD)
	assert_eq(LookComposer.compose(look.look).fallbacks, PackedStringArray(), "every part found, all on one figure")
	for id: StringName in BOY_PARTS:
		var part := _catalog().get_entry(&"parts", id) as LookPart
		assert_eq(part.figure, LookPart.BOY, "%s is drawn on the boy's figure" % id)
		assert_eq(part.problems(), PackedStringArray(), "%s has a frame in every pose" % id)


func test_his_head_sits_lower_by_his_rules_over_the_same_feet() -> void:
	var boy: Image = _sheet(BOY_BODY)
	var man: Image = _sheet(&"body_man")
	for family: StringName in DROPS:
		for cell: Vector2i in LookPart.pose_cells(family):
			var boy_rows: Vector2i = _rows(_cell(boy, cell))
			var man_rows: Vector2i = _rows(_cell(man, cell))
			assert_eq(boy_rows.x - man_rows.x, DROPS[family], "%s cell %s: the top of his body %d px lower" % [family, cell, DROPS[family]])
			assert_eq(boy_rows.y, man_rows.y, "%s cell %s: on the same feet line" % [family, cell])
	# The composed looks measure their head anchors on the composite: his (where speech and badges
	# sit) is lower than El Chino's, whose cap is about as high as his spikes would be.
	var his: ComposedLook = LookComposer.compose(NpcLookData.of(YUNIOR).look)
	var grown: ComposedLook = LookComposer.compose(NpcLookData.of(&"el_chino").look)
	assert_gt(his.head_anchor(&"walk"), grown.head_anchor(&"walk"), "his speech and badges sit lower than a grown man's")


func test_the_portrait_is_his_shorter_standing_frame() -> void:
	var standing: Image = _image(NpcLookData.frame_of(YUNIOR))
	assert_eq(standing.get_size(), Vector2i(CELL), "one frame")
	var body: Image = _cell(_sheet(BOY_BODY), Vector2i.ZERO)
	var missing: int = 0
	for y: int in body.get_height():
		for x: int in body.get_width():
			if body.get_pixel(x, y).a8 > 0 and standing.get_pixel(x, y).a8 == 0:
				missing += 1
	assert_eq(missing, 0, "his whole boy's body is under his clothes and head")
	assert_eq(_rows(standing).y, _rows(body).y, "standing on his feet")


func test_a_look_that_mixes_figures_says_so() -> void:
	var grown_clothes: PlayerLookData = NpcLookData.of(YUNIOR).look.duplicate() as PlayerLookData
	grown_clothes.id = &"mixed_outfit"
	grown_clothes.outfit_id = &"outfit_tee_shorts"
	var composed: ComposedLook = LookComposer.compose(grown_clothes)
	assert_eq(composed.fallbacks.size(), 1, str(composed.fallbacks))
	if composed.fallbacks.size() == 1:
		assert_string_contains(composed.fallbacks[0], "outfit_tee_shorts")
		assert_string_contains(composed.fallbacks[0], "boy")
	var grown_body: PlayerLookData = NpcLookData.of(&"el_chino").look.duplicate() as PlayerLookData
	grown_body.id = &"mixed_head"
	grown_body.hair_id = BOY_HEAD
	var mixed: ComposedLook = LookComposer.compose(grown_body)
	assert_eq(mixed.fallbacks.size(), 1, "his head on a grown body is reported too: %s" % str(mixed.fallbacks))


func test_nobody_else_wears_a_boys_part_and_the_lobby_offers_none() -> void:
	var players: Dictionary[String, Resource] = _looks_in(PLAYER_LOOKS)
	assert_gt(players.size(), 0)
	for file: String in players:
		var look := players[file] as PlayerLookData
		for id: StringName in [look.body_id, look.outfit_id, look.hair_id, look.item_id]:
			assert_false(BOY_PARTS.has(id), "%s wears no boy's part" % file)
	var npcs: Dictionary[String, Resource] = _looks_in(NPC_LOOKS)
	for file: String in npcs:
		if file.get_basename() == String(YUNIOR):
			continue
		var npc := npcs[file] as NpcLookData
		for id: StringName in [npc.look.body_id, npc.look.outfit_id, npc.look.hair_id, npc.look.item_id]:
			assert_false(BOY_PARTS.has(id), "%s wears no boy's part" % file)
	assert_false(Pinta.BODIES.has(BOY_BODY), "Tu pinta offers the grown bodies only")


# --- with exactly 1 player, offline ---------------------------------------------------------------

# A run seed whose own roll stands Yunior on the coast cay (island 2).
func _seed() -> int:
	var npc := GameState.content.get_entry(&"npcs", YUNIOR) as NpcData
	for run_seed: int in range(1, 400):
		if CompanionLot.own_island(run_seed, npc) == 2:
			return run_seed
	return 0


func test_a_solo_player_meets_yunior_a_head_shorter_than_a_grown_man() -> void:
	rig.before()
	var run_seed: int = _seed()
	assert_gt(run_seed, 0, "a seed whose roll stands him on the coast cay")
	var shell := rig.shell(run_seed)
	await rig.go_to(shell, 2)
	assert_eq(shell.session.peer_ids().size(), 1, "one offline player")
	var standing := NpcKeeper.of(shell.session).body_of(YUNIOR)
	assert_not_null(standing, "Yunior hides on the coast cay")
	if standing == null or standing.sprite == null:
		return
	assert_same(standing.sprite.texture, NpcLookData.frame_of(YUNIOR), "drawn in his own look")
	var his: Vector2i = _rows(_image(standing.sprite.texture))
	var grown: Vector2i = _rows(_cell(_sheet(&"body_man"), Vector2i.ZERO))
	assert_eq(his.y, grown.y, "on the same feet as a grown man")
	var boy_body: Image = _cell(_sheet(BOY_BODY), Vector2i.ZERO)
	assert_eq(_rows(boy_body).x, grown.x + 3, "his body's head 3 px lower")
	var figure: Image = _image(standing.sprite.texture)
	var missing: int = 0
	for y: int in boy_body.get_height():
		for x: int in boy_body.get_width():
			if boy_body.get_pixel(x, y).a8 > 0 and figure.get_pixel(x, y).a8 == 0:
				missing += 1
	assert_eq(missing, 0, "the figure on the cay is the boy's body, clothed")
