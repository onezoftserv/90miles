extends GutTest
## la-medalla-avisa: once the medal stood the player up its card says it is spent, and the libreta says
## during the run what the player can win in it. Everything here is exactly one player, offline; the
## client's side is in test_la_herencia_net.gd. Every profile is a scratch file, wiped.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MEDAL: StringName = &"medalla_caridad"

var settings_path: String = UserTmp.path("test_la_medalla_avisa.cfg")


func before_each() -> void:
	_forget()
	Habla.set_locale("es")
	GameState.experiencia_level = 0
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	Habla.set_locale("es")
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# --- the medal -----------------------------------------------------------------------------------------

func test_solo_the_card_of_a_spent_medal_says_so() -> void:
	var shell := _shell(["foto_familia", "medalla_caridad"], ["medalla_caridad"], 2)
	var player: PlayerBody = shell.session.body(1)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	await wait_process_frames(2)
	assert_string_contains(_card(player), "Una vez por viaje te levanta sola")
	player.meters.harm(500.0, DeathCause.OTHER)
	assert_eq(player.meters.health, 30.0, "stood up")
	assert_true(player.meters.free_revive_spent)
	assert_string_contains(_card(player), "Ya te levantó una vez en este viaje. De aquí pa'lante, cuídate tú.")
	assert_false(_card(player).contains("te levanta sola"), "and no longer promises it")


# The fall off a cliff has a line of its own, and it comes a frame after the medal's.
func test_solo_a_fall_the_medal_saved_you_from_does_not_cover_its_line() -> void:
	var shell := _shell(["foto_familia", "medalla_caridad"], ["medalla_caridad"], 2)
	var player: PlayerBody = shell.session.body(1)
	var text: HudText = HudText.load_default()
	await wait_process_frames(2)
	player.meters.harm(500.0, DeathCause.FALL)
	player.record_fall()
	await wait_process_frames(6)
	assert_eq(shell.hud.notice.shown_text(), text.line(&"medal_raised", "es"))
	assert_eq(shell.hud.notice.waiting_text(), text.line(&"cliff_fall", "es"), "the fall waits its turn")
	# Any other fall says so at once.
	shell.hud.notice.drop_line(text.line(&"cliff_fall", "es"))
	shell.hud.notice.clear()
	player.record_fall()
	await wait_process_frames(6)
	assert_eq(shell.hud.notice.shown_text(), text.line(&"cliff_fall", "es"))


func test_only_the_medal_has_words_for_being_spent() -> void:
	for keepsake: KeepsakeData in Recuerdos.all():
		var spent: bool = keepsake.free_revives_per_run > 0
		assert_eq(not keepsake.spent_es.is_empty() and not keepsake.spent_en.is_empty(), spent, String(keepsake.id))
		assert_eq(keepsake.effect_text("es", true) != keepsake.effect_es, spent, String(keepsake.id))
		assert_eq(keepsake.effect_text("en"), keepsake.effect_en)


func test_a_run_kept_for_later_remembers_the_medal_is_spent() -> void:
	var before := SurvivalMeters.new()
	var after := SurvivalMeters.new()
	autofree(before)
	autofree(after)
	before.free_revive_spent = true
	RunSnapshot.fields_in(after, RunSnapshot.fields_out(before, RunSnapshot.KEPT[RunSnapshot.METERS]), [&"free_revive_spent"])
	assert_true(after.free_revive_spent)


# --- what can be won, in the libreta -------------------------------------------------------------------

func test_solo_the_libreta_says_what_can_be_won_this_time() -> void:
	var shell := _shell(["foto_familia"], [], 3, {"route_raft": 2})
	var page := await _libreta(shell)
	assert_has(_section(page, "Lo que hay pa' ganar"), Recuerdos.goal_lines(_perfil())[0])
	assert_string_contains(page.goals[0], "Nudo del pescador.")
	assert_string_contains(page.goals[0], "(2 de 3)")
	# The third raft crossing is this one: it is done, and the next goal comes up.
	RecuerdosKeeper.of(shell.session).count("route_raft")
	page._ways_at_ms = 0
	page.follow()
	assert_eq(page.goals.size(), 2)
	assert_eq(page.goals[0], "Ya está: al acabar el viaje, Nudo del pescador entra en tus recuerdos.")
	assert_false(page.goals[1].contains("Nudo"), "and something else to try")


func test_solo_a_first_run_has_no_goal_yet() -> void:
	var page := await _libreta(_shell([], [], 0))
	assert_eq(page.goals, PackedStringArray())
	assert_eq(_section(page, "Lo que hay pa' ganar"), PackedStringArray())


func test_the_libretas_goal_is_the_one_the_title_named() -> void:
	for runs: int in range(1, 12):
		var perfil := Perfil.new()
		perfil.runs = runs
		perfil.best_island = mini(runs, 6)
		perfil.keepsakes = PackedStringArray(["foto_familia"])
		for i: int in runs:
			Recuerdos.turn_goal(perfil)
		var lines: PackedStringArray = Recuerdos.goal_lines(perfil)
		assert_eq(lines.size(), 1)
		var tail: String = lines[0].trim_prefix("Un final: ").trim_prefix("Otro final: ")
		assert_string_ends_with(Recuerdos.closest_text(perfil), tail, "run %d" % runs)


func test_a_shark_killed_this_run_counts_before_the_run_ends() -> void:
	var perfil := Perfil.new()
	perfil.runs = 4
	perfil.best_island = 4
	perfil.keepsakes = PackedStringArray(["foto_familia"])
	var knife := Recuerdos.data(&"cuchillo_abuelo")
	assert_eq(Recuerdos.progress(knife, perfil).x, 0)
	var now: Dictionary = {Recuerdos.KILLED_NOW % "reef_shark": 1}
	assert_eq(Recuerdos.progress(knife, perfil, null, now).x, 1)
	assert_eq(Recuerdos.goal_lines(perfil, now)[0], "Ya está: al acabar el viaje, %s entra en tus recuerdos." % knife.name_es)
	Habla.set_locale("en")
	assert_eq(Recuerdos.goal_lines(perfil, now)[0], "Done: %s joins your keepsakes when the run ends." % knife.name_en)


# la-foto: the favour opens the knot at the run's end, however many crossings are left to its record.
func test_solo_a_keepsake_a_favour_opened_is_done() -> void:
	var shell := _shell(["foto_familia"], [], 3, {"route_raft": 1})
	var keeper := RecuerdosKeeper.of(shell.session)
	assert_string_starts_with(keeper.goal_lines()[0], "Nudo del pescador.")
	shell.session.run_record.set_flag(Recuerdos.unlock_flag(&"nudo_pescador"))
	assert_eq(keeper.goal_lines()[0], "Ya está: al acabar el viaje, Nudo del pescador entra en tus recuerdos.")
	assert_false(keeper.goal_lines()[1].contains("Nudo"), "and something else to try")


# The oficio is the run's: a goal that asks to land with another one is for the next.
func test_a_goal_for_another_oficio_gives_way() -> void:
	var perfil := Perfil.new()
	perfil.best_island = 6
	perfil.landings = 1
	perfil.keepsakes = PackedStringArray(["foto_familia", "llave_almendron"])
	var casete: String = Recuerdos.data(&"casete_son").name_es
	var named: int = 0
	for runs: int in range(1, 40):
		perfil.runs = runs
		Recuerdos.turn_goal(perfil)
		var next: String = Recuerdos.closest_text(perfil)
		var fisher: String = Recuerdos.goal_lines(perfil, {Recuerdos.OFICIO_NOW: "pescador"})[-1]
		var musician: String = Recuerdos.goal_lines(perfil, {Recuerdos.OFICIO_NOW: "musico"})[-1]
		assert_string_ends_with(next, musician.trim_prefix("Un final: "), "run %d" % runs)
		assert_false(fisher.is_empty() or fisher.contains(casete), "run %d: %s" % [runs, fisher])
		if next.contains(casete):
			named += 1
		else:
			assert_eq(fisher, musician, "run %d: any other goal stays the one the title named" % runs)
	assert_gt(named, 0, "the title does name it")


# --- helpers ------------------------------------------------------------------------------------------

func _perfil() -> Perfil:
	return Perfil.load_from(Perfil.path_beside(settings_path))


func _shell(opened: Array, chosen: Array, runs: int, counts: Dictionary = {}) -> GameShell:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.save()
	var perfil := _perfil()
	perfil.keepsakes = PackedStringArray(opened)
	perfil.chosen_keepsakes = PackedStringArray(chosen)
	perfil.runs = runs
	perfil.best_island = 2 if runs > 0 else 0
	for key: String in counts:
		perfil.add_count(key, counts[key])
	perfil.save()
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	return shell


func _card(player: PlayerBody) -> String:
	var tuning := load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning
	return " ".join(ItemCardText.build(Recuerdos.data(MEDAL), null, player, tuning, HudText.load_default(), "es").lines)


func _libreta(shell: GameShell) -> LibretaPage:
	var menu: PauseMenu = shell.hud.pause_menu
	LibretaKeeper.of(shell.session).card.clear()
	await wait_process_frames(2)
	menu.open()
	menu.open_libreta()
	await wait_process_frames(2)
	return menu.view as LibretaPage


# The lines under the heading `title` on the page, none when it has no such block.
func _section(page: LibretaPage, title: String) -> PackedStringArray:
	var found := PackedStringArray()
	for block: Node in page._lines.get_children():
		if block.get_child_count() == 0 or not block.get_child(0) is Label or (block.get_child(0) as Label).text != title:
			continue
		for i: int in range(1, block.get_child_count()):
			found.append((block.get_child(i) as Label).text)
	return found
