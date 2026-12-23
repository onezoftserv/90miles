## Why

In six bot runs written down with `tests/manual/sound_log.tscn`, a run plays the step on sand 1,255 times, on rock 506, in brush 469, and the knock of work on wood 203 times: always the very same file, a little higher or lower. Nothing a player hears repeats more, and a nudge of pitch does not hide it. The ear knows the same recording.

## What Changes

- The sound generator can record a one-shot in several **takes**: the same gesture, a little higher or lower, longer or shorter, brighter or duller, with other noise, and as loud as the first.
- 29 sounds heard over and over have two to five takes: the seven steps, strokes and oars, work on wood, sand and leaf, hits, the swing, a knock on the raft, splashes, munching, pages, the wreck's creaks, a call, and the crab, gull, dog and hutía.
- The sound bank lists a sound's takes, and the game plays any but the one just heard. A sound that is a signal (thirst, the loudhailer, an arrival, a pickup) keeps one take: it has to be known at once.

## Impact

- Specs: `audio`.
- Code: `sound_data.gd`, `sound_bank.gd`, `audio_manager.gd`; `tools/audio/sfx.py` and its recipe; 66 small WAVs, 1 MB. No caller changes.
