## Why

The owner asked for a full pass over the art, looking at each thing by itself. Looking at whole islands, one fault of the ground was on 74 of 115: wherever a ground is one tile wide, it was drawn as a row of round islets. On the last bar, two tides in, the way to the raft was a string of separate dots in the sea. Between the scrub and the rock, on 54 islands, rock lay as rows of round grey paving stones that nobody had laid. Round the blue hole, the rim was a necklace. In the mangrove, the mud broke up into brown dots in the sea.

## What Changes

- **Ground one tile wide is drawn as a strip.** A tile whose neighbour is of its ground, but has no whole corner in common with it, takes a thin piece: its own tile with an arm to that neighbour. The sand has them, with its foam, and so do the rock, the shingle, the cliff, the hammock, the mud and the buoy's deck.
- **A strip keeps its edge.** The sand its wet lip, the rock its lit lip and its face over the water, the foam its line along both sides and none across, and at the top of a wave its middle stays dry.
- **A lone tile is still an islet, and a row of bushes still a row of bushes.** The scrub has no thin pieces on purpose.
- **A tide pool on the reef has a rim of stones.** It had the sandbar's rim of wet sand, and stood on the sea beside the rock like a hoop.

## Impact

- Specs: `art-pass`.
- Code: `terrain_art.gd`, `terrain_art_data.gd`, `shore_rule.gd`, `terrain_paint.gd`, the three tile sets; tools `ground.py`, `terrain.py`, `monte.py`, `terrain_tiles.json`.
- Looks only: no cell, step, tide or roll changes. The tile set loads in about 35 ms instead of 16, once.
