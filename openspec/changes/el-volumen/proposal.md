# el-volumen

## Why

The owner asked (2026-12-16) for a sound pass: balance the new tide, sea creature and boat sounds against the rest of the game. `mix.py --check` already passes, because it matches only each sound's loudest 50 ms. That lets a long sound outshout a short one of the same tier: the tide's two-second wash (`tide_flood`, `tide_ebb`), the king tide's surge, the patrol motor the jet-ski also runs on, the boatman's motor and people's calls all peak like a creature's cry but hold that level for a second or more, and the ear hears them as several dB louder. Nobody on the project can listen in a cloud thread, so the balance has to be measured.

## What changes

- **`tools/audio/mix.py` measures a held loudness** beside the peak: the sound's loudest 0.4 s window (`sustain_window_s` in `mix.json`), padded with silence when the file is shorter, plus its bank level. `--report` prints both.
- **A ceiling on what a one-shot tier holds** (`sustain_max_db` in `mix.json`): alarm -16, cue -20, feedback -23, soft -26 (each 2 to 3 dB under the tier's peak target). `--check` fails a sound above it; `--apply` lowers it to the ceiling in 0.5 dB steps. Beds, music, songs and themes have none: they are meant to be held.
- **The bank levels move** (`--apply`): `patrol_motor` -4 dB (it also carries the jet-ski and the cutter), `cutter_siren` and `boss_rage` -1.5, `voice_call`, `motor_catch` and `botija_note` -1.5, `swell_call`, `boat_horn`, `tide_flood` and `tide_ebb` -1, `tide_surge`, `moray_rise`, `drone_buzz`, `radio_sintonia` and (after merging main) `generator_hum` -0.5. Every one still sits within its tier's peak tolerance.

No game script changes. No synced property, RPC, autoload or player-facing text.

## Solo

Levels only: the same for one offline player as for four.

## Calls made

1. **Held loudness over a 0.4 s window**, the length the loudness meters broadcast uses call "momentary". Long enough that a click reads as quiet, short enough that a two-second wash is judged by its loud middle, not averaged with its fade.
2. **The ceiling caps; it does not raise.** A short hit stays as it is; only sounds held too loud come down. Raising quiet short sounds would push their peaks past the alarms.
3. **The patrol motor comes down the most (4 dB)**: it is a loop that plays at full while a boat is near, so held, it was louder than any alarm; the swell `PatrolSwell` and `CutterSwell` give it still runs over the beds.
4. **The beds keep their 4 dB tolerance.** The sea bed is 6 dB over the birds, but the runtime ambience levels (`RunAmbience`) set what is heard; a file-level change there would fight them.
