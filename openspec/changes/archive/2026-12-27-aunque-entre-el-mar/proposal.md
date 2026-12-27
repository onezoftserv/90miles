# Under a roof, even if the sea comes in

## Why
`techo-que-tape` led the storm's goal to a roof that stays dry. A second reader held its words against the game (2026-12-23) and found the hurricane still told a player the wrong thing in four places:

- Only the nine roofed cells of the rental shack shelter with the sea on them. Whoever stood in the back of it read "Aguanta aquí" until the first wet, and then "Busca techo" and a way across the open to the hotel, with the nearest roof two steps away.
- Rest still took the beached car for a roof. It offered a siesta or the night there while the hurricane blew, and the wind dragged the sleeper off.
- Whoever lay in the shack was woken by the sea with "Aquí afuera el viento te lleva", under a roof that shelters, while the goal said to stay.
- A pit on the beach read "Aguanta aquí" until the sea filled it, though the goal knew that it would.

## What changes
- **Once it blows, any roof will do.** Whoever is under one stays, wet feet and all. Whoever is out goes to the nearest, sea on its floor or not. A pit or a back room that the surge will fill is no refuge.
- **Nobody lies down in the wind**, by the car or by a fire in the open: the rest is refused with the line that says why, and whoever was lying there gets up. In a pit that the sea will fill nothing offers to lie down either, for the goal is leading out of it.
- **Woken by the sea under a roof**, the player reads about the water and is not told to go and look for a roof.
- The texts say what the car's shade still does: it hides from patrols and lets a player sleep on a night with no storm.

## Impact
- Specs: `ui-shell` (the storm's goal), `survival-meters` (one added, "Shade with no roof" modified).
- Code: `Objective`, `RestKeeper`; comments in `PoiData`, `GridTerrain`, `TerrainQuery`; a sentence of `docs/ISLANDS.md`.
- No number changes and no island does.
