# un-barco-a-la-vista: somebody says there is a ship

## Why

Landing on the shipwreck reef as a first-time player (2026-12-22): rock, a scrap of beach, a few palms. The freighter, with the chest, the outboard, the galley and the camp, lies two or three screens to the east, and nothing at the landing says so but the island's name on the map page. A player who walks round the west shore, builds the raft and leaves never learns what this island was.

The eight special faces an island can have are each announced by the player's own voice on landing ("Mira eso: un hoyo azul en el medio del cayo..."). The biggest thing in the whole run was not, because only a chain's variants could carry a line.

The bubble also left too soon: 4 s for any line, when the libreta gives a text of this length 7 to 8.

## What Changes

- A chain may carry a landing line of its own, said on its standard island as a variant's is on the variant. The shipwreck reef has one: "Allá pa'l este se ve un carguero trepa'o en el arrecife. Ahí adentro algo bueno tiene que quedar."
- A variant still says its own line, or none: it never says the standard island's.
- No other chain gets a line.
- A landing line, any island's, shows for its reading time (the libreta's own, never under the 4 s it had).

## Capabilities

### Modified Requirements

- `ui-shell`: "Telling a chain variant".

### New Requirements

- `ui-shell`: "A landing line can be read".

## Impact

- `game/scripts/data/chain_data.gd` (`landing_line_es`, `landing_line_en`), `game/scripts/levels/generation/chain_variants.gd` (`landing_line`), `game/scenes/ui/variant_watch.gd`, `game/resources/chains/wreck_freighter.tres`.
- Drawing only: each peer reads its own island; nothing is sent and nothing generated changes.
