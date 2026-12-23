## Why

The yacht graveyard is the one island a party chooses by looking: six boats, three dives, and what each holds is read off its deck. The six were 48×32, no longer than three people lying down, and at that size a surfboard was four pixels wide and the owner's motor yacht was smaller than his dinghy would be. The owner asked for a full pass over the art, "even the pixel art decisions and sizes", and every other boat has just been drawn at the size of the people who ride it.

## What Changes

- **Six yachts at people's size.** Each is drawn again in a 112×96 frame, shut and forced open: the *Miss Hialeah* on her side with her mast snapped, the *Dulce Vida* down by the stern under her striped awning, the *Segunda Hipoteca* grey and rusty under her net boom, the green *Viento Prestao* with her sail furled, the *Pulmón Libre* low and flat with her rack of tanks, and the *Cero Impuestos*, the biggest, bow to the sky.
- **What it holds is plain from the shore.** The surfboard is as tall as a person, the toolbox as wide as one, the tanks stand in their rack.
- **They lie in the water as every boat does**: cut at the water line with the ripple on it, and see-through round whoever swims behind.
- **The dive reaches the hull that is drawn.** A dive works at the hatch from 2.5 tiles instead of 1.5, so a player beside the bow or the stern is beside the yacht.
- **A painter for them.** `tools/art/yachts.py` uses the hulls, rails and gear of `boats.py`.

## Impact

- Specs: `art-pass`, `island-generation`.
- Code: `sunken_vault_look.gd`, `sunken_vault_data.gd`; tools `yachts.py`, `structure_sheets.json`.
- Berths, goods, picks and the time of a dive do not change.
