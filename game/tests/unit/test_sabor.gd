extends GutTest
## sabor: the Músico's Sabor meter as data and as host logic on one body, and through the shell with
## exactly 1 player, offline (no hosting, no port, no second peer): his own work fills the meter,
## the maracas start the best song it opens, and the song lifts Ánimo, energy and work speed. The
## host and client case is in test_sabor_net.gd.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_sabor_settings.cfg")
var body: PlayerBody
var bench: Workbench
var sabor: Sabor
var tuning: SaborTuning


func before_each() -> void:
	_forget()
	tuning = SaborTuning.standard()
	body = PLAYER_SCENE.instantiate() as PlayerBody
	body.auto_advance = false
	add_child_autofree(body)
	bench = Workbench.new()
	bench.position = Vector2(8, 0)
	add_child_autofree(bench)
	sabor = Sabor.of(body)
	sabor.auto = false


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _work() -> RecipeData:
	var recipe := RecipeData.new()
	recipe.id = &"test_sabor_work"
	recipe.time_s = 100.0
	body.crafter.register(recipe)
	assert_true(body.crafter.start(recipe, bench), "the work starts")
	return recipe


func test_the_numbers_are_sound_and_the_three_songs_are_styles() -> void:
	assert_eq(tuning.problems(), PackedStringArray())
	var ids := PackedStringArray()
	for song: SaborSong in tuning.songs:
		ids.append(String(song.id))
	assert_eq(ids, PackedStringArray(["son", "guaguanco", "bolero"]), "lowest threshold first")
	assert_lt(tuning.own_fill_per_s, tuning.fill_per_s, "a Músico's own work fills slower than a teammate's")
	assert_eq(tuning.tier(0.0), 0)
	assert_eq(tuning.tier(tuning.songs[1].threshold), 2)
	assert_null(tuning.song_for(tuning.songs[0].threshold - 1.0))
	assert_eq(tuning.song_for(tuning.max_value).id, &"bolero")


func test_every_player_has_the_node_and_only_a_musico_fills_it() -> void:
	assert_not_null(sabor, "made with the oficio on every body")
	assert_false(sabor.is_musician(), "no background, no meter")
	_work()
	sabor.step(10.0)
	assert_eq(sabor.value, 0.0)
	body.background_id = &"pescador"
	sabor.step(10.0)
	assert_eq(sabor.value, 0.0, "a Pescador's work fills nothing")
	assert_false(sabor.play())


func test_a_lone_musicos_own_work_fills_the_meter_at_the_slower_rate() -> void:
	body.background_id = &"musico"
	assert_true(sabor.is_musician())
	sabor.step(10.0)
	assert_eq(sabor.value, 0.0, "standing about fills nothing")
	_work()
	assert_true(Sabor.is_working(body))
	sabor.step(10.0)
	assert_almost_eq(sabor.value, tuning.own_fill_per_s * 10.0, 0.001)
	sabor.step(1000.0)
	assert_eq(sabor.value, tuning.max_value, "it stops at the top")


func test_the_meter_falls_only_after_a_while_with_nobody_working() -> void:
	body.background_id = &"musico"
	sabor.value = 50.0
	sabor.step(tuning.idle_grace_s)
	assert_eq(sabor.value, 50.0, "the grace holds it")
	sabor.step(10.0)
	assert_almost_eq(sabor.value, 50.0 - tuning.decay_per_s * 10.0, 0.001)


func test_playing_starts_the_best_song_the_meter_opens_and_spends_it() -> void:
	body.background_id = &"musico"
	var son: SaborSong = tuning.song(&"son")
	sabor.value = son.threshold - 1.0
	assert_false(sabor.play(), "below the first song the maracas are only maracas")
	sabor.value = son.threshold + 5.0
	watch_signals(sabor)
	assert_true(sabor.play())
	assert_signal_emitted(sabor, "song_started")
	assert_eq(sabor.song_id, &"son")
	assert_almost_eq(sabor.value, 5.0, 0.001, "the song's threshold is spent")
	sabor.value = tuning.max_value
	assert_false(sabor.play(), "one song at a time")
	assert_eq(sabor.value, tuning.max_value)
	body.meters.morale = 40.0
	sabor.value = 0.0
	sabor.step(10.0)
	assert_almost_eq(body.meters.morale, 40.0 + son.morale_per_s * 10.0, 0.01, "the son lifts Ánimo while it plays")
	sabor.step(son.duration_s)
	assert_eq(sabor.song_id, &"", "and it ends")
	assert_null(sabor.song())


func test_the_bolero_rests_and_the_guaguanco_speeds_the_work() -> void:
	body.background_id = &"musico"
	var recipe := _work()
	body.crafter.cancel()
	var slow: float = body.crafter.recipe_time(recipe)
	assert_almost_eq(slow, 100.0 / 0.8, 0.001, "the Músico's manía, with no song")
	sabor.value = tuning.song(&"guaguanco").threshold
	assert_true(sabor.play())
	assert_eq(sabor.song_id, &"guaguanco")
	assert_almost_eq(Sabor.work_boost(body), tuning.song(&"guaguanco").work_factor, 0.001)
	assert_almost_eq(body.crafter.recipe_time(recipe), slow / tuning.song(&"guaguanco").work_factor, 0.001, "work goes faster under the guaguancó")
	sabor.step(tuning.song(&"guaguanco").duration_s)
	assert_almost_eq(body.crafter.recipe_time(recipe), slow, 0.001, "and as before once it ends")
	var bolero: SaborSong = tuning.song(&"bolero")
	sabor.value = tuning.max_value
	assert_true(sabor.play())
	assert_eq(sabor.song_id, &"bolero")
	body.meters.energy = 30.0
	sabor.step(10.0)
	assert_almost_eq(body.meters.energy, 30.0 + bolero.energy_per_s * 10.0, 0.01, "the bolero gives energy back")


func test_a_peers_copy_takes_only_what_is_well_formed() -> void:
	sabor.take_state(42.0, "son", 12.0)
	assert_eq(sabor.value, 42.0)
	assert_eq(sabor.song_id, &"son")
	sabor.take_state(10.0, "reguetón", 5.0)
	assert_eq(sabor.value, 42.0, "a song the data does not have is dropped")
	sabor.take_state(NAN, "", 0.0)
	assert_eq(sabor.value, 42.0)
	sabor.take_state(1000.0, "", 0.0)
	assert_eq(sabor.value, tuning.max_value, "clamped to the meter")
	assert_eq(sabor.song_id, &"")


func test_the_mark_fills_one_pip_per_song() -> void:
	body.background_id = &"musico"
	sabor.step(0.1)
	var mark := body.get_node_or_null(NodePath(Sabor.MARK_NAME)) as SaborMark
	assert_not_null(mark, "the Músico's own peer draws his mark")
	if mark == null:
		return
	sabor.value = tuning.songs[0].threshold / 2.0
	assert_almost_eq(mark.pip_fill(0), 0.5, 0.001)
	assert_eq(mark.pip_fill(1), 0.0)
	sabor.value = tuning.songs[1].threshold
	assert_eq(mark.pip_fill(0), 1.0)
	assert_eq(mark.pip_fill(1), 1.0)
	assert_eq(mark.pip_fill(2), 0.0)


func test_a_player_who_is_no_musico_has_no_mark() -> void:
	body.background_id = &"mecanico"
	sabor.step(0.1)
	assert_false(body.has_node(NodePath(Sabor.MARK_NAME)))


# --- exactly 1 player, offline, through the shell -------------------------------------------------

func _shell(background: StringName) -> GameShell:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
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


func test_solo_the_musico_fills_it_alone_and_the_maracas_start_the_son() -> void:
	var shell := _shell(&"musico")
	var player: PlayerBody = shell.session.body(1)
	var own: Sabor = Sabor.of(player)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_true(own.is_musician())
	own.auto = false
	var recipe := RecipeData.new()
	recipe.id = &"test_sabor_solo_work"
	recipe.time_s = 500.0
	player.crafter.register(recipe)
	var station := shell.session.get_node(^"HutWorkbench") as Workbench
	player.global_position = station.global_position + Vector2(0.0, 10.0)
	assert_true(player.crafter.start(recipe, station))
	own.step(60.0)
	assert_almost_eq(own.value, tuning.own_fill_per_s * 60.0, 0.001, "his own work fills it, slower, with nobody else")
	assert_eq(own.tier(), 1, "the son is open")
	player.crafter.cancel()
	player.meters.morale = 40.0
	player.inventory.add(&"maracas", 1)
	var slot: int = -1
	for i: int in player.inventory.slots.size():
		if player.inventory.slots[i].item_id == &"maracas":
			slot = i
	assert_true(shell.session.use_for(1, slot, 0, 0), "he plays the maracas")
	assert_eq(own.song_id, &"son", "and the son starts")
	assert_almost_eq(own.value, tuning.own_fill_per_s * 60.0 - tuning.song(&"son").threshold, 0.001)
	var bubble := player.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble, "he calls it out")
	if bubble != null:
		assert_eq(bubble.text, tuning.song(&"son").call_es)
	var before: float = player.meters.morale
	own.step(5.0)
	assert_gt(player.meters.morale, before, "his own Ánimo rises with the song")
	assert_true(player.has_node(NodePath(Sabor.MARK_NAME)), "his mark is on his own screen")
