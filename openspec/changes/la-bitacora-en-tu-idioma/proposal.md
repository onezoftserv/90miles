## Why

The logbook of the Recuerdos page says what ended each run. It kept the word itself, in the language the run was played in: "Reef shark" stayed in English after going back to Spanish, and "thirst" showed among Spanish lines. Everything else a profile or a kept run holds is an id or both languages (looked through in four whole runs, 2026-12-22).

The English of what was merged on 2026-12-22 after `el-ingles-al-dia` has a few words that are not the ones the game uses.

## What Changes

- Each entry of the run log also keeps the id of what ended this player's run, and the page names it in the language of now. A run logged before, or a creature a later version drops, keeps the word it was written with.
- Seven English lines get the game's own words: the ones of the wait, of bleeding at sea, of a sound's caption, of Tito's rope and of the gamepad's vibration, and one on the release page.

## Impact

- Specs: `endings-progression`.
- Code: `perfil.gd`, `recuerdos_keeper.gd`, `recuerdos_screen.gd`. The profile's version number does not move: an old file reads as before, and an older game reads a new one.
