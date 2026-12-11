# Design: las-picuas

## References

- **Don't Starve Together** (wiki "Hound", "Hound Attack"; mirror `brains/houndbrain.lua`): packs of fast, weak attackers that rush and back off. Borrowed: dart, bite, back off, dart again; many weak bodies. Rejected: timed waves (the school is a place, not a clock).
- **Brogue CE** `Monsters.c` jackals (`MA_ATTACKS_PENETRATE`-free pack rushers) and `MONST_FLEES_NEAR_DEATH`, `monstersFlee`: packs that rush and flee together. Borrowed: the school breaks together.
- **Shattered Pixel Dungeon** `actors/mobs/Piranha.java`: fast biters that live only in water and die out of it. Borrowed: water only (`can_stand`).
- **DCSS** `mon-behv.cc` band leaders and `mon-gear.cc` (monsters wanting items): bands spawn together; some monsters go for items. Borrowed: spawned as a band; drawn to an item tag.

## Decisions

- **Shiny is an item tag** (SHINY already exists on the mirror, lure, broken bottle, sunglasses and coin), so new shiny items need no code.
- **Decoy before quarry**: a shiny thing in the water within sight wins over any player, so throwing one away always works.
- **Group spawn** lives in `CreatureSpawner._offshore_spots` and only runs for rules with `group_radius_tiles` above 0, so every other creature's spots (and the shared dice) are unchanged.
- **Breaking** counts kills of its kind in the island's run record since the fish came, so a school breaks the same way whoever kills.
