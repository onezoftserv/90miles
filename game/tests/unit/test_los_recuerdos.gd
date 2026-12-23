extends GutTest
## los-recuerdos (endings-progression "Keepsakes"): the keepsakes as data, what opens each one,
## the profile's choice (at most two), the host's check, what each does, the Recuerdos page, and
## through the shell with exactly 1 player, offline: the chosen keepsakes ride in the bag from the
## start and a run's end opens the ones it earned. Every profile here is a scratch file, wiped.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PAGE_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const IDS: Array[StringName] = [&"casete_son", &"cuchillo_abuelo", &"foto_familia", &"llave_almendron", &"medalla_caridad", &"nudo_pescador", &"pedazo_mapa", &"pelota_firmada", &"pluma_galleguito"]
const TOLERANCE: float = 0.0001

var settings_path: String = UserTmp.path("test_los_recuerdos_settings.cfg")
var perfil_path: String = UserTmp.path("test_los_recuerdos_perfil.cfg")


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
	for path: String in [settings_path, Perfil.path_beside(settings_path), perfil_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# --- the data -----------------------------------------------------------------------------------

func test_nine_keepsakes_each_with_its_words_and_an_icon() -> void:
	var found: Array[String] = []
	for keepsake: KeepsakeData in Recuerdos.all():
		found.append(String(keepsake.id))
		assert_eq(keepsake.category, ItemData.Category.KEEPSAKE, keepsake.id)
		assert_true(keepsake.tags.has(DataEnums.ItemTag.KEEPSAKE), "%s is tagged a keepsake" % keepsake.id)
		assert_not_null(keepsake.sprite, "%s has an icon" % keepsake.id)
		for text: String in [keepsake.name_es, keepsake.name_en, keepsake.effect_es, keepsake.effect_en, keepsake.unlock_hint_es, keepsake.unlock_hint_en]:
			assert_false(text.is_empty(), "%s has every line" % keepsake.id)
	found.sort()
	var expected: Array[String] = []
	for id: StringName in IDS:
		expected.append(String(id))
	assert_eq(found, expected)


func test_the_grandfathers_knife_is_a_knife_that_never_wears_out() -> void:
	var knife := Recuerdos.data(&"cuchillo_abuelo")
	var plain := GameState.content.get_entry(&"items", &"knife") as ItemData
	assert_eq(knife.capabilities, plain.capabilities, "cuts like the knife")
	assert_eq(knife.durability, 0, "no counter: it never breaks")
	assert_true(knife.kept_overboard)


# --- what opens each ------------------------------------------------------------------------------

func test_each_keepsake_opens_on_its_own_record() -> void:
	var perfil := Perfil.load_from(perfil_path)
	assert_eq(Recuerdos.newly_unlocked(perfil), [] as Array[StringName], "a new profile has none")
	perfil.runs = 1
	assert_eq(Recuerdos.newly_unlocked(perfil), [&"foto_familia"] as Array[StringName], "the first run's end opens the photo")
	perfil.add_count(Perfil.ROUTE_COUNT % "raft", 2)
	assert_eq(Recuerdos.newly_unlocked(perfil), [] as Array[StringName], "two raft crossings are not three")
	perfil.add_count(Perfil.ROUTE_COUNT % "raft")
	perfil.add_count(Perfil.STOOD_UP_COUNT)
	perfil.add_count(Perfil.CAPTURED_COUNT)
	perfil.album_killed.append("reef_shark")
	perfil.landings = 1
	var opened: Array[StringName] = Recuerdos.newly_unlocked(perfil)
	assert_eq(opened.size(), 5, "the five these records open: %s" % [opened])
	var read := Perfil.load_from(perfil_path)
	assert_eq(read.keepsakes.size(), 6, "kept in the profile")
	assert_eq(read.count_of(Perfil.ROUTE_COUNT % "raft"), 3)


# sin-soga-pero-zarpa: a raft under sail or out on the Stream is a raft too, and "Cruza tres veces en balsa" is so.
func test_solo_a_raft_under_sail_or_on_the_stream_counts_for_the_knot() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.add_count(Perfil.ROUTE_COUNT % "raft")
	perfil.add_count(Perfil.ROUTE_COUNT % "tarp_sail")
	perfil.add_count(Perfil.ROUTE_COUNT % "turtle", 4)
	assert_false(Recuerdos.earned(Recuerdos.data(&"nudo_pescador"), perfil), "two on a raft, and a turtle is none")
	perfil.add_count(Perfil.ROUTE_COUNT % "gulf_stream")
	assert_true(Recuerdos.earned(Recuerdos.data(&"nudo_pescador"), perfil))


func test_a_crab_kill_does_not_open_the_knife() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.album_killed.append("land_crab")
	assert_false(Recuerdos.earned(Recuerdos.data(&"cuchillo_abuelo"), perfil))


# --- the choice -------------------------------------------------------------------------------------

func test_at_most_two_chosen_and_only_opened_ones() -> void:
	var perfil := Perfil.load_from(perfil_path)
	assert_false(perfil.toggle_chosen(&"foto_familia"), "a closed one cannot be chosen")
	perfil.keepsakes = PackedStringArray(["foto_familia", "medalla_caridad", "pluma_galleguito"])
	assert_true(perfil.toggle_chosen(&"foto_familia"))
	assert_true(perfil.toggle_chosen(&"medalla_caridad"))
	assert_false(perfil.toggle_chosen(&"pluma_galleguito"), "no third")
	assert_false(perfil.toggle_chosen(&"foto_familia"), "a press puts one back")
	assert_true(perfil.toggle_chosen(&"pluma_galleguito"))
	assert_eq(Perfil.load_from(perfil_path).chosen(), [&"medalla_caridad", &"pluma_galleguito"] as Array[StringName])


func test_the_host_keeps_keepsake_files_only_two_and_no_repeats() -> void:
	assert_eq(Recuerdos.checked(["foto_familia", "foto_familia", "knife", 7, "medalla_caridad", "pluma_galleguito"]),
			[&"foto_familia", &"medalla_caridad"] as Array[StringName])
	assert_eq(Recuerdos.checked([]), [] as Array[StringName])


# --- the page ---------------------------------------------------------------------------------------

func test_the_page_shows_the_level_the_record_and_chooses() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.experiencia_level = 2
	perfil.runs = 3
	perfil.best_island = 4
	perfil.keepsakes = PackedStringArray(["foto_familia"])
	perfil.save()
	var page := PAGE_SCENE.instantiate() as RecuerdosScreen
	add_child_autofree(page)
	page.show_profile(perfil)
	assert_string_contains(page.level.text, "Ayuda del mar: 2 de 8")
	assert_string_contains(page.record.text, "Travesías: 3")
	assert_eq(page.buttons().size(), 9)
	var at: int = page.ids.find(&"foto_familia")
	assert_eq(page.buttons()[at].text, "Foto de la familia")
	page.buttons()[at].pressed.emit()
	assert_eq(page.buttons()[at].icon, page.get_theme_icon(&"checked", &"CheckBox"), "ticked")
	assert_eq(Perfil.load_from(perfil_path).chosen(), [&"foto_familia"] as Array[StringName], "saved at once")
	var closed: int = page.ids.find(&"pluma_galleguito")
	assert_eq(page.buttons()[closed].text, "Pluma de galleguito")
	assert_eq(page.buttons()[closed].theme_type_variation, RecuerdosScreen.LOCKED_LOOK, "a closed one is pale")
	assert_null(page.buttons()[closed].icon, "with no box to tick")
	page.buttons()[closed].pressed.emit()
	assert_string_contains(page.hint.text, "guardacostas", "a closed one says how it opens")
	watch_signals(page)
	page.back_button.pressed.emit()
	assert_signal_emitted(page, "back_requested")


# --- exactly 1 player, offline, through the shell ----------------------------------------------------

func _shell(opened: PackedStringArray, chosen: PackedStringArray) -> GameShell:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.save()
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	perfil.keepsakes = opened
	perfil.chosen_keepsakes = chosen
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


func test_solo_the_title_opens_the_page_and_volver_comes_back() -> void:
	var shell := _shell(PackedStringArray(), PackedStringArray())
	shell.back_to_title()
	var title := shell.screen as TitleScreen
	assert_eq(title.buttons()[3].text, "Recuerdos")
	title.buttons()[3].pressed.emit()
	var page := shell.screen as RecuerdosScreen
	assert_not_null(page, "the Recuerdos page shows")
	page.back_button.pressed.emit()
	assert_true(shell.screen is TitleScreen)


func test_solo_the_chosen_keepsakes_ride_in_the_bag_and_work() -> void:
	var shell := _shell(PackedStringArray(IDS), PackedStringArray(["foto_familia", "medalla_caridad"]))
	var player: PlayerBody = shell.session.body(1)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_eq(player.keepsake_ids, [&"foto_familia", &"medalla_caridad"] as Array[StringName])
	assert_eq(player.inventory.count_id(&"foto_familia"), 1)
	assert_eq(player.inventory.count_id(&"medalla_caridad"), 1)
	assert_almost_eq(player.meters.morale_drain_factor, 0.7, TOLERANCE, "the photo: Ánimo falls 30% slower")
	assert_eq(player.meters.free_revives, 1, "the medal: one free revive")
	# The medal stands the player up once at 0 health.
	player.meters.health = 0.0
	player.meters.tick(0.0, MeterContext.new())
	assert_false(player.meters.dead)
	assert_gt(player.meters.health, 0.0)
	assert_eq(player.meters.free_revives, 0)
	# A second run's equip changes nothing.
	assert_eq(Recuerdos.equip(player, [&"pluma_galleguito"] as Array[StringName]), [] as Array[StringName])


func test_solo_the_key_speeds_building_and_the_knot_spares_the_raft() -> void:
	var shell := _shell(PackedStringArray(IDS), PackedStringArray(["llave_almendron", "nudo_pescador"]))
	var player: PlayerBody = shell.session.body(1)
	var recipe := RecipeData.new()
	recipe.id = &"test_recuerdos_work"
	recipe.time_s = 60.0
	var without: float = Oficio.of(player).work_factor(recipe)
	assert_almost_eq(Recuerdos.holder_factor(player, ModifierData.Stat.BUILD_SPEED), 1.2, TOLERANCE)
	player.inventory.remove_id(&"llave_almendron", 1)
	assert_almost_eq(Oficio.of(player).work_factor(recipe) * 1.2, without, TOLERANCE, "the key works while carried")
	assert_almost_eq(Recuerdos.riders_factor([player], ModifierData.Stat.VESSEL_HAZARD_DAMAGE), 0.85, TOLERANCE, "la-medida: 15% less (it was 25%)")
	assert_almost_eq(Recuerdos.riders_factor([], ModifierData.Stat.VESSEL_HAZARD_DAMAGE), 1.0, TOLERANCE)


func test_solo_the_feather_keeps_the_gulls_off() -> void:
	var shell := _shell(PackedStringArray(IDS), PackedStringArray(["pluma_galleguito"]))
	var player: PlayerBody = shell.session.body(1)
	var gull := GameState.content.get_entry(&"creatures", &"seagull") as CreatureData
	assert_true(CreatureWorld.carries_negator(gull, player))
	player.inventory.remove_id(&"pluma_galleguito", 1)
	assert_false(CreatureWorld.carries_negator(gull, player))


func test_solo_nothing_chosen_brings_nothing() -> void:
	var shell := _shell(PackedStringArray(), PackedStringArray())
	var player: PlayerBody = shell.session.body(1)
	assert_eq(player.keepsake_ids, [] as Array[StringName])
	assert_almost_eq(player.meters.morale_drain_factor, 1.0, TOLERANCE)
	assert_eq(player.meters.free_revives, 0)


func test_solo_a_first_run_opens_the_photo_and_the_summary_says_so() -> void:
	var shell := _shell(PackedStringArray(), PackedStringArray())
	var keeper := RecuerdosKeeper.of(shell.session)
	keeper.count(Perfil.CAPTURED_COUNT)
	var summary := RunSummary.new()
	LibretaKeeper.of(shell.session).close_run(summary)
	assert_eq(summary.prize_names(RunPrize.Kind.KEEPSAKE), ["Foto de la familia", "Pluma de galleguito"] as Array[String])
	var read := Perfil.load_from(Perfil.path_beside(settings_path))
	assert_true(read.has_keepsake(&"foto_familia"))
	assert_eq(read.count_of(Perfil.CAPTURED_COUNT), 1)
	assert_eq(summary.prizes[0].title(), "Recuerdo nuevo: Foto de la familia.")


func test_solo_a_raft_crossing_and_getting_up_count() -> void:
	var shell := _shell(PackedStringArray(), PackedStringArray())
	var keeper := RecuerdosKeeper.of(shell.session)
	var finished := CrossingResult.new()
	finished.route_id = &"raft"
	finished.riders = {1: {"dead": false}}
	keeper.crossed(finished)
	var drowned := CrossingResult.new()
	drowned.route_id = &"raft"
	drowned.riders = {1: {"dead": true}}
	keeper.crossed(drowned)
	assert_eq(keeper.run_counts.get(Perfil.ROUTE_COUNT % "raft", 0), 1, "only a crossing finished alive")
	var player: PlayerBody = shell.session.body(1)
	player.meters.last_stand = true
	player.meters.last_stand = false
	assert_eq(keeper.run_counts.get(Perfil.STOOD_UP_COUNT, 0), 1, "up again from a last stand")
