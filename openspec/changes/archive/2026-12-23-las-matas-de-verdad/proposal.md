## Why

The owner asked for a full pass over the art, sizes included, and trees are what they see first. A palm was 32×48, a person and a half tall, and so were the mangroves and the grove of casuarinas. The mango and the manchineel, which people shelter under, were as tall as a person. `docs/ART_RULES.md` now says a palm is three people tall. This change draws the trees and plants to that rule.

## What Changes

- **Palms.** Three looks of 80×88, about three people tall, each on a slim, ringed trunk that leans its own way, with a full crown of long arching fronds in light and shade, a bunch of green coconuts one can count, and a gull's nest with three eggs that reads as a nest.
- **Trees.** Three red mangroves on real prop roots, a dead one, an almácigo and a mahogany, 67 to 72 px tall. Shrubs of 31 to 56 px: sea grape, guano palm, hibiscus and buttonwood. Twelve low plants that nobody takes for a find. The casuarina grove, the keeper's mango, the manchineel and the straw militiaman, all new and at the size of the people beside them.
- **What hangs on a palm goes with its crown.** Every look says where its crown is, and the coconuts, the nest and the perched gull go there. The gull glides down from the crown instead of jumping.
- **Nobody is lost behind a palm.** Palms and the manchineel turn see-through round whoever stands behind them, as the growth's trees do. A gull in its nest opens with the crown.
- **A crown's shade.** A soft shade two tiles wide lies under every palm and tree.
- **A painter.** `tools/art/plants.py` paints all of it from no pack. The last frond taken from an outside pack leaves the game, and its courtesy line with it.

## Impact

- Specs: `art-pass`.
- Code: `structure_look.gd`, `structure_art_data.gd`, `creature_look.gd`, `creature_art_entry.gd`, `palm_wind.gd`, `see_through.gd`, `growth_view.gd`, `growth_rule.gd`, `terrain_paint.gd`. Tools: `plants.py`, and an option `--only` in `structures.py` and `creatures.py`.
- Looks only: every trunk stands where it stood on its one tile, and climbing, hiding, shade and the gulls' reach are as they were. One handmade layout changes: on the secret cay the embers and the cigar stub move three and one tiles east, out from under the crown, and the two cells they lie on are sand instead of scrub.
