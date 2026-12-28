## Why

Found on a whole run of two, in English with large letters, looking for words over words (seed 9861, island 1): the raft was off the top of the picture, a hurt friend stood just under that edge, and the arrow to the raft, with the raft's little picture under it, lay for 1.8 s on the middle of "Balsera". `ningun-nombre-tapao` keeps the arrows to the friends off the names over their heads. The arrow to the raft is drawn by another node, and nobody had told it either.

Read against the game by another thread, `ningun-nombre-tapao` and `tu-sed-es-tuya` had left two more. Where only the name beside a friend's arrow would lie on the one over another's head, the arrow stayed and lost its name: a friend who goes down beyond a hurt one had a red arrow that said nobody's. And whoever is dead and watches a friend lost that friend's lines, as if they were any other's.

## What Changes

- The arrow to the raft, and its picture, step along their edge off a name over a friend's head, to the nearest clear place. With no such place they stay: the way to the raft is never lost for a name.
- The arrow to a friend steps along its edge for its name as well as for itself, so both that name and the one over the other friend's head are read.
- Whoever is dead and watches a friend has that friend's meters in the window. What changes for that friend is written with room or without, as one's own is. `tu-sed-es-tuya` took them for any other friend.
- The tool that looks for words over words gives the small motions of the HUD (`HudPop`, `HudGhost`) the time of the run. A window that steps out of another's way is there in 0.13 s, and was reported as lying on it for more than a second.

## Capabilities

### Modified Capabilities

- `ui-shell`: "Raft-site arrow", "Teammate pointers keep clear and hide", "The look of a teammate's name over their head" (one scenario said that an arrow always has a name; with one friend who stands it has none).
- `survival-meters`: "Change floats over the body".

## Impact

`game/scenes/ui/site_arrow.gd`, `game/scenes/ui/teammate_pointers.gd`, `game/scenes/ui/run_hud.gd`, comments in `name_tag.gd` and `change_floats.gd`, `game/tests/manual/words_watch.gd`. Drawing only, on each peer by itself: nothing is sent and no number of the game moves.
