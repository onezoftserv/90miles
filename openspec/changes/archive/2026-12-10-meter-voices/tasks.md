# Tasks

Built on 2026-12-10 in the shared wave checkout, without waiting for owner answers. The calls are in proposal.md "Calls made without the owner".

## 1. Data

- [x] 1.1 `MeterVoiceTuning` and `game/resources/meter_voice_tuning.tres` (steps 50 and 25, margin 8, 20 s and 90 s cooldowns, 1 s settle, 4 s show, 112 px wrap).
- [x] 1.2 `DialogueData.Kind.METER_VOICES`; `game/resources/dialogue/meter_voices.tres`: 12 states, 36 lines, es and en. Verified by `test_meter_voice.gd` (three or more per state, both languages, unique ids, found by the catalog).

## 2. Logic and wiring

- [x] 2.1 `MeterVoice`: steps, hysteresis, the two cooldowns, waiting, settle, the lower step first, variants in turn. Verified by `test_meter_voice.gd`.
- [x] 2.2 `MeterVoices` and the run HUD's wiring (created in `bind`, held under a screen). Verified by `test_meter_voice.gd` with exactly 1 player, offline: the line over the player, wrapped, Spanish, picked from the run seed; nothing on wobble or inside the cooldown; held under a screen.
- [x] 2.3 Host and client: both peers show the same line over the teammate whose meter fell. Verified by `test_meter_voice_net.gd`.

## 3. Documents

- [ ] 3.1 `TASKS.md` line (reported to the lead; this wave does not edit it).
- [ ] 3.2 The full suite on the merged checkout (run by the lead).

## 4. After playing (owner)

- [ ] 4.1 Read the 36 lines aloud: which sound written and not spoken? Is 20 s / 90 s quiet enough, above all for energy?
- [ ] 4.2 With `reference/` cloned: how Shattered Pixel Dungeon, Brogue CE and DCSS word and rate-limit their hunger and low-health messages; record it in design.md.
- [ ] 4.3 Voice clips for the lines (the bubble already takes one).
