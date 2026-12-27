extends GutTest
## la-libreta-de-vuelta (endings-progression "The landing card"): on land the libreta is read back as the
## notebook it is. The days go down the left leaf, then the right; the landing begins a leaf of its own under a
## photo of itself, cut from the ending's picture around whoever stands in it; full leaves turn and no entry is
## cut. The words are as large as the player asked. One player, offline.

const ENDING_SCENE: PackedScene = preload("res://scenes/shell/libreta_ending.tscn")
const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const LONG: String = "En mi casa a esta hora 'tán viendo la novela, si no se fue la luz. Aquí la luz no se va: se pone. Y nadie pide el último, que es lo raro."


func after_each() -> void:
	Letra.size = Letra.Size.NORMAL


func _new_card() -> LibretaEnding:
	var made := ENDING_SCENE.instantiate() as LibretaEnding
	add_child_autofree(made)
	made.set_process(false)
	return made


func _days(count: int, text: String = "Un día más.") -> Array[Dictionary]:
	var made: Array[Dictionary] = []
	for index: int in count:
		made.append({"header": "Día %d · Milla %d" % [index + 2, index * 10], "text": "%d %s" % [index, text]})
	return made


func _landing() -> Array[Dictionary]:
	return [{"header": "Día 7 · Milla 90", "text": "Pisamos arena."}, {"header": Libreta.KEPT_ES, "text": "Ya se lo dije."}]


func _run(ending: int, players: int = 1, companions: Array[StringName] = []) -> RunSummary:
	var made := RunSummary.new()
	made.ending_id = ending
	made.landed = true
	made.ending = true
	for peer: int in range(1, players + 1):
		made.entries.append({"name": "Yuni", "dead": false, "cause": &"", "cause_label": "", "line": "", "line_id": &"", "peer": peer, "route": "Balsa", "route_id": &"raft"})
		made.looks[peer] = {"slot": peer - 1, "pinta": ""}
	for id: StringName in companions:
		made.companion_fates[id] = EndingRoleData.NpcEndState.ARRIVED
	return made


func _drawn(ending: int, players: int = 1, companions: Array[StringName] = []) -> EndingPicture:
	var made := EndingPicture.new()
	made.build(EndingArtData.of(ending), _run(ending, players, companions), GameState.content)
	return made


func _write_all(card: LibretaEnding, count: int) -> void:
	card.advance(LibretaEnding.ACCEPT_DELAY_S)
	while card.shown_count() < count:
		card.skip()


func _left(card: LibretaEnding) -> VBoxContainer:
	return card.get_node(^"%LeftLines") as VBoxContainer


func _right(card: LibretaEnding) -> VBoxContainer:
	return card.get_node(^"%RightLines") as VBoxContainer


func test_one_player_lands_and_reads_the_days_then_the_landing_under_its_photo() -> void:
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	add_child_autofree(screen)
	var made := _run(DataEnums.Ending.SOLO)
	made.ending_pages = [{"header": "", "text": "Solo."}, {"header": "", "text": "Mami, llegué."}]
	made.libreta = _days(5)
	made.landing = _landing()
	screen.show_summary(made, "Otra vez")
	var card: LibretaEnding = screen.ending
	card.set_process(false)
	_write_all(card, 2 + 5)
	assert_eq(card.leaf_texts(_left(card)).size(), 5, "the days down the left leaf")
	assert_eq(_right(card).get_child_count(), 0, "the right one waits for the landing")
	assert_null(card.photo)
	_write_all(card, 2 + 5 + 2)
	assert_eq(card.leaf_texts(_left(card)).size(), 5, "nothing more on the left")
	assert_eq(card.leaf_texts(_right(card)), ["Pisamos arena.", "Ya se lo dije."] as Array[String], "the landing on the right")
	assert_not_null(card.photo, "under its photo")
	assert_eq(_right(card).get_child(0), card.photo)
	assert_eq(card.photo.picture.texture.get_size(), LibretaEnding.PHOTO, "a pixel for a pixel")


func test_the_photo_shows_whoever_stands_in_the_picture() -> void:
	var whole := Vector2(320.0, 180.0)
	for ending: int in EndingScene.IDS:
		for picture: EndingPicture in [_drawn(ending), _drawn(ending, 4, [&"papo", &"yunior", &"dayana"] as Array[StringName])]:
			var region: Rect2 = LibretaEnding.photo_region(picture, whole)
			assert_true(Rect2(Vector2.ZERO, whole).encloses(region), "the photo of ending %d is all picture" % ending)
			for figure: Node2D in picture.figures():
				var body := Rect2(figure.position - Vector2(6.0, 24.0), Vector2(12.0, 24.0))
				assert_true(region.encloses(body), "%s is out of the photo of ending %d, %d people" % [body, ending, picture.figures().size()])
			picture.free()


func test_without_a_picture_the_landing_still_begins_its_own_leaf() -> void:
	var card := _new_card()
	card.play(_days(2) + _landing(), 0, null, 2)
	_write_all(card, 4)
	assert_eq(card.leaf_texts(_left(card)).size(), 2)
	assert_eq(card.leaf_texts(_right(card)), ["Pisamos arena.", "Ya se lo dije."] as Array[String])
	assert_null(card.photo)


func test_days_that_reach_the_right_leaf_give_the_landing_a_clean_pair() -> void:
	var card := _new_card()
	var days: Array[Dictionary] = _days(7, LONG)
	card.play([{"header": "", "text": "Solo."}] as Array[Dictionary] + days + _landing(), 1, _drawn(DataEnums.Ending.SOLO), 8)
	_write_all(card, 8)
	assert_gt(_right(card).get_child_count(), 0, "the days went on to the right leaf")
	_write_all(card, 10)
	assert_eq(card.card_texts(), ["Pisamos arena.", "Ya se lo dije."] as Array[String], "the leaf turned")
	assert_eq(_left(card).get_child(0), card.photo, "and the photo is first")
	assert_eq(card.texts().size(), 10, "every page counts as read")


# The longest lines, at both sizes: whatever is on show is whole, inside its leaf and clear of the hint.
func test_no_entry_is_cut_whatever_the_size_of_the_words() -> void:
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = size
		var card := _new_card()
		var pages: Array[Dictionary] = _days(14, LONG)
		card.play(pages)
		card.advance(LibretaEnding.ACCEPT_DELAY_S)
		var turned: bool = false
		for count: int in range(2, pages.size() + 1):
			var before: int = card.card_texts().size()
			card.skip()
			await wait_process_frames(2)
			turned = turned or card.card_texts().size() < before
			assert_eq(card.card_texts().back(), pages[count - 1]["text"], "the newest is on show")
			for leaf: VBoxContainer in [_left(card), _right(card)]:
				assert_lte(leaf.get_global_rect().end.y, card.card.get_global_rect().end.y - 8.0, "page %d at size %d stays on the leaf" % [count, size])
				assert_almost_eq(leaf.size.x, LibretaEnding.LEAF_PX, 0.5, "a leaf is as wide as it is measured")
		assert_true(turned, "a leaf turned at size %d" % size)
		assert_true(get_viewport().get_visible_rect().encloses(card.card.get_global_rect()))


func test_large_words_are_large_on_the_card_and_the_caption() -> void:
	Letra.size = Letra.Size.LARGE
	var card := _new_card()
	card.play([{"header": "", "text": "Solo."}, {"header": "", "text": "Mami, llegué."}] as Array[Dictionary] + _days(1), 2, _drawn(DataEnums.Ending.SOLO))
	_write_all(card, 2)
	var line := card.get_node(^"%SceneLines").get_child(0).get_child(-1) as Label
	assert_eq(line.get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX)
	_write_all(card, 3)
	assert_eq((_left(card).get_child(0).get_child(-1) as Label).get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX)
