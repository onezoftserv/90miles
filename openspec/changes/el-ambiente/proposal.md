# el-ambiente

## Why

After `la-bulla` the creatures and features have their own sounds, but the run around them is still thin: an island by day is the sea alone, a squall is wind with no rain, a calm night has crickets and no music, the tiger shark fight has the same danger stem as a crab, the end of a run is silent, and the game-feel animations and menus (the new day, refusals, the crafting list, the strip, a finished build) make no sound. Nothing checks the mix either: levels were set by ear one change at a time, so a pickup heard a hundred times a run was as loud as a hurt, and the sea could cover a sting.

## What changes

- **Ambience:** a day birds bed on islands (full by day, softer at dawn and dusk, gone at night, at sea and in a squall) and a rain bed in every squall, on islands and at sea (`RunAmbience`, new `SoundBank` levels). The place beds (surf, monte, laguna) already follow each island's ground.
- **Music:** a night stem (the calm bed, night on an island only), a boss stem while a boss's bar shows (it replaces the danger and patrol stems), and the moray rising, the picúas darting and the tiger circling or striking now start the danger stem (`DangerMusic`, `danger_music_tuning.tres`).
- **End of run:** the summary opens on a bright tune for a landing and a falling one for a lost run.
- **Game-feel and UI:** the rooster crows a new day (el-gallo); every refusal buzzes (el-aviso, la-lista, the strip's uses and hand-overs); the crafting list's highlight and a newly chosen strip slot tick (la-lista, la-mano); a finished build knocks where it stands (el-polvo, placed by `CreatureSounds`).
- **Mix pass:** `tools/audio/mix.json` puts every bank sound in a tier (alarm, cue, feedback, soft, bed, night bed, music, calm) with a target loudness; `tools/audio/mix.py --check` (run by CI through `test_mix.py`) fails a sound out of its tier, and `--apply` moved the 15 that were (pickup -5.5 dB, keepsake chime -5.5, dolphins -5, horn -3.5, raft hit +3.5, and so on). The Ambiente bus now ducks under loud effects with a compressor keyed to Efectos.
- 10 generated sounds: `birds_day`, `rain`, `music_night`, `music_boss` (loops), `landing_tune`, `lost_tune`, `rooster`, `refuse`, `ui_tick`, `build_done`.

Client-side sound only: no synced property, RPC, autoload or simulation change. No player-facing text.

## Solo

Every cue reads only what one peer holds; `test_el_ambiente_solo.gd` runs them from the shell with exactly 1 player, offline.

## Calls made

1. **Loudness is the loudest 50 ms window plus the bank level**, not LUFS: standard library only, stable for short one-shots, and good enough to catch a 5 dB outlier. The tiers carry tolerance so hand-tuned levels inside them are kept.
2. **The sea, wind and thunder recordings were not re-levelled** (they sit inside their tiers); task 5.3 of sound-pass, the owner's listen, is still the real check.
3. **No speech-bubble blip.** Bubbles already play the speaker's voice where one is set; a blip on every bubble from every NPC was noise. Made and dropped.
4. **The boss stem replaces the danger stem** rather than layering on it, so the fight has its own music and the mix does not stack two stems.
5. **The night stem plays only on an island**; at sea the night is the sea and the wind.
6. **The compressor's numbers are constants in `AudioBuses`**, beside the voice count, as that file already holds the mix's constants.
