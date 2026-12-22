extends GutTest
## las-estampas-guardadas (endings-progression "The endings' pictures kept"), with exactly 1 player,
## offline: on the "Finales" page a read ending shows its picture with the player's own look in it, an
## unread one an empty page; the keepsakes' side is as it was.

const PAGE_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")

var perfil_path: String = UserTmp.path("test_las_estampas_guardadas.cfg")


func after_each() -> void:
	if FileAccess.file_exists(perfil_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(perfil_path))


func _page(read: Array[StringName], pinta: String = "") -> RecuerdosScreen:
	var perfil := Perfil.load_from(perfil_path)
	for id: StringName in read:
		perfil.keep_ending(String(id))
	var page := PAGE_SCENE.instantiate() as RecuerdosScreen
	page.pinta = pinta
	add_child_autofree(page)
	page.show_profile(perfil)
	return page


func test_a_read_ending_shows_its_picture_and_an_unread_one_an_empty_page() -> void:
	var page := _page([&"ending_solo"])
	assert_false(page.stamp.visible, "none among the keepsakes")
	page.turn_page(true)
	assert_true(page.stamp.visible)
	page.describe_ending(&"ending_solo")
	assert_false(page.stamp.blank.visible)
	assert_eq(page.stamp.picture().art, EndingArtData.of(DataEnums.Ending.SOLO))
	page.describe_ending(&"ending_devuelto")
	assert_true(page.stamp.blank.visible, "nothing of it is told")
	assert_null(page.stamp.picture())
	page.describe_ending(&"ending_solo")
	assert_false(page.stamp.blank.visible, "and back")


func test_each_side_shows_what_is_its_own() -> void:
	var page := _page([])
	assert_true(page.level.visible and page.record.visible and page.log_label.visible)
	page.turn_page(true)
	assert_false(page.level.visible or page.record.visible or page.log_label.visible)
	assert_true(page.endings_log.is_visible_in_tree())
	assert_eq(page.endings_log.text, page.log_label.text, "the same log, under the names")
	page.turn_page(false)
	assert_true(page.level.visible and page.record.visible and page.log_label.visible)
	assert_false(page.stamp.visible)


func test_every_ending_has_its_picture_with_one_player_in_it() -> void:
	for id: StringName in Finales.ids():
		var made: EndingPicture = EndingPicture.for_album(id, "", GameState.content)
		assert_not_null(made, "%s" % id)
		if made == null:
			continue
		autofree(made)
		var players: Array[Dictionary] = made.people.filter(func(person: Dictionary) -> bool: return person["kind"] == EndingPicture.Kind.PLAYER)
		assert_eq(players.size(), 1, "%s: the player" % id)
		assert_eq(made.people.size() - 1, made.art.album_party.size(), "%s: and everyone its data names" % id)
		assert_eq(made.chairs.size(), made.art.album_lost.size(), "%s: a chair each" % id)
		assert_eq(made.landed_in, DataEnums.Vessel.RAFT, "%s" % id)
	assert_null(EndingPicture.for_album(&"no_such_ending", "", GameState.content))


func test_who_stands_in_them_fits_the_ending() -> void:
	assert_true(EndingArtData.of(DataEnums.Ending.SOLO).album_party.is_empty(), "alone")
	assert_gt(EndingArtData.of(DataEnums.Ending.TODOS).album_party.size(), 1, "everyone")
	assert_true(EndingArtData.of(DataEnums.Ending.TODOS).album_lost.is_empty(), "and nobody missing")
	assert_false(EndingArtData.of(DataEnums.Ending.LOS_QUE_LLEGAMOS).album_lost.is_empty(), "somebody is")
	var boy: EndingPicture = autofree(EndingPicture.for_album(&"ending_el_nino", "", GameState.content)) as EndingPicture
	assert_true(boy.people.any(func(person: Dictionary) -> bool: return person.get("lead", false)), "the kid leads")


func test_the_player_stands_in_their_own_look() -> void:
	var pinta: String = Pinta.make(Pinta.BODIES[1], 2, &"hair_3")
	assert_false(pinta.is_empty())
	var page := _page([&"ending_solo"], pinta)
	page.turn_page(true)
	page.describe_ending(&"ending_solo")
	assert_eq(page.stamp.picture().people[0]["pinta"], pinta)


func test_the_windows_over_the_settings_dim_them() -> void:
	for path: String in ["res://scenes/shell/comfort_screen.tscn", "res://scenes/shell/sound_screen.tscn"]:
		var window := (load(path) as PackedScene).instantiate() as Control
		autofree(window)
		var shade := window.get_node_or_null(^"Shade") as ColorRect
		assert_not_null(shade, path)
		if shade == null:
			continue
		assert_eq(shade.get_index(), 0, "behind the window's own panel")
		assert_gt(shade.color.a, 0.0)
		assert_eq([shade.anchor_right, shade.anchor_bottom], [1.0, 1.0], "over the whole page")
