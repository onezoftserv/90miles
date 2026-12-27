## Why

Whoever asks to sleep when they cannot reads why under the goal: "Not yet: siesta time starts in 3h. Meanwhile, a bite to eat gives you strength." The words of a change ("+60 Energy") rose right through that line, a companion's or the coast guard's call from far lay on it with its window, and the arrows at the picture's edge could too. Two texts one on the other, and neither can be read. Seen on 2026-12-27 in five of ten games of a player who presses keys at random, in both languages.

And whoever asked with a sign's paper open read the answer across the paper's words.

Only the interact prompt and what is said in a bubble kept off that line.

## What Changes

- The changes that float, the calls from far, the raft's arrow and the arrows at friends keep off the line about resting while it is on show, as they keep off every window of the HUD.
- While a paper is being read, the line stands under it, as it does under the libreta's card.
- Nothing moves while there is no such line.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ui-shell`: a new requirement, "Nothing is written over the line about resting".

## Impact

- `game/scenes/ui/run_hud.gd` (who keeps off what), `game/scenes/ui/rest_overlay.gd` (the paper).
- Tests: `test_dos_lineas.gd` (one player, offline).
