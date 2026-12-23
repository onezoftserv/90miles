## Why

A run is five or six crossings, each a minute or more on the water, and the companions make all of them: they are drawn on the raft, seated beside the player. In all that sea they never open their mouths. A shark goes by at arm's length, a wave wets everybody, Florida shows on the horizon after ninety miles, and Papo, who has a word about every bus he ever fixed, says nothing. It is the part of the game that is about them, and the part where they are furniture.

## What Changes

- On a crossing, when nothing needs the riders' eyes, one companion aboard says one short line: as they set off, in a calm stretch, once a shark went by, a rock or a wave hit or the squall blew, with the next cay in sight, with Florida in sight, to a rider who fell in, and in the water once the vessel broke.
- Twenty lines each for the ten companions, 200 in Spanish and English, two rows at most, so they are read with an oar in hand.
- Each line comes at most once a run, the ones a player never heard come first, and no crossing has more than five.
- The words go in the small window that calls already use, under the vessel and out to the side the speaker sits on, so they never cover what comes from the north or what the prompt says. Only the riders of that crossing see them.
- Danger goes first: while the crossing's HUD calls one, or a cutter bears down, nobody talks. After a death nobody jokes.

## Capabilities

### New Capabilities

### Modified Capabilities
- `npcs-dialogue`: "The companions talk at sea" added.
- `guardacostas-stealth`: "Call windows" says where a call from a crossing goes and who sees it.

## Impact

A new role of the run's people, `game/scripts/npc/sea_talk_keeper.gd`; `game/scenes/ui/call_windows.gd`, `game/scenes/crossing/crossing_companions_look.gd`, `game/scripts/run/run_snapshot.gd`, and the ten companions' `*_talk.tres`. Words only: the crossing, its hazards, the riders and the companions' meters stay as they are.
