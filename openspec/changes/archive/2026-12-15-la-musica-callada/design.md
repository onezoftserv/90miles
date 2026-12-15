# Design: la-musica-callada

## Decisions

- **Copy the stream, not wait for the mix.** Godot gives no call that makes the audio thread drop a stopped playback now, and the order of its shutdown (resource cache, then audio server) is the engine's. Holding a pathless copy keeps the cache out of it whatever the timing. The engine may still warn that two objects leaked (a warning, not an error, and only in that race); the CI step fails on errors only.
- **Loops only.** A loop plays for minutes and the title's is always on at quit. One-shots last a second or two, and `test_audio_manager` checks that a voice plays the bank's own stream.
- **Once per id.** The copy is made the first time a loop starts and reused after, so starting and stopping a loop costs nothing new. `duplicate()` on a WAV shares its sample data until it is written, so the copy costs no memory.

## Reference games

Not a mechanic: an engine teardown order. Shattered Pixel Dungeon, Brogue CE, DCSS and Don't Starve Together were not consulted for it; nothing borrowed.
