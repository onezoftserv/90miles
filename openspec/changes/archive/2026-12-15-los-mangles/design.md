# Design: los-mangles

## Decisions

- **One cell of roots, as data.** The rim is the first row of mangrove beside the water, like the beach band (one row of shallows beside the sand). `mangrove_flood_tiles` widens it.
- **Shallows, not a new terrain.** Flooded roots are wading water: the same rules as any shallows (you wade, you are not hidden in the roots, nothing is built). A new "flooded mangrove" kind would need art and rules everywhere for a few cells.
- **High tide floods, low tide uncovers.** This is the opposite of the beach band, which uncovers sand at low tide. Both follow the same clock. The king tide holds the rim under too.
- **Dry where things stand.** What lies on the island, the POIs and the skiff's start keep the cells round them dry, so no pick-up ends in water and El Viejo's skiff does not move. Sightings are still placed on the drawn ground, and the rim is mangrove there, so no boat sits on roots.

## Reference games

- Don't Starve Together (wiki page "Flooding", Shipwrecked "Tidal Marsh"): tidal ground that floods and drains. Borrowed: ground that changes with the water level. Nothing else.
- Brogue CE: deep and shallow water that a flood trap raises and lets fall (`DF_FLOOD`, `DEEP_WATER` and `SHALLOW_WATER` spreading). Borrowed: shallow water spreading over the edge and draining back.
- Shattered Pixel Dungeon: water tiles, no tide. Ideas only.
- DCSS: shallow water slows and hinders. Already how shallows work here; nothing new taken.
