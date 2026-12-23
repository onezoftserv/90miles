## Why

Found by playing the packed game on a Windows laptop with its windows switched, minimized and put on the whole screen (a hold, a crossing, a landing, a load, two copies together):

- **A run began without its player.** The menu stops a solo run when the window loses the focus, but a run that is still loading has no menu yet. A player who goes to another window during the load, which takes seconds with "Seguir" on an old computer, came back to a run whose clock, thirst and patrols had gone on alone.
- **The lobby left things behind.** For the clothes of each figure it dresses, the lobby (and the oficio window, and the bed) makes a whole drawn player and frees it. Two of its parts, six drawings in all, are only taken in when it enters the scene, so they stayed in memory for as long as the game was open.

Everything else held: held keys are let go, solo runs stop, co-op ones go on on both sides with either window minimized, landings and loads finish minimized, and the picture and the sound output change with nothing lost.

## What Changes

- **A solo run that is there after its player has gone to another window begins stopped on its menu.** Co-op runs never stop, as before.
- **A drawn player that never entered the scene frees all it made.**

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `coop-networking`: the requirement on the window's focus covers a run still loading.

## Impact

- `scenes/shell/game_shell.gd`, `scenes/art/player_look.gd`. No data, no message to other players.
- Tests: `tests/unit/test_mirando_pa_otro_lado.gd`.
