# Design: la-aguaviva

## References

- **Don't Starve Together** (wiki "Jellyfish" and "Rainbow Jellyfish"; mirror `prefabs/jellyfish.lua`, `brains/jellyfishbrain.lua`): drifts aimlessly in the water, does not attack, stings (damage) whoever attacks it without protection. Borrowed: wandering drift, harmless unless touched, the bare-hand sting. Rejected: catching it alive (no net item yet).
- **Shattered Pixel Dungeon** `levels/traps/Trap.java` and `actors/mobs/Piranha.java`: traps that trigger on contact; a creature bound to water. Borrowed: a contact trigger and water-only movement.
- **Brogue CE** `Monsters.c` (the eel's `DF_` submerged movement, `MONST_RESTRICTED_TO_LIQUID`): a monster that cannot leave its liquid. Borrowed: `can_stand` is water only.
- **DCSS** `mon-act.cc` (stationary and wandering monsters, `MONS_JELLYFISH`-like `M_NO_EXP_GAIN` drifters): a wander with no target. Borrowed: wander without a target.

## Decisions

- **Contact, not sight.** It has no senses; a touch is distance under `attack_range_tiles` with the player in water or swimming. Crouching does not help, looking does.
- **Rest after a sting** so the stung player can step away and is not stung every frame.
- **Push on a hit**: the heading turns away from the striker at four times its speed for 2 s, so a spear clears a path without killing.
- **STUNG** already existed in `DataEnums.Status` with no rule; this change gives it a duration and the thirst factor in `SurvivalMeters.tick`, and the HUD a row.
