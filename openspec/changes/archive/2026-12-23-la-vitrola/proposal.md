## Why

`la-banda` wrote the music again, but a run still plays only what the old stems played: the danger, the patrol, the night and the radio. In six bot runs written down with `tests/manual/sound_log.tscn`, a crossing has music for 5 to 15 % of its time, an island by day has none unless somebody is working or being chased, and the gaps reach three to six minutes. What does play by day is the work radio, one 48-second song that a novice heard for ten minutes of a run. Nothing tells one island from another by ear, and nothing at sea says "we are on our way".

The owner's tone is "keep it a bit fun, like the cubans that laugh of their problems" (2026-12-22). A run of islands should sound like a trip.

## What Changes

- 18 new pieces, played by the same band: a tune for each of the nine kinds of island, three that suit any island by day (a street seller's call, a sucu-sucu, a siesta with somebody snoring in it), three for the crossings (by day, by night, in a squall), a second song for the night, and two more programmes for the work radio (a soap opera with no words, a ball game by the band in the stands).
- `Vitrola`, a node under the run's HUD: it plays the calm music one tune at a time, once through, with a minute or two of quiet between, and changes tune with the place, the hour and the weather. Its tables are data.
- Turns: the bank says whose turn it is when several scores are asked for at once, so two of them never sound together. The threat always wins.
- The work radio goes from one programme to the next, and leaves room for the island's tune.

## Impact

- Specs: `audio`.
- Code: `game/scripts/audio/` (`vitrola.gd`, `vitrola_tuning.gd`, `island_tunes.gd`, `work_radio.gd`, `danger_music.gd`), `audio_manager.gd`, `sound_bank`, `game_shell.gd`; scores and files in `tools/audio/` and `game/assets/audio/loops/`. Nothing in the simulation changes.
- Size: 18 Ogg files, 14.6 MB.
