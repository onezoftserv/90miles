extends GutTest
## art-pass "Item icons" and "Art coverage" for items (task 7.1; design.md D17, D21): every item in
## game/resources/items/ (14 today) has a 16x16 icon with the item inside the 14x14 box one pixel
## in from each edge and its closed outline, no two icons share a silhouette, and an item file
## without an icon fails naming the file. A solo player sees each icon in the strip.

const ITEMS_DIR: String = "res://resources/items"
const NO_ICON_FIXTURE: String = "res://tests/fixtures/art/items/no_icon.tres"
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const NOWHERE: Vector2i = Vector2i(-1, -1)


func _item_files() -> PackedStringArray:
	return ArtChecks.files_under(ITEMS_DIR, ["tres"])


func _outline() -> Dictionary:
	return ArtChecks.palette_from_colors(ArtTuning.standard().outline_colors)


func test_every_item_file_is_checked() -> void:
	var files: PackedStringArray = _item_files()
	assert_gte(files.size(), 14, "the 14 items of today, at least")
	assert_has(files, ITEMS_DIR + "/coco.tres")


func test_every_item_has_a_16x16_icon_inside_the_box_with_its_outline() -> void:
	var outline: Dictionary = _outline()
	var failures: PackedStringArray = []
	for path: String in _item_files():
		failures.append_array(ArtChecks.check_item_icon(path, load(path) as ItemData, outline))
	assert_eq(failures, PackedStringArray())


func test_no_two_items_share_a_silhouette() -> void:
	var icons: Dictionary[String, Image] = {}
	for path: String in _item_files():
		var item := load(path) as ItemData
		if item == null or item.sprite == null:
			fail_test("%s has no icon to compare" % path)
			continue
		icons[path.get_file().get_basename()] = ArtChecks.read_png(item.sprite.resource_path)
	assert_eq(ArtChecks.check_silhouettes(icons), PackedStringArray())


func test_an_item_without_an_icon_fails_naming_the_file() -> void:
	var item := load(NO_ICON_FIXTURE) as ItemData
	assert_not_null(item, "the fixture is a valid item")
	var failures: PackedStringArray = ArtChecks.check_item_icon(NO_ICON_FIXTURE, item, _outline())
	assert_eq(failures.size(), 1)
	if failures.size() == 1:
		assert_string_contains(failures[0], NO_ICON_FIXTURE)


func test_a_solo_player_sees_each_icon_in_the_strip() -> void:
	NetManager.start_solo()
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.local_name = "Yuni"
	add_child_autofree(session)
	session.start()
	var body: PlayerBody = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	var shown: int = 0
	for path: String in _item_files():
		var item := load(path) as ItemData
		body.inventory.slots[0].clear()
		if body.inventory.add(item.id, 1) != 1:
			continue
		hud.strip.refresh()
		var slot: StripSlot = hud.strip.slot_view(0)
		assert_not_null(item.sprite, "%s has an icon" % item.id)
		# fruta-roja (2026-12-13): an unknown plant shows its run's look until the party knows it.
		var look: PlantLook = PlantLooks.look_for(item, body)
		var drawn: Texture2D = look.sprite if look != null else item.sprite
		assert_eq(slot.icon.texture, drawn, "%s shows its icon" % item.id)
		assert_true(slot.icon.visible, "%s's icon is visible" % item.id)
		if look != null:
			IdentifyKeeper.of(session).identify(item.id, false)
			hud.strip.refresh()
			assert_eq(slot.icon.texture, item.sprite, "%s named shows its own icon" % item.id)
		shown += 1
	assert_gte(shown, 14, "every item went through the strip")


## art-prop-polish D2: a part under 3 px thick turns to solid outline once rimmed, so in the five
## redrawn icons the black outline is at most half of the icon's opaque pixels.
func test_the_five_redrawn_icons_keep_their_fill() -> void:
	for id: String in ["nails", "tarp", "crab_cooked", "hutia_cooked", "iguana_cooked"]:
		var image := (load("res://assets/art/items/%s.png" % id) as Texture2D).get_image()
		var opaque: int = 0
		var black: int = 0
		for y: int in image.get_height():
			for x: int in image.get_width():
				var colour: Color = image.get_pixel(x, y)
				if colour.a > 0.5:
					opaque += 1
					if colour.to_html(false) == "000000":
						black += 1
		assert_lte(black * 2, opaque, "%s: %d outline pixels of %d" % [id, black, opaque])


## pa-que-nadie-reclame: a red cross is a protected emblem, so a medicine's cross is green. A cross here is five
## red pixels whose corners are not red (a square stamp is no cross).
func _red_cross_at(image: Image) -> Vector2i:
	for y: int in range(1, image.get_height() - 1):
		for x: int in range(1, image.get_width() - 1):
			var arms: bool = true
			var corners: bool = false
			for step_y: int in [-1, 0, 1]:
				for step_x: int in [-1, 0, 1]:
					var red: bool = _is_red(image.get_pixel(x + step_x, y + step_y))
					if step_x != 0 and step_y != 0:
						corners = corners or red
					else:
						arms = arms and red
			if arms and not corners:
				return Vector2i(x, y)
	return NOWHERE


func _is_red(colour: Color) -> bool:
	return colour.a > 0.5 and colour.r > 0.5 and colour.g < 0.35 and colour.b < 0.35


func test_no_item_carries_a_red_cross() -> void:
	for path: String in _item_files():
		var item := load(path) as ItemData
		if item != null and item.sprite != null:
			assert_eq(_red_cross_at(ArtChecks.read_png(item.sprite.resource_path)), NOWHERE, "%s has a red cross" % path)


func test_the_check_finds_a_red_cross_and_lets_a_stamp_and_a_green_one_be() -> void:
	var icon := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	icon.fill(Color.WHITE)
	icon.fill_rect(Rect2i(10, 10, 3, 3), Color8(172, 50, 50))
	assert_eq(_red_cross_at(icon), NOWHERE, "a square stamp is no cross")
	for arm: Vector2i in [Vector2i.ZERO, Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		icon.set_pixelv(Vector2i(4, 5) + arm, Color8(55, 148, 110))
	assert_eq(_red_cross_at(icon), NOWHERE, "a green cross is a pharmacy's")
	for arm: Vector2i in [Vector2i.ZERO, Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		icon.set_pixelv(Vector2i(4, 5) + arm, Color8(172, 50, 50))
	assert_eq(_red_cross_at(icon), Vector2i(4, 5))
