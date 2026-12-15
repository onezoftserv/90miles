# Proposal: la-musica-callada

## Why

CI's "Run the game headless" step failed now and then since 2026-12-14 ~01:35 UTC with `ERROR: 1 resources still in use at exit`. With `--verbose` on (#256), the log of #267's run named it: `res://assets/audio/loops/music_title.wav` (an `AudioStreamWAV`) held by one `AudioStreamPlaybackWAV`, on the main-scene launch (`--quit-after 300`). The title music plays from the first frame, so it is always playing at quit. `AudioManager._exit_tree` already stops and frees every loop, but a stopped playback is let go by the audio thread on its next mix, and the engine clears its resource cache before it shuts the audio server down. When the quit beats that mix, the playback still holds the cached file.

## What changes

- A loop plays a copy of its bank stream with no resource path, made once per id and reused (the copy shares the sample data). A playback left over at quit then holds nothing in the resource cache, so the error has nothing to report. One-shots are unchanged.

## Capabilities

### Modified
- `audio`: loops (what a loop's player holds).

## Impact

`AudioManager` (`_loop_streams`, `_loop_stream`). No sync, no data. Tests: `test_la_musica_callada.gd`.
