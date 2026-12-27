extends GutTest
## quien-fue, with exactly 1 player, offline: nobody left them, nobody is waited for, and they read what they always
## did. And the lines themselves: both languages, whole with the longest name, and each for the one it speaks of.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
## The longest name the game lets one write.
const LONGEST: String = "Maximiliano Jose"

var settings_path: String = UserTmp.path("test_quien_fue_settings.cfg")
var words: HudText = HudText.load_default()
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child(shell)
	shell.start_solo()


func after_each() -> void:
	if is_instance_valid(shell):
		shell._end_run()
		shell.free()
	NetManager.leave()
	WeatherManager.stop()
	get_tree().paused = false
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_alone_nobody_leaves_without_you() -> void:
	await wait_process_frames(3)
	var hud: RunHud = shell.hud
	hud._return_lines.clear()
	hud.tell_who_left([CoopSession.HOST_ID] as Array[int])
	assert_eq(hud._return_lines.size(), 0, "the one who leaves reads nothing of it")
	assert_eq(hud.teammate_rows().size(), 0, "and there is no crew list")
	assert_eq(hud._only_friend(), "")
	assert_eq(RunHud.away_word(shell.session, CoopSession.HOST_ID, CoopSession.HOST_ID), "")


func test_alone_the_fork_is_not_told_as_to_a_newcomer() -> void:
	await wait_process_frames(3)
	assert_false(shell.hud.rumbo_words.fork_ahead(), "no fork on the first island")
	assert_eq(shell.hud.rumbo_words._arrival_left_s, -1.0)
	assert_eq(shell.hud.rumbo_words.last_line, "")


func test_alone_the_hint_and_the_sleep_are_as_they_were() -> void:
	await wait_process_frames(3)
	var keeper := shell.session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	keeper.asleep = 1
	assert_eq(keeper._friend_resting(), 0)
	assert_false(keeper.hint_text().contains("descansa"), keeper.hint_text())
	assert_eq(keeper.waiting_text(), "", "nobody to wait for")


func test_whose_eyes_are_closed_or_about_to() -> void:
	await wait_process_frames(3)
	var keeper := shell.session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	keeper.set_physics_process(false)
	keeper.wait_source = func() -> bool: return false
	assert_false(keeper.sleeps_on(), "up")
	for state: RestKeeper.State in [RestKeeper.State.SLEEP, RestKeeper.State.SIESTA, RestKeeper.State.BED]:
		keeper._states[CoopSession.HOST_ID] = state
		assert_true(keeper.sleeps_on(), "%d" % state)
	keeper._states[CoopSession.HOST_ID] = RestKeeper.State.DOMINO
	assert_false(keeper.sleeps_on(), "at the table nobody closes them")
	keeper._states[CoopSession.HOST_ID] = RestKeeper.State.WAIT
	assert_false(keeper.sleeps_on(), "the raft they waited for has gone: they get up")
	keeper.wait_source = func() -> bool: return true
	assert_true(keeper.sleeps_on(), "there is another to wait for")
	keeper._states.clear()


func test_every_line_is_in_both_languages_and_whole_with_the_longest_name() -> void:
	for locale: String in ["es", "en"]:
		for key: StringName in [&"gone_without_you", &"gone_without_you_more", &"rumbo_held_needle_one", &"friend_wait_over"]:
			_fits(words.line(key, locale) % LONGEST)
		_fits(shell.hud.rumbo_words.held_line(&"coast_cay", locale, LONGEST))
		for line: String in [LlegadasTuning.standard().of_self(Llegadas.How.ASHORE, locale, LONGEST), LlegadasTuning.standard().of_self(Llegadas.How.AHEAD, locale, LONGEST)]:
			assert_string_contains(line, LONGEST)
			_fits(line)
		assert_eq(LlegadasTuning.standard().of_self(Llegadas.How.ABOARD, locale, LONGEST), LlegadasTuning.standard().of_self(Llegadas.How.ABOARD, locale))
	assert_eq(words.line(&"stay_taken_back_other", "es") % "Papo", "Papo ya no se queda a vivir aquí. El viaje sigue.")
	assert_eq(words.line(&"stay_taken_back_other", "en") % "Papo", "Papo isn't staying after all. The journey goes on.")
	assert_eq(shell.hud.rumbo_words.held_line(&"coast_cay", "es", "Papo"), "Papo ya salió pa'l cayo de la costa. El rumbo no se cambia.")
	assert_eq(shell.hud.rumbo_words.held_line(&"coast_cay", "en", "Papo"), "Papo already set off for the coast cay. The heading can't change now.")


# On the notice row, in both sizes of letters.
func _fits(line: String) -> void:
	for size: Letra.Size in [Letra.Size.LARGE, Letra.Size.NORMAL]:
		Letra.size = size
		assert_lte(Letra.wrap(line, HudNotice.TEXT_PX).size(), HudNotice.ROWS_MAX, line)


func test_the_start_of_every_party_line_is_the_one_a_name_takes_the_place_of() -> void:
	for locale: String in ["es", "en"]:
		for key: StringName in RestKeeper.PARTY_KEYS.values():
			assert_true(words.line(key, locale).begins_with(words.line(&"rest_party", locale)), "%s %s" % [key, locale])
