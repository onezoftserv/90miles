extends GutTest
## quien-es-quien: the third list of "Lo visto" is everybody a run may meet: with their figure, who they are and the
## runs they were met in once met, and before that their shape, the cay where they may be and what to look for. With
## exactly 1 player, offline.

const PAGE_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const ART: VitrinaArt = preload(VitrinaArt.STANDARD_PATH)
const PAINT: GDScript = preload("res://tests/manual/paint_people.gd")
# The most letters of who somebody is and of a clue: what the page holds beside the figure.
const MOST_ABOUT: int = 300
const MOST_CLUE: int = 110

var settings_path: String = UserTmp.path("test_quien_es_quien_solo.cfg")
var perfil_path: String = Perfil.path_beside(settings_path)


func before_each() -> void:
	_forget()


func after_each() -> void:
	Habla.set_locale("es")
	_forget()


func _forget() -> void:
	for path: String in [settings_path, settings_path + ".bak", perfil_path, perfil_path + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _perfil(keys: Array[String] = []) -> Perfil:
	var perfil := Perfil.load_from(perfil_path)
	perfil.runs = 4
	for key: String in keys:
		perfil.add_count(key)
	perfil.save()
	return perfil


func _met(id: String) -> String:
	return Conocidos.COUNT_KEY % id


func _person(id: StringName, perfil: Perfil) -> Sight:
	for sight: Sight in LoVisto.people(perfil):
		if sight.npc == id:
			return sight
	return null


func _page(perfil: Perfil) -> LoVistoPage:
	var page := PAGE_SCENE.instantiate() as RecuerdosScreen
	add_child_autofree(page)
	page.show_profile(perfil)
	page.show_side(RecuerdosScreen.PageSide.SEEN)
	return page.seen_page


# The page's row of person `id`.
func _row(page: LoVistoPage, id: StringName) -> int:
	return page.sights.find_custom(func(sight: Sight) -> bool: return sight.npc == id)


# Everybody who can be on the page: the ones on the way, and the ones there only once met.
func _everybody() -> Array[Sight]:
	var perfil := Perfil.new()
	for id: StringName in GameState.content.list_ids(Conocidos.CONTENT_TYPE):
		perfil.add_count(_met(String(id)))
	return LoVisto.people(perfil)


# --- what the page says ------------------------------------------------------------------------------------

func test_solo_somebody_met_shows_who_they_are_and_somebody_not_met_where_to_look() -> void:
	var page := _page(_perfil([Perfil.ISLE_COUNT % "rock_colony", _met("el_loco"), _met("el_loco"), _met("papo"), Perfil.NPC_LANDED_COUNT % "papo"]))
	var isles_and_ways: int = LoVisto.isles().size() + LoVisto.ways().size()
	assert_eq(page.sights.size(), isles_and_ways + LoVisto.people(page._perfil).size(), "after the cays and the ways off")
	assert_gte(_row(page, &"el_loco"), isles_and_ways)
	var loco := GameState.content.get_entry(&"npcs", &"el_loco") as NpcData
	page.describe(page.sights[_row(page, &"el_loco")])
	assert_eq(page.buttons()[_row(page, &"el_loco")].text, "El Loco")
	assert_eq([page.title.text, page.about.text, page.words.text], ["El Loco", loco.description_es, "Se han visto en 2 travesías."])
	page.describe(page.sights[_row(page, &"papo")])
	assert_eq(page.words.text, "Se han visto en una travesía. Ya llegó a la Florida una vez.")
	var yusnavy := GameState.content.get_entry(&"npcs", &"yusnavy") as NpcData
	page.describe(page.sights[_row(page, &"yusnavy")])
	assert_eq(page.buttons()[_row(page, &"yusnavy")].text, "¿?")
	assert_eq(page.title.text, "¿?")
	assert_false(page.about.visible)
	assert_eq(page.words.text, "En el cayo de piedra, por la milla 20, puede haber alguien que falta en esta lista. " + yusnavy.unmet_hint_es, "the cay the player knows, not the first of all")
	page.describe(page.sights[_row(page, &"rosita")])
	assert_string_starts_with(page.words.text, "En un cayo que falta en esta lista, por la milla 52, puede haber alguien que falta también. ")


# falta-en-la-lista: he stands on dunes and scrub, and neither of these cays has any.
func test_nobody_is_looked_for_where_they_never_stand() -> void:
	var perfil := _perfil([Perfil.ISLE_COUNT % "rock_colony", Perfil.ISLE_COUNT % "mangrove_maze"])
	var said: String = LoVisto.words(_person(&"yunior", perfil), perfil, [])
	assert_string_starts_with(said, "En un cayo que falta en esta lista, por la milla 6, ")
	perfil.add_count(Perfil.ISLE_COUNT % "coast_cay")
	assert_string_contains(LoVisto.words(_person(&"yunior", perfil), perfil, []), "puede haber alguien que falta en esta lista")


# falta-en-la-lista: a run put away for another day is not counted yet, so the page speaks of the list alone.
func test_what_is_missing_is_missing_from_the_list() -> void:
	for text: String in [LoVisto.PERSON_AT, LoVisto.PERSON_UNSEEN, LoVisto.WAY_FROM_UNSEEN]:
		assert_string_contains(text, "falta en esta lista")
		assert_string_contains(Habla.t(text), "falta en esta lista")
		assert_false(text.contains("no conoces") or text.contains("no has visto"), text)


func test_the_words_count_the_runs_in_both_languages() -> void:
	var perfil := _perfil()
	for id: String in ["tomas", "ramon"]:
		for time: int in 3:
			perfil.add_count(_met(id))
	for time: int in 2:
		perfil.add_count(Perfil.NPC_LANDED_COUNT % "tomas")
	assert_eq(LoVisto.words(_person(&"tomas", perfil), perfil, []), "Se han visto en 3 travesías. Ya ha llegado a la Florida 2 veces.")
	assert_eq(LoVisto.words(_person(&"ramon", perfil), perfil, []), "Se han visto en 3 travesías.")
	Habla.set_locale("en")
	assert_eq(LoVisto.words(_person(&"tomas", perfil), perfil, []), "You've met on 3 runs. They've made it to Florida 2 times.")


# --- who is on it --------------------------------------------------------------------------------------------

func test_everybody_on_the_way_waits_on_some_cay_the_page_can_name() -> void:
	var perfil := _perfil()
	var last: int = 0
	for sight: Sight in LoVisto.people(perfil):
		assert_false(sight.from.is_empty(), "%s: no cay of the journey stands them" % sight.npc)
		assert_eq(sight.from.size(), sight.from_stops.size(), sight.npc)
		var earliest: int = Array(sight.from_stops).min()
		assert_gte(earliest, last, "%s: in the order a run may meet them" % sight.npc)
		last = earliest
	var caridad: Array = _person(&"caridad", perfil).from.map(func(isle: Sight) -> String: return VitrinaArt.cay_id(isle))
	assert_eq(caridad, ["lighthouse_caridad"], "she is not on the dark lighthouse")
	assert_eq(Array(_person(&"tito", perfil).from_stops), [5, 5], "the reef is on three stops, and he is on the last of them")


func test_the_captain_comes_last_and_only_once_met() -> void:
	assert_null(_person(&"rodriguez", _perfil()))
	var perfil := _perfil([_met("rodriguez")])
	var people: Array[Sight] = LoVisto.people(perfil)
	assert_eq(people[-1].npc, &"rodriguez")
	assert_eq(LoVisto.words(people[-1], perfil, []), "Se han visto en una travesía.")


func test_everybody_says_who_they_are_and_leaves_a_clue_without_their_name() -> void:
	var clues := PackedStringArray()
	for sight: Sight in _everybody():
		var npc := GameState.content.get_entry(&"npcs", sight.npc) as NpcData
		for about: String in [npc.description_es, npc.description_en]:
			assert_between(about.length(), 40, MOST_ABOUT, "%s: %s" % [sight.npc, about])
		if sight.from.is_empty():
			continue
		for clue: String in [npc.unmet_hint_es, npc.unmet_hint_en]:
			assert_between(clue.length(), 10, MOST_CLUE, "%s: %s" % [sight.npc, clue])
			assert_false(clues.has(clue), clue)
			clues.append(clue)
			for word: String in (npc.name_es + " " + npc.name_en).split(" "):
				if word.length() > 3:
					assert_false(word.to_lower() in clue.to_lower(), "%s gives the name away: %s" % [sight.npc, clue])


# --- how they look ------------------------------------------------------------------------------------------

func test_everybody_has_a_figure_and_the_sheet_is_the_one_of_their_looks() -> void:
	var ids: Array[StringName] = []
	for sight: Sight in _everybody():
		ids.append(sight.npc)
		assert_has(ART.person_ids, sight.npc, "add the id at the end of person_ids in vitrina_art.tres and run tests/manual/paint_people.tscn")
	assert_eq(ART.person_ids.size(), ids.size(), "and none that is gone")
	var fresh := PAINT.call(&"sheet_of", ART.person_ids) as Image
	var kept: Image = ART.people.get_image()
	kept.convert(Image.FORMAT_RGBA8)
	assert_eq(kept.get_size(), fresh.get_size())
	for i: int in ART.person_ids.size():
		var cell := Rect2i(Vector2i(i * int(VitrinaArt.FIGURE.x), 0), Vector2i(VitrinaArt.FIGURE))
		var differs: int = 0
		for y: int in cell.size.y:
			for x: int in cell.size.x:
				var a: Color = kept.get_pixelv(cell.position + Vector2i(x, y))
				var b: Color = fresh.get_pixelv(cell.position + Vector2i(x, y))
				if a.a8 != b.a8 or (a.a8 > 0 and a != b):
					differs += 1
		assert_eq(differs, 0, "%s looks otherwise now: run tests/manual/paint_people.tscn" % ART.person_ids[i])


func test_solo_somebody_not_met_is_a_shape_in_the_row_and_over_the_words() -> void:
	var page := _page(_perfil([_met("tito")]))
	for id: StringName in [&"tito", &"fefa"] as Array[StringName]:
		var met: bool = id == &"tito"
		var at: int = _row(page, id)
		var row := RowPicture.of(page.buttons()[at])
		assert_eq((row.picture as AtlasTexture).atlas, ART.people, id)
		assert_eq(row.shut, not met, id)
		page.describe(page.sights[at])
		await wait_process_frames(2)
		assert_eq((page.picture.picture.texture as AtlasTexture).region, (ART.of_person(id) as AtlasTexture).region, id)
		assert_eq(page.picture.picture.modulate, Color.WHITE if met else Color.BLACK, id)
		assert_eq(page.picture.picture.size, VitrinaArt.FIGURE * SightPicture.SCENE_SCALE, id)
	page.describe(page.sights[-1])
	page.describe(page.sights[LoVisto.isles().size()])
	assert_eq(page.picture.picture.modulate, Color.WHITE, "a way off has its own dark shape")


func test_somebody_with_no_figure_yet_shows_the_empty_place() -> void:
	var sight := Sight.new()
	sight.npc = &"gente_nueva"
	assert_eq((ART.of_sight(sight, true) as AtlasTexture).region, (ART.empty() as AtlasTexture).region)
	assert_eq((ART.of_person(&"gente_nueva") as AtlasTexture).region, (ART.empty() as AtlasTexture).region)


func test_solo_the_summary_shows_the_face_of_the_first_one_met() -> void:
	var prize: RunPrize = RunPrize.people([&"mirta", &"tito"] as Array[StringName], Vector2i(2, 25))
	var row := PrizeRow.new(prize)
	add_child_autofree(row)
	assert_eq((row.icon.texture as AtlasTexture).region, (ART.of_sight(prize.first_sight, true) as AtlasTexture).region)
	assert_eq(prize.first_sight.npc, &"mirta")
