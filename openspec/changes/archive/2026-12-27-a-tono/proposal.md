## Why

The short tunes of the game were written one by one, each in the key that suited it, and so was the music. Played together they often disagreed. The blip of a thing picked up was in E, and over the danger music (C minor) it rubbed 75 % of the time. The three notes that say that nobody watches the sea are only ever heard with a squad ashore, over two scores, and they fitted neither. The stamp of a new animal in the album is a tune in C, and the danger music and the reef's tune are not.

The last screen of a run had three faults more. The prizes climbed by a share of the pitch and not by a scale, so the second was a black key and the sixth fell between two notes. A press that shows them all was one pluck, for two things won or for seven. And on every lost run the falling tune and the ending's theme played at the same time: two bands, at two speeds, for nearly seven seconds.

## What Changes

- **Four small sounds have other notes**: the pick-up, the sea that opens, the sea that shuts and the bell of the dusk. They are of the march's scale and of the danger's, so they fit both.
- **Eighteen short tunes in C follow the music**: each score of the bank says how many semitones they move while it is heard, three at most. Horns, bells and alarms stay where they are.
- **Prizes climb a real scale**, and the level is its next note.
- **What comes out in one look is one strum**, a pluck for each and the big one last. It takes the place of the one pluck of `cada-cosa-a-su-hora`.
- **The losing tune first, the theme after it.** The tune itself waits for a band that is still going out, and with the effects' volume at nothing nobody waits for it.
- **The sea of a run that ended goes out** over a second and a half. It is no longer cut. What stops short by nature, as the heart of the last stand, still does.
- No new sound: four recipes with other notes.

## Impact

- Specs: `audio` and `core-services` (`sfx_placed` tells the pitch asked for, and not the key it was moved to).
- Code: `AudioManager` (the key of a tune, and the loops that go out), `SoundData` and `SoundBank` (`in_c`, `key_step` and three numbers), `MenuSounds` and its tuning (the scale, the strum), `SummaryScreen` (when the theme comes). `tools/audio/music.py` works the key out of a score, and a test holds the bank to it. Nothing in the simulation changes, and nothing new is sent.
