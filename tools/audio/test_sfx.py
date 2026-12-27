"""Tests for sfx.py, the retro sound generator (openspec change sound-pass D1). They stand in for
ears: every sound in sounds.json is checked for level, clipping, length and, for loops, a seam
no worse than any ordinary step; and the tracked WAVs are checked against a fresh render.

Run: python -I -m unittest discover -s tools/audio -p "test_*.py"
"""
import io
import math
import pathlib
import sys
import tempfile
import unittest
import wave

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import sfx  # noqa: E402

RATE = sfx.RATE
# The twelve generated ids. sea, wind and thunder are CC0 recordings (owner Q2 B), made by
# recordings.py; test_recordings checks that the two lists cover the fifteen spec ids once each.
GENERATED_IDS = {
    "night", "patrol_motor",
    "pickup", "hurt_hit", "hurt_big", "hurt_drain", "use_done",
    "thirst_low", "raft_hit", "loudhailer", "arrival", "compass_rattle",
    # 2026-12-10, change patrol-sounds: the step, the stroke and the squad's oars.
    "footstep", "swim_stroke", "oar_stroke",
    # 2026-12-10, change work-wobble: a tick of work on wood, in sand and on leaf.
    "work_wood", "work_sand", "work_leaf",
    # 2026-12-10, changes radio-de-faena and el-monte-suena: the near shore, the inland
    # and the lagoon beds.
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
    # 2026-12-22, change el-bote-del-68: the Miami fisherman's diesel.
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
LOOPS = {"night", "patrol_motor"}
# 2026-12-10, changes radio-de-faena and el-monte-suena.
LOOPS |= {"surf", "monte", "laguna"}
# 2026-12-12, change el-ambiente.
LOOPS |= {"birds_day", "rain"}
# 2026-12-15, change el-dron.
LOOPS |= {"drone_buzz", "plane_engine"}
# 2026-12-16, change el-generador-suena.
LOOPS |= {"generator_hum"}
# 2026-12-16, change lo-que-no-suena.
LOOPS |= {"jetski_motor"}
# cada-cayo-suena: the beds of single grounds, the queue and the wedding.
LOOPS |= {"manglar", "ranas", "rompiente", "murmullo"}
# 2026-12-22, change el-bote-del-68.
LOOPS |= {"pesquero_motor"}
# 2026-12-22, change la-balsa-suena.
LOOPS |= {"leak_run", "almendron_motor", "lancha_motor"}
# 2026-12-22, change lo-que-trae-la-mar.
LOOPS |= {"tromba", "rompe_cerca", "sea_laps", "line_run", "neon_buzz", "florida_lejos", "gringo_motor"}
# 2026-12-22, change la-candela-y-el-ciclon.
LOOPS |= {"cyclone_howl", "casuarinas", "cave_drip", "fire_crackle"}
# 2026-12-22, change los-avisos.
LOOPS |= {"last_stand"}
# 2026-12-22, change la-guardia-y-los-bichos.
LOOPS |= {"eye_fill", "crabs_march", "colony", "squeeze"}
# 2026-12-22, change los-rincones.
LOOPS |= {"reef_crackle", "hull_groan", "no_north", "river_run", "tower_moan", "bees"}


def rms(samples):
    return math.sqrt(sum(s * s for s in samples) / max(len(samples), 1))


def zero_crossings(samples):
    return sum(1 for a, b in zip(samples, samples[1:]) if (a < 0.0) != (b < 0.0))


def part(**fields):
    base = {"length": 0.5}
    base.update(fields)
    return base

# 2026-12-23, change a-su-tiempo: what is heard as it is seen to strike, shut or land, with nothing before it.
STRUCK = ("hit_flesh", "hit_shell", "hit_fish", "hit_rock", "hit_big", "hit_metal", "hurt_hit", "hurt_big", "raft_hit",
          "creature_death", "body_fall", "crab_pinch", "jaws_snap", "rat_nip", "croc_snap", "shark_lunge", "spear_jab",
          "bird_splash", "float_plop", "float_dip", "coco_thud", "ram_crunch", "put_down", "heavy_drop", "tool_break",
          "work_wood", "work_hammer", "work_sand", "work_leaf", "bench_tap", "bench_rasp", "gull_squawk", "line_bite",
          "wings_down", "sand_dig", "skid", "box_lands", "find_box", "machete_cut", "net_over", "moray_bite",
          "mate_hurt", "grip_tug", "anima_nudge",
          # 2026-12-23, change a-la-pelota.
          "bat_crack", "bat_foul", "bat_homer", "ball_out", "ball_down", "strike_call",
          # 2026-12-27, change cuando-toca-el-agua: a body and a thing as they reach the water, a tile as it is slapped down.
          "fall_in", "big_splash", "drop_plop", "ficha_domino")
# la-mar-con-lo-suyo: the warnings that must not be taken for one more wave. The rock (rompe_cerca) and the waterspout
# (tromba) are not among them: they are loops of water that grow for seconds, and their level sets them apart (D8, D10).
OVER_THE_SEA = ("swell_call", "leak_run", "palos_cerca")


class VoiceTest(unittest.TestCase):
    """The oscillators and their shapes."""

    def test_a_square_at_441_hz_crosses_zero_twice_a_cycle(self):
        samples = sfx.render_part(part(wave="square", freq=441.0, length=1.0), RATE)
        self.assertAlmostEqual(zero_crossings(samples), 882, delta=2)
        self.assertEqual({round(s, 6) for s in samples}, {1.0, -1.0})

    def test_a_square_duty_sets_the_share_of_high_samples(self):
        samples = sfx.render_part(part(wave="square", freq=441.0, duty=0.25, length=1.0), RATE)
        high = sum(1 for s in samples if s > 0.0) / len(samples)
        self.assertAlmostEqual(high, 0.25, delta=0.02, msg="within one sample of the 50-sample cycle")

    def test_triangle_and_sine_stay_in_range_and_have_the_frequency(self):
        for shape in ("triangle", "sine", "saw"):
            samples = sfx.render_part(part(wave=shape, freq=441.0, length=1.0), RATE)
            self.assertLessEqual(max(abs(s) for s in samples), 1.0 + 1e-9, shape)
            self.assertAlmostEqual(zero_crossings(samples), 882, delta=4, msg=shape)

    def test_noise_is_seeded_and_changes_at_its_rate(self):
        one = sfx.render_part(part(wave="noise", freq=2205.0, seed=7), RATE)
        two = sfx.render_part(part(wave="noise", freq=2205.0, seed=7), RATE)
        other = sfx.render_part(part(wave="noise", freq=2205.0, seed=8), RATE)
        self.assertEqual(one, two)
        self.assertNotEqual(one, other)
        changes = sum(1 for a, b in zip(one, one[1:]) if a != b)
        self.assertAlmostEqual(changes, 2205 * 0.5, delta=40, msg="a new value about every 10 samples")

    def test_brown_noise_is_darker_than_white(self):
        white = sfx.render_part(part(wave="noise", freq=RATE, seed=3, length=1.0), RATE)
        brown = sfx.render_part(part(wave="brown", seed=3, length=1.0), RATE)
        self.assertLess(zero_crossings(brown), zero_crossings(white) / 4)


class ShapeTest(unittest.TestCase):
    """Envelope, sweeps, steps, filters and the crush."""

    def test_the_envelope_rises_holds_and_releases_to_silence(self):
        env = {"attack": 0.1, "decay": 0.1, "sustain": 0.5, "release": 0.1}
        samples = sfx.render_part(part(wave="sine", freq=1000.0, length=1.0, env=env), RATE)
        attack = rms(samples[int(0.02 * RATE):int(0.04 * RATE)])
        hold = rms(samples[int(0.5 * RATE):int(0.6 * RATE)])
        peak = rms(samples[int(0.09 * RATE):int(0.11 * RATE)])
        self.assertLess(attack, peak)
        self.assertAlmostEqual(hold, 0.5 / math.sqrt(2.0), delta=0.02)
        self.assertLess(abs(samples[-1]), 0.01, "the release ends at silence")

    def test_a_sweep_down_lowers_the_pitch(self):
        samples = sfx.render_part(part(wave="sine", freq=800.0, to=200.0, length=1.0), RATE)
        first = zero_crossings(samples[: RATE // 4])
        last = zero_crossings(samples[-RATE // 4:])
        self.assertGreater(first, last * 2)

    def test_steps_change_the_pitch_at_their_times(self):
        samples = sfx.render_part(part(wave="square", freq=441.0, steps=[[0.5, 882.0]], length=1.0), RATE)
        self.assertAlmostEqual(zero_crossings(samples[: RATE // 2]), 441, delta=3)
        self.assertAlmostEqual(zero_crossings(samples[RATE // 2:]), 882, delta=3)

    def test_the_lowpass_takes_out_high_frequency_energy(self):
        raw = sfx.render_part(part(wave="noise", freq=RATE, seed=5, length=1.0), RATE)
        low = sfx.render_part(part(wave="noise", freq=RATE, seed=5, length=1.0, lowpass=500.0), RATE)
        self.assertLess(zero_crossings(low), zero_crossings(raw) / 2)

    def test_the_highpass_takes_out_the_low_end(self):
        raw = sfx.render_part(part(wave="sine", freq=60.0, length=1.0), RATE)
        high = sfx.render_part(part(wave="sine", freq=60.0, length=1.0, highpass=2000.0), RATE)
        self.assertLess(rms(high), rms(raw) / 10)

    def test_the_crush_leaves_few_levels(self):
        samples = sfx.render_part(part(wave="sine", freq=300.0, crush=3), RATE)
        self.assertLessEqual(len({round(s, 9) for s in samples}), 9)

    def test_a_repeat_plays_the_part_again_quieter(self):
        sound = {"id": "t", "folder": "sfx", "length_s": 0.4, "parts": [
            part(wave="square", freq=1000.0, length=0.05, repeat={"count": 3, "every_s": 0.1, "decay": 0.5}),
        ]}
        samples = sfx.render_sound(sound, RATE, normalise=False)
        bursts = [rms(samples[int(k * 0.1 * RATE):int((k * 0.1 + 0.05) * RATE)]) for k in range(3)]
        gaps = rms(samples[int(0.06 * RATE):int(0.09 * RATE)])
        self.assertAlmostEqual(bursts[1], bursts[0] * 0.5, delta=0.02)
        self.assertAlmostEqual(bursts[2], bursts[0] * 0.25, delta=0.02)
        self.assertEqual(gaps, 0.0)


class LoopTest(unittest.TestCase):
    def test_a_folded_loop_continues_across_its_seam(self):
        sound = {"id": "t", "folder": "loops", "length_s": 1.0, "loop": True, "crossfade_s": 0.25,
                 "parts": [part(wave="brown", seed=2, lowpass=800.0)]}
        samples = sfx.render_sound(sound, RATE)
        self.assertEqual(len(samples), RATE)
        self.assertTrue(sfx.seam_ok(samples, RATE), "the seam is no worse than an ordinary step")

    def test_a_cut_loop_fails_the_seam_check(self):
        samples = [math.sin(2.0 * math.pi * 3.3 * i / RATE) for i in range(RATE)]
        self.assertFalse(sfx.seam_ok(samples, RATE))


class WavTest(unittest.TestCase):
    def test_the_wav_is_mono_16_bit_at_the_rate_and_round_trips(self):
        samples = [0.0, 0.5, -0.5, 0.99, -0.99]
        data = sfx.wav_bytes(samples, RATE)
        with wave.open(io.BytesIO(data)) as reader:
            self.assertEqual((reader.getnchannels(), reader.getsampwidth(), reader.getframerate()), (1, 2, RATE))
            self.assertEqual(reader.getnframes(), len(samples))
        self.assertEqual(sfx.read_wav(data)[1], [round(s * 32767) for s in samples])


class RecipeTest(unittest.TestCase):
    """Every sound of the recipe, rendered once."""

    @classmethod
    def setUpClass(cls):
        cls.recipe = sfx.load_recipe()
        cls.sounds = {sound["id"]: sound for sound in cls.recipe["sounds"]}
        cls.takes = {sid: sfx.render_takes(sound, RATE) for sid, sound in cls.sounds.items()}
        cls.rendered = {sid: takes[0][1] for sid, takes in cls.takes.items()}

    def test_the_recipe_has_the_twelve_generated_ids_in_their_folders(self):
        self.assertEqual(set(self.sounds), GENERATED_IDS)
        for sid, sound in self.sounds.items():
            self.assertEqual(sound["folder"], "loops" if sid in LOOPS else "sfx", sid)
            self.assertEqual(bool(sound.get("loop", False)), sid in LOOPS, sid)

    def test_no_sound_is_silent_or_clips(self):
        for sid, samples in self.rendered.items():
            self.assertGreater(rms(samples), 0.05, f"{sid} is too quiet")
            self.assertLess(max(abs(s) for s in samples), 0.99, f"{sid} clips")

    def test_every_sound_has_its_length(self):
        for sid, samples in self.rendered.items():
            self.assertEqual(len(samples), round(self.sounds[sid]["length_s"] * RATE), sid)

    def test_one_shots_end_in_silence(self):
        for sid, samples in self.rendered.items():
            if sid not in LOOPS:
                self.assertLess(max(abs(s) for s in samples[-32:]), 0.02, f"{sid} ends with a click")

    def test_loops_hold_their_seam(self):
        for sid in LOOPS:
            self.assertTrue(sfx.seam_ok(self.rendered[sid], RATE), f"{sid} clicks at its seam")

    def test_two_renders_are_byte_identical(self):
        for sid in ("night", "loudhailer"):
            again = sfx.render_sound(self.sounds[sid], RATE)
            self.assertEqual(sfx.wav_bytes(again, RATE), sfx.wav_bytes(self.rendered[sid], RATE), sid)

    def test_the_tracked_files_are_the_recipes(self):
        """Byte for byte on the machine that wrote them; elsewhere a different maths library may move
        a sample by one step of the last bit, never more."""
        for sid, takes in self.takes.items():
            for name, samples in takes:
                path = sfx.DEFAULT_OUT / self.sounds[sid]["folder"] / name
                self.assertTrue(path.exists(), f"{path} is missing: run python -I tools/audio/sfx.py")
                rate, tracked = sfx.read_wav(path.read_bytes())
                self.assertEqual(rate, RATE, name)
                fresh = sfx.read_wav(sfx.wav_bytes(samples, RATE))[1]
                self.assertEqual(len(tracked), len(fresh), name)
                self.assertLessEqual(max(abs(a - b) for a, b in zip(tracked, fresh)), 1, name)

    def test_the_takes_of_a_sound_are_alike_but_not_the_same(self):
        """las-tomas: another step of the same foot, as loud, as long, and ending in silence."""
        for sid, takes in self.takes.items():
            self.assertEqual(len(takes), int(self.sounds[sid].get("takes", 1)), sid)
            if len(takes) > 1:
                self.assertNotIn(sid, LOOPS, "a loop has one take")
            for number, (name, samples) in enumerate(takes[1:], 2):
                self.assertEqual(name, f"{sid}_{number}.wav")
                self.assertEqual(len(samples), len(takes[0][1]), name)
                self.assertLess(max(abs(s) for s in samples), 0.99, f"{name} clips")
                self.assertLess(max(abs(s) for s in samples[-32:]), 0.02, f"{name} ends with a click")
                louder = 20.0 * math.log10(sfx._loudest(samples, RATE) / sfx._loudest(takes[0][1], RATE))
                self.assertLess(abs(louder), 1.5, f"{name} is as loud as the first")
                for other, theirs in takes[:number - 1]:
                    self.assertGreater(rms([a - b for a, b in zip(samples, theirs)]), 0.01, f"{name} is not {other} again")

    def test_one_that_speaks_says_what_is_written(self):
        """que-la-musica-respire: a take of the guards' loudhailer is its own words, not the first ones varied."""
        for sid, sound in self.sounds.items():
            if "said" not in sound:
                continue
            self.assertEqual(len(sound["said"]), int(sound["takes"]) - 1, sid)
            self.assertEqual(sfx.take(sound, 1)["parts"], sound["parts"], sid)
            for number, parts in enumerate(sound["said"], 2):
                self.assertEqual(sfx.take(sound, number)["parts"], parts, f"{sid} {number}")
                self.assertNotEqual([p.get("start") for p in parts], [p.get("start") for p in sound["parts"]], f"{sid} {number}")
        self.assertIn("said", self.sounds["loudhailer"])

    def test_a_blow_is_heard_as_it_is_seen(self):
        # a-su-tiempo: what is played as something is seen to strike, shut or land is there within 60 ms.
        window = sfx.RATE // 200
        for sid in STRUCK:
            sound = next(s for s in self.recipe["sounds"] if s["id"] == sid)
            samples = sfx.render_sound(sound)
            levels = [sum(x * x for x in samples[i:i + window]) for i in range(0, len(samples) - window, window)]
            attack_s = next(i for i, level in enumerate(levels) if level >= 0.25 * max(levels)) * window / sfx.RATE
            self.assertLessEqual(attack_s, 0.06, sid)

    def test_what_warns_over_the_sea_is_not_only_a_noise(self):
        # la-mar-con-lo-suyo: the sea and the wind are noise, and a warning that is only more of it goes under them.
        # Over 200 Hz, where a small speaker begins, its tones are at least 3 dB over its own hiss and splash.
        for sid in OVER_THE_SEA:
            levels = []
            for noise in (False, True):
                parts = [p for p in self.sounds[sid]["parts"] if (p["wave"] in ("noise", "brown")) == noise]
                self.assertTrue(parts, f"{sid} has water in it and a tone")
                samples = sfx.render_sound({**self.sounds[sid], "parts": parts}, normalise=False)
                levels.append(rms(sfx._highpass(samples, 200.0, RATE)))
            self.assertGreaterEqual(20.0 * math.log10(levels[0] / levels[1]), 3.0, sid)

    def test_the_big_wave_is_heard_to_climb(self):
        # la-mar-con-lo-suyo: the loudest of its tones over 200 Hz goes up an octave at least: one that stood still, or
        # fell, would be over the noise as well, and would not say that something rises.
        wave_up = self.sounds["swell_call"]
        tones = [p for p in wave_up["parts"] if p["wave"] not in ("noise", "brown")]
        loudest = max(tones, key=lambda p: rms(sfx._highpass(sfx.render_sound({**wave_up, "parts": [p]}, normalise=False), 200.0, RATE)))
        self.assertGreaterEqual(loudest.get("to", loudest["freq"]), 2.0 * loudest["freq"])

    def test_a_sound_heard_all_the_time_has_takes(self):
        """The bot's runs hear these more than ten times each (tests/manual/sound_log.tscn)."""
        for sid in ("footstep", "step_rock", "step_brush", "step_mud", "step_wet", "step_wood", "step_steel", "work_wood",
                    "work_leaf", "work_sand", "swim_stroke", "raft_hit", "crab_scurry"):
            self.assertGreaterEqual(int(self.sounds[sid].get("takes", 1)), 3, sid)

    def test_build_writes_only_inside_out(self):
        with tempfile.TemporaryDirectory() as tmp:
            written = sfx.build(self.recipe, pathlib.Path(tmp), only={"pickup"})
            self.assertEqual([p.relative_to(tmp).as_posix() for p in written], ["sfx/pickup.wav"])
            self.assertEqual(sorted(p.relative_to(tmp).as_posix() for p in pathlib.Path(tmp).rglob("*") if p.is_file()), ["sfx/pickup.wav"])


if __name__ == "__main__":
    unittest.main()
