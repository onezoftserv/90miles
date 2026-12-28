## Why

With a finished raft on the island the game ran slow, alone and with friends, until the raft was launched. The raft chip, the prompt and the raft's own points ask `CrossingTuning.standard()` how loose a raft may be, several times a frame. That call loaded `crossing_tuning.tres`. Godot keeps a loaded file only while something holds it, and ashore nothing does, so each call read the file, its encounters and their pictures from the disk again: about 4 ms each time.

Counted on one whole solo run (seed 7404): 11,205 reads in the first 13,000 frames, 47.6 s of the 287 s the machine worked. A host with two friends spent 40 to 60 ms of each physics step on it.

## What Changes

- The sea's numbers (`CrossingTuning`), its words (`CrossingText`), the voices (`HabladeraTuning`) and the gestures (`GestureArt`) are read once and kept, as most of the game's sets of numbers already are.
- A test lists the sets that are not kept, so that a new one is.
- The whole run for friends (`coop_full_run`) presses twice when two ride the turtle and somebody stays ashore, since the game asks about that (uno-se-apura), and checks that the first press only asks.

No number of the game changes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `content-data`: ADDED "What play asks for is read from disk once".

## Impact

- `game/scripts/crossing/crossing_tuning.gd`, `game/scripts/crossing/crossing_text.gd`, `game/scripts/audio/habladera_tuning.gd`, `game/scripts/art/gesture_art.gd`.
- `game/tests/manual/coop_full_run.gd`, `game/tests/unit/test_una_sola_lectura_solo.gd`.
