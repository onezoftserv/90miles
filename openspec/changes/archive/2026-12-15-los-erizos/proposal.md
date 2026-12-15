# Proposal: los-erizos

## Why

The tire sandals could be worn and did nothing: their whole point ("Ni el erizo, ni la raya, ni las hormigas") lives on creatures that did not exist, and the tire they are made of had no source either (`test_item_sources.gd` WAITS_ON: sandals and tire). The bestiary's sea urchin field (BESTIARY 18: reef flats, a cluster, damage and bleeding per step, "Sandals (craft: tire + rope) or the long way") is the smallest of those creatures and the one the sandals' text names first.

## What Changes

- **A field of urchins (`erizos`).** A new creature with the bestiary's `static_hazard` behaviour: it sits in the reef shallows (2 to 3 fields an island, one more from stage 4), never moves, and pricks whoever stands or wades on it: 5 damage and bleeding, then it bristles 3 s, during which that player is not pricked again. A swimmer passes over it. It can be struck and broken (3 health). It has its sight line, description and hint like every creature.
- **`StaticHazard` brain** (`scripts/ai/static_hazard.gd`), found by its behaviour name like every brain.
- **Worn-item counters run.** `CreatureCounterData` ITEM_WORN → NEGATE had no reader; `CreatureWorld.wears_negator` reads it (worn, not carried). The urchins carry the sandals' counter, so the immunity lives on the creature (ITEMS.md).
- **Sandals from a tire and a rope.** A bench recipe `chancletas`: tire + rope, with a blade, 12 s. Ramón sells one old tire a run.
- **Art.** `erizos.png`: four 16×16 hand frames (three urchins, idle swaying and bristling), built through `tools/art/creatures.py`; `erizos_frames.tres` (`idle`, `prick`); its CreatureArt entry (no shadow, under the water).

## Capabilities

### Modified Capabilities
- `creatures-ai`: ADDED "Static hazard: the urchin field" and "Worn gear negates a creature".
- `crafting-inventory`: ADDED "Tire sandals are made at the bench".

## Impact

- Data: `creatures/erizos.tres`; `recipes/chancletas.tres`; `npc_trader_ramon.tres` (`goma`); `assets/art/creatures/erizos.png`, `erizos_frames.tres`, `creature_art.tres`, `License.txt`; `tools/art/creature_sheets.json`, `tools/art/fixes/creatures/erizos.png`.
- Code: `StaticHazard`; `CreatureWorld.wears_negator`.
- Tests: `test_los_erizos.gd`, `test_los_erizos_solo.gd` (1 player, offline, through the shell to a reef); re-pinned `test_craft_list.gd`, `test_item_sources.gd`; `tools/art/test_creatures.py` (the sheet list).

## Out of scope

- The stingray and the fire ants (the sandals' other counters) and coral cuts.
- Reef-flat terrain: the generator lays none, so the urchins sit in the shallows.
