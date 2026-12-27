extends GutTest
## una-meta-a-tu-alcance: the thing to try next is one the player is near enough to try, the title keeps it,
## and the level's line says what it eases or, after a landing, boasts. With exactly 1 player, offline, but
## for the words a client and a dead friend read.

const TITLE_SCENE: PackedScene = preload("res://scenes/shell/title_screen.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RUNS: int = 20

var settings_path: String = UserTmp.path("test_una_meta_a_tu_alcance.cfg")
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


# Every closing line a profile reads over RUNS runs that open nothing and get to `island`.
func _said(opened: Array[String], island: int, landings: int = 0) -> String:
	var perfil := Perfil.load_from(perfil_path)
	perfil.keepsakes = PackedStringArray(opened)
	perfil.best_island = island
	perfil.landings = landings
	var lines := PackedStringArray()
	for i: int in RUNS:
		perfil.runs = i + 1
		Recuerdos.turn_goal(perfil)
		lines.append(Recuerdos.closest_text(perfil))
	return "\n".join(lines)


func test_solo_a_beginner_is_never_sent_after_what_needs_a_landing() -> void:
	var said: String = _said(["foto_familia"], 2)
	assert_string_contains(said, "Nudo del pescador")
	assert_string_contains(said, "Medalla de la Caridad")
	for far: String in ["tiburón", "Llega al otro lado", "músico", "Yusnavy", "final:", "tormenta"]:
		assert_false(far in said, "%s is not for island 2" % far)


func test_solo_what_comes_next_grows_with_how_far_the_player_got() -> void:
	assert_string_contains(_said(["foto_familia"], 3), "tiburón")
	var far: String = _said(["foto_familia"], 5)
	assert_string_contains(far, "Llega al otro lado")
	assert_string_contains(far, "un final:", "one needs no landing, and it is the first")
	assert_false("otro final" in far)
	assert_false("músico" in far)
	var landed: String = _said(["foto_familia", "llave_almendron"], 6, 1)
	assert_string_contains(landed, "músico")


## With everything in reach already open, the nearest of the rest: every run ends on something to try.
func test_solo_there_is_always_something_to_try() -> void:
	var said: String = _said(["foto_familia", "nudo_pescador", "medalla_caridad", "pluma_galleguito"], 1)
	for line: String in said.split("\n"):
		assert_string_contains(line, "tiburón")


func test_every_keepsake_that_needs_a_landing_waits_for_one() -> void:
	for keepsake: KeepsakeData in Recuerdos.all():
		if keepsake.unlock in [KeepsakeData.UnlockKind.NPC_REACHES_LAND, KeepsakeData.UnlockKind.FINISH_WITH_BACKGROUND]:
			assert_eq(keepsake.try_from_island, KeepsakeData.ONCE_LANDED, keepsake.id)


# --- on the title --------------------------------------------------------------------------------------

func test_solo_the_title_keeps_the_last_runs_line() -> void:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.save()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	assert_eq((shell.screen as TitleScreen).goal.text, "", "nothing before the first run")
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).meters._die(&"thirst")
	await wait_until(func() -> bool: return shell.flow == GameShell.Flow.SUMMARY, 5.0)
	var closest: String = (shell.screen as SummaryScreen).summary.closest_full
	assert_ne(closest, "")
	shell.back_to_title()
	assert_eq((shell.screen as TitleScreen).goal.text, closest)


func test_the_longest_goal_stays_over_the_menu_in_both_languages() -> void:
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var title := TITLE_SCENE.instantiate() as TitleScreen
		add_child_autofree(title)
		title.offer_run(3, 4)
		for keepsake: KeepsakeData in Recuerdos.all():
			title.say_goal(Habla.t(Recuerdos.CLOSEST) % [Habla.field(keepsake, "name"), Habla.field(keepsake, "unlock_hint")] + " (2 de 3)")
			await wait_process_frames(2)
			assert_lte(title.goal.get_line_count(), 2, "%s, %s: two rows" % [locale, keepsake.id])
			assert_lte(title.goal_plate.get_global_rect().end.y, title.go_on.get_global_rect().position.y, "%s, %s" % [locale, keepsake.id])


# --- the level's words ---------------------------------------------------------------------------------

func _moved(before: int, after: int, landed: bool = false) -> RunSummary:
	var made := RunSummary.new()
	made.experiencia_before = before
	made.experiencia_after = after
	made.landings = 1 if landed else 0
	return made


func test_solo_a_lost_run_says_what_gets_easier() -> void:
	var said: String = SummaryScreen.experiencia_text(_moved(2, 3))
	assert_string_contains(said, "Ayuda del mar: 3 (antes 2). Ya sabes dónde 'tá el agua.")
	assert_string_contains(said, "sed y hambre −12%, coco y madera +75% por isla")


func test_solo_a_landing_is_respected_and_a_champion_is_known() -> void:
	assert_eq(SummaryScreen.experiencia_text(_moved(5, 3, true)), "Ayuda del mar: 3 (antes 5). Llegaste, y el mar se picó: eso es respeto.")
	assert_eq(SummaryScreen.experiencia_text(_moved(0, 0, true)), "Ayuda del mar: 0. El mar ya sabe quién tú eres: por eso no te regala na'.")
	var perfil := Perfil.load_from(perfil_path)
	perfil.runs = 1
	perfil.landings = 1
	var page := (load("res://scenes/shell/recuerdos_screen.tscn") as PackedScene).instantiate() as RecuerdosScreen
	add_child_autofree(page)
	page.show_profile(perfil)
	assert_string_contains(page.level.text, "El mar ya sabe quién tú eres")


func test_a_friend_who_died_before_the_landing_is_not_told_they_landed() -> void:
	assert_eq(SummaryScreen.experiencia_text(_moved(5, 3, true), true), "Ayuda del mar: 3 (antes 5). Tu gente llegó, y el mar se picó: eso es respeto.")
	var perfil := Perfil.load_from(perfil_path)
	perfil.keep_run(true, 6)
	perfil.log_run(6, 4, true, "sed")
	assert_string_contains(RecuerdosScreen.log_text(perfil), "1 · Tu gente llegó, día 4")


func test_a_client_is_told_whose_level_the_run_plays() -> void:
	var made := _moved(2, 3)
	made.guest = true
	var said: String = SummaryScreen.experiencia_text(made)
	assert_string_contains(said, "en bote ajeno vale la de quien lo puso")
	assert_false("La próxima viene más suave" in said)
