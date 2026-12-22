# aguantar-el-ciclon: riding the hurricane out

## Why

The storm cay played whole (2026-12-22): a careful player has seen and done everything on it in about two minutes, and the storm comes in at two and a half. Then they stand under a roof for four minutes with nothing to do, because everything outside is wind, there is nothing left to make, and the bed is closed. Ánimo falls from 60 to 34 while they watch. The siesta was open for a part of it, if the storm happened to fall between 12:00 and 15:00; the rest of the day the rest button answered "No es hora de siesta ni de dormir."

## What Changes

- While the hurricane blows, a player under a roof or in a pit may lie down and ride it out: "[R] Echarte a aguantar", "Aguantando el ciclón…". It is `la-espera`'s wait: the same seconds at the pace of the night once everyone rests, nothing given and nothing taken.
- They get up when it passes, when the sea takes the pit, at thirst 20, at a hit, a threat or their own press.
- A siesta under the storm ends with it: the good wind that follows is for leaving. A night's sleep goes on.
- While it is only warned nothing changes: there is a raft to tie down.

## Capabilities

### New Requirements

- `survival-meters`: "Waiting out the hurricane", "What refuses and what ends a wait".

### Modified Requirements

- `survival-meters`: "Waiting for the dark" (its refusals and ends move to "What refuses and what ends a wait", and the storm has its own wait).

## Impact

- `game/scripts/world/rest_keeper.gd`, `game/resources/hud_text.tres`. The state, the message and the pace are the ones there are; one note is added at the end of the list.
