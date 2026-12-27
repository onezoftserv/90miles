"""Tests for recordings.py, which trims the approved CC0 recordings into game sounds (openspec change
sound-pass, owner Q2 B). The shaping is checked on plain lists; the ffmpeg pass is checked on
synthetic WAVs in the downloads' own formats, and is skipped where ffmpeg is not installed.

Run: python -I -m unittest discover -s tools/audio -p "test_*.py"
"""
import math
import pathlib
import random
import shutil
import struct
import sys
import tempfile
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import recordings  # noqa: E402
import sfx  # noqa: E402

RATE = sfx.RATE
HAS_FFMPEG = shutil.which("ffmpeg") is not None and shutil.which("ffprobe") is not None


def noise(n, seed=1, amp=0.3):
    rng = random.Random(seed)
    return [rng.uniform(-amp, amp) for _ in range(n)]


def write_wav(path, frames, rate, bits, floating):
    """A stereo WAV of `frames` [(left, right)], 32-bit float or 16/24-bit PCM."""
    width = bits // 8
    data = bytearray()
    for left, right in frames:
        for value in (left, right):
            if floating:
                data += struct.pack("<f", value)
            else:
                top = (1 << (bits - 1)) - 1
                data += int(round(max(-1.0, min(1.0, value)) * top)).to_bytes(width, "little", signed=True)
    fmt = struct.pack("<HHIIHH", 3 if floating else 1, 2, rate, rate * 2 * width, 2 * width, bits)
    body = b"WAVE" + b"fmt " + struct.pack("<I", len(fmt)) + fmt + b"data" + struct.pack("<I", len(data)) + bytes(data)
    pathlib.Path(path).write_bytes(b"RIFF" + struct.pack("<I", len(body)) + body)


class ShapingTest(unittest.TestCase):
    def test_level_meets_the_target_rms(self):
        samples, gain, capped = recordings.level([0.1, -0.1] * 100, 0.2)
        self.assertAlmostEqual(recordings.rms(samples), 0.2, places=6)
        self.assertAlmostEqual(gain, 2.0, places=6)
        self.assertFalse(capped)

    def test_level_holds_a_peak_under_the_cap(self):
        crack = [0.0] * 999 + [0.5]
        samples, _gain, capped = recordings.level(crack, 0.5)
        self.assertTrue(capped)
        self.assertAlmostEqual(max(abs(s) for s in samples), recordings.PEAK_CAP, places=6)

    def test_level_leaves_silence_alone(self):
        self.assertEqual(recordings.level([0.0] * 10, 0.2)[0], [0.0] * 10)

    def test_fade_starts_at_zero_and_ends_at_silence(self):
        out = recordings.fade([0.5] * RATE, 0.01, 0.5)
        self.assertEqual(out[0], 0.0)
        self.assertLess(abs(out[-1]), 1e-9)
        self.assertAlmostEqual(out[RATE // 4], 0.5)

    def test_window_levels_and_flattest(self):
        levels = [1.0, 0.2, 0.9, 0.5, 0.5, 0.5, 0.5, 0.1]
        self.assertEqual(recordings.flattest(levels, 4), 3)
        self.assertEqual(recordings.flattest([0.01, 0.01, 0.01, 0.5, 0.4, 0.5], 3, floor=0.2), 3)
        self.assertEqual(recordings.window_levels([0.5] * 100, 10 / RATE, RATE), [0.5] * 10)

    def test_a_loop_is_folded_to_a_clean_seam(self):
        rec = {"id": "sea", "loop": True, "length_s": 2.0, "crossfade_s": 0.5, "rms": 0.18}
        out = recordings.shape(rec, noise(int(2.5 * RATE)))
        self.assertEqual(len(out), 2 * RATE)
        self.assertTrue(sfx.seam_ok(out, RATE))
        self.assertAlmostEqual(recordings.rms(out), 0.18, places=3)

    def test_a_one_shot_ends_in_silence(self):
        rec = {"id": "thunder", "loop": False, "length_s": 1.0, "fade_out_s": 0.3, "rms": 0.1}
        out = recordings.shape(rec, noise(2 * RATE))
        self.assertEqual(len(out), RATE)
        self.assertLess(max(abs(s) for s in out[-32:]), 0.02)
        self.assertLess(abs(out[0]), 1e-9)

    def test_a_trim_past_the_end_fails(self):
        with self.assertRaises(ValueError):
            recordings.shape({"id": "sea", "loop": True, "length_s": 2.0, "crossfade_s": 0.5, "rms": 0.1}, noise(RATE))

    def test_the_params_name_three_cc0_recordings(self):
        recs = recordings.load_params()["recordings"]
        self.assertEqual(sorted(r["id"] for r in recs), ["sea", "thunder", "wind"])
        for rec in recs:
            self.assertEqual(rec["folder"], "loops" if rec["loop"] else "sfx", rec["id"])
            self.assertIn("CC0", rec["licence"], rec["id"])
            self.assertTrue(rec["page"].startswith("https://freesound.org/"), rec["id"])
            self.assertTrue(rec["source"].startswith(f"{rec['freesound_id']}__"), rec["id"])
            if rec.get("seamless", False):
                self.assertTrue(rec["loop"], rec["id"])
                self.assertAlmostEqual(rec["length_s"], rec["expect_s"], delta=0.05, msg=rec["id"])
            else:
                self.assertGreater(rec["expect_s"], rec["start_s"] + rec["length_s"] + rec.get("crossfade_s", 0.0), rec["id"])


SPEC_IDS = {
    "sea", "wind", "night", "patrol_motor",
    "pickup", "hurt_hit", "hurt_big", "hurt_drain", "use_done",
    "thirst_low", "raft_hit", "loudhailer", "thunder", "arrival", "compass_rattle",
    # 2026-12-10, change patrol-sounds: the step, the stroke and the squad's oars.
    "footstep", "swim_stroke", "oar_stroke",
    # 2026-12-10, change work-wobble: a tick of work on wood, in sand and on leaf.
    "work_wood", "work_sand", "work_leaf",
    # 2026-12-10, changes radio-de-faena and el-monte-suena: the three place beds.
    "surf", "monte", "laguna",
    # 2026-12-12, change la-bulla: creature hits, tells and cries, the swing, the puff, the boss, the
    # sightings, the turtle's care, the raft stove and locker, the Recuerdos page and chime.
    "hit_flesh", "hit_shell", "hit_fish", "creature_death", "swing", "crab_click", "shark_lunge", "moray_rise", "moray_bite", "jelly_sting", "picua_dart", "gull_squawk", "hutia_squeak", "boss_sting", "boss_rage", "big_splash", "dolphin_chatter", "boat_horn", "net_cut", "munch", "fire_light", "locker_open", "page_turn", "keepsake_pick",
    # 2026-12-12, change el-ambiente: day birds, rain, the rooster, the refusal, the UI tick and the build's knocks.
    "birds_day", "rain", "rooster", "refuse", "ui_tick", "build_done",
    # 2026-12-12, change el-megafono: the coast guard cutter's siren when it spots the vessel.
    "cutter_siren",
    # 2026-12-14, change el-griterio: the swell's call and crash, a person's call, the boatman's motor,
    # the dog's bark, the gull colony's scream, the rite's bell, the smouldering scrub and a trade.
    "swell_call", "swell_crash", "motor_catch", "dog_bark", "gull_scream", "rite_bell", "smoke_crackle", "trade_done",
    # 2026-12-15, change la-botija: the botija's note, blown at a fire.
    "botija_note",
    "guamo",
    # 2026-12-15, change el-dron: the drone's rotors overhead.
    "drone_buzz",
    # 2026-12-22, change la-avioneta: the patrol plane's engines overhead.
    "plane_engine",
    # 2026-12-15, change el-repunte: the tide coming in and going out, and the sea rising over the land.
    "tide_flood", "tide_ebb", "tide_surge",
    # 2026-12-15, change la-onda-corta: El Loco's radio tuning in a broadcast.
    "radio_sintonia",
    # 2026-12-16, change el-generador-suena: the resort generator's hum and its cough.
    "generator_hum", "generator_cough",
    # 2026-12-16, change lo-que-no-suena: creatures, boats and the stern line that were silent.
    "whale_blow", "remora_suck", "snake_hiss", "dog_growl", "mosquito_whine", "gofast_motor",
    "line_bite", "line_snap", "jetski_motor",
    # los-pasos: a step for each ground.
    "step_rock", "step_brush", "step_mud", "step_wet", "step_wood", "step_steel",
    # 2026-12-22, change el-casco-por-dentro: the wreck's rotten plates.
    "deck_creak", "deck_break",
    # 2026-12-22, change el-palo-arde: the tarp sail worked, and torn off its yard.
    "sail_cloth", "sail_rip",
    # 2026-12-22, change el-animo-se-oye: a flock taking off, a sand crab, and Ánimo up and down.
    "wings_up", "crab_scurry", "morale_up", "morale_down",
    # cada-cayo-suena: the sounds of single islands and places.
    "manglar", "ranas", "rompiente", "murmullo", "campana_boya", "ficha_domino",
    "pesquero_motor",
    # 2026-12-22, change la-balsa-suena: what a crossing's vessel and its riders do: a paddle, an oar, a leak opened, running and plugged, the hits by what struck, the raft coming apart, floating again and mended, two motors, a dolphin and a turtle, a rider falling in, climbing back and tied, the launch and the cutter's ram.
    "paddle_dip", "oar_pull", "leak_spurt", "leak_run", "plug_pop", "work_rag", "hit_palos", "hit_rock",
    "hit_big", "hit_metal", "raft_break", "raft_refloat", "lash_plank", "ram_crunch", "launch_raft",
    "almendron_start", "almendron_motor", "lancha_motor", "fall_in", "climb_aboard", "rope_tie",
    "rope_slack", "dolphin_talk", "turtle_sigh",
    # 2026-12-22, change lo-que-trae-la-mar: what the sea brings to a crossing: a waterspout, water breaking on a rock ahead, a fin, a shark shooed, a mat of sargassum, the current, a lost ship's horn in fog, the night sea on the planks, the stern line, what falls in and sinks, another raft and a castaway, a bottle, the stove put out, Florida far off and its false lights, and the American cutter.
    "tromba", "rompe_cerca", "fin_rise", "shark_off", "sargassum_grab", "fog_horn", "sea_laps",
    "current_pull", "line_throw", "line_run", "line_creak", "line_away", "drop_plop", "sink_glug",
    "balsa_saluda", "silbido", "cork_pop", "stove_hiss", "neon_buzz", "florida_lejos", "gringo_siren",
    "gringo_motor",
    # 2026-12-22, change la-candela-y-el-ciclon: fires that crackle, catch, take wood, ask for it and are stamped out, food on the sticks and in the pot, a well's bucket, the hurricane coming, howling and letting go, gusts, the ground before a bolt and the grass after it, palms and coconuts, nightfall, the casuarinas, the cave and the great lamp.
    "cyclone_howl", "cyclone_warn", "cyclone_gone", "gust", "ground_crackle", "scorch", "palm_shake",
    "coco_thud", "night_falls", "casuarinas", "cave_drip", "great_lamp", "fire_crackle", "fire_catch",
    "fire_feed", "fire_stamp", "fire_low", "roast_ready", "sizzle_on", "pot_stir", "pot_bubble",
    "well_down", "well_up",
    # 2026-12-22, change las-manos-suenan: what hands do: a hammer, a saw, a machete in the mangrove, water poured and scooped, a gulp, a bandage, a net, a spear and what they bring up or do not, a find under the sand, a chest, a lock's dials, a thing set down, handed over, broken or with no room, a flare, a heavy load, maracas, a wall coming down, a hat gone with the wind; and a body diving, coming up and lying down.
    "work_hammer", "work_saw", "machete_cut", "water_pour", "sea_scoop", "drink_gulp", "bandage",
    "care_done", "dive_under", "come_up", "lie_down", "maracas", "wall_fall", "tool_break", "hat_off",
    "find_box", "net_cast", "spear_jab", "fish_landed", "empty_try", "caught_small", "net_over",
    "chest_open", "dial_tick", "lock_wrong", "lock_give", "put_down", "hand_over", "bag_full",
    "flare_throw", "heavy_lift", "heavy_drag", "heavy_drop",
    # 2026-12-22, change los-avisos: what the menus, the alarms and the prizes sound like: buttons, the map, a window of choices, the lobby and the start of the trip; hunger, health, tiredness, the sun, no breath, a wound and its cure, a theft, a friend or oneself down, dead and up again, the crabs' raid and its end, night near, a dead friend's gust; a skill, a recipe, a feat, a boss, a new animal, a promise, a favour, a companion, a way off, a page, what the guards keep, and the prizes of the summary.
    "ui_move", "ui_slide", "ui_toggle", "ui_press", "ui_back", "map_open", "map_close", "choice_open",
    "begin_trip", "seat_in", "seat_out", "ping_mark", "way_found", "take_away", "mate_down",
    "self_down", "last_stand", "died", "back_up", "hunger_low", "health_low", "tired_low", "sun_dizzy",
    "out_of_breath", "robbed", "raid_near", "raid_over", "night_near", "anima_gust", "bleed_start",
    "belly_turn", "all_better", "fresh_page", "skill_up", "recipe_new", "feat_done", "boss_won",
    "album_new", "promise_made", "promise_kept", "favour_done", "party_join", "party_gone", "prize",
    "prize_big",
    # 2026-12-22, change la-guardia-y-los-bichos: the guards and the animals that had no voice or somebody else's: a soldier's whistle, his grip and getting free, the eye that fills, the patrol's two calls, being hidden, a chase that is over; the crocodile, the feral dogs' howl, a dog before it darts and one that takes to you, the nest and the colony stirring and at rest, crabs marching and giving up, the laughing gull, the pelican, wings over a line, the bush bird, the booby, the manchineel, a grip that squeezes, and the informer's saucepan.
    "guard_whistle", "guard_grab", "guard_free", "eye_fill", "patrol_alert", "patrol_calm", "croc_rise",
    "croc_snap", "pack_howl", "dog_huff", "dog_wag", "nest_stir", "crab_quit", "crabs_march",
    "colony_stir", "colony", "gull_laugh", "pelican_plunge", "gulp_wings", "bird_chirp", "booby_honk",
    "manchineel", "squeeze", "informer_call", "lost_them", "hidden",
    # 2026-12-22, change los-pasos-ajenos: whoever else walks or sleeps near: a soldier's boot, the small feet of the friend who came back as a crab, and a snore.
    "boot_step", "crab_feet", "snore",
    # 2026-12-22, change los-rincones: the corners: the air of a reef, a hull, a river, a lighthouse, an old garden and the cay where no compass settles; a loose door, a rocking chair and the pebbles of a quarry; a cup ready, a trap full, a box that lands, the view from the tower, the next act, a crew that swims, something put on; and a thing taken down or taken by the storm.
    "reef_crackle", "hull_groan", "no_north", "river_run", "tower_moan", "bees", "loose_door",
    "rocking_chair", "quarry_pebbles", "box_lands", "cup_ready", "look_out", "act_change", "swim_party",
    "trap_full", "wear_on", "take_apart", "washed_off",
    # 2026-12-23, change entre-socios: what friends do together: a rope hauled in and made fast, the blow the ropes take, a throw caught or landed on a head, the hand game, a stowaway and whoever turns up, and the raft in tow.
    "rope_haul", "rope_tight", "ropes_held", "toss_caught", "toss_missed", "hand_dare", "hand_count",
    "hand_shown", "hand_lost", "hand_draw", "stowaway", "tun_tun", "tow_creak",
    # 2026-12-23, change los-menus-contestan: what the menus and the papers never said: a note put down, the storyteller's card, a line written in the libreta, a run put away for later, nobody at the other end, the host's line that drops, and one small wave and four plucks to hear a volume by.
    "note_shut", "card_in", "pencil_line", "run_kept", "no_answer", "line_dropped", "sample_ambience",
    "sample_music",
    # 2026-12-23, change a-su-tiempo: what the new animations show: a fist, a spear and a throw through the air; claws, jaws and a rat's teeth that shut; an animal that comes down, a bird that lands or dives, feet that brake, a crab that digs in; a float, a file and a mallet at the bench; a wreck that goes under and weed that lets go.
    "swing_fist", "swing_thrust", "throw_out", "crab_pinch", "jaws_snap", "rat_nip", "body_fall",
    "wings_down", "skid", "bird_splash", "float_plop", "float_dip", "bench_tap", "bench_rasp",
    "wreck_under", "weed_off", "sand_dig",
    # 2026-12-23, change al-lado: what happens to a friend beside you: a blow they take, getting up, a body dragged, a signal lost and found, what the dead point at, and your own tug at what grips you.
    "mate_hurt", "get_up", "body_drag", "signal_gone", "signal_back", "anima_point", "anima_nudge",
    "grip_tug",
    # 2026-12-23, change lo-callado: what the place never said: the arrow post turned on its nail, a fly that comes to look at food gone off, a rack whose catch is dry, and the boatman's motor going away.
    "arrow_turn", "fly_visit", "rack_ready", "motor_away",
    # 2026-12-23, change recien-llegao: what the guard's comings and goings mean: nobody watches the sea, somebody does again, and a friend rowed away.
    "sea_open", "sea_shut", "rowed_off",
    # 2026-12-23, change a-la-pelota: a game of ball on the beach (a hit, a foul, one that leaves the cay, an out, three strikes and a ball that comes down on the sand) and the patrol launch that runs out of gas at the shore with a friend aboard.
    "bat_crack", "bat_foul", "bat_homer", "ball_out", "ball_down", "strike_call", "out_of_gas",
    # 2026-12-23, change con-el-oido-puesto: the groan of a vessel nearly done for.
    "hull_weary",
    # 2026-12-23, change la-mar-con-lo-suyo: floating sticks ahead, told before they hit.
    "palos_cerca",
}


class TrackedRecordingsTest(unittest.TestCase):
    """The tracked files recordings.py wrote. The raw downloads are git-ignored, so this checks the
    results, not a rebuild."""

    @classmethod
    def setUpClass(cls):
        cls.recs = recordings.load_params()["recordings"]

    def test_the_recipe_and_the_recordings_cover_the_fifteen_ids_once(self):
        generated = [sound["id"] for sound in sfx.load_recipe()["sounds"]]
        recorded = [rec["id"] for rec in self.recs]
        self.assertEqual(sorted(generated + recorded), sorted(SPEC_IDS))

    def test_each_recording_is_a_22050_hz_mono_file_of_its_length(self):
        for rec in self.recs:
            path = sfx.DEFAULT_OUT / rec["folder"] / f"{rec['id']}.wav"
            self.assertTrue(path.exists(), f"{path} is missing: run python -I tools/audio/recordings.py")
            rate, ints = sfx.read_wav(path.read_bytes())
            self.assertEqual(rate, RATE, rec["id"])
            self.assertEqual(len(ints), round(rec["length_s"] * RATE), rec["id"])
            samples = [v / 32767 for v in ints]
            self.assertGreater(recordings.rms(samples), 0.05, f"{rec['id']} is too quiet")
            self.assertLessEqual(max(abs(s) for s in samples), recordings.PEAK_CAP + 1e-3, f"{rec['id']} clips")
            if rec["loop"]:
                self.assertTrue(sfx.seam_ok(samples, RATE), f"{rec['id']} clicks at its seam")
            else:
                self.assertLess(max(abs(s) for s in samples[-32:]), 0.02, f"{rec['id']} ends with a click")
                self.assertLess(abs(samples[0]), 0.02, f"{rec['id']} starts with a click")

    def test_the_generator_leaves_the_recordings_alone(self):
        with tempfile.TemporaryDirectory() as tmp:
            written = sfx.build(sfx.load_recipe(), pathlib.Path(tmp))
            names = {p.relative_to(tmp).as_posix() for p in written}
        for rec in self.recs:
            self.assertNotIn(f"{rec['folder']}/{rec['id']}.wav", names)


@unittest.skipUnless(HAS_FFMPEG, "ffmpeg is not installed")
class FfmpegPassTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = pathlib.Path(self.tmp.name)
        (self.root / "raw").mkdir()

    def tearDown(self):
        self.tmp.cleanup()

    def rec(self, **fields):
        base = {"id": "sea", "folder": "loops", "loop": True, "source": "1__a__sea.wav", "freesound_id": 1,
                "expect_s": 4.0, "start_s": 0.5, "length_s": 2.0, "crossfade_s": 0.5, "rms": 0.18}
        base.update(fields)
        return base

    def test_a_float_stereo_download_becomes_a_mono_loop(self):
        left, right = noise(4 * 44100, 1), noise(4 * 44100, 2)
        write_wav(self.root / "raw" / "1__a__sea.wav", list(zip(left, right)), 44100, 32, True)
        path, notes = recordings.prepare(self.rec(), self.root / "raw", self.root / "out")
        self.assertEqual(path, self.root / "out" / "loops" / "sea.wav")
        rate, ints = sfx.read_wav(path.read_bytes())
        self.assertEqual(rate, RATE)
        self.assertEqual(len(ints), 2 * RATE)
        samples = [v / 32767 for v in ints]
        self.assertTrue(sfx.seam_ok(samples, RATE), notes)
        self.assertAlmostEqual(recordings.rms(samples), 0.18, places=2)
        self.assertIn("seam ok", notes)

    def test_a_seamless_download_is_taken_whole_turn_from_inside(self):
        rate, seconds = 44100, 2.0
        wave_at = [0.2 * math.sin(2 * math.pi * 5 * i / rate) + 0.1 * math.sin(2 * math.pi * 441 * i / rate)
                   for i in range(int(seconds * rate))]
        write_wav(self.root / "raw" / "1__a__sea.wav", list(zip(wave_at, wave_at)), rate, 32, True)
        rec = self.rec(expect_s=2.0, start_s=0.7, length_s=2.0, crossfade_s=0.0, seamless=True)
        path, notes = recordings.prepare(rec, self.root / "raw", self.root / "out")
        rate_out, ints = sfx.read_wav(path.read_bytes())
        self.assertEqual((rate_out, len(ints)), (RATE, 2 * RATE))
        samples = [v / 32767 for v in ints]
        self.assertTrue(sfx.seam_ok(samples, RATE), notes)
        self.assertAlmostEqual(recordings.rms(samples), 0.18, places=2)

    def test_a_24_bit_48k_download_is_found_by_its_number(self):
        left = noise(4 * 48000, 3)
        write_wav(self.root / "raw" / "1__renamed.wav", list(zip(left, left)), 48000, 24, False)
        rec = self.rec(id="thunder", folder="sfx", loop=False, fade_out_s=0.5, rms=0.1)
        rec.pop("crossfade_s")
        path, _notes = recordings.prepare(rec, self.root / "raw", self.root / "out")
        rate, ints = sfx.read_wav(path.read_bytes())
        self.assertEqual((rate, len(ints)), (RATE, 2 * RATE))
        self.assertLess(max(abs(v) for v in ints[-32:]), 0.02 * 32767)

    def test_a_download_of_the_wrong_length_is_refused(self):
        left = noise(2 * 44100, 4)
        write_wav(self.root / "raw" / "1__a__sea.wav", list(zip(left, left)), 44100, 16, False)
        with self.assertRaises(ValueError):
            recordings.prepare(self.rec(), self.root / "raw", self.root / "out")

    def test_a_missing_download_names_itself(self):
        with self.assertRaises(FileNotFoundError):
            recordings.prepare(self.rec(), self.root / "raw", self.root / "out")
        self.assertFalse((self.root / "out").exists())

    def test_analyse_reports_the_flattest_take(self):
        quiet, loud = [0.01] * (2 * 44100), noise(2 * 44100, 5, 0.5)
        frames = list(zip(loud + quiet, loud + quiet))
        write_wav(self.root / "raw" / "1__a__sea.wav", frames, 44100, 16, False)
        lines = recordings.analyse(self.rec(length_s=1.0, crossfade_s=0.0), self.root / "raw")
        self.assertIn("  flattest 1.0 s starts at 0.0 s", lines)


if __name__ == "__main__":
    unittest.main()
