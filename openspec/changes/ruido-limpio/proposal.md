# Proposal: ruido-limpio

## Why

The 2026-12-12 harsh review's bot runs logged `Error calling deferred method: 'Node(creature_sounds.gd)::_on_drawn': Cannot convert argument 1 from Object to Object.` three times in 50 runs (review Broken 14). The creature cues hear a swing arc, a death puff or a build puff the frame it is added, and wait one deferred call for its place to be set. When that drawing is freed in the same frame, the deferred call hands a freed object to the cue's typed argument, which fails before the cue can check it. CLAUDE.md asks for a run that is clean, so every such error hides the ones that matter.

## What Changes

- The cue holds the drawing it waits for weakly. A drawing freed before the cue runs is passed over, with nothing heard and nothing logged.
- What is heard is unchanged: every swing and every puff still plays.

## Solo

A 1-player test frees a swing arc and a death puff in the frame they appear. Before the fix it failed on the two logged errors; now nothing is heard and nothing is logged.

## Capabilities

- Modified: `audio` ("Placed world cues", from la-bulla: a drawing freed before its cue runs is passed over; one scenario).

## Impact

- `game/scripts/audio/creature_sounds.gd` (`_on_node_added`, `_on_drawn`).
- Test: `test_creature_sounds_solo.gd` (1 player, offline).
