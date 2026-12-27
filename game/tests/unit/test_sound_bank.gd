extends GutTest
## sound-pass audio "Sounds are data" (design D3): every sound the game plays is an entry of
## res://resources/sound_bank.tres, every id resolves to a tracked file that loads, the loops loop
## and the one-shots do not, and the cue numbers live beside them.

const SPEC_IDS: PackedStringArray = [
	# 2026-12-10, change patrol-sounds: re-pinned on purpose, the bank gains footstep, oar_stroke and
	# swim_stroke (the step, the squad's oars and the stroke). Kept in sorted order.
	# 2026-12-10, change danger-music: re-pinned on purpose, the bank gains the two music stems
	# music_danger and music_patrol (loops on the ambience bus).
	# 2026-12-10, changes work-wobble, radio-de-faena and el-monte-suena: re-pinned on purpose, the
	# bank gains the three work ticks (work_leaf, work_sand, work_wood), the work radio's loop
	# (radio_faena) and the three place beds (laguna, monte, surf), loops on the ambience bus.
	# 2026-12-12, change la-bulla: re-pinned on purpose, the bank gains 23 one-shots: creature hits,
	# tells and cries, the swing and the death puff, the boss stings, the sightings, the turtle's care,
	# the raft stove and locker, and the Recuerdos page and chime.
	# 2026-12-12, change el-ambiente: re-pinned on purpose, the bank gains the day birds, the rain and
	# the night and boss music stems (loops on the ambience bus) and six one-shots: the landing and lost
	# tunes, the rooster, the refusal, the UI tick and the build's knocks.
	# 2026-12-13, change el-golpe: re-pinned on purpose, the moray's bite (moray_bite, a one-shot) as
	# it sinks after a bite.
	# 2026-12-12, change el-megafono: re-pinned on purpose, the bank gains the coast guard cutter's
	# siren (cutter_siren, a one-shot), played when the cutter spots the vessel on a crossing.
	# 2026-12-13, change la-musica: re-pinned on purpose, the bank gains seven music loops from
	# tools/audio/music.py: the three Músico songs, the three ending themes and the title's.
	# 2026-12-14, change el-griterio: re-pinned on purpose, the bank gains nine generated one-shots: the
	# swell's call and crash, a person's call, the boatman's motor, the dog's bark, the gull colony's
	# scream, the rite's bell, the smouldering scrub's crackle and a trade's coins.
	# 2026-12-15, change la-botija: re-pinned on purpose, the bank gains the botija's note
	# (botija_note, a one-shot), played on every peer near a botija blown at a fire.
	# 2026-12-15, change el-dron: re-pinned on purpose, the bank gains the drone's buzz (drone_buzz,
	# a loop on the effects bus like the patrol motor's), heard on every peer while the drone flies.
	# 2026-12-15, change el-concurso: re-pinned on purpose, the bank gains El Loco's radio
	# (radio_concurso, a loop on the ambience bus like the Músico's songs), heard while the show is on.
	# 2026-12-15, change el-repunte: re-pinned on purpose, the bank gains three generated one-shots: the
	# tide coming in (tide_flood), going out (tide_ebb) and the sea rising over the land (tide_surge).
	# 2026-12-15, change la-onda-corta: re-pinned on purpose, the bank gains El Loco's radio tuning in
	# (radio_sintonia, a one-shot), played on every peer that hears a broadcast at the radio cave.
	# 2026-12-16, change el-generador-suena: re-pinned on purpose, the bank gains the resort generator's
	# hum (generator_hum, a loop on the ambience bus like the other loops) and its cough (generator_cough, a one-shot).
	# 2026-12-16, change lo-que-no-suena: re-pinned on purpose, the bank gains eight generated one-shots
	# (whale_blow, remora_suck, snake_hiss, dog_growl, mosquito_whine, gofast_motor, line_bite,
	# line_snap) and the jet-ski's own motor (jetski_motor, a loop on the effects bus like the patrol's).
	# 2026-12-22, change el-casco-por-dentro: re-pinned on purpose, the bank gains two generated one-shots:
	# a rotten deck plate taking a weight (deck_creak) and one giving (deck_break).
	# 2026-12-22, change la-avioneta: re-pinned on purpose, the bank gains the patrol plane's engines
	# (plane_engine, a loop on the effects bus like the drone's), heard while the plane is over the island.
	# 2026-12-22, change los-pasos: re-pinned on purpose, the bank gains a step for each ground (step_brush,
	# step_mud, step_rock, step_steel, step_wet, step_wood).
	# 2026-12-22, change el-animo-se-oye: re-pinned on purpose, the bank gains four generated one-shots: a
	# flock taking off (wings_up), a sand crab (crab_scurry), and Ánimo up and down (morale_up, morale_down).
	# 2026-12-22, change cada-cayo-suena: re-pinned on purpose, the bank gains the mangrove's bed and its
	# frogs, the cliff's waves, the queue's murmur and the wedding's music (loops), the buoy's bell and a
	# domino on the table.
	# 2026-12-22, change el-bote-del-68: re-pinned on purpose, the bank gains the Miami fisherman's
	# diesel (pesquero_motor, a loop on the effects bus like the patrol motor's).
	# 2026-12-22, change el-palo-arde: re-pinned on purpose, the bank gains two generated one-shots: the
	# tarp sail set or furled (sail_cloth) and torn off its yard (sail_rip).
	# 2026-12-22, change la-banda: re-pinned on purpose, the bank gains a theme for each of the endings that
	# shared one (ending_todos, ending_nino, ending_quedaron, ending_lost); every score is now Ogg Vorbis.
	# 2026-12-22, change la-vitrola: re-pinned on purpose, the bank gains the run's calm music (loops on the
	# music bus): a tune for each kind of island, three for any, three for the crossings, a second night song
	# and two more programmes for the work radio.
	# 2026-12-22, change la-habladera: re-pinned on purpose, the bank gains the twelve instruments people talk
	# with (habla_*, a take a vowel, on the voices bus) and loses the one mumble they shared (voice_call).
	# 2026-12-22, change la-balsa-suena: re-pinned on purpose, the bank gains what a crossing's vessel and its
	# riders do: a paddle, an oar, a leak opened, running and plugged, the hits by what struck, the raft
	# coming apart, floating again and mended, two motors, a dolphin and a turtle, a rider falling in,
	# climbing back and tied, the launch and the cutter's ram.
	# 2026-12-22, change lo-que-trae-la-mar: re-pinned on purpose, the bank gains what the sea brings to a
	# crossing: a waterspout, water breaking on a rock ahead, a fin, a shark shooed, a mat of sargassum, the
	# current, a lost ship's horn in fog, the night sea on the planks, the stern line, what falls in and
	# sinks, another raft and a castaway, a bottle, the stove put out, Florida far off and its false lights,
	# and the American cutter.
	# 2026-12-22, change la-candela-y-el-ciclon: re-pinned on purpose, the bank gains fires that crackle,
	# catch, take wood, ask for it and are stamped out, food on the sticks and in the pot, a well's bucket,
	# the hurricane coming, howling and letting go, gusts, the ground before a bolt and the grass after it,
	# palms and coconuts, nightfall, the casuarinas, the cave and the great lamp.
	# 2026-12-22, change las-manos-suenan: re-pinned on purpose, the bank gains what hands do: a hammer, a
	# saw, a machete in the mangrove, water poured and scooped, a gulp, a bandage, a net, a spear and what
	# they bring up or do not, a find under the sand, a chest, a lock's dials, a thing set down, handed over,
	# broken or with no room, a flare, a heavy load, maracas, a wall coming down, a hat gone with the wind;
	# and a body diving, coming up and lying down.
	# 2026-12-22, change los-avisos: re-pinned on purpose, the bank gains what the menus, the alarms and the
	# prizes sound like: buttons, the map, a window of choices, the lobby and the start of the trip; hunger,
	# health, tiredness, the sun, no breath, a wound and its cure, a theft, a friend or oneself down, dead and
	# up again, the crabs' raid and its end, night near, a dead friend's gust; a skill, a recipe, a feat, a
	# boss, a new animal, a promise, a favour, a companion, a way off, a page, what the guards keep, and the
	# prizes of the summary.
	# 2026-12-22, change la-guardia-y-los-bichos: re-pinned on purpose, the bank gains the guards and the
	# animals that had no voice or somebody else's: a soldier's whistle, his grip and getting free, the eye
	# that fills, the patrol's two calls, being hidden, a chase that is over; the crocodile, the feral dogs'
	# howl, a dog before it darts and one that takes to you, the nest and the colony stirring and at rest,
	# crabs marching and giving up, the laughing gull, the pelican, wings over a line, the bush bird, the
	# booby, the manchineel, a grip that squeezes, and the informer's saucepan.
	# 2026-12-22, change los-pasos-ajenos: re-pinned on purpose, the bank gains whoever else walks or sleeps
	# near: a soldier's boot, the small feet of the friend who came back as a crab, and a snore.
	# 2026-12-22, change los-rincones: re-pinned on purpose, the bank gains the corners: the air of a reef, a
	# hull, a river, a lighthouse, an old garden and the cay where no compass settles; a loose door, a rocking
	# chair and the pebbles of a quarry; a cup ready, a trap full, a box that lands, the view from the tower,
	# the next act, a crew that swims, something put on; and a thing taken down or taken by the storm.
	# 2026-12-23, change entre-socios: re-pinned on purpose, the bank gains what friends do together: a rope
	# hauled in and made fast, the blow the ropes take, a throw caught or landed on a head, the hand game, a
	# stowaway and whoever turns up, and the raft in tow.
	# 2026-12-23, change los-menus-contestan: re-pinned on purpose, the bank gains what the menus and the
	# papers never said: a note put down, the storyteller's card, a line written in the libreta, a run put
	# away for later, nobody at the other end, the host's line that drops, and one small wave and four plucks
	# to hear a volume by.
	# 2026-12-23, change a-su-tiempo: re-pinned on purpose, the bank gains what the new animations show: a
	# fist, a spear and a throw through the air; claws, jaws and a rat's teeth that shut; an animal that comes
	# down, a bird that lands or dives, feet that brake, a crab that digs in; a float, a file and a mallet at
	# the bench; a wreck that goes under and weed that lets go.
	# 2026-12-23, change al-lado: re-pinned on purpose, the bank gains what happens to a friend beside you: a
	# blow they take, getting up, a body dragged, a signal lost and found, what the dead point at, and your
	# own tug at what grips you.
	# 2026-12-23, change lo-callado: re-pinned on purpose, the bank gains what the place never said: the arrow
	# post turned on its nail, a fly that comes to look at food gone off, a rack whose catch is dry, and the
	# boatman's motor going away.
	# 2026-12-23, change recien-llegao: re-pinned on purpose, the bank gains what the guard's comings and
	# goings mean: nobody watches the sea, somebody does again, and a friend rowed away.
	# 2026-12-23, change a-la-pelota: re-pinned on purpose, the bank gains a game of ball on the beach (a hit,
	# a foul, one that leaves the cay, an out, three strikes and a ball that comes down on the sand) and the
	# patrol launch that runs out of gas at the shore with a friend aboard.
	# 2026-12-23, change con-el-oido-puesto: re-pinned on purpose, the bank gains the groan of a vessel nearly
	# done for.
	# 2026-12-23, change otra-conga: re-pinned on purpose, the bank gains a second tune for what a run hears
	# most: the danger's mozambique, the patrol's retreta, the first beach's tres; and the hunt, for people
	# who look for somebody.
	# 2026-12-23, change la-mar-con-lo-suyo: re-pinned on purpose, the bank gains floating sticks ahead, told
	# before they hit.
	# 2026-12-27, change con-otra-melodia: re-pinned on purpose, the bank gains the second tune of the sea by
	# day and by night, a third calm night and the lobby's own.
	"act_change", "album_new", "all_better", "almendron_motor", "almendron_start", "anima_gust", "anima_nudge",
	"anima_point", "arrival", "arrow_turn", "back_up", "bag_full", "ball_down", "ball_out", "balsa_saluda",
	"bandage", "bat_crack", "bat_foul", "bat_homer", "bees", "begin_trip", "belly_turn", "bench_rasp", "bench_tap",
	"big_splash", "bird_chirp", "bird_splash", "birds_day", "bleed_start", "boat_horn", "body_drag", "body_fall",
	"booby_honk", "boot_step", "boss_rage", "boss_sting", "boss_won", "botija_note", "box_lands", "build_done",
	"campana_boya", "card_in", "care_done", "casuarinas", "caught_small", "cave_drip", "chest_open", "choice_open",
	"climb_aboard", "coco_thud", "colony", "colony_stir", "come_up", "compass_rattle", "cork_pop", "crab_click",
	"crab_feet", "crab_pinch", "crab_quit", "crab_scurry", "crabs_march", "creature_death", "croc_rise",
	"croc_snap", "cup_ready", "current_pull", "cutter_siren", "cyclone_gone", "cyclone_howl", "cyclone_warn",
	"deck_break", "deck_creak", "dial_tick", "died", "dive_under", "dog_bark", "dog_growl", "dog_huff", "dog_wag",
	"dolphin_chatter", "dolphin_talk", "drink_gulp", "drone_buzz", "drop_plop", "empty_try", "ending_devuelto",
	"ending_llegada", "ending_lost", "ending_nino", "ending_quedaron", "ending_solo", "ending_todos", "eye_fill",
	"fall_in", "favour_done", "feat_done", "ficha_domino", "fiesta", "fin_rise", "find_box", "fire_catch",
	"fire_crackle", "fire_feed", "fire_light", "fire_low", "fire_stamp", "fish_landed", "flare_throw", "float_dip",
	"float_plop", "florida_lejos", "fly_visit", "fog_horn", "footstep", "fresh_page", "generator_cough",
	"generator_hum", "get_up", "gofast_motor", "great_lamp", "gringo_motor", "gringo_siren", "grip_tug",
	"ground_crackle", "guamo", "guard_free", "guard_grab", "guard_whistle", "gull_laugh", "gull_scream",
	"gull_squawk", "gulp_wings", "gust", "habla_armonica", "habla_clarinete", "habla_corneta", "habla_fagot",
	"habla_flauta", "habla_ocarina", "habla_peine", "habla_saxo", "habla_trombon", "habla_trompeta", "habla_tuba",
	"habla_violin", "hand_count", "hand_dare", "hand_draw", "hand_lost", "hand_over", "hand_shown", "hat_off",
	"health_low", "heavy_drag", "heavy_drop", "heavy_lift", "hidden", "hit_big", "hit_fish", "hit_flesh",
	"hit_metal", "hit_palos", "hit_rock", "hit_shell", "hull_groan", "hull_weary", "hunger_low", "hurt_big",
	"hurt_drain", "hurt_hit", "hutia_squeak", "informer_call", "jaws_snap", "jelly_sting", "jetski_motor",
	"keepsake_pick", "laguna", "lancha_motor", "landing_tune", "lash_plank", "last_stand", "launch_raft",
	"leak_run", "leak_spurt", "lie_down", "line_away", "line_bite", "line_creak", "line_dropped", "line_run",
	"line_snap", "line_throw", "lock_give", "lock_wrong", "locker_open", "look_out", "loose_door", "lost_them",
	"lost_tune", "loudhailer", "machete_cut", "manchineel", "manglar", "map_close", "map_open", "maracas",
	"mate_down", "mate_hurt", "monte", "morale_down", "morale_up", "moray_bite", "moray_rise", "mosquito_whine",
	"motor_away", "motor_catch", "munch", "murmullo", "music_boss", "music_danger",
	"music_danger_mozambique", "music_hunt", "music_lobby_domino", "music_night",
	"music_night_criolla", "music_night_trova", "music_patrol", "music_patrol_retreta",
	"music_title", "neon_buzz", "nest_stir", "net_cast", "net_cut",
	"net_over", "night", "night_falls", "night_near", "no_answer", "no_north", "note_shut", "oar_pull",
	"oar_stroke", "out_of_breath", "out_of_gas", "pack_howl", "paddle_dip", "page_turn", "palm_shake",
	"palos_cerca", "party_gone", "party_join", "patrol_alert", "patrol_calm", "patrol_motor", "pelican_plunge",
	"pencil_line", "pesquero_motor", "pickup", "picua_dart", "ping_mark", "plane_engine", "plug_pop", "pot_bubble",
	"pot_stir", "prize", "prize_big", "promise_kept", "promise_made", "put_down", "quarry_pebbles", "rack_ready",
	"radio_concurso", "radio_faena", "radio_novela", "radio_pelota", "radio_sintonia", "raft_break", "raft_hit",
	"raft_refloat", "raid_near", "raid_over", "rain", "ram_crunch", "ranas", "rat_nip", "recipe_new",
	"reef_crackle", "refuse", "remora_suck", "rite_bell", "river_run", "roast_ready", "robbed", "rocking_chair",
	"rompe_cerca", "rompiente", "rooster", "rope_haul", "rope_slack", "rope_tie", "rope_tight", "ropes_held",
	"rowed_off", "run_kept", "sail_cloth", "sail_rip", "sample_ambience", "sample_music", "sand_dig",
	"sargassum_grab", "scorch", "sea", "sea_day", "sea_day_punto", "sea_laps", "sea_night", "sea_night_nengon",
	"sea_open", "sea_scoop", "sea_shut",
	"sea_storm", "seat_in", "seat_out", "self_down", "shark_lunge", "shark_off", "signal_back", "signal_gone",
	"silbido", "sink_glug", "sizzle_on", "skid", "skill_up", "smoke_crackle", "snake_hiss", "snore", "song_bolero",
	"song_guaguanco", "song_son", "spear_jab", "squeeze", "step_brush", "step_mud", "step_rock", "step_steel",
	"step_wet", "step_wood", "stove_hiss", "stowaway", "strike_call", "sun_dizzy", "surf", "swell_call",
	"swell_crash", "swim_party", "swim_stroke", "swing", "swing_fist", "swing_thrust", "take_apart", "take_away",
	"thirst_low", "throw_out", "thunder", "tide_ebb", "tide_flood", "tide_surge", "tired_low", "tool_break",
	"toss_caught", "toss_missed", "tow_creak", "tower_moan", "trade_done", "trap_full", "tromba", "tun_tun",
	"tune_coast_cay", "tune_final", "tune_lighthouse", "tune_mangrove", "tune_pregon", "tune_reef", "tune_rocky",
	"tune_sandbar", "tune_sandbar_tres", "tune_siesta", "tune_storm", "tune_sucu", "tune_wreck", "turtle_sigh",
	"ui_back", "ui_move", "ui_press", "ui_slide", "ui_tick", "ui_toggle", "use_done", "wall_fall", "washed_off",
	"water_pour", "way_found", "wear_on", "weed_off", "well_down", "well_up", "whale_blow", "wind", "wings_down",
	"wings_up", "work_hammer", "work_leaf", "work_rag", "work_sand", "work_saw", "work_wood", "wreck_under",
]
const LOOP_IDS: PackedStringArray = ["almendron_motor", "bees", "birds_day", "casuarinas", "cave_drip", "colony", "crabs_march", "cyclone_howl", "drone_buzz", "ending_devuelto", "ending_llegada", "ending_lost", "ending_nino", "ending_quedaron", "ending_solo", "ending_todos", "eye_fill", "fiesta", "fire_crackle", "florida_lejos", "generator_hum", "gringo_motor", "hull_groan", "jetski_motor", "laguna", "lancha_motor", "last_stand", "leak_run", "line_run", "manglar", "monte", "murmullo", "music_boss", "music_danger", "music_danger_mozambique", "music_hunt", "music_lobby_domino", "music_night", "music_night_criolla", "music_night_trova", "music_patrol", "music_patrol_retreta", "music_title", "neon_buzz", "night", "no_north", "patrol_motor", "pesquero_motor", "plane_engine", "radio_concurso", "radio_faena", "radio_novela", "radio_pelota", "rain", "ranas", "reef_crackle", "river_run", "rompe_cerca", "rompiente", "sea", "sea_day", "sea_day_punto", "sea_laps", "sea_night", "sea_night_nengon", "sea_storm", "song_bolero", "song_guaguanco", "song_son", "squeeze", "surf", "tower_moan", "tromba", "tune_coast_cay", "tune_final", "tune_lighthouse", "tune_mangrove", "tune_pregon", "tune_reef", "tune_rocky", "tune_sandbar", "tune_sandbar_tres", "tune_siesta", "tune_storm", "tune_sucu", "tune_wreck", "wind"]
## The owner's approved CC0 recordings (owner Q2 B); every other id comes from tools/audio/sfx.py.
const RECORDING_IDS: PackedStringArray = ["sea", "thunder", "wind"]

var bank: SoundBank


func before_each() -> void:
	bank = load(SoundBank.STANDARD_PATH) as SoundBank


func test_the_bank_loads_with_no_problems() -> void:
	assert_not_null(bank)
	assert_eq(bank.problems(), PackedStringArray())


func test_the_bank_has_the_fifteen_ids() -> void:
	var ids: PackedStringArray = []
	for id: StringName in bank.ids():
		ids.append(String(id))
	ids.sort()
	assert_eq(ids, SPEC_IDS)


func test_every_id_resolves_to_a_tracked_file_that_loads() -> void:
	for entry: SoundData in bank.entries:
		var path: String = entry.stream.resource_path if entry.stream != null else ""
		var talks: bool = entry.bus == SoundData.Bus.TALK
		var folder: String = SoundBank.TALK_FOLDER if talks else (SoundBank.LOOPS_FOLDER if entry.loop else SoundBank.SFX_FOLDER)
		assert_true(path.begins_with(folder), "%s lives in %s: %s" % [entry.id, folder, path])
		var kind: String = "ogg" if entry.stream is AudioStreamOggVorbis else "wav"
		assert_eq(path.get_file(), "%s%s.%s" % [entry.id, "_a" if talks else "", kind], "%s's file is named by its id" % entry.id)
		assert_eq(kind == "ogg", MUSIC_LOOPS.has(entry.id) or MUSIC_ONCE.has(entry.id), "%s: the scores, and only they, are Ogg Vorbis" % entry.id)
		assert_true(FileAccess.file_exists(path), "%s's file is tracked: %s" % [entry.id, path])
		assert_false(path.contains("audio/ambience/"), "the git-ignored downloads folder is never named")


func test_the_loops_loop_and_the_one_shots_do_not() -> void:
	for entry: SoundData in bank.entries:
		assert_true(entry.stream is AudioStreamWAV or entry.stream is AudioStreamOggVorbis, "%s is a sound file" % entry.id)
		assert_eq(entry.loop, LOOP_IDS.has(String(entry.id)), "%s's loop flag" % entry.id)
		assert_eq(SoundBank.loops(entry.stream), entry.loop, "%s %s after import" % [entry.id, "loops" if entry.loop else "plays once"])


## The patrol motor warns, and the drone's buzz (el-dron D9) asks for an answer: both are loops on the
## effects bus, so turning the ambience down never hides them.
const WARNING_LOOPS: Array[StringName] = [&"patrol_motor", &"drone_buzz", &"plane_engine", &"jetski_motor", &"pesquero_motor", &"leak_run", &"almendron_motor", &"lancha_motor", &"tromba", &"rompe_cerca", &"line_run", &"gringo_motor", &"last_stand", &"eye_fill", &"crabs_march", &"squeeze"]


## cada-cosa-a-su-volumen: the scores, the songs and the radios, which have a volume of their own.
const MUSIC_LOOPS: Array[StringName] = [
	&"music_danger", &"music_patrol", &"music_night", &"music_boss", &"music_title", &"song_son", &"song_guaguanco",
	&"song_bolero", &"ending_todos", &"ending_llegada", &"ending_solo", &"ending_devuelto", &"ending_nino", &"ending_quedaron",
	&"ending_lost", &"radio_faena", &"radio_concurso", &"fiesta", &"music_night_criolla", &"sea_day", &"sea_night", &"sea_storm",
	&"tune_sandbar", &"tune_coast_cay", &"tune_reef", &"tune_mangrove", &"tune_rocky", &"tune_lighthouse", &"tune_storm",
	&"tune_wreck", &"tune_final", &"tune_pregon", &"tune_sucu", &"tune_siesta", &"radio_novela", &"radio_pelota",
	# 2026-12-23, change otra-conga.
	&"music_danger_mozambique", &"music_hunt", &"music_patrol_retreta", &"tune_sandbar_tres",
	# 2026-12-27, change con-otra-melodia.
	&"sea_day_punto", &"sea_night_nengon", &"music_night_trova", &"music_lobby_domino",
]
## la-banda: the scores that play once, over the summary's card, on the effects bus.
const MUSIC_ONCE: Array[StringName] = [&"landing_tune", &"lost_tune"]
## los-menus-contestan: what "Sonido" plays as a volume is turned goes by that volume.
const SAMPLES: Dictionary[StringName, SoundData.Bus] = {
	&"sample_ambience": SoundData.Bus.AMBIENCE,
	&"sample_music": SoundData.Bus.MUSIC,
}


func test_loops_are_music_or_ambience_and_effects_are_effects_but_the_motor_warns() -> void:
	for entry: SoundData in bank.entries:
		var expected: SoundData.Bus = SoundData.Bus.AMBIENCE if entry.loop and not WARNING_LOOPS.has(entry.id) else SoundData.Bus.SFX
		if MUSIC_LOOPS.has(entry.id):
			expected = SoundData.Bus.MUSIC
		if entry.stream.resource_path.begins_with(SoundBank.TALK_FOLDER):
			expected = SoundData.Bus.TALK
		expected = SAMPLES.get(entry.id, expected)
		assert_eq(entry.bus, expected, "%s's bus" % entry.id)


func test_every_entry_has_sane_numbers() -> void:
	for entry: SoundData in bank.entries:
		assert_between(entry.volume_db, -40.0, 0.0, "%s level" % entry.id)
		assert_between(entry.pitch_spread, 0.0, 0.2, "%s pitch spread" % entry.id)
		assert_true(entry.min_interval_s >= 0.0, "%s repeat guard" % entry.id)
		assert_true(entry.fade_s > 0.0, "%s fade" % entry.id)
		assert_eq(entry.generated, not RECORDING_IDS.has(String(entry.id)), "%s's generated flag" % entry.id)


func test_the_low_thirst_step_is_the_sed_bars_pulse_step() -> void:
	# 2026-12-27, change un-no-tambien-se-oye: the steps are AlarmSounds' now, which says thirst in its turn.
	var alarms := AlarmSoundTuning.standard()
	assert_eq(alarms.thirst_low_at, MeterBar.CRITICAL_LOW)
	assert_gt(alarms.thirst_rearm_above, alarms.thirst_low_at)


func test_the_cue_numbers() -> void:
	assert_lt(bank.motor_low_db, bank.motor_high_db, "the motor swells up")
	assert_lt(bank.motor_far_db, bank.motor_high_db)
	assert_lt(bank.motor_near_tiles, bank.motor_far_tiles)
	assert_lt(bank.thunder_gap_min_s, bank.thunder_gap_max_s)
	assert_lt(bank.thunder_far_db, 0.0, "a warned squall's thunder is quieter")
	assert_true(bank.squall_weathers.has(&"squall"))
	assert_true(GameState.content.get_entry(&"weather", &"squall") != null, "the squall weather exists")
	assert_lt(bank.sea_island, bank.sea_crossing, "the sea is louder at sea")
	assert_lt(bank.wind_crossing, bank.wind_squall, "the wind is louder in a squall")


func test_entry_finds_by_id_and_misses_are_null() -> void:
	assert_eq(bank.entry(&"pickup").id, &"pickup")
	assert_null(bank.entry(&"no_such_sound"))
	assert_null(bank.entry(&""))


func test_problems_name_an_entry_without_a_file_and_a_repeated_id() -> void:
	var broken := SoundBank.new()
	var missing := SoundData.new()
	missing.id = &"missing_file"
	var first := SoundData.new()
	first.id = &"twice"
	first.stream = bank.entry(&"pickup").stream
	var second := SoundData.new()
	second.id = &"twice"
	second.stream = bank.entry(&"pickup").stream
	var looped := SoundData.new()
	looped.id = &"not_a_loop"
	looped.loop = true
	looped.stream = bank.entry(&"pickup").stream
	broken.entries = [missing, first, second, looped]
	var problems: String = "\n".join(broken.problems())
	assert_string_contains(problems, "missing_file")
	assert_string_contains(problems, "twice")
	assert_string_contains(problems, "not_a_loop")
