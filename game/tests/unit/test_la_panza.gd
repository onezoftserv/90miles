extends GutTest
## la-panza (art-pass "Marisol is drawn seven months pregnant"): Marisol is drawn on the panza figure,
## the grown woman with a belly laid on every walk frame. In profile it stands out 2 px in front of
## her waist at rest and in front of the grown woman on every step, an arm swung forward stays in
## front of it, and seated it rests on her lap; from the front her shirt's hem dips over it; from
## behind she is the grown woman. Her body, her T-shirt and shorts and her headwrap are drawn on that
## figure, nobody else wears them, and a look that mixes figures says so. Drawing only: a solo player,
## offline, meets her drawn that way (the last case).

const MARISOL: StringName = &"marisol"
const PANZA_BODY: StringName = &"body_woman_panza"
const PANZA_OUTFIT: StringName = &"outfit_tee_shorts_panza"
const PANZA_HEAD: StringName = &"hair_marisol"
const PANZA_PARTS: Array[StringName] = [PANZA_BODY, PANZA_OUTFIT, PANZA_HEAD]
const GROWN_BODY: StringName = &"body_woman"
const GROWN_OUTFIT: StringName = &"outfit_tee_shorts"
const ROOT: String = "res://assets/art/characters"
const PLAYER_LOOKS: String = "res://assets/art/characters/looks/"
const NPC_LOOKS: String = "res://scenes/npc/looks/"
const CELL: Vector2i = Vector2i(32, 32)
const SIDE: int = 1
## Frame 0's rows where the belly stands out furthest in profile, and how far (design.md D1).
const BELLY_ROWS: Array[int] = [22, 23, 24]
const BELLY_PX: int = 2
## The rows the belly rests on in the seated (crouch) cell from walk frame 0: BELLY_ROWS moved 3 px down.
const LAP_ROWS: Array[int] = [25, 26, 27]
## The front facing's hem over the belly (design.md D2): frame 0's row and columns.
const HEM_ROW: int = 25
const HEM_COLUMNS: Array[int] = [14, 15, 16, 17]

var rig: PeopleRig = PeopleRig.new(self, "test_la_panza")


func before_each() -> void:
	LookComposer.clear_cache()


func after_each() -> void:
	rig.after()


func after_all() -> void:
	LookComposer.clear_cache()


func _catalog() -> ContentCatalog:
	return ContentCatalog.new(ROOT, {&"parts": LookPart})


func _part(id: StringName) -> LookPart:
	return _catalog().get_entry(&"parts", id) as LookPart


# A part's sheet (RGBA8).
func _sheet(id: StringName) -> Image:
	return _image(_part(id).sheet)


func _image(texture: Texture2D) -> Image:
	var image: Image = texture.get_image()
	if image.get_format() != Image.FORMAT_RGBA8:
		image.convert(Image.FORMAT_RGBA8)
	return image


# The rightmost column of row `y` that any of `sheets` draws in the cell at `cell` (her front, facing
# right); -1 for none.
func _front(sheets: Array[Image], cell: Vector2i, y: int) -> int:
	for x: int in range(CELL.x - 1, -1, -1):
		for sheet: Image in sheets:
			if sheet.get_pixel(cell.x * CELL.x + x, cell.y * CELL.y + y).a8 > 0:
				return x
	return -1


func _looks_in(folder: String) -> Dictionary[String, Resource]:
	var found: Dictionary[String, Resource] = {}
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".tres"):
			found[file] = load(folder.path_join(file))
	return found


func test_marisol_is_drawn_on_the_panza_figure_with_every_part() -> void:
	var look := NpcLookData.of(MARISOL)
	assert_not_null(look)
	if look == null:
		return
	assert_eq(look.look.body_id, PANZA_BODY)
	assert_eq(look.look.outfit_id, PANZA_OUTFIT)
	assert_eq(look.look.hair_id, PANZA_HEAD)
	assert_eq(LookComposer.compose(look.look).fallbacks, PackedStringArray(), "every part found, all on one figure")
	for id: StringName in PANZA_PARTS:
		var part := _part(id)
		assert_eq(part.figure, LookPart.PANZA, "%s is drawn on the panza figure" % id)
		assert_eq(part.problems(), PackedStringArray(), "%s has a frame in every pose" % id)


func test_in_profile_her_belly_stands_out_in_front_of_her_on_every_step() -> void:
	var panza: Array[Image] = [_sheet(PANZA_BODY), _sheet(PANZA_OUTFIT)]
	var grown: Array[Image] = [_sheet(GROWN_BODY), _sheet(GROWN_OUTFIT)]
	for column: int in PoseRules.WALK_FRAMES:
		var cell: Vector2i = Vector2i(column, SIDE)
		var bob: int = PoseRules.WALK_BOBS[column]
		var further: int = 0
		for y: int in BELLY_ROWS:
			var hers: int = _front(panza, cell, y + bob)
			var woman: int = _front(grown, cell, y + bob)
			assert_gte(hers, woman, "walk cell %s row %d: never behind the grown woman" % [cell, y + bob])
			if hers > woman:
				further += 1
			if bob == 0:
				assert_eq(hers, woman + BELLY_PX, "walk cell %s row %d: at rest the belly is %d px out" % [cell, y, BELLY_PX])
		assert_gt(further, 0, "walk cell %s: the belly shows on this step" % cell)


func test_a_swung_arm_stays_in_front_of_her_belly() -> void:
	var outline: Dictionary = ArtChecks.palette_from_colors((load("res://resources/art_tuning.tres") as ArtTuning).outline_colors)
	var bump: Dictionary = PoseRules.bump_of(String(PANZA_BODY))
	var pixels: Dictionary = bump.get(SIDE, {}).get("pixels", {})
	assert_false(pixels.is_empty(), "the recipe lays a belly in profile")
	var woman: Image = _sheet(GROWN_BODY)
	var body: Image = _sheet(PANZA_BODY)
	var shirt: Image = _sheet(GROWN_OUTFIT)
	var outfit: Image = _sheet(PANZA_OUTFIT)
	var arm_pixels: int = 0
	for column: int in PoseRules.WALK_FRAMES:
		var origin: Vector2i = Vector2i(column, SIDE) * CELL
		for drawn: Vector2i in pixels:
			var at: Vector2i = origin + drawn + Vector2i(0, PoseRules.WALK_BOBS[column])
			var skin: Color = woman.get_pixelv(at)
			if skin.a8 == 0 or outline.has(ArtChecks.rgb_key(skin)):
				continue
			arm_pixels += 1
			assert_eq(body.get_pixelv(at), skin, "walk cell %s: the arm at %s is the grown woman's" % [Vector2i(column, SIDE), at - origin])
			assert_true(PoseRules.same_pixel(outfit.get_pixelv(at), shirt.get_pixelv(at)), "walk cell %s: no belly drawn over the arm at %s, only the grown sleeve" % [Vector2i(column, SIDE), at - origin])
	assert_gt(arm_pixels, 0, "an arm swings across the belly on some steps")


func test_seated_her_belly_rests_on_her_lap() -> void:
	var panza: Array[Image] = [_sheet(PANZA_BODY), _sheet(PANZA_OUTFIT)]
	var grown: Array[Image] = [_sheet(GROWN_BODY), _sheet(GROWN_OUTFIT)]
	var seated: Vector2i = LookPart.pose_cells(&"crouch")[2]
	assert_eq(seated, Vector2i(6, SIDE), "the profile crouch from walk frame 0")
	for y: int in LAP_ROWS:
		assert_gte(_front(panza, seated, y), _front(grown, seated, y) + BELLY_PX, "crouch row %d: the belly on her lap" % y)


func test_from_the_front_her_hem_dips_over_the_belly_and_from_behind_nothing_shows() -> void:
	var outfit: Image = _sheet(PANZA_OUTFIT)
	var grown_outfit: Image = _sheet(GROWN_OUTFIT)
	var line: Color = Color.html("#157a5c")
	for column: int in PoseRules.WALK_FRAMES:
		var origin: Vector2i = Vector2i(column, 0) * CELL
		for x: int in HEM_COLUMNS:
			var at: Vector2i = origin + Vector2i(x, HEM_ROW + PoseRules.WALK_BOBS[column])
			assert_eq(outfit.get_pixelv(at).to_html(false), line.to_html(false), "walk cell %s: the hem drawn at %s" % [Vector2i(column, 0), at - origin])
			assert_ne(grown_outfit.get_pixelv(at).to_html(false), line.to_html(false), "where the grown woman shows her shorts")
	var panza: Array[Image] = [_sheet(PANZA_BODY), outfit]
	var grown: Array[Image] = [_sheet(GROWN_BODY), grown_outfit]
	for column: int in PoseRules.WALK_FRAMES:
		for row: int in [0, 2]:
			var region: Rect2i = Rect2i(Vector2i(column, row) * CELL, CELL)
			for index: int in 2:
				var hers: Image = panza[index].get_region(region)
				var woman: Image = grown[index].get_region(region)
				if row == 2:
					assert_eq(hers.get_data(), woman.get_data(), "walk cell %s: from behind she is the grown woman" % Vector2i(column, row))
				else:
					for y: int in CELL.y:
						for x: int in CELL.x:
							assert_eq(hers.get_pixel(x, y).a8 > 0, woman.get_pixel(x, y).a8 > 0, "walk cell %s: the same outline from the front" % Vector2i(column, row))


func test_a_look_that_mixes_figures_says_so() -> void:
	var grown_clothes: PlayerLookData = NpcLookData.of(MARISOL).look.duplicate() as PlayerLookData
	grown_clothes.id = &"mixed_panza_outfit"
	grown_clothes.outfit_id = GROWN_OUTFIT
	var composed: ComposedLook = LookComposer.compose(grown_clothes)
	assert_eq(composed.fallbacks.size(), 1, str(composed.fallbacks))
	if composed.fallbacks.size() == 1:
		assert_string_contains(composed.fallbacks[0], String(GROWN_OUTFIT))
		assert_string_contains(composed.fallbacks[0], "panza")
	var grown_body: PlayerLookData = NpcLookData.of(&"tania").look.duplicate() as PlayerLookData
	grown_body.id = &"mixed_panza_head"
	grown_body.hair_id = PANZA_HEAD
	var mixed: ComposedLook = LookComposer.compose(grown_body)
	assert_eq(mixed.fallbacks.size(), 1, "her headwrap on a grown body is reported too: %s" % str(mixed.fallbacks))


func test_nobody_else_wears_a_panza_part_and_the_lobby_offers_none() -> void:
	var players: Dictionary[String, Resource] = _looks_in(PLAYER_LOOKS)
	assert_gt(players.size(), 0)
	for file: String in players:
		var look := players[file] as PlayerLookData
		for id: StringName in [look.body_id, look.outfit_id, look.hair_id, look.item_id]:
			assert_false(PANZA_PARTS.has(id), "%s wears no panza part" % file)
	var npcs: Dictionary[String, Resource] = _looks_in(NPC_LOOKS)
	for file: String in npcs:
		if file.get_basename() == String(MARISOL):
			continue
		var npc := npcs[file] as NpcLookData
		for id: StringName in [npc.look.body_id, npc.look.outfit_id, npc.look.hair_id, npc.look.item_id]:
			assert_false(PANZA_PARTS.has(id), "%s wears no panza part" % file)
	assert_false(Pinta.BODIES.has(PANZA_BODY), "Tu pinta offers the grown bodies only")


# --- with exactly 1 player, offline ---------------------------------------------------------------

# The first run seed whose companion lot stands Marisol on the sandbar.
func _seed() -> int:
	for run_seed: int in range(1, 200):
		if CompanionLot.plan_for(run_seed, GameState.content).has(MARISOL):
			return run_seed
	return 0


func test_a_solo_player_meets_marisol_with_her_belly() -> void:
	rig.before()
	var run_seed: int = _seed()
	assert_gt(run_seed, 0, "a seed whose lot stands her on the sandbar")
	var shell := rig.shell(run_seed)
	await wait_process_frames(2)
	assert_eq(shell.session.peer_ids().size(), 1, "one offline player")
	var standing := NpcKeeper.of(shell.session).body_of(MARISOL)
	assert_not_null(standing, "Marisol waits under a palm on the sandbar")
	if standing == null or standing.sprite == null:
		return
	assert_same(standing.sprite.texture, NpcLookData.frame_of(MARISOL), "drawn in her own look")
	var line: Color = NpcLookData.of(MARISOL).clothing[3]
	var figure: Image = _image(standing.sprite.texture)
	for x: int in HEM_COLUMNS:
		assert_eq(figure.get_pixel(x, HEM_ROW).to_html(false), line.to_html(false), "her shirt's hem dips over the belly at column %d" % x)
	var profile: Texture2D = NpcLookData.pose_frame_of(MARISOL, &"idle_side")
	assert_not_null(profile, "her profile")
	if profile == null:
		return
	var woman: Image = _sheet(GROWN_BODY)
	var side: Image = _image(profile)
	for y: int in BELLY_ROWS:
		var hers: int = -1
		var grown: int = -1
		for x: int in range(CELL.x - 1, -1, -1):
			if hers < 0 and side.get_pixel(x, y).a8 > 0:
				hers = x
			if grown < 0 and woman.get_pixel(x, SIDE * CELL.y + y).a8 > 0:
				grown = x
		assert_eq(hers, grown + BELLY_PX, "row %d: in profile her belly stands %d px in front of a grown woman" % [y, BELLY_PX])
