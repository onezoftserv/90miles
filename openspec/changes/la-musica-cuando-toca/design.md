# Design: la-musica-cuando-toca

## Reference games

- **Shattered Pixel Dungeon** (`Music.java` `play()` and `playTracks()`; `Sample.load(String[])`, which queues every sound as the game is created): one tune at a time, streamed from its file as it is asked for, while the short sounds are all read ahead. The same split is borrowed: music when it plays, sounds always.
- **Dungeon Crawl Stone Soup** (`play_sound()` in `sound.cc`: it reads the file each time and frees the one before). Rejected for steps and hits in `sin-esperar-la-orquesta`, and borrowed here for what begins every few minutes.
- **Brogue CE** has no sounds. Nothing to borrow.
- **Don't Starve Together** (our notes in `docs/REFERENCE_DST.md`): its music changes with the place and with a danger that comes at once, as ours. How it holds its files is not known. Nothing borrowed.

## Decisions

**D1. Read on the game's own thread, as it is asked for.** Reading one takes 5 ms on average and 11 ms at worst on the machine these were timed on, which is 2.5 to 3 times as fast as the slowest phones we promise: one picture at most, as a tune begins, which is every few minutes ashore and every minute or two at sea and beside a camp's radio. A thread for it would bring a silence of its own and a second way for each score to be missing.

**D2. What comes with no warning stays.** The danger's music, the patrol's and the boss's (`SoundData.turn` 5 and up, 5 of the 36 MB of files) begin at the very moment when a late picture could cost a hit.

**D3. Put away half a minute after the last player of it is freed**, and not when it goes silent. At sea, and for a song or a party, a tune whose turn a danger took goes on from where it was, and a tune that a finished run left going out may be asked for again before it is out. The half minute is for the camp's radio: with two friends at work in two places it can come and go twice a second, each time with the next of its three programmes, and each would be a file read again.

**D4. By what the machine is, not by what is in hand.** A phone played with a gamepad has a phone's memory. The sounds begin to be read before the phone's frame is up, so the platform is asked as well as `TouchNames.on`.

**D5. Not on a computer.** Windows stays as it is in v1. There 45 MB lose nothing, and a slow disk would be a new thing to wait for.
