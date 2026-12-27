extends GutTest
## la-herencia (endings-progression "Experiencia carry-over"): a lost run keeps half the skill XP
## it earned, a landing all of it, never past level 2 (la-medida; it was 3), and recipes a run taught are kept,
## except a background's own (oficio-cierto: those stay a lesson of that run). Through the shell with
## exactly 1 player, offline, a Pescador (Pesca is his own skill, starting at level 1). Every profile
## here is a scratch file, wiped.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
## Re-pinned 2026-12-12 (oficio-cierto): the knot mend, a recipe of nobody's oficio (it was the
## Mecánico's caulking, which no longer carries).
const TAUGHT: StringName = &"raft_amarre"
## A background's own recipe a run can teach (the Mecánico's caulking): it does not carry.
const OFICIO_TAUGHT: StringName = &"raft_calafateo"

var settings_path: String = UserTmp.path("test_la_herencia_settings.cfg")


func before_each() -> void:
	_forget()
	GameState.experiencia_level = 0
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	GameState.experiencia_level = 0
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell() -> GameShell:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.background_id = &"pescador"
	saved.save()
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	_hold(shell)
	return shell


func _hold(shell: GameShell) -> void:
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false


# A second run from the title, in the same shell.
func _again(shell: GameShell) -> void:
	shell.back_to_title()
	(shell.screen as TitleScreen).solo_requested.emit()
	_hold(shell)


func _practica(shell: GameShell) -> Practica:
	return Practica.of(shell.session.body(1))


func _end(shell: GameShell, landed: bool) -> RunSummary:
	var keeper := LibretaKeeper.of(shell.session)
	if landed:
		keeper.book().write_landing(3)
	var summary := RunSummary.new()
	keeper.close_run(summary)
	return summary


func test_solo_a_lost_run_keeps_half_and_the_next_run_starts_with_it() -> void:
	var shell := _shell()
	var practica := _practica(shell)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_eq(practica.xp(DataEnums.Skill.FISHING), 10, "his own skill starts at level 1")
	for i: int in 3:
		practica.practise(DataEnums.Skill.BUILDING, &"vessel_built")
	practica.practise(DataEnums.Skill.FISHING, &"line_catch")
	assert_eq(practica.xp(DataEnums.Skill.BUILDING), 30)
	var summary := _end(shell, false)
	var read := Perfil.load_from(Perfil.path_beside(settings_path))
	assert_eq(read.carried_xp.get(int(DataEnums.Skill.BUILDING), 0), 15, "half of 30")
	assert_eq(read.carried_xp.get(int(DataEnums.Skill.FISHING), 0), 3, "half of the 6 earned past his start")
	assert_eq(summary.carried, "Construcción 1", "in whole words: the skill this run raised")
	assert_string_contains(SummaryScreen.CARRIED % summary.carried, "De lo aprendido, te llevas")
	_again(shell)
	practica = _practica(shell)
	assert_eq(practica.xp(DataEnums.Skill.BUILDING), 15, "the next run starts with it")
	assert_eq(practica.level(DataEnums.Skill.BUILDING), 1)
	assert_eq(practica.xp(DataEnums.Skill.FISHING), 10, "his own start is larger than 3")
	# A second lost run with nothing practised keeps what was carried.
	_end(shell, false)
	assert_eq(Perfil.load_from(Perfil.path_beside(settings_path)).carried_xp.get(int(DataEnums.Skill.BUILDING), 0), 15)


# Re-pinned 2026-12-12 (la-medida): the carry stops at level 2 (30 XP); it was level 3.
func test_solo_a_landing_keeps_all_and_the_carry_stops_at_level_2() -> void:
	var shell := _shell()
	var practica := _practica(shell)
	for i: int in 9:
		practica.practise(DataEnums.Skill.BUILDING, &"vessel_built")
	assert_eq(practica.xp(DataEnums.Skill.BUILDING), 60, "level 3 is the other skills' cap")
	_end(shell, true)
	var read := Perfil.load_from(Perfil.path_beside(settings_path))
	assert_eq(read.carried_xp.get(int(DataEnums.Skill.BUILDING), 0), 30, "all of it, up to level 2")
	read.carried_xp[int(DataEnums.Skill.FISHING)] = 500
	read.save()
	_again(shell)
	practica = _practica(shell)
	assert_eq(practica.xp(DataEnums.Skill.FISHING), 30, "carried XP never lifts his own skill past level 2")
	assert_eq(practica.level(DataEnums.Skill.FISHING), 2)
	practica.practise(DataEnums.Skill.FISHING, &"line_catch")
	assert_eq(practica.xp(DataEnums.Skill.FISHING), 36, "a run's own practice goes on past it")


func test_solo_a_taught_recipe_is_kept_for_good() -> void:
	var shell := _shell()
	var oficio := Oficio.of(shell.session.body(1))
	assert_true(oficio.learn(TAUGHT))
	assert_true(oficio.learn(OFICIO_TAUGHT), "the run teaches the Pescador the caulking too")
	_end(shell, false)
	var kept := Perfil.load_from(Perfil.path_beside(settings_path))
	assert_true(kept.taught_recipes.has(String(TAUGHT)))
	assert_false(kept.taught_recipes.has(String(OFICIO_TAUGHT)), "an oficio's recipe is not kept")
	_again(shell)
	assert_true(Oficio.of(shell.session.body(1)).has_learned(TAUGHT), "known from the next run's start")
	assert_false(Oficio.of(shell.session.body(1)).knows(GameState.content.get_entry(&"recipes", OFICIO_TAUGHT) as RecipeData), "and the caulking is the Mecánico's again")


func test_solo_an_old_profile_carries_no_oficio_recipe() -> void:
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	perfil.taught_recipes = PackedStringArray([String(OFICIO_TAUGHT), String(TAUGHT)])
	perfil.save()
	var shell := _shell()
	var oficio := Oficio.of(shell.session.body(1))
	assert_true(oficio.has_learned(TAUGHT))
	assert_false(oficio.has_learned(OFICIO_TAUGHT), "a profile kept before the change still lists it; the host passes it over")


func test_the_recuerdos_page_shows_what_is_carried() -> void:
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	perfil.carried_xp[int(DataEnums.Skill.BUILDING)] = 30
	perfil.taught_recipes = PackedStringArray([String(TAUGHT)])
	perfil.runs = 1
	perfil.save()
	var page := (load("res://scenes/shell/recuerdos_screen.tscn") as PackedScene).instantiate() as RecuerdosScreen
	add_child_autofree(page)
	page.show_profile(perfil)
	assert_string_contains(page.record.text, "Lo aprendido: Construcción 2")
	assert_string_contains(page.record.text, "Recetas aprendidas: 1")


func test_a_malformed_row_carries_nothing() -> void:
	var shell := _shell()
	var practica := _practica(shell)
	assert_false(practica.carry(PackedInt32Array([1, 2]), 3))
	var row := PackedInt32Array()
	row.resize(Practica.SKILL_COUNT)
	row[int(DataEnums.Skill.MEDICINE)] = -40
	assert_false(practica.carry(row, 3), "a negative count is nothing")
	assert_eq(practica.xp(DataEnums.Skill.MEDICINE), 0)
