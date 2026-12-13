# Proposal: la-musica

## Why

The game has generated sound effects, beds and short music stems (danger, patrol, night, boss), but no real music: the Músico's three songs (son, guaguancó, bolero) change numbers and are silent, the five endings close on a one-shot tune and a quiet summary, and the title and menus play nothing. TASKS.md Milestone G lists "Music: Músico songs, ending themes". The project only takes original or CC0 sound.

## What changes

- A stdlib music generator, `tools/audio/music.py`, renders pieces written as text in `tools/audio/music.json` (notes, chords, hits and rests per part, at a tempo) with plucked-string, bass, flute and hand-percussion voices, into seamless 22 050 Hz mono loops in `game/assets/audio/loops/`. `--check` fails when a tracked file is stale, like `sfx.py`.
- Seven original pieces: `song_son`, `song_guaguanco`, `song_bolero` (the Músico's songs), `ending_llegada`, `ending_solo`, `ending_devuelto` (the endings' themes) and `music_title`.
- The sound bank gains them as loops on the ambience bus, a "Music" group (title loop, a theme per ending, a lost-run theme, the song level) and two mix tiers.
- `SaborSong.loop_id` names each song's loop. A new `SaborMusic` node under the run HUD plays the loop of the song this peer's player hears, from state already synced, and silences the rest.
- The shell plays the title loop under every menu, silences it in a run and under the summary. The summary starts its ending's theme. A run's end stops the run's loops and keeps the shell's (`AudioManager.stop_run_loops`).

## Capabilities

- `audio`: music as data, the songs heard by listeners, the shell's and endings' music.

## Impact

Sound only: nothing in the simulation reads any of it. Solo works the same: a lone Músico hears his own song. No new autoload, no new RPC or synced field.
