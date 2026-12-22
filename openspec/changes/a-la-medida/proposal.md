## Why

The owner asked for a full pass over the art, "even the pixel art decisions and sizes". The sizes were wrong where they matter most to a place: a house was 48×48 beside a person 28 px tall, its door reached their chest, the lighthouse was shorter than three people and the hotel no taller than a shed. Islands read as toys left on the sand.

## What Changes

- **Buildings at people's size.** Every building is drawn again beside a grown person and by the page of rules: the family's house, the village's in five coats and states, the keeper's house lived in and shut, the lighthouse lit and dark, the hotel, the watch post, the sandbar's hut, the camp's tarp, the rental kiosk and the hideout. Doors take a person; the lighthouse is six people high.
- **A painter for them.** `tools/art/houses.py` draws walls of boards, plaster, block, tin, tile and thatch roofs, doors, windows, posts and wires from code in the master palette, so a new house is a few lines and never a scaled copy.
- **A porch under every roof.** The roofed three by three cells before a house get a floor of their own: planks, worn tiles or cement.
- **Nobody is lost behind a building.** A picture taller than a person goes see-through round each player, creature, person and pick-up behind it, with the shader the trees already use.
- **Who lives in a house stands before it.** Caridad, Rosita and the rest were placed on the first free cell round the house, which is now behind its wall; a person is never stood on ground a building hides.

## Impact

- Specs: `art-pass`, `npcs-dialogue`, `island-generation`.
- Code: `see_through.gd` and its shader, `growth_view.gd`, `decor_view.gd`, `faro_tower.gd`, `shadow.gd`, `sandbar_island.gd`, `npc_placement.gd`; tools `houses.py`, `structures.py`.
- No cell, roof, wall or route moves. The people of a house stand a few cells from where they stood.
