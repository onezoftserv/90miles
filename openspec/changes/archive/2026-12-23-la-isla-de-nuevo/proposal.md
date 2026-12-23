## Why

The owner asked for a full pass over the art, "looking at each thing by itself, ... even the pixel art decisions and sizes". The ground and the water fill most of every screen, and they were the weakest drawing in the game: one 16 px tile repeated, flat sand, bushes that read as cabbages in rows, a sea of one tone with the shallows as a pale stripe.

## What Changes

- **Drawing rules.** `docs/ART_RULES.md` holds the decisions of the whole pass: picture, grid, tile, people and item sizes (kept, with the reason for each), how big a door, a house, a palm and a boat are beside a person, light, outlines, colours.
- **Ground painted on the world.** The tile sheets hold shapes with one flat key colour inside. A shader paints a 64×64 fill there by the world's position, with a second look in broad soft patches, so no ground shows its grid. Fifteen grounds, all drawn new: beach, dune, bush, meadow, hammock, leaf litter, mud, rock, shingle, cliff, pine needles, reef flat, coral, planks and steel.
- **Edges redrawn**: the sand's lip, the dune's rim, hedges with leaves, lone bushes, the rock's lit lip and face, black water, soil and pebbles inland.
- **A sea with depth.** Five bands from the lagoon to the deep in brighter blues, a finer 64 px water, calm patches that drift with it, and a wash that breaks and runs up the sand.
- **Palette.** Eleven near-double sea colours leave, fourteen come in for the sea, the sand and the limestone. The pictures that used the old ones move to the nearest new one.

## Impact

- Specs: `art-pass`.
- Code: `ground.gdshader`, `world_sea.gdshader`, `sea_mask.gd`, `terrain_paint.gd`, `terrain_view.gd`, `crossing_sea.gd`, `player_look.gd`; tools `ground.py`, `paint.py`, `terrain.py`.
- Looks only: no cell, edge, depth or rule of play moves. No pack is needed to build the ground any more.
