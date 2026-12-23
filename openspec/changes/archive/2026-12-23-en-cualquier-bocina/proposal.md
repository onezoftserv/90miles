## Why

The game's sounds were made and measured with every low note in place. A laptop's or a phone's speaker plays next to nothing under about 250 Hz, and many people will play on one. Measured without those lows, the heartbeat that says "you are bleeding to death" is 22 dB quieter: it is not there. The motors, the generator, the boss's drum, the jug blown at the fire and the player's own steps lose 10 to 18 dB.

## What Changes

- **Ten sounds get some body higher up**, and keep their lows: the bleeding heartbeat, the boss's drum, the boatman's outboard, the fishing boat, the patrol boat, the generator (running and coughing), the jug, a step on sand and a step on planks. On good headphones they are the same sounds.
- **A rule and its check**: `tools/audio/mix.py --check` measures each sound again with its lows taken away, and names the ones a small speaker loses.

## Impact

- Specs: `audio`.
- Code: ten recipes in `tools/audio/sounds.json` and their files, their levels in the bank, `tools/audio/mix.py`, `mix.json`, `test_mix.py`. No game script changes and nothing in the simulation.
