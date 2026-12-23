## Why

Everybody in the game talks, and nobody is heard. A talk with Ramón opens a panel, the letters write themselves out for as long as twenty lines and it closes, all of it in silence. So is a companion shouting that he is hungry, a squad of soldiers ordering you to stop, a teammate's quick call and your own player's complaints. The audit of 2026-12-22 found it the most common silence of a run. Four people shared one mumble for their calls; the other 25 had nothing.

Recorded voices are for v3 (owner, 2026-12-22). The owner's tone is "keep it a bit fun, like the cubans that laugh of their problems", and a grumbling trombone is funny in a way that silence is not.

## What Changes

- **Everybody talks with an instrument.** Twelve instruments, synthesised like the band's, each saying the five vowels: a plunger trumpet and trombone, a tuba, a clarinet, a bassoon, a saxophone, a flute, an ocarina, a corneta china, a comb and paper, a harmonica and a violin. Each person has one, at a pitch of their own, on their data: Fefa is the corneta china, Papo the tuba, Yunior the ocarina.
- **`Habladera`** makes the tune of a line from its own text: its vowels, its accents, its question marks and full stops, and the emotion each line already carries and nothing read until now. Some jokes end in a laugh.
- It is heard in the talk panel and the capture scene as the line shows (a press hushes it), and over a head: people, companions, the other balseros, soldiers, the patrol boat, quick calls and the player's own lines, a few notes each, from where they stand.
- **"Voces"** in the Sonido window: the talk has a volume of its own, down to nothing.
- The old shared mumble (`voice_call`) goes.

## Impact

- Specs: `audio`, `ui-shell`.
- Code: `game/scripts/audio/` (`habladera.gd`, `habla_voice.gd`, `habladera_tuning.gd`, `world_sounds.gd`, `audio_buses.gd`, the bank), `audio_manager.gd`, the talk panel, the capture panel, `NpcData` and `CreatureData` (`talk_sound_id`, `talk_pitch`), the settings; `tools/audio/habla.py` with its recipe, lock and tests; 60 small WAVs, 0.45 MB. Nothing in the simulation changes.
