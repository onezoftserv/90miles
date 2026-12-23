extends GutTest
## el-premio-en-la-mano: what a run won shows as prizes on the run summary, this peer's player first, and
## comes along to the next run when there is room for it. With exactly 1 player, offline, but for the order
## of a summary with four.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const KNIFE: StringName = &"cuchillo_abuelo"
const FEATHER: StringName = &"pluma_galleguito"

var settings_path: String = UserTmp.path("test_el_premio_en_la_mano.cfg")
var perfil_path: String = Perfil.path_beside(settings_path)


func before_each() -> void:
	_forget()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	HurtCues.reduce_flashes = false
	get_tree().paused = false
	GameState.experiencia_level = 0
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, perfil_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A lone player ashore, with `prepare` (Perfil) called on the profile they come with.
func _shell(prepare: Callable = Callable()) -> GameShell:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.save()
	var perfil := Perfil.load_from(perfil_path)
	if prepare.is_valid():
		prepare.call(perfil)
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


func _end(shell: GameShell) -> RunSummary:
	var made := RunSummary.new()
	LibretaKeeper.of(shell.session).close_run(made)
	return made


func _entry(player_name: String, peer: int, cause: StringName = &"thirst") -> Dictionary:
	return {
		"name": player_name, "dead": true, "cause": cause, "cause_label": "sed", "line": "Una línea.",
		"line_id": &"death_thirst_1", "peer": peer, "tip": "Toma agua.",
	}


func _screen(made: RunSummary, local_peer: int = 1) -> SummaryScreen:
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	add_child_autofree(screen)
	screen.show_summary(made, "Otra vez", local_peer)
	return screen


func _won(ids: Array[StringName]) -> RunSummary:
	var made := RunSummary.new()
	made.experiencia_before = 0
	made.experiencia_after = 1
	for id: StringName in ids:
		made.prizes.append(RunPrize.keepsake(Recuerdos.data(id), true))
	return made


# --- the prize, the night it is won -------------------------------------------------------------------

## The album is counted before the keepsakes, so the shark killed tonight opens the knife tonight.
func test_solo_a_shark_killed_this_run_opens_the_knife_tonight() -> void:
	var shell := _shell()
	shell.session.run_record.kills[&"reef_shark"] = 1
	var made := _end(shell)
	assert_true(made.prize_names(RunPrize.Kind.KEEPSAKE).has("Cuchillo del abuelo"))
	assert_true(Perfil.load_from(perfil_path).has_keepsake(KNIFE))
	assert_false("Cuchillo" in made.closest, "and it is not what to try next")


func test_every_shark_that_can_die_counts_for_the_knife() -> void:
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		if id in [&"reef_shark", &"el_tigre", &"cornuda", &"bull_shark"] or "tibur" in data.name_es.to_lower():
			assert_true(data.creature_tags.has(DataEnums.CreatureTag.SHARK), "%s is a shark" % id)


func test_solo_a_keepsake_won_comes_along_while_there_is_room() -> void:
	var shell := _shell(func(perfil: Perfil) -> void:
		perfil.keepsakes = PackedStringArray(["foto_familia"])
		perfil.chosen_keepsakes = PackedStringArray(["foto_familia"])
		perfil.runs = 1)
	RecuerdosKeeper.of(shell.session).count(Perfil.CAPTURED_COUNT)
	shell.session.run_record.kills[&"reef_shark"] = 1
	var made := _end(shell)
	var perfil := Perfil.load_from(perfil_path)
	assert_eq(perfil.chosen().size(), 2, "the second place is taken")
	assert_true(perfil.chosen().has(&"foto_familia"), "what the player chose stays")
	var said: Dictionary[String, String] = {}
	for prize: RunPrize in made.prizes:
		if prize.kind == RunPrize.Kind.KEEPSAKE:
			said[String(prize.id)] = prize.use
	assert_eq(said.size(), 2, "two won")
	for id: String in said:
		var comes: bool = perfil.chosen().has(StringName(id))
		assert_string_contains(said[id], RunPrize.KEEPSAKE_COMES if comes else RunPrize.KEEPSAKE_WAITS, id)
		assert_string_contains(said[id], Recuerdos.data(StringName(id)).effect_es, "and what it does")
	assert_true(RunPrize.KEEPSAKE_WAITS in said.values()[1], "the third one waits on the page")


# dos-ventanas: the other window of this computer closed the same run first and put it on: it is not taken off.
func test_solo_a_keepsake_the_other_window_put_on_stays_on() -> void:
	var shell := _shell()
	shell.session.run_record.kills[&"reef_shark"] = 1
	var other := Perfil.load_from(perfil_path)
	other.keepsakes.append(String(KNIFE))
	other.chosen_keepsakes.append(String(KNIFE))
	other.save()
	_end(shell)
	assert_true(Perfil.load_from(perfil_path).chosen().has(KNIFE))


# --- what was learned, and what was seen for the first time --------------------------------------------

func test_solo_plants_and_places_and_people_are_prizes_once() -> void:
	var shell := _shell(func(perfil: Perfil) -> void: perfil.runs = 3)
	var keeper := RecuerdosKeeper.of(shell.session)
	assert_true(IdentifyKeeper.of(shell.session).identify(&"noni"))
	keeper.reached(DataEnums.ChainFamily.REEF)
	keeper.count(Perfil.ISLE_COUNT % "reef_traps")
	keeper.met(&"ramon")
	var made := _end(shell)
	assert_eq(made.prize_names(RunPrize.Kind.PLANTS), ["noni"] as Array[String])
	assert_eq(made.prize_names(RunPrize.Kind.PEOPLE).size(), 1)
	assert_string_contains(made.prize_names(RunPrize.Kind.SIGHTS)[0], "el cayo del arrecife")
	shell.back_to_title()
	(shell.screen as TitleScreen).solo_requested.emit()
	keeper = RecuerdosKeeper.of(shell.session)
	keeper.reached(DataEnums.ChainFamily.REEF)
	keeper.count(Perfil.ISLE_COUNT % "reef_traps")
	keeper.met(&"ramon")
	made = _end(shell)
	for kind: RunPrize.Kind in [RunPrize.Kind.PLANTS, RunPrize.Kind.PEOPLE, RunPrize.Kind.SIGHTS] as Array[RunPrize.Kind]:
		assert_eq(made.prize_names(kind), [] as Array[String], "said once: %s" % RunPrize.Kind.keys()[kind])


func test_solo_on_the_first_run_every_island_is_new_so_none_is_said() -> void:
	var made := _end(_shell())
	assert_eq(made.prize_names(RunPrize.Kind.SIGHTS), [] as Array[String])


func test_only_the_skills_this_run_raised_are_said() -> void:
	var shell := _shell(func(perfil: Perfil) -> void:
		perfil.carried_xp[int(DataEnums.Skill.BUILDING)] = 30)
	var made := _end(shell)
	assert_eq(made.carried, "", "carried before, not raised now")
	assert_eq(Herencia.carried_levels(Perfil.load_from(perfil_path)).size(), 1, "and still carried")


# --- on the summary ------------------------------------------------------------------------------------

func test_the_prizes_come_out_one_by_one_and_all_at_once_with_flashes_reduced() -> void:
	var made := _won([KNIFE, FEATHER] as Array[StringName])
	var screen := _screen(made)
	assert_eq(screen.prize_lines().size(), 2)
	assert_eq(screen.prizes_shown(), 0)
	assert_eq(screen._prizes[0].modulate.a, 0.0)
	screen.step_prizes(SummaryScreen.PRIZE_FIRST_S)
	assert_eq(screen.prizes_shown(), 1)
	assert_eq(screen._prizes[0].modulate.a, 1.0)
	screen.step_prizes(SummaryScreen.PRIZE_EVERY_S)
	assert_eq(screen.prizes_shown(), 2)
	assert_not_null(screen._prizes[0].icon.texture, "the knife's own picture")
	HurtCues.reduce_flashes = true
	screen = _screen(made)
	screen.step_prizes(0.0)
	assert_eq(screen.prizes_shown(), 2)


func test_a_run_that_won_nothing_has_no_empty_heading() -> void:
	var screen := _screen(_won([] as Array[StringName]))
	assert_null(screen._rows.get_node_or_null(NodePath(SummaryScreen.PRIZES_BOX)))
	assert_not_null(screen._rows.get_node_or_null(NodePath(SummaryScreen.EXPERIENCIA_BOX)))


## Four lost at sea: the reader's own player, what they won, what is next, and then the others.
func test_with_four_players_mine_and_what_i_won_come_first() -> void:
	var made := _won([KNIFE] as Array[StringName])
	made.entries = [_entry("Ana", 1), _entry("Beto", 7), _entry("Caro", 8), _entry("Dani", 9)] as Array[Dictionary]
	var screen := _screen(made, 8)
	assert_true(screen.rows()[0].begins_with("Caro"))
	assert_eq(screen.rows().size(), 4)
	var won: int = screen._rows.get_node(NodePath(SummaryScreen.PRIZES_BOX)).get_index()
	var next: int = screen._rows.get_node(NodePath(SummaryScreen.EXPERIENCIA_BOX)).get_index()
	assert_eq([won, next], [1, 2])
	assert_eq(screen.row(1).get_index(), 3, "the others under them")
	assert_ne(screen.tips()[0], "", "the tip on my own row")
	assert_eq(screen.tips().slice(1), ["", "", ""] as Array[String], "said once")


func test_solo_a_keepsake_taken_out_of_the_bag_is_not_said_to_come() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.keepsakes.append("foto_familia")
	perfil.toggle_chosen(&"foto_familia", Recuerdos.MAX_CHOSEN)
	perfil.save()
	var made := RunSummary.new()
	made.prizes = [RunPrize.keepsake(Recuerdos.data(&"foto_familia"), true)] as Array[RunPrize]
	var screen := _screen(made)
	screen.perfil = perfil
	screen.clock = func() -> float: return 100.0
	screen.shown_at_s = 0.0
	assert_string_contains(screen.prize_lines()[0], RunPrize.KEEPSAKE_COMES)
	for comes: bool in [false, true]:
		screen.recuerdos_button.pressed.emit()
		perfil.toggle_chosen(&"foto_familia", Recuerdos.MAX_CHOSEN)
		screen.recuerdos.back_requested.emit()
		assert_eq(perfil.chosen().has(&"foto_familia"), comes)
		assert_string_contains(screen.prize_lines()[0], RunPrize.KEEPSAKE_COMES if comes else RunPrize.KEEPSAKE_WAITS)


func test_solo_back_from_recuerdos_the_points_are_the_ones_left() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.puntos = 5
	perfil.save()
	var made := _won([] as Array[StringName])
	made.points_earned = 3
	made.points_banked = 5
	var screen := _screen(made)
	screen.perfil = perfil
	screen.clock = func() -> float: return 100.0
	screen.shown_at_s = 0.0
	screen.recuerdos_button.pressed.emit()
	assert_true(screen.recuerdos.buy_boost(&"soga"))
	screen.recuerdos.back_requested.emit()
	var said: String = "\n".join(screen.experiencia_lines())
	assert_string_contains(said, SummaryScreen.POINTS_LEFT % perfil.puntos)
	assert_false("+3" in said, "not the old line")
