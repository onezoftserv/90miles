# Proposal: las-picuas

## Why

Fights in la-pelea are one creature at a time. Don't Starve Together's best fights are packs (hounds): many weak, fast enemies that teach you to fight in the right place or not at all. BESTIARY's barracuda school (*picúas*) is that, with a twist that ties it to items: it goes only for what shines, so what you carry into the water is a choice.

## What Changes

- **Las picúas** (`creatures/picua.tres`, `Behavior.PACK_SWARM`): 4 health, 4 damage, 4 tiles/s, 5 tiles of sight, 8 tiles of leash; a school of 4–5 per reef island (one more from stage 4).
- **`PackSwarm` brain**: MILL round the school's spot; DART at a player in the water within sight who carries a SHINY item; bite, BACK off for the attack cooldown, dart again; a SHINY item lying in the water within sight is a decoy (they mill round it and bite nobody); struck, a fish darts at the striker in the water; SCATTER for good once `flee_after_group_deaths` (3) of its kind died on the island.
- **Schools spawn together**: `CreatureSpawner` now reads `CreatureSpawnRuleData.group_radius_tiles` (it was never read): one cell, then the rest within that radius.
- Drawn from shapes (a silver fish with a streak while darting), a sight line, an apunte (its perk marks where the school mills), BESTIARY updated.

## Solo

Everything is one player's; `test_las_picuas.gd` and `test_las_picuas_solo.gd` have exactly one player.

## Calls made without the owner

1. 4–5, not 5–8: four players' scaling already adds to the count, and five fast biters on one solo player is a death sentence in the water.
2. Carried, not only held: our inventory has no "sheathed" state; leaving shiny things on the sand is the counter.
3. 4 damage without bleeding: a school's bites add up fast; bleeding would also call every shark.
4. The school breaks after 3 deaths of its kind on the island, counted from the run record.
