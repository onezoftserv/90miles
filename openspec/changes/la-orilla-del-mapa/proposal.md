# la-orilla-del-mapa: nobody leaves the picture

## Why
Seen with two real windows on the storm key (2026-12-23): the hurricane's wind took both players west, past the side of the map. The camera stops at the map's edge and the players did not, so each looked at an empty sea with their own player somewhere off the screen, losing health, with no way to tell how far to swim back. The same happens to one player alone on any island who swims out on a calm day.

## What Changes
- A body's own steps (strokes, the current, the wind) stop half a tile short of the edge of the ground its camera is held to: the island, or a crossing's sea.
- A captive in the soldiers' boat, who is carried and does not swim, goes where the boat goes, as before.

## Capabilities
### Modified Capabilities
- `player-movement`: the edge of the map holds the player.

## Impact
`PlayerBody.hold_inside` and `room`, called where the camera's limits were set (`IslandArrival.fit_camera`, `Crossing._bind_body`). The host and the client that predicts its own player take the same edge from the same ground. Works the same for 1 player offline.
