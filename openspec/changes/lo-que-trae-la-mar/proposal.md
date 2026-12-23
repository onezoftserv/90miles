## Why

On a crossing a player has five seconds to paddle round a rock and five to shoo a shark, and only the eyes are told. A waterspout is called twenty seconds ahead by one line of text. The stern line runs, loads and parts in silence, so a fight about tension is read off a bar. Another raft says hello, a castaway calls from the water, a turtle waits in a net: nothing is heard until somebody takes them, and then it is the sound of a mood going up. At the end of the last crossing the lights of Florida come up ahead, the moment the whole game is about, and the sea sounds the same as on the first night.

## What Changes

- **`SeaSigns`**, one a peer beside `SeaSounds`, reads the crossing the player rides and plays what the sea brings, from its side.
- **What to dodge is heard coming**: a waterspout that turns nearer, and water breaking on the rock ahead that grows until it is passed and stops the moment the vessel is clear of it.
- **Fins** come up with an "uh-oh", lunge, or leave with a flick of the tail when somebody shoos them. The tiger keeps her sting. A lookout whistles for what they see first.
- **Sargassum** takes hold of the hull, and the current is heard as it starts to win.
- **Whoever comes by** says so: a drum and a whistle from another raft (the ones you robbed only row), a castaway's whistle, dolphins, an old turtle.
- **The stern line** is thrown, whirrs as the fish runs, creaks faster and faster as it loads, and gives a sad little plop when it gets away.
- **On the deck**: what a rider held falls in and sinks, a bottle is uncorked, the stove is put out, a plate is eaten.
- **The night and the fog**: small water on the planks at night; in fog the sea is hushed and a lost ship calls from somewhere.
- **Florida**: a far-off party that grows with every stroke, and the false lights that buzz like a cheap sign for whoever still believes them.
- The American cutter has its own engine and siren.
- 22 new sounds, all synthesised here.

## Impact

- Specs: `audio`.
- Code: `game/scripts/audio/sea_signs.gd` (new), `sea_sound_tuning.gd`, `run_ambience.gd`, `run_sounds.gd`, `world_sounds.gd` (a bolt hisses), `sound_bank.gd`; sound ids on `EncounterTuning`, `EncounterMood` and `CutterTuning` and their files; the mix, `tools/audio/sounds.json`. Nothing in the simulation changes.
