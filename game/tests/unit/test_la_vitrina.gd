extends GutTest
## la-vitrina: every row of the Recuerdos page has its picture, what is closed as a dark shape, and the page keeps
## its size and its words in both languages. With exactly 1 player, offline.

const PAGE_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const ART: VitrinaArt = preload(VitrinaArt.STANDARD_PATH)
const PAGE: Rect2 = Rect2(32.0, 16.0, 576.0, 328.0)
const SOLO_ENDING: StringName = &"ending_solo"

var perfil_path: String = UserTmp.path("test_la_vitrina.cfg")


func before_each() -> void:
	_forget()


func after_each() -> void:
	Habla.set_locale("es")
	_forget()


func _forget() -> void:
	if FileAccess.file_exists(perfil_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(perfil_path))


# Someone who has played a lot: a full log, one keepsake still closed, points to spend and one boost bought.
func _perfil() -> Perfil:
	var perfil := Perfil.load_from(perfil_path)
	perfil.runs = 24
	perfil.landings = 6
	perfil.best_mile = 90
	perfil.experiencia_level = 3
	perfil.puntos = 7
	for keepsake: KeepsakeData in Recuerdos.all():
		perfil.keepsakes.append(String(keepsake.id))
	perfil.keepsakes.remove_at(1)
	perfil.keep_ending(String(SOLO_ENDING))
	perfil.add_count(Perfil.ISLE_COUNT % "sandbar")
	perfil.add_count(Perfil.ROUTE_COUNT % "raft")
	for number: int in 4:
		perfil.run_log.append({"number": 24 - number, "landed": false, "days": 12, "islands": 4, "end": "Guardacostas", "ending": ""})
	# A second line under the record: the fullest page.
	perfil.carried_xp[int(DataEnums.Skill.values()[0])] = 1000
	perfil.taught_recipes = PackedStringArray(["pesquero"])
	assert_true(Puntos.buy(perfil, &"aguante"))
	return perfil


func _page(perfil: Perfil) -> RecuerdosScreen:
	var page := PAGE_SCENE.instantiate() as RecuerdosScreen
	add_child_autofree(page)
	page.show_profile(perfil)
	return page


func test_every_cay_way_off_ending_and_boost_has_a_picture_of_its_own() -> void:
	assert_eq(ART.problems(), PackedStringArray())
	assert_eq(VitrinaArt.SIDES, RecuerdosScreen.PageSide.size())
	var nothing: Rect2 = (ART.empty() as AtlasTexture).region
	for group: Array[Sight] in [LoVisto.isles(), LoVisto.ways()] as Array[Array]:
		var used: Dictionary[Rect2, String] = {}
		for sight: Sight in group:
			var picture := ART.of_sight(sight, true) as AtlasTexture
			assert_ne(picture.atlas, ART.endings, "%s: add a column to the sheet and its id to vitrina_art.tres" % sight.name)
			assert_false(used.has(picture.region), "%s has the picture of %s" % [sight.name, used.get(picture.region, "")])
			used[picture.region] = sight.name
			var shape := ART.of_sight(sight, false) as AtlasTexture
			assert_eq(shape.region.position, picture.region.position + Vector2(0.0, VitrinaArt.CELL.y), "%s: its own shape under it" % sight.name)
	for id: StringName in Finales.ids():
		assert_ne((ART.of_ending(id, true) as AtlasTexture).region, nothing, id)
		assert_eq((ART.of_ending(id, false) as AtlasTexture).region, nothing, id)
	for boost: StringName in Puntos.tuning().boosts:
		assert_eq(ART.of_boost(boost, Puntos.tuning(), GameState.content).get_size(), Vector2(16.0, 16.0), boost)


func test_something_with_no_picture_yet_shows_the_empty_place() -> void:
	var sight := Sight.new()
	sight.isle = &"cayo_nuevo"
	sight.family = 0
	assert_eq((ART.of_sight(sight, true) as AtlasTexture).region, (ART.empty() as AtlasTexture).region)
	assert_eq((ART.of_ending(&"ending_nuevo", true) as AtlasTexture).region, (ART.empty() as AtlasTexture).region)


func test_solo_a_closed_keepsake_is_a_dark_shape_in_its_row_and_in_the_case() -> void:
	var page := _page(_perfil())
	for i: int in page.ids.size():
		var picture := RowPicture.of(page.buttons()[i])
		assert_eq(picture.picture, Recuerdos.data(page.ids[i]).sprite, page.ids[i])
		assert_eq(picture.shut, i == 1, page.ids[i])
	page.describe(page.ids[0])
	assert_eq(page.case_thing.texture, Recuerdos.data(page.ids[0]).sprite)
	assert_eq(page.case_thing.modulate, Color.WHITE)
	page.describe(page.ids[1])
	assert_eq(page.case_thing.modulate, Color.BLACK)
	page.describe_boost(&"soga")
	assert_eq(page.case_thing.texture, (GameState.content.get_entry(&"items", &"rope") as ItemData).sprite)
	assert_eq(page.case_thing.modulate, Color.WHITE)
	page.turn_page(true)
	assert_false(page.case_box.is_visible_in_tree(), "the endings have their own picture there")


func test_the_words_begin_after_the_picture_whatever_the_button_looks_like() -> void:
	var button := Button.new()
	add_child_autofree(button)
	button.text = "Soga"
	var narrow: float = button.get_combined_minimum_size().x
	RowPicture.show_on(button, null)
	var from: float = RowPicture.EDGE_PX + RowPicture.WELL_PX + RowPicture.GAP_PX
	for look: StringName in [&"", RecuerdosScreen.LOCKED_LOOK, &""] as Array[StringName]:
		button.theme_type_variation = look
		for state: StringName in RowPicture.STATES:
			assert_eq(button.get_theme_stylebox(state).content_margin_left, from, "%s, %s" % [look, state])
		var plain := Button.new()
		plain.theme_type_variation = look
		add_child_autofree(plain)
		assert_eq((button.get_theme_stylebox(&"normal") as StyleBoxTexture).modulate_color, (plain.get_theme_stylebox(&"normal") as StyleBoxTexture).modulate_color, "and it still looks like one")
	assert_gt(button.get_combined_minimum_size().x, narrow)
	RowPicture.show_on(button, null, true)
	assert_eq(button.find_children("*", "RowPicture", true, false).size(), 1, "one picture a row")


func test_a_press_on_the_picture_is_a_press_on_the_row() -> void:
	# A picture of its own: what runs the tests has a window over the screen's.
	var view := SubViewport.new()
	view.size = Vector2i(640, 360)
	add_child_autofree(view)
	var page := PAGE_SCENE.instantiate() as RecuerdosScreen
	view.add_child(page)
	page.show_profile(_perfil())
	await wait_process_frames(2)
	var at: Vector2 = RowPicture.of(page.buttons()[0]).get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = pressed
		click.position = at
		click.global_position = at
		view.push_input(click, true)
	assert_eq(page.perfil.chosen(), [page.ids[0]] as Array[StringName])


func test_the_page_keeps_its_size_and_every_row_its_words_in_both_languages() -> void:
	for language: String in ["es", "en"]:
		Habla.set_locale(language)
		_forget()
		var page := _page(_perfil())
		var panel := page.get_node(^"Panel") as Control
		await wait_process_frames(3)
		for id: StringName in page.ids:
			page.describe(id)
			await wait_process_frames(2)
			assert_eq(panel.get_global_rect(), PAGE, "%s, %s" % [id, language])
		for boost: StringName in Puntos.tuning().boosts:
			page.describe_boost(boost)
			await wait_process_frames(2)
			assert_eq(panel.get_global_rect(), PAGE, "%s, %s" % [boost, language])
		for row: Button in page.buttons() + page.boost_buttons():
			_has_all_its_words(row, language)
		page.turn_page(true)
		for id: StringName in page.ending_ids:
			page.describe_ending(id)
			await wait_process_frames(2)
			assert_eq(panel.get_global_rect(), PAGE, "%s, %s" % [id, language])
		page.show_side(RecuerdosScreen.PageSide.SEEN)
		for sight: Sight in page.seen_page.sights:
			page.seen_page.describe(sight)
			await wait_process_frames(2)
			assert_eq(panel.get_global_rect(), PAGE, "%s, %s" % [sight.name, language])
		for row: Button in page.seen_page.buttons():
			_has_all_its_words(row, language)
		page.free()


# a-las-claras: what the sea's help eases and how it moves takes its four rows at every level, never a fifth.
func test_the_page_keeps_its_size_at_every_level() -> void:
	for language: String in ["es", "en"]:
		Habla.set_locale(language)
		for level: int in Experiencia.tuning().max_level + 1:
			_forget()
			var perfil: Perfil = _perfil()
			perfil.experiencia_level = level
			var page := _page(perfil)
			await wait_process_frames(2)
			assert_eq((page.get_node(^"Panel") as Control).get_global_rect(), PAGE, "level %d, %s" % [level, language])
			page.free()


# Four runs that ended in long words, under two lines of record, pushed the paper and its buttons 9 px down.
func test_the_log_says_the_runs_that_fit_and_the_endings_side_all_of_them() -> void:
	Habla.set_locale("en")
	var perfil := _perfil()
	for entry: Dictionary in perfil.run_log:
		entry["died_of"] = String(DeathCause.HURRICANE)
	var page := _page(perfil)
	assert_lte(page._rows_in(page.log_label), RecuerdosScreen.LOG_ROWS)
	assert_gte(page.log_label.text.count("\n"), 1, "the last run always")
	assert_string_contains(page.log_label.text, "24 · ", "newest first")
	assert_eq(page.endings_log.text, RecuerdosScreen.log_text(perfil), "every run it has")
	page.log_rows = 0
	assert_eq(page.log_label.text, page.endings_log.text, "and where it scrolls too")


func _has_all_its_words(row: Button, language: String) -> void:
	var box: StyleBox = row.get_theme_stylebox(&"normal")
	var room: float = row.size.x - box.content_margin_left - box.content_margin_right
	if row.icon != null:
		room -= row.icon.get_width() + row.get_theme_constant(&"h_separation")
	var wide: float = row.get_theme_font(&"font").get_string_size(row.text, HORIZONTAL_ALIGNMENT_LEFT, -1, row.get_theme_font_size(&"font_size")).x
	assert_true(wide <= room, "%s, %s: %.0f of %.0f" % [row.text, language, wide, room])


func test_solo_the_level_the_points_and_the_lists_have_their_cells() -> void:
	var page := _page(_perfil())
	await wait_process_frames(3)
	var level := page.level.find_children("*", "LevelBar", false, false)[0] as LevelBar
	assert_eq([level.level, level.most], [3, Experiencia.tuning().max_level])
	assert_true(level.is_visible_in_tree())
	var row: Rect2 = AfterWords.first_row(page.level)
	assert_gt(level.position.x, row.end.x, "after the words")
	assert_true(level.position.y >= row.position.y - 1.0 and level.position.y + level.size.y <= row.end.y + 1.0, "on their row")
	var points := page.points.find_children("*", "LevelBar", false, false)[0] as LevelBar
	assert_eq([points.level, points.most], [page.perfil.puntos, Puntos.tuning().max_banked])
	page.buy_boost(&"soga")
	assert_eq(points.level, page.perfil.puntos)
	page.show_side(RecuerdosScreen.PageSide.SEEN)
	await wait_process_frames(3)
	var bars: Array[Node] = page.seen_page.find_children("*", "LevelBar", true, false)
	assert_eq(bars.size(), 2)
	assert_eq([(bars[0] as LevelBar).level, (bars[0] as LevelBar).most], [1, LoVisto.isles().size()])


func test_what_stands_after_the_words_goes_when_they_fill_the_row() -> void:
	var label := Label.new()
	label.theme_type_variation = &"PanelLabel"
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size = Vector2(160.0, 40.0)
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	add_child_autofree(label)
	var bar := LevelBar.small(8, 3)
	AfterWords.put(label, bar)
	label.text = "Nivel 3"
	await wait_process_frames(3)
	assert_true(bar.visible)
	var near: float = bar.position.x
	label.text = "Nivel 3 de 8 y\notra cosa más larga debajo"
	await wait_process_frames(3)
	assert_true(bar.visible, "the first row alone counts")
	assert_gt(bar.position.x, near)
	label.text = "Nivel 3 de 8 y muchas palabras más que llenan la fila"
	await wait_process_frames(3)
	assert_false(bar.visible)
	label.text = ""
	await wait_process_frames(3)
	assert_false(bar.visible)


func test_solo_a_read_ending_is_mounted_and_one_to_read_has_its_place_marked() -> void:
	var page := _page(_perfil())
	page.turn_page(true)
	page.describe_ending(SOLO_ENDING)
	assert_false(page.stamp.mount.empty)
	assert_eq(page.stamp.mount.size, page.stamp.size, "over the whole picture")
	for i: int in page.ending_ids.size():
		if page.ending_ids[i] != SOLO_ENDING:
			page.describe_ending(page.ending_ids[i])
			assert_true(page.stamp.mount.empty)
		assert_eq((RowPicture.of(page.ending_buttons()[i]).picture as AtlasTexture).region, (ART.of_ending(page.ending_ids[i], page.ending_ids[i] == SOLO_ENDING) as AtlasTexture).region)


func test_a_new_cay_and_a_new_ending_show_that_picture_among_the_prizes() -> void:
	var hole: Sight = LoVisto.isles()[5]
	var places := PrizeRow.new(RunPrize.sights([hole] as Array[Sight], Vector2i(5, 18)))
	autofree(places)
	assert_eq((places.icon.texture as AtlasTexture).region, (ART.of_sight(hole, true) as AtlasTexture).region)
	assert_true(Rect2(Vector2.ZERO, places.well.custom_minimum_size).encloses(Rect2(places.icon.position, places.icon.size)), "inside its well")
	var ending := PrizeRow.new(RunPrize.ending(SOLO_ENDING, "Solo", 1, 6))
	autofree(ending)
	assert_eq((ending.icon.texture as AtlasTexture).atlas, ART.endings)


func test_a_closed_row_is_pale_on_a_phone_too() -> void:
	var root := Control.new()
	root.theme = FingerMenus.theme()
	add_child_autofree(root)
	var row := Button.new()
	row.theme_type_variation = RecuerdosScreen.LOCKED_LOOK
	row.text = "¿?"
	root.add_child(row)
	RowPicture.show_on(row, ART.empty())
	var pale: Color = (ThemeDB.get_project_theme().get_stylebox(&"normal", RecuerdosScreen.LOCKED_LOOK) as StyleBoxTexture).modulate_color
	assert_eq((row.get_theme_stylebox(&"normal") as StyleBoxTexture).modulate_color, pale)
	assert_true(row.get_combined_minimum_size().y >= FingerMenus.TALL)
	row.size = row.get_combined_minimum_size()
	assert_eq(RowPicture.of(row).size.y, row.size.y - 2.0 * RowPicture.EDGE_PX, "and its picture's well as tall as it")
