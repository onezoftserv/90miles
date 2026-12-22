extends GutTest
## el-album-page, libreta "El álbum": the libreta page lists every creature kind with a sight line
## after the notes: the ones this install has met with their name and line (and "cazado" once one
## was killed), the rest counted on one line. Read-only and local. Exactly 1 player, offline.

const PAGE_SCENE: PackedScene = preload("res://scenes/shell/libreta_page.tscn")

var perfil_path: String = UserTmp.path("test_el_album_page_perfil.cfg")


func before_each() -> void:
	_forget()


func after_each() -> void:
	_forget()


func _forget() -> void:
	if FileAccess.file_exists(perfil_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(perfil_path))


func _page(perfil: Perfil, locale: String = "es") -> LibretaPage:
	var page := PAGE_SCENE.instantiate() as LibretaPage
	add_child_autofree(page)
	page.album = perfil
	page.show_state(Libreta.open(3, 0), 1, -1.0, locale)
	return page


func test_the_listing_hides_what_was_never_seen() -> void:
	var perfil := Perfil.new(perfil_path)
	perfil.keep_seen(&"morena")
	var killed: Array[StringName] = [&"morena"]
	perfil.keep_killed(killed)
	var rows: Array[Dictionary] = perfil.album_listing()
	assert_eq(rows.size(), AlbumKeeper.total_kinds(), "one row per kind with a line")
	for row: Dictionary in rows:
		if row["id"] == &"morena":
			assert_true(row["seen"])
			assert_true(row["killed"])
			assert_false((row["line"] as String).is_empty(), "its line is shown")
		else:
			assert_false(row["seen"], "%s not seen" % row["id"])
			assert_eq(row["name"], "", "%s keeps its name hidden" % row["id"])
			assert_eq(row["line"], "")


func test_the_page_lists_the_album_after_the_notes() -> void:
	var perfil := Perfil.new(perfil_path)
	perfil.keep_seen(&"land_crab")
	var page := _page(perfil)
	var shown: PackedStringArray = page.album_texts()
	assert_eq(shown.size(), 2, "the crab, and one line for all the others")
	assert_eq(shown[1], "· Te faltan %d por ver." % (AlbumKeeper.total_kinds() - 1))
	var crab := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	var met: int = 0
	for line: String in shown:
		if line.contains(crab.sight_line_es):
			met += 1
			assert_true(line.contains(crab.name_es), "the name beside the line")
			assert_false(line.contains("(cazado)"), "not killed yet")
	assert_eq(met, 1, "the crab's line, once")
	assert_eq(page.album_heading, "Álbum · 1 de %d" % AlbumKeeper.total_kinds(), "the heading counts what was met")


func test_a_kill_and_the_english_page() -> void:
	var perfil := Perfil.new(perfil_path)
	perfil.keep_seen(&"hutia")
	var killed: Array[StringName] = [&"hutia"]
	perfil.keep_killed(killed)
	var page := _page(perfil, "en")
	var hutia := GameState.content.get_entry(&"creatures", &"hutia") as CreatureData
	var found: bool = false
	for line: String in page.album_texts():
		if line.contains(hutia.sight_line_en):
			found = true
			assert_true(line.ends_with("(hunted)"))
	assert_true(found)


func test_no_album_no_rows() -> void:
	var page := _page(null)
	assert_eq(page.album_texts().size(), 0)
