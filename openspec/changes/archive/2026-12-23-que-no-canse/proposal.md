## Why

A run has a thousand steps and a hundred pulls at a leaf, and each of them is over in a fifth of a second. Nobody notices a step that hisses. After two hours the ear has noticed a thousand. Three whole runs by the bot were measured with an acoustician's sharpness, weighed by how often and how loud each sound is heard. As a whole the game is even. What stood out was small and constant: the step in the brush, sharper than any other step and 3 dB louder than the one on sand, the tick of harvesting, the page, and one same square blip for every single thing that goes into the bag.

## What Changes

- **Steps in the brush, harvesting and the page** are made of a darker noise: the same gesture, as long as before, without the hiss. A step in the brush is now as loud as one on sand.
- **The file at the bench and the step on the reef flat** were over the same limit, and get the same touch.
- **Things picked up one after another climb a scale**: five steps up to the octave, each a little softer, and there it stays. After a pause it starts from the bottom. The six stacks of the raft's locker are the whole scale, and each is that one blip: the click of the key that took it is gone.
- **The pick-up blip** loses its edge, since it is now played up to an octave higher.
- **A report of what tires**: `tools/audio/run_mix.py` says how often a minute each sound was heard and how sharp it is, and lists the ten that tire most.
- **A check that holds it**: `mix.py --check` fails for a sound heard all the time that has too much hiss, and names it. CI holds the bank to the same rule in `test_mix.py`.

## Impact

- Specs: `audio`.
- Code: `RunSounds` (the pick-up) and `SoundBank` (its numbers); `HudHoldPanel`, `CajonPanel` and `RaftLocker` (a row that is heard by itself). Six recipes, eighteen files; no new sound. `tools/audio/mix.py`, `mix.json` and `run_mix.py`. Nothing in the simulation changes.
