extends GutTest
## las-postales: on "Lo visto" a cay the player has seen shows its postcard, one still to see the place it will
## have, and a way off its little scene; the page keeps its size with every one of them, in both languages. With
## exactly 1 player, offline.

const PAGE_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const CAPTURE: GDScript = preload("res://tests/manual/capture_postales.gd")
const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
# The narrowest phone the game is laid out for.
const PHONE: Vector2i = Vector2i(1920, 1080)
const PAGE: Rect2 = Rect2(32.0, 16.0, 576.0, 328.0)

var settings_path: String = UserTmp.path("test_las_postales.cfg")
var perfil_path: String = Perfil.path_beside(settings_path)
var window_size: Vector2i = Vector2i.ZERO


func before_each() -> void:
	window_size = get_window().size
	_forget()


func after_each() -> void:
	FingerChecks.clear_glass(get_tree(), false)
	TouchNames.on = false
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
	get_window().size = window_size
	Habla.set_locale("es")
	_forget()


func _forget() -> void:
	for path: String in [settings_path, settings_path + ".bak", perfil_path, perfil_path + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The page turned to "Lo visto" by someone who has seen the first cay and left it by raft, or all there is.
func _seen_page(everything: bool, on: Node = self) -> LoVistoPage:
	var perfil := Perfil.load_from(perfil_path)
	perfil.runs = 24
	perfil.add_count(Perfil.ISLE_COUNT % "sandbar")
	perfil.add_count(Perfil.ROUTE_COUNT % "raft")
	if everything:
		for sight: Sight in LoVisto.isles() + LoVisto.ways() + LoVisto.people(perfil):
			perfil.add_count(sight.keys[0])
			perfil.add_count(sight.keys[0])
			# quien-es-quien: with whoever has landed at this player's side, the longest words of all.
			if not sight.npc.is_empty():
				perfil.add_count(Perfil.NPC_LANDED_COUNT % sight.npc, 2)
	var page := PAGE_SCENE.instantiate() as RecuerdosScreen
	on.add_child(page)
	autofree(page)
	page.show_profile(perfil)
	page.show_side(RecuerdosScreen.PageSide.SEEN)
	return page.seen_page


func _postales() -> Postales:
	return load(Postales.STANDARD_PATH) as Postales


func test_every_cay_has_a_postcard_of_its_own_and_a_line_to_take_it_again() -> void:
	var postales := _postales()
	assert_eq(postales.problems(), PackedStringArray())
	var ids: Array[String] = []
	var used: Array[Texture2D] = []
	for sight: Sight in LoVisto.isles():
		var id: String = VitrinaArt.cay_id(sight)
		ids.append(id)
		var postcard: Texture2D = postales.of_sight(sight)
		assert_not_null(postcard, "%s: a line in capture_postales.gd's SHOTS, its picture, and its id in postales.tres" % id)
		if postcard == null:
			continue
		assert_false(used.has(postcard), id)
		used.append(postcard)
		assert_eq(postcard.resource_path.get_file(), CAPTURE.call(&"file_of", id))
	var shots: Array = (CAPTURE.get_script_constant_map()["SHOTS"] as Dictionary).keys()
	assert_eq(shots, ids, "the capture takes the journey's cays, in its order")
	assert_eq(postales.cays.size(), ids.size(), "and none that is gone")


func test_solo_a_cay_shows_its_postcard_only_once_it_was_seen() -> void:
	var page := _seen_page(false)
	page.describe(page.sights[0])
	await wait_process_frames(2)
	assert_eq(page.picture.picture.texture, _postales().of_sight(page.sights[0]))
	assert_true(page.picture.picture.is_visible_in_tree())
	assert_eq(page.picture.picture.size, Postales.PICTURE, "a pixel of it is a pixel of the page")
	assert_false(page.picture.blank.visible)
	assert_false(page.picture.mount.empty)
	page.describe(page.sights[1])
	assert_false(page.picture.picture.visible, "nothing of it is told")
	assert_ne(page.picture.picture.texture, _postales().of_sight(page.sights[1]))
	assert_true(page.picture.blank.is_visible_in_tree())
	assert_true(page.picture.mount.empty)


func test_solo_a_way_off_shows_the_scene_of_its_row_larger() -> void:
	var page := _seen_page(false)
	var first: int = LoVisto.isles().size()
	for i: int in [first, first + 1] as Array[int]:
		page.describe(page.sights[i])
		await wait_process_frames(2)
		var row := RowPicture.of(page.buttons()[i]).picture as AtlasTexture
		assert_eq((page.picture.picture.texture as AtlasTexture).region, row.region, "seen, or its dark shape")
		assert_eq(page.picture.picture.size, row.get_size() * SightPicture.SCENE_SCALE)
		assert_true(page.picture.picture.is_visible_in_tree())
		assert_false(page.picture.mount.empty)


func test_a_cay_with_no_postcard_yet_shows_its_little_scene() -> void:
	var page := _seen_page(false)
	page.picture.show_sight(page.sights[0], true, RecuerdosScreen.ART.of_sight(page.sights[0], true), Postales.new())
	assert_eq((page.picture.picture.texture as AtlasTexture).region, (RecuerdosScreen.ART.of_sight(page.sights[0], true) as AtlasTexture).region)
	assert_eq(page.picture.picture.stretch_mode, TextureRect.STRETCH_KEEP_CENTERED)
	assert_true(page.picture.picture.visible)


func test_the_page_keeps_its_size_with_every_picture_over_its_words_in_both_languages() -> void:
	for language: String in ["es", "en"]:
		Habla.set_locale(language)
		for everything: bool in [false, true]:
			_forget()
			var page := _seen_page(everything)
			var panel := page.owner.get_node(^"Panel") as Control
			var told := page.picture.get_parent() as Control
			for sight: Sight in page.sights:
				page.describe(sight)
				await wait_process_frames(2)
				var about: String = "%s, %s, %s" % [sight.name, language, everything]
				assert_eq(panel.get_global_rect(), PAGE, about)
				assert_true(page.words.get_global_rect().end.y <= told.get_global_rect().end.y, about)
			page.owner.free()


func test_on_a_phone_every_picture_and_its_words_fit_a_finger_in_both_languages() -> void:
	FingerChecks.clear_glass(get_tree(), true)
	for language: String in ["es", "en"]:
		# The headless window is 64 pixels wide.
		get_window().size = PHONE
		var frame := FRAME_SCENE.instantiate() as PhoneFrame
		frame.settings_path = settings_path
		add_child_autofree(frame)
		Habla.set_locale(language)
		var page := _seen_page(true, frame.shell.screen)
		for sight: Sight in page.sights:
			page.describe(sight)
			await wait_process_frames(3)
			assert_eq(FingerChecks.slips(page.owner as Control), PackedStringArray(), "%s, %s" % [sight.name, language])
		for bar: Node in page.find_children("*", "", true, false).filter(func(node: Node) -> bool: return node is LevelBar):
			assert_true((bar as Control).visible, "%s has its cells, %s" % [(bar.get_parent() as Label).text, language])
		frame.free()


func test_nothing_loads_the_postcards_before_the_page_is_open() -> void:
	for path: String in [VitrinaArt.STANDARD_PATH, "res://scenes/shell/recuerdos_screen.tscn", "res://scenes/shell/lo_visto_page.tscn", "res://scenes/shell/sight_picture.tscn"]:
		for needs: String in ResourceLoader.get_dependencies(path):
			assert_false("postales.tres" in needs or "art/postales" in needs, "%s needs %s" % [path, needs])
