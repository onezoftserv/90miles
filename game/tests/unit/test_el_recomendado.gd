extends GutTest
## el-recomendado: the hard background as data (worse at everything, no skill, opened by a landed
## run), its slogans (formal Spanish and English), the profile's win and the oficio window's lock,
## and through the shell with exactly 1 player, offline: he speaks his meter lines and his quick
## chat in slogans, and a run that lands opens him. Every profile here is a scratch file, wiped.
## The host and client case is in test_el_recomendado_net.gd.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const OFICIO_SCENE: String = "res://scenes/shell/oficio_screen.tscn"
const ID: StringName = &"el_recomendado"
const VOICE: StringName = &"recomendado_lemas"
## Spoken contractions an official slogan never uses.
const SPOKEN: Array[String] = ["pa'", "na'", "to'", "'tá", "'toy", "ao"]

var settings_path: String = UserTmp.path("test_el_recomendado_settings.cfg")


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _data() -> BackgroundData:
	return GameState.content.get_entry(&"backgrounds", ID) as BackgroundData


func _shell(background: StringName) -> GameShell:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.background_id = background
	saved.save()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	return shell


func test_he_is_a_bit_worse_at_everything_by_data() -> void:
	var data := _data()
	assert_not_null(data)
	assert_true(data.needs_win, "opened by a landed run")
	assert_true(data.skills.is_empty(), "no skill of his own")
	assert_eq(data.voice_dialogue_id, VOICE)
	for text: String in [data.name_es, data.name_en, data.description_es, data.description_en, data.skill_summary_es, data.skill_summary_en, data.mania_es, data.mania_en]:
		assert_false(text.is_empty())
	assert_between(data.factor(ModifierData.Stat.BUILD_SPEED), 0.7, 0.99, "slower at the bench and building")
	assert_between(data.factor(ModifierData.Stat.REPAIR_SPEED), 0.7, 0.99, "slower at mending")
	assert_gte(data.meter_drain_per_min.size(), 4, "and several meters wear faster")
	for meter: DataEnums.Meter in data.meter_drain_per_min:
		assert_between(data.meter_drain_per_min[meter], 0.1, 1.0, "mildly")
	for id: StringName in GameState.content.list_ids(&"backgrounds"):
		var other := GameState.content.get_entry(&"backgrounds", id) as BackgroundData
		assert_eq(other.needs_win, id == ID, "%s: only he is closed" % id)
	for id: StringName in GameState.content.list_ids(&"recipes"):
		var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
		assert_false(recipe.backgrounds.has(ID), "no recipe is his alone")
	var errors := PackedStringArray()
	for error: String in ContentValidator.new().validate(GameState.content):
		if error.contains(String(ID)) or error.contains(String(VOICE)):
			errors.append(error)
	assert_eq(errors, PackedStringArray())


func test_the_slogans_cover_every_meter_line_and_the_wheel_in_formal_spanish() -> void:
	var lines := DeathLines.from_catalog(GameState.content, VOICE)
	var common := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
	var total: int = 0
	var tuning := load(MeterVoices.TUNING_PATH) as MeterVoiceTuning
	for meter: DataEnums.Meter in MeterVoice.METERS:
		for threshold: int in tuning.thresholds:
			var key := MeterVoice.key(meter, threshold)
			# cada-loco-con-su-tema: a run says each step several times, and he has no common line to fall back on.
			var often: bool = meter != DataEnums.Meter.MORALE and meter != DataEnums.Meter.HEALTH
			assert_gte(lines.count(key), 5 if often else 4, "%s has slogans for a whole run" % key)
			total += lines.count(key)
			assert_gt(common.count(key), 0)
	var wheel := QuickChatPhrases.from_dialogue(GameState.content.get_entry(&"dialogue", VOICE) as DialogueData)
	assert_eq(wheel.size(), QuickChatPhrases.SLOTS, "a slogan per quick-chat slot")
	total += wheel.size()
	assert_gte(total, 20, "twenty slogans or more")
	var data := GameState.content.get_entry(&"dialogue", VOICE) as DialogueData
	var seen: Dictionary[String, bool] = {}
	for state: DialogueStateData in data.states:
		for line: DialogueLineData in state.lines:
			assert_false(line.text_es.is_empty() or line.text_en.is_empty(), "%s: es and en" % line.id)
			assert_false(seen.has(line.text_es), "%s: no slogan twice" % line.id)
			seen[line.text_es] = true
			for spoken: String in SPOKEN:
				assert_false(line.text_es.to_lower().contains(spoken), "%s: an official slogan stays formal" % line.id)


func test_the_profile_keeps_a_win_for_good() -> void:
	var path: String = Perfil.path_beside(settings_path)
	assert_false(Perfil.load_from(path).won, "a fresh profile has not landed")
	var perfil := Perfil.load_from(path)
	assert_true(perfil.keep_win())
	assert_false(perfil.keep_win(), "once is enough")
	assert_true(Perfil.load_from(path).won)
	var again := Perfil.load_from(path)
	again.keep_line("una línea", "a line")
	assert_true(Perfil.load_from(path).won, "saving something else keeps it")
	assert_eq(Perfil.load_from(path).last_line_es, "una línea")


func test_the_oficio_window_keeps_him_closed_until_a_run_lands() -> void:
	var settings := GameSettings.new(settings_path)
	var screen := (load(OFICIO_SCENE) as PackedScene).instantiate() as OficioScreen
	add_child_autofree(screen)
	watch_signals(screen)
	screen.ask(settings)
	var at: int = screen.ids.find(ID)
	assert_eq(at, screen.ids.size() - 1, "listed last")
	assert_true(screen.is_locked(ID))
	assert_eq(screen.buttons()[at].text, "El Recomendado  (cerrado)")
	screen.buttons()[at].grab_focus()
	assert_eq(screen.description.text, OficioScreen.LOCKED_LINE, "closed: it says how it opens")
	assert_eq(screen.mania.text, "")
	screen.buttons()[at].pressed.emit()
	assert_signal_not_emitted(screen, "closed")
	assert_ne(settings.background_id, ID, "a press picks nothing while closed")
	Perfil.load_from(Perfil.path_beside(settings_path)).keep_win()
	screen.ask(settings)
	assert_false(screen.is_locked(ID))
	assert_eq(screen.buttons()[at].text, "El Recomendado")
	screen.buttons()[at].grab_focus()
	assert_string_contains(screen.description.text, "recomendación")
	assert_string_contains(screen.mania.text, "Manía: To' le cuesta")
	screen.buttons()[at].pressed.emit()
	assert_signal_emitted(screen, "closed")
	assert_eq(GameSettings.load_from(settings_path).background_id, ID, "and the pick is kept")


# --- exactly 1 player, offline, through the shell -------------------------------------------------

func test_solo_he_works_slower_and_speaks_in_slogans() -> void:
	var shell := _shell(ID)
	var player: PlayerBody = shell.session.body(1)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_eq(player.background_id, ID)
	var recipe := RecipeData.new()
	recipe.id = &"test_recomendado_work"
	recipe.time_s = 85.0
	assert_almost_eq(player.crafter.recipe_time(recipe), 100.0, 0.001, "0.85 times as fast at the bench")
	var before: float = player.meters.energy
	Oficio.of(player).tick(60.0)
	assert_almost_eq(before - player.meters.energy, _data().meter_drain_per_min[DataEnums.Meter.ENERGY], 0.001, "and he tires sooner")
	assert_eq(Oficio.voice_of(player), VOICE)
	var voices: MeterVoices = shell.hud.meter_voices
	var line := voices.lines_of(player).line_for(&"thirst_25", voices.first_of(voices.lines_of(player), &"thirst_25", player), 0)
	assert_true(String(line.id).begins_with("lema_thirst_25"), "his thirst speaks a slogan")
	# The meter falls through a step: the bubble over him is a slogan.
	watch_signals(voices)
	voices.tick(2.0)
	player.meters.thirst = 20.0
	voices.tick(0.1)
	assert_signal_emitted(voices, "line_spoken")
	var bubble := player.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble)
	if bubble != null:
		var slogans := PackedStringArray()
		for i: int in voices.lines_of(player).count(&"thirst_25"):
			slogans.append(voices.lines_of(player).line_for(&"thirst_25", i, 0).text_es)
		assert_true(slogans.has(bubble.text), "said: %s" % bubble.text)
	# Quick chat: slot 1 is "¡Dame agua!" for anyone else.
	assert_eq(Oficio.quick_line(player, 1, "es"), "¡Se solicita agua por los canales correspondientes!")
	assert_eq(Oficio.quick_line(player, 1, "en"), "Water is requested through the proper channels!")
	shell.session.say(1)
	bubble = player.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble)
	if bubble != null:
		assert_eq(bubble.text, "¡Se solicita agua por los canales correspondientes!")


func test_solo_anyone_else_keeps_the_common_lines() -> void:
	var shell := _shell(&"pescador")
	var player: PlayerBody = shell.session.body(1)
	assert_eq(Oficio.voice_of(player), &"")
	assert_eq(Oficio.quick_line(player, 1, "es"), "")
	var voices: MeterVoices = shell.hud.meter_voices
	assert_eq(voices.lines_of(player), voices.lines)


func test_solo_a_run_that_lands_opens_him_and_one_that_does_not_does_not() -> void:
	var shell := _shell(&"pescador")
	var path: String = Perfil.path_beside(settings_path)
	var keeper := LibretaKeeper.of(shell.session)
	assert_false(keeper.perfil.won)
	keeper.book().write_landing(3)
	assert_true(keeper.party_landed())
	keeper.close_run(RunSummary.new())
	assert_true(Perfil.load_from(path).won, "the landing is kept in the profile")


func test_solo_a_run_that_ends_at_sea_opens_nothing() -> void:
	var shell := _shell(&"pescador")
	var keeper := LibretaKeeper.of(shell.session)
	keeper.close_run(RunSummary.new())
	assert_false(Perfil.load_from(Perfil.path_beside(settings_path)).won)
