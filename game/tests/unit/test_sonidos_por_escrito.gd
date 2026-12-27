extends GutTest
## sonidos-por-escrito: what is heard, in writing on the run's HUD, for a player who cannot hear it. 1
## player, offline.

## The strip's left edge with every slot a player can carry.
const STRIP_LEFT: float = 153.0
const SOUND: PackedScene = preload("res://scenes/shell/sound_screen.tscn")

## The bank's sounds with no words, and why the screen already tells what they tell.
const UNWRITTEN: Array[StringName] = [
	# Beds: the sea, the weather and the hour are drawn.
	&"sea", &"wind", &"night", &"surf", &"monte", &"laguna", &"birds_day", &"rain", &"manglar", &"ranas", &"rompiente",
	# Scores, songs and tunes.
	&"music_danger", &"music_patrol", &"music_night", &"music_boss", &"music_title", &"radio_faena", &"song_son",
	&"song_guaguanco", &"song_bolero", &"ending_todos", &"ending_llegada", &"ending_solo", &"ending_devuelto",
	&"ending_nino", &"ending_quedaron", &"ending_lost", &"landing_tune",
	&"lost_tune", &"arrival", &"boss_sting", &"music_night_criolla", &"sea_day", &"sea_night", &"sea_storm",
	&"tune_sandbar", &"tune_coast_cay", &"tune_reef", &"tune_mangrove", &"tune_rocky", &"tune_lighthouse", &"tune_storm",
	&"tune_wreck", &"tune_final", &"tune_pregon", &"tune_sucu", &"tune_siesta", &"radio_novela", &"radio_pelota",
	# otra-conga: scores too. That they are looked for, a player who cannot hear the hunt reads in the boat's and the squad's
	# calls, and sees in the light and the open eye.
	&"music_danger_mozambique", &"music_hunt", &"music_patrol_retreta", &"tune_sandbar_tres",
	# con-otra-melodia: scores too, of the sea, of a calm night and of the lobby: they tell nothing.
	&"sea_day_punto", &"sea_night_nengon", &"music_night_trova", &"music_lobby_domino",
	# The player's own body: the meters, the hit marks and the ripple at their feet.
	# 2026-12-27, change un-no-tambien-se-oye: a dry mouth is written like an empty belly and a tired body: "Boca seca".
	&"hurt_hit", &"hurt_big", &"hurt_drain", &"morale_up", &"morale_down", &"footstep", &"swim_stroke",
	&"step_rock", &"step_brush", &"step_mud", &"step_wet", &"step_wood", &"step_steel", &"jelly_sting",
	# Work, fights and trades in front of them.
	&"pickup", &"use_done", &"work_wood", &"work_sand", &"work_leaf", &"swing", &"hit_flesh", &"hit_shell", &"hit_fish",
	&"creature_death", &"net_cut", &"munch", &"fire_light", &"build_done", &"rite_bell", &"trade_done", &"locker_open",
	&"sail_cloth",
	# What people talk with: the line is on the screen as they say it.
	&"habla_trompeta", &"habla_trombon", &"habla_tuba", &"habla_clarinete", &"habla_fagot", &"habla_saxo",
	&"habla_flauta", &"habla_ocarina", &"habla_corneta", &"habla_peine", &"habla_armonica", &"habla_violin",
	# Menus and pages.
	&"page_turn", &"keepsake_pick", &"refuse", &"ui_tick",
	# la-balsa-suena: what the riders do with their own hands, and the vessel under them.
	&"paddle_dip", &"oar_pull", &"leak_run", &"plug_pop", &"work_rag", &"lash_plank", &"launch_raft",
	&"almendron_motor", &"lancha_motor", &"climb_aboard", &"rope_tie", &"rope_slack", &"dolphin_talk",
	&"turtle_sigh",
	# lo-que-trae-la-mar: what answers the riders' own hands, and what is only the sea or the shore.
	&"shark_off", &"fog_horn", &"sea_laps", &"line_throw", &"line_creak", &"line_away", &"drop_plop", &"sink_glug",
	&"cork_pop", &"stove_hiss", &"neon_buzz", &"florida_lejos",
	# la-candela-y-el-ciclon: what answers the player's own hands, and what is only the island's air.
	&"scorch", &"night_falls", &"casuarinas", &"cave_drip", &"fire_crackle", &"fire_catch", &"fire_feed",
	&"fire_stamp", &"sizzle_on", &"pot_stir", &"pot_bubble", &"well_down", &"well_up",
	# las-manos-suenan: what the player's own hands and body do, shown as they do it.
	&"work_hammer", &"work_saw", &"machete_cut", &"water_pour", &"sea_scoop", &"drink_gulp", &"bandage",
	&"care_done", &"dive_under", &"come_up", &"lie_down", &"net_cast", &"spear_jab", &"empty_try", &"caught_small",
	&"net_over", &"chest_open", &"dial_tick", &"lock_wrong", &"put_down", &"hand_over", &"bag_full", &"heavy_lift",
	&"heavy_drag", &"heavy_drop",
	# los-avisos: menus, and what the screen says in words or numbers as it is heard.
	&"ui_move", &"ui_slide", &"ui_toggle", &"ui_press", &"ui_back", &"map_open", &"map_close", &"choice_open",
	&"begin_trip", &"seat_in", &"seat_out", &"ping_mark", &"way_found", &"take_away", &"self_down", &"last_stand",
	&"fresh_page", &"skill_up", &"recipe_new", &"feat_done", &"boss_won", &"album_new", &"promise_made",
	&"promise_kept", &"favour_done", &"party_join", &"party_gone", &"prize", &"prize_big",
	# la-guardia-y-los-bichos: what the screen shows as it is heard.
	&"eye_fill", &"crabs_march", &"colony", &"squeeze",
	# los-pasos-ajenos: steps, as the player's own, which come one after another, and a snore under a black screen.
	&"boot_step", &"crab_feet",
	# los-rincones: what the screen shows as it is heard.
	&"reef_crackle", &"hull_groan", &"no_north", &"river_run", &"tower_moan", &"bees", &"act_change", &"wear_on",
	&"take_apart",
	# entre-socios: one's own hands on a rope and in a game already on the screen.
	&"rope_haul", &"toss_caught", &"hand_count", &"hand_shown", &"hand_draw", &"tow_creak",
	# los-menus-contestan: the menus, whose words are already on the screen.
	&"note_shut", &"card_in", &"pencil_line", &"run_kept", &"no_answer", &"line_dropped", &"sample_ambience",
	&"sample_music",
	# a-su-tiempo: one's own hands, and what is on the screen as it is heard.
	&"swing_fist", &"swing_thrust", &"throw_out", &"body_fall", &"wings_down", &"skid", &"float_plop", &"bench_tap",
	&"bench_rasp", &"sand_dig",
	# al-lado: a friend's blow and a body dragged are on the screen, and getting up and a tug are one's own.
	&"mate_hurt", &"get_up", &"body_drag", &"grip_tug",
	# lo-callado: the turned heading and the boatman's going are already told in words on the notice row.
	&"arrow_turn", &"motor_away",
]

var settings_path: String = UserTmp.path("test_sonidos_por_escrito.cfg")
var written: WrittenSounds = null
var _now_s: float = 100.0


func before_each() -> void:
	WrittenSounds.corner = WrittenSounds.CORNER
	WrittenSounds.on = true
	AudioManager.stop_run_loops()
	AudioManager.reset_guard()
	AudioManager.clock = func() -> float: return _now_s
	written = WrittenSounds.new()
	written.set_process(false)
	add_child_autofree(written)


func after_each() -> void:
	WrittenSounds.on = false
	Letra.size = Letra.Size.NORMAL
	Habla.set_locale("es")
	AudioManager.stop_run_loops()
	AudioManager.reset_guard()
	AudioManager.clock = func() -> float: return Time.get_ticks_msec() / 1000.0
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))


func test_every_sound_has_its_words_or_a_reason_not_to() -> void:
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	for sound: SoundData in bank.entries:
		if UNWRITTEN.has(sound.id):
			assert_eq(sound.caption_es + sound.caption_en, "", "%s is listed as unwritten" % sound.id)
			continue
		assert_ne(sound.caption_es, "", "%s: write what is heard, or list it in UNWRITTEN" % sound.id)
		assert_ne(sound.caption_en, "", String(sound.id))
		assert_lte(maxi(sound.caption_es.length(), sound.caption_en.length()), WrittenSounds.GLYPHS, String(sound.id))
	for id: StringName in UNWRITTEN:
		assert_not_null(bank.entry(id), "%s left the bank" % id)


func test_a_bark_is_written_with_its_side_and_goes() -> void:
	AudioManager.play_sfx_at(&"dog_bark", -6.0, -0.7)
	written.step(0.0)
	assert_eq(written.texts(), ["Ladrido"] as Array[String])
	assert_eq(written.side_of("Ladrido"), -1)
	assert_true(written.visible)
	_now_s += 2.0
	written.step(2.0)
	AudioManager.play_sfx_at(&"dog_bark", -6.0, 0.7)
	written.step(1.0)
	assert_eq(written.texts().size(), 1, "heard again, it keeps its row")
	assert_eq(written.side_of("Ladrido"), 1)
	written.step(WrittenSounds.SHOW_S)
	assert_false(written.visible)


# viene-un-rayo: the warning is the same sound on the storm key and under a squall at sea, where there is no ground to
# crackle: its words say what comes, on either.
func test_a_bolts_warning_says_what_comes_ashore_and_at_sea() -> void:
	var sounds := load(IslandSoundTuning.STANDARD_PATH) as IslandSoundTuning
	for reading: Array in [["es", "Viene un rayo"], ["en", "Bolt coming"]]:
		Habla.set_locale(reading[0])
		written.step(WrittenSounds.SHOW_S)
		_now_s += 5.0
		AudioManager.play_sfx_at(sounds.mark_id, 0.0, 0.7)
		written.step(0.0)
		assert_eq(written.texts(), [reading[1]] as Array[String])
		assert_eq(written.side_of(reading[1]), 1, "from the side it will fall")


# el-rayo-ya-cayo: a bolt falls 1.5 s after its mark: "Viene un rayo" beside the thunder of that same bolt told of another.
func test_a_bolts_warning_is_gone_as_it_falls() -> void:
	var sounds := load(IslandSoundTuning.STANDARD_PATH) as IslandSoundTuning
	var bolts := load("res://resources/weather/rayos.tres") as WeatherData
	var warning: SoundData = AudioManager.bank.entry(sounds.mark_id)
	assert_almost_eq(warning.caption_s, bolts.warning_lead_s, 0.001, "written for as long as the bolt takes to fall")
	Habla.set_locale("es")
	AudioManager.play_sfx(sounds.mark_id)
	written.step(bolts.warning_lead_s - 0.1)
	assert_eq(written.texts(), ["Viene un rayo"] as Array[String])
	AudioManager.play_sfx(&"thunder")
	written.step(0.11)
	assert_eq(written.texts(), ["Trueno"] as Array[String], "the bolt that was coming has come")
	written.step(WrittenSounds.SHOW_S - 0.2)
	assert_eq(written.texts(), ["Trueno"] as Array[String], "every other sound stays as long as it did")


# lo-que-ya-no-es-suyo: with large letters two rows fit: a motor has one and the bolt's warning the other. The power
# plant that begins to be heard meanwhile is written as the bolt falls.
func test_a_place_heard_under_a_bolts_warning_is_written_after_it() -> void:
	var sounds := load(IslandSoundTuning.STANDARD_PATH) as IslandSoundTuning
	var warning: SoundData = AudioManager.bank.entry(sounds.mark_id)
	WrittenSounds.room_px = 2.0 * Letra.row_px()
	AudioManager.set_loop_level(&"patrol_motor", 1.0)
	written.step(0.1)
	AudioManager.play_sfx(sounds.mark_id)
	written.step(0.1)
	AudioManager.set_loop_level(&"generator_hum", 1.0)
	written.step(0.1)
	assert_eq(written.texts(), ["Motor: patrulla", "Viene un rayo"] as Array[String])
	for _i: int in 3:
		written.step(warning.caption_s / 2.0)
	assert_eq(written.texts(), ["Motor: patrulla", "Planta"] as Array[String], "its turn has come")
	WrittenSounds.room_px = WrittenSounds.ROOM_PX
	AudioManager.set_loop_level(&"generator_hum", 0.0)
	AudioManager.set_loop_level(&"patrol_motor", 0.0)


func test_a_sound_all_around_has_no_side_and_a_hand_at_work_no_words() -> void:
	AudioManager.play_sfx(&"thunder")
	AudioManager.play_sfx(&"pickup")
	written.step(0.0)
	assert_eq(written.texts(), ["Trueno"] as Array[String])
	assert_eq(written.side_of("Trueno"), 0)


func test_a_patrols_motor_stays_while_it_is_heard() -> void:
	AudioManager.set_loop_pan(&"patrol_motor", 0.6)
	AudioManager.set_loop_level(&"patrol_motor", 0.05)
	written.step(0.1)
	assert_false(written.visible, "still too far to be heard")
	AudioManager.set_loop_level(&"patrol_motor", 0.5)
	for _i: int in 30:
		written.step(1.0)
	assert_eq(written.texts(), ["Motor: patrulla"] as Array[String])
	assert_eq(written.side_of("Motor: patrulla"), 1)
	AudioManager.set_loop_level(&"patrol_motor", 0.0)
	written.step(1.0)
	assert_true(written.visible)
	written.step(WrittenSounds.SHOW_S)
	assert_false(written.visible)


func test_a_places_loop_is_written_as_it_starts_to_be_heard() -> void:
	AudioManager.set_loop_level(&"generator_hum", 0.6)
	written.step(0.1)
	assert_eq(written.texts(), ["Planta"] as Array[String])
	written.step(WrittenSounds.SHOW_S)
	assert_false(written.visible, "a player who stands beside it is not told all day")
	AudioManager.set_loop_level(&"generator_hum", 0.0)
	written.step(0.1)
	AudioManager.set_loop_level(&"generator_hum", 0.6)
	written.step(0.1)
	assert_true(written.visible)


func test_the_rows_that_fit_hold_the_newest_and_warnings_leave_one() -> void:
	for id: StringName in [&"patrol_motor", &"plane_engine", &"drone_buzz"]:
		AudioManager.set_loop_level(id, 1.0)
	written.step(0.1)
	assert_eq(written.texts().size(), 2)
	AudioManager.play_sfx(&"dog_bark")
	written.step(0.1)
	AudioManager.play_sfx(&"thunder")
	written.step(0.1)
	assert_eq(written.texts(), ["Motor: patrulla", "Dron", "Trueno"] as Array[String])
	# con-el-telefono-callao: a list opens on a phone, and under it two fit.
	WrittenSounds.room_px = 2.0 * Letra.row_px()
	written.step(0.1)
	assert_eq(written.texts().size(), 2, "both are used")
	assert_true(written.texts().has("Trueno"), "one of the warnings makes way, and not what was just heard: %s" % [written.texts()])
	written.step(WrittenSounds.SHOW_S)
	_now_s += 10.0
	AudioManager.play_sfx(&"thunder")
	written.step(0.1)
	assert_true(written.texts().has("Trueno"), "%s" % [written.texts()])
	WrittenSounds.room_px = WrittenSounds.ROOM_PX
	written.step(0.1)
	assert_true(written.texts().has("Dron") and written.texts().has("Motor: patrulla"), "and is back once the list closes")
	Letra.size = Letra.Size.LARGE
	assert_eq(WrittenSounds.most(), 2)


func test_the_window_stays_in_its_corner_at_both_sizes() -> void:
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = size
		for locale: String in Habla.LOCALES:
			Habla.set_locale(locale)
			for sound: SoundData in (load(SoundBank.STANDARD_PATH) as SoundBank).entries:
				if sound.caption_es.is_empty():
					continue
				_now_s += 10.0
				if sound.loop:
					AudioManager.set_loop_level(sound.id, 1.0)
				else:
					AudioManager.play_sfx(sound.id)
				written.step(0.1)
				AudioManager.stop_run_loops()
				var rect: Rect2 = written.get_rect()
				assert_eq(Vector2(rect.position.x, rect.end.y), WrittenSounds.CORNER, String(sound.id))
				assert_lte(rect.end.x, STRIP_LEFT - 1.0, "%s clear of the strip" % sound.id)
				assert_gte(rect.position.y, HudNotice.ROW_Y + HudStyle.ROW_PX + 2.0, "%s under the notice row" % sound.id)
			written.step(WrittenSounds.SHOW_S)


func test_it_is_off_until_asked_for_and_the_choice_is_kept() -> void:
	WrittenSounds.on = false
	AudioManager.play_sfx(&"thunder")
	AudioManager.set_loop_level(&"patrol_motor", 1.0)
	written.step(0.1)
	assert_false(written.visible)
	assert_false(GameSettings.new(settings_path).written_sounds)
	var screen := SOUND.instantiate() as SoundScreen
	add_child_autofree(screen)
	screen.ask(GameSettings.new(settings_path))
	watch_signals(screen)
	screen.written_box.button_pressed = true
	assert_signal_emitted(screen, "changed")
	assert_true(GameSettings.load_from(settings_path).written_sounds)
	var config := ConfigFile.new()
	config.set_value("audio", "written", "sí")
	config.save(settings_path)
	assert_false(GameSettings.load_from(settings_path).written_sounds)


func test_a_solo_run_writes_what_is_heard_once_it_is_on() -> void:
	NetManager.start_solo()
	var session := (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.body(CoopSession.HOST_ID).player_input.enabled = false
	var hud := (load("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	AudioManager.play_sfx(&"thunder")
	hud.written_sounds.step(0.0)
	assert_eq(hud.written_sounds.texts(), ["Trueno"] as Array[String])
	var heard: Rect2 = hud.written_sounds.get_global_rect()
	assert_true(hud.panel_rects().any(func(rect: Rect2) -> bool: return rect.encloses(heard)), "the prompt keeps clear of it")
	hud.set_screen_shown(true)
	hud.refresh()
	hud.written_sounds.step(0.0)
	assert_false(hud.written_sounds.visible)
