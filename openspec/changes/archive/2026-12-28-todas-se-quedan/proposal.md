## Why

`una-sola-lectura` kept four of the game's shared sets in memory and left 33 others to "whoever asks for them and holds them". Another reader of the game found that several of the 33 are asked for by somebody who does not hold them: `PartyTuning` in every step of every player, `ArtTuning` in every frame of a crossing. They are not read from disk again today only because the bag's strip, or the look of something near, happens to hold them. That is the same luck that ran out ashore for the sea's numbers and made the game stutter. The check looked only at functions called `standard()`, too, so the words of the HUD, the numbers of Ánimo and the list of what hunts were on no list at all.

## What Changes

- Every shared set keeps what it reads: the 33 of the list, `HudText`, `AnimoTuning` and `Hunt.tuning()`. The list of exceptions goes.
- A test looks through every script for a function that asks for nothing and gives back what it has just read from disk, whatever its name.
- The co-op check's guests stop when the host's run is over on a failed check; they went on waiting until their own deadline, up to three quarters of an hour.

No number of the game moves, and nothing looks or reads differently.

## Capabilities

### New Capabilities

### Modified Capabilities
- `content-data`: "What play asks for is read from disk once" has no exceptions any more.

## Impact

36 scripts under `game/scripts/`, `game/tests/unit/test_una_sola_lectura_solo.gd`, `game/tests/manual/coop_full_run.gd`. About 4 MB of small pictures stay in memory at sea too; ashore they were there already.
