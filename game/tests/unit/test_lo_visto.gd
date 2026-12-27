extends GutTest
## lo-visto: the third side of the Recuerdos page lists every cay of the journey and every way off one, by
## name once seen and with where to look for it before; the run summary counts the first times, and the
## closest goal may be a way off a cay the player knows. With exactly 1 player, offline.

const PAGE_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SECRET: StringName = &"cayo_sin_norte"

var settings_path: String = UserTmp.path("test_lo_visto.cfg")
var perfil_path: String = Perfil.path_beside(settings_path)


func before_each() -> void:
	_forget()


func after_each() -> void:
	Habla.set_locale("es")
	NetManager.leave()
	WeatherManager.stop()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, perfil_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _perfil(keys: Array[String] = []) -> Perfil:
	var perfil := Perfil.load_from(perfil_path)
	perfil.runs = 4
	for key: String in keys:
		perfil.add_count(key)
	perfil.save()
	return perfil


func _named(sights: Array[Sight], shown: String) -> Sight:
	for sight: Sight in sights:
		if sight.name == shown:
			return sight
	return null


# --- what there is to see -----------------------------------------------------------------------------

func test_every_cay_of_the_journey_is_listed_once_with_its_variants() -> void:
	var names := PackedStringArray()
	var keys := PackedStringArray()
	for isle: Sight in LoVisto.isles():
		assert_false(names.has(isle.name), "%s twice" % isle.name)
		names.append(isle.name)
		keys.append_array(isle.keys)
		assert_false(isle.about.is_empty(), "%s says what it is" % isle.name)
		assert_false(String(SECRET) in isle.keys[0], "the secret cay is never named")
	for index: int in range(1, Journey.island_count() + 1):
		for id: StringName in Journey.pool(index):
			assert_has(keys, Perfil.ISLE_COUNT % String(id))
	assert_has(keys, Perfil.ISLE_COUNT % "lighthouse_caridad.apagado")
	assert_has(keys, Perfil.ISLE_COUNT % "sandbar.gemelos", "a drawn island's too")


func test_every_route_is_a_way_off_and_one_name_is_one_way() -> void:
	var ways: Array[Sight] = LoVisto.ways()
	var keys := PackedStringArray()
	for way: Sight in ways:
		keys.append_array(way.keys)
	for id: StringName in GameState.content.list_ids(&"routes"):
		assert_eq(keys.count(Perfil.ROUTE_COUNT % String(id)), 1, id)
	assert_eq(_named(ways, "La Esperanza II").keys.size(), 2, "mended or with Ramón, it is one boat")
	assert_eq(ways[0].name, "Balsa", "the first island's own comes first")


func test_what_is_missing_says_where_in_both_languages() -> void:
	var perfil := _perfil()
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var isles: Array[Sight] = LoVisto.isles()
		for sight: Sight in isles + LoVisto.ways():
			var said: String = LoVisto.words(sight, perfil, isles)
			assert_false(said.is_empty() or "%" in said, "%s: %s" % [sight.name, said])
			assert_false(sight.name in said, "it never gives the name away: %s" % said)


func test_solo_the_words_lead_from_what_the_player_knows() -> void:
	var perfil := _perfil([Perfil.ISLE_COUNT % "lighthouse_caridad"])
	var isles: Array[Sight] = LoVisto.isles()
	assert_eq(LoVisto.words(_named(isles, "El cayo del manglar"), perfil, isles), "Queda por la milla 20 o la 35. Escógelo donde el camino se parte en dos.")
	assert_eq(LoVisto.words(_named(isles, "El último banco"), perfil, isles), "Queda por la milla 70.")
	assert_eq(LoVisto.words(_named(isles, "El faro a oscuras"), perfil, isles), "Donde viste el cayo del faro hay veces que encuentras otra cosa.")
	assert_eq(LoVisto.words(_named(isles, "El cayo del faro"), perfil, isles), "Pasaste por ahí una vez.")
	var ways: Array[Sight] = LoVisto.ways()
	assert_eq(LoVisto.words(_named(ways, "El bote de remos"), perfil, isles), "En el cayo del faro hay otra manera de salir. En el muelle queda algo lleno de agua de lluvia que todavía flota. Le falta con qué remar.")
	assert_string_contains(LoVisto.words(_named(ways, "El bote de la familia"), perfil, isles), "todavía no has visto, por la milla 52")
	assert_string_contains(LoVisto.words(_named(ways, "La chalupa de la guardia"), perfil, isles), "Cuando la guardia se baja")
	var yachts := _perfil([Perfil.ISLE_COUNT % "wreck_freighter.yates"])
	assert_eq(LoVisto.words(_named(ways, "La lancha varada"), yachts, isles).get_slice(".", 0), "En el cementerio de yates hay veces que aparece otra manera de salir", "the yachts have a launch of their own in the freighter's place")


func test_a_cay_counted_before_its_variants_were_is_the_standard_one() -> void:
	var perfil := _perfil()
	perfil.add_count(Perfil.FAMILY_COUNT % DataEnums.ChainFamily.LIGHTHOUSE, 3)
	var isles: Array[Sight] = LoVisto.isles()
	assert_eq(LoVisto.times(_named(isles, "El cayo del faro"), perfil), 3)
	assert_false(LoVisto.seen(_named(isles, "El faro a oscuras"), perfil))
	perfil.add_count(Perfil.FAMILY_COUNT % DataEnums.ChainFamily.LIGHTHOUSE)
	perfil.add_count(Perfil.ISLE_COUNT % "lighthouse_caridad.apagado")
	assert_eq(LoVisto.times(_named(isles, "El cayo del faro"), perfil), 3, "a run on the other one adds nothing here")
	assert_eq(LoVisto.times(_named(isles, "El faro a oscuras"), perfil), 1)


# --- the page -------------------------------------------------------------------------------------------

func test_solo_the_page_turns_to_what_was_seen_and_back() -> void:
	var page := PAGE_SCENE.instantiate() as RecuerdosScreen
	add_child_autofree(page)
	page.show_profile(_perfil([Perfil.ISLE_COUNT % "sandbar", Perfil.ROUTE_COUNT % "raft"]))
	assert_false(page.seen_page.visible)
	page.seen_button.pressed.emit()
	assert_true(page.seen_page.visible)
	assert_eq(page.heading.text, "Lo visto")
	assert_eq(page.seen_button.text, "Recuerdos")
	var rows: Array[Button] = page.seen_page.buttons()
	assert_eq(rows.size(), LoVisto.isles().size() + LoVisto.ways().size() + LoVisto.people(page.perfil).size())
	assert_eq(rows[0].text, "El banco de arena")
	assert_eq(String(rows[0].theme_type_variation), "")
	assert_eq(rows[1].text, "¿? · milla 0")
	assert_eq(rows[1].theme_type_variation, RecuerdosScreen.LOCKED_LOOK)
	assert_true(rows[1].has_focus(), "on the first one still to see")
	assert_false("gemelos" in page.seen_page.title.text)
	rows[0].grab_focus()
	assert_eq(page.seen_page.title.text, "El banco de arena")
	assert_string_contains(page.seen_page.about.text, "media luna de arena")
	assert_eq(page.note.text, "Cayos: 1 de %d · Más abajo, maneras de salir: 1 de %d y gente: 0 de 25" % [LoVisto.isles().size(), LoVisto.ways().size()])
	page.turn_button.pressed.emit()
	assert_true(page.showing_endings, "from here to the endings")
	assert_false(page.seen_page.visible)
	page.seen_button.pressed.emit()
	page.seen_button.pressed.emit()
	assert_eq(page.side, RecuerdosScreen.PageSide.KEEPSAKES)
	assert_true(page.buttons()[0].is_visible_in_tree())


func test_the_page_opens_on_its_heading() -> void:
	var page := PAGE_SCENE.instantiate() as RecuerdosScreen
	add_child_autofree(page)
	page.show_profile(_perfil([Perfil.ISLE_COUNT % "sandbar"]))
	page.show_side(RecuerdosScreen.PageSide.SEEN)
	await wait_process_frames(4)
	var list: ScrollContainer = page.seen_page.scroll
	assert_true(page.seen_page.buttons()[1].has_focus())
	assert_eq(list.scroll_vertical, 0, "the heading is not cut")
	var last: Button = page.seen_page.buttons()[9]
	assert_lte(last.get_global_rect().end.y, list.get_global_rect().end.y, "the tenth row is whole under it")
	page.seen_page.buttons()[-1].grab_focus()
	await wait_process_frames(4)
	assert_gt(list.scroll_vertical, 0, "further down it scrolls with the focus")


func test_the_page_opens_on_what_is_missing_however_far_down() -> void:
	for missing: String in [LoVisto.isles()[-1].name, LoVisto.ways()[-1].name, LoVisto.people(_perfil())[-1].name]:
		var perfil := _perfil()
		for sight: Sight in LoVisto.isles() + LoVisto.ways() + LoVisto.people(perfil):
			if sight.name != missing:
				perfil.add_count(sight.keys[0])
		var page := PAGE_SCENE.instantiate() as RecuerdosScreen
		add_child_autofree(page)
		page.show_profile(perfil)
		# As a player presses it: before the frame's own signal, and on a screen faster than the physics.
		page.seen_button.grab_focus()
		await wait_process_frames(2)
		var ticks: int = Engine.physics_ticks_per_second
		Engine.physics_ticks_per_second = 2
		for down: bool in [true, false]:
			var press := InputEventAction.new()
			press.action = &"ui_accept"
			press.pressed = down
			Input.parse_input_event(press)
		await wait_process_frames(6)
		Engine.physics_ticks_per_second = ticks
		var row: Button = page.seen_page.buttons()[page.seen_page.sights.find_custom(func(sight: Sight) -> bool: return sight.name == missing)]
		assert_true(row.has_focus(), missing)
		var view: Rect2 = page.seen_page.scroll.get_global_rect()
		assert_true(view.encloses(row.get_global_rect()), "%s: the row it opens on is on the screen, %s in %s" % [missing, row.get_global_rect(), view])


func test_solo_with_everything_seen_the_page_says_so() -> void:
	var perfil := _perfil()
	for sight: Sight in LoVisto.isles() + LoVisto.ways() + LoVisto.people(perfil):
		perfil.add_count(sight.keys[0])
	var page := PAGE_SCENE.instantiate() as RecuerdosScreen
	add_child_autofree(page)
	page.show_profile(perfil)
	page.show_side(RecuerdosScreen.PageSide.SEEN)
	assert_eq(page.note.text, LoVistoPage.NOTE_ALL)
	assert_true(page.seen_page.buttons()[0].has_focus())


# --- a run -----------------------------------------------------------------------------------------------

func test_solo_a_run_counts_its_cay_and_the_first_time_out_another_way() -> void:
	_perfil([Perfil.ISLE_COUNT % "coast_cay"])
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var keeper := RecuerdosKeeper.of(shell.session)
	var stood: Array = keeper.run_counts.keys().filter(func(key: String) -> bool: return key.begins_with("isle_sandbar"))
	assert_eq(stood.size(), 1, "the island the run opens on")
	keeper.count(Perfil.ROUTE_COUNT % "raft")
	keeper.count(Perfil.ROUTE_COUNT % "turtle")
	var made := RunSummary.new()
	LibretaKeeper.of(shell.session).close_run(made)
	assert_eq(made.prize_names(RunPrize.Kind.WAYS), ["la Vieja"] as Array[String], "the raft is nobody's discovery")
	assert_eq(made.prize_names(RunPrize.Kind.SIGHTS).size(), 1)
	for prize: RunPrize in made.prizes:
		if prize.kind == RunPrize.Kind.SIGHTS:
			assert_string_contains(prize.use, "Van 2 de %d" % LoVisto.isles().size())
		if prize.kind == RunPrize.Kind.WAYS:
			assert_string_contains(prize.use, "Van 2 de %d" % LoVisto.ways().size())


func test_the_secret_cay_is_counted_nowhere() -> void:
	var secret := GameState.content.get_entry(&"islands", SECRET) as IslandLayoutData
	assert_eq(LoVisto.key_of(secret), "")
	assert_eq(LoVisto.key_of(null), "")
	var keeper := RecuerdosKeeper.new()
	keeper.count(LoVisto.key_of(secret))
	assert_true(keeper.run_counts.is_empty())
	keeper.free()


func test_solo_the_next_thing_to_try_may_be_another_way_off() -> void:
	var perfil := _perfil([Perfil.ISLE_COUNT % "sandbar", Perfil.ISLE_COUNT % "reef_traps", Perfil.ROUTE_COUNT % "raft"])
	perfil.keepsakes = PackedStringArray(Recuerdos.all().map(func(keepsake: KeepsakeData) -> String: return String(keepsake.id)))
	perfil.endings = PackedStringArray(Finales.ids().map(func(id: StringName) -> String: return String(id)))
	perfil.best_island = 2
	assert_eq(Recuerdos.closest_text(perfil), "", "not before island 3")
	perfil.best_island = 3
	var said := PackedStringArray()
	for i: int in 2:
		perfil.runs = 4 + i
		Recuerdos.turn_goal(perfil)
		said.append(Recuerdos.closest_text(perfil))
	# algo-que-querer: the reef's other ways off stand there in some runs only, and it says so.
	assert_has(said, "Pa' la próxima: en el cayo del arrecife hay veces que aparece otra manera de salir, y no la has probao.")
	assert_has(said, "Pa' la próxima: en el banco de arena hay otra manera de salir, y no la has probao.")
	assert_eq(said[-1], "Pa' la próxima: " + Recuerdos.goal_lines(perfil)[0].replace("En el", "en el"), "the libreta says the same")
	for way: Sight in LoVisto.ways():
		perfil.add_count(way.keys[0])
	assert_eq(Recuerdos.closest_text(perfil), "", "nothing left")
