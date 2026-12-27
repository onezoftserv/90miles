# A roof that covers

## Why
Played as a beginner, alone, in Spanish and in English side by side (2026-12-23), the hurricane at the half-built hotel. A minute before it comes in the goal reads "Busca techo al este" ("Find a roof: east"). It led to the beached almendrón: a convertible with no top, at the water's edge. The game counted its nine cells of shade as a roof, so the player stood in the open under the worst storm of the run, unhurt, while the sea came up to their knees, the goal said "Aguanta aquí a que pase" and the storm's bar said "Sube el mar: lejos de la orilla". Once the car was on the screen the arrow went away, so nothing said which of the things in sight was meant.

Measured on 25 generated hotels: 13 have the car and 18 the rental shack, both near the shore, and the surge (three rings of land) reached at least one of their cells every time. On 24 of the 25 there was one or the other to take the goal from the hotel itself, whose floor is never nearer than four tiles to the water.

## What changes
- **Shade is not a roof.** A place's data may say that what shades its cells is open to the sky (`PoiData.open_to_sky`). The beached almendrón's is. Whoever is there is out of the sun, as before, and in the rain, the wind and the lightning.
- **The goal leads to a roof that stays dry.** The storm's goal passes over any cover that the surge has taken or will take. If it will take them all, it names the nearest. Once the storm blows, whoever is under a roof stays under it, wet feet and all, and whoever is out goes to the nearest one.
- **Nobody lies down in the wind.** Lying by the car, or by a fire in the open, is refused while the hurricane blows, with the line that says why. Whoever the sea wakes under a roof is no longer told to go and look for one.
- **The arrow stands over that roof.** With it on the screen, the arrow points down at it from right above, in place of going away.

## Impact
- Specs: `survival-meters` (two added), `ui-shell` (the objective and the arrow in the hurricane, modified).
- Code: `GridTerrain`, `TideKeeper`, `Objective`, `RestKeeper`, `SiteArrow`, `PoiData`, one line of data.
- No island changes: what is laid, grown or dressed still reads the car's cells as before.
- Harder in one place: the car no longer keeps the hurricane off. The hotel and the family's house still do, and so does a pit.
