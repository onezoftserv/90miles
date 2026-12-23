## Why

Playing as somebody new, the hut showed the player lying in its hammock, under its roof, and the game burned them, told them there was no siesta in the sun and rained on them. The hut's picture grew to a whole house, and only one row of the ground it hides was shade, open to the rain. The same held for every house, the hotel, the kiosk and the bus stop. And a newcomer who gets hot walks to the nearest palm, which gives no shade by design, and nothing says so.

## What Changes

- Wherever a building's picture shows a person inside it, they are under a roof: no sun, no rain, a siesta, the wait for the dark and the night with no fire, and shelter from the hurricane. On every island with a building, the shore that the low tide dries under one included. Beside a building, where they are drawn outside, they are outside.
- The sea is never inside: where the tide or the surge comes in there is no roof, and whoever rests there gets up.
- Nothing else reads that ground, so every seed's island stands as it stood.
- Whoever gets hot beside a palm says, once a run, that a palm gives coconuts and no shade.
- The lady of the coast cay sends people under a roof instead of "into the shade", and saves them a patch of sand and not a shade, since she says it beside a palm.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `survival-meters`: the ground a building's picture shows as its inside is under its roof.
- `ui-shell`: a palm is no roof.

## Impact

`island_layout.gd`, `grid_terrain.gd`, `terrain_query.gd`, `tide_keeper.gd`, `npc_placement.gd` (one shared constant), `rest_keeper.gd`, `player.gd`, `sandbar_island.gd`, `rain_overlay.gd`, `storm_overlay.gd`, `meter_voices.gd`, `palm.gd`; a field on `PoiData` and `ParajeData` with its value on nine buildings; `roof_back_rows` leaves the three hand-drawn layouts; two dialogue resources. No network message, save or layout text changes: every peer works the ground out from the island's text.
