# Design: la-banda

## What was measured first

`tests/manual/sound_log.tscn` plays a bot's whole run with no window and writes every sound asked for. Six runs (seeds 2, 5, 7 and 11 attentive, 2 novice, 3 rusher): music for 46 to 59 % of a run, from loops of 4 to 10 seconds; 7 to 17 % at sea. The weakest thing the ear meets is the music, so it goes first.

## Decisions (each with its reason)

- **D1 Our own work still, no recordings.** Real players or CC0 single notes would sound better, but a sound from outside needs the owner's yes, file by file (spec "Approved recordings"), and freesound cannot be reached from the cloud threads. A synthesised tres that swings beats a square wave now, and a recorded note can take a voice's place in `band.py` later without touching a score.
- **D2 numpy and scipy to render, the standard library to check.** The old generator was plain Python so that CI could render again and compare bytes. Whole pieces by a whole band take minutes that way, and floating point differs between machines. So the render happens on the machine that wrote the score, and `music_lock.json` keeps the hash of the score, of `band.py` and of the file, with its length and loudness. CI fails when a score or the band changed and was not rendered, or a file is not the one the lock names. Rejected: a tracker module (`.xm`, `.it`) played by the engine: Godot has no player for them.
- **D3 Ogg Vorbis, stereo, 44.1 kHz.** A minute is 0.65 MB, where a mono WAV at half the rate is 2.6 MB. Godot loops an Ogg on its exact last sample; a test decodes every loop across its seam.
- **D4 A piece is written as a band plays it.** Accompaniment is a pattern (what a tresero or a bongosero knows by heart) laid over the chords, so a score holds only what is worth writing: the form, the chords, the melody and who plays. Bass and chords lean on the chord to come, as in a son.
- **D5 Nobody plays like a clock.** Each note is a few thousandths early or late and a shade louder or softer, from the piece's own seed, and a repeated note has four takes.
- **D6 A loop lasts 25 seconds at least, most a minute.** Long enough that one danger hears it once. A test holds the least.
- **D7 No voices.** A son wants singers. Recorded or synthesised voices are v3 (owner, 2026-12-22), so whistles, a clarinet and a plunger trombone do the talking.
- **D8 One at a time.** The patrol's layer was a drum and a fifth that could lie under anything. A march in F cannot lie under a conga in C minor, nor a bolero under a march. The danger silences the patrol, and either silences the night.
- **D9 The tone.** The danger is a conga: you run, but in step. Being sent back is a cha-cha-chá that shrugs. The lost run's card falls down four steps and says cha-cha-chá. The wake for a run lost at sea is slow for half a minute, and then it does what wakes do. No piece mocks the dead; they are mourned first.
- **D10 Every piece is ours.** Styles and rhythms belong to everybody; melodies do not. A second reader compared each line, from memory, with the songs it could be taken for. Three came close and were written again: the raft's tune ("You Are My Sunshine"), the baby's music box (Brahms's lullaby) and the radio contest ("The Entertainer").
- **D11 The wedding's party is on the music bus.** It is a band playing, so the music volume rules it, like the radio's and the Músico's.

## Reference games

- **Shattered Pixel Dungeon** (`SPD-classes/.../noosa/audio/Music.java`: `playTracks`, `fadeOut`; `core/.../levels/SewerLevel.java` `SEWER_TRACK_LIST` and `SEWER_TRACK_CHANCES`; `PrisonLevel.java` and `MiningLevel.java` with their `*_TENSE` tracks; `CavesBossLevel.java` with its finale). Borrowed: tense and boss music are whole tracks of their own, not a layer; streamed Ogg files. For the next change: a list of tracks a region, drawn by chance.
- **Brogue CE** (`reference/BrogueCE`): no music. **Dungeon Crawl Stone Soup** (`reference/crawl`): no music; `sound` options are effects only. Nothing to borrow.
- **Don't Starve Together** (wiki "Soundtrack"): danger music that starts with a fight, epic music for giants, pieces a minute and more long. Borrowed: the danger as a tune with a beat you fight to. Rejected: the same danger tune every season, which its players complain of; ours can take a list later.

## Risks

- **No person has listened.** Loudness of every player against the lead, the loop seams, the notes against the chords and the instruments' ranges are measured; whether it swings is for ears. The owner gets a listening page, and a bar is a line of text to change.
- **Size.** 9 MB of WAV go and 12 MB of Ogg come, so the game grows by 3 MB. The next change brings the islands' and the sea's tunes.
