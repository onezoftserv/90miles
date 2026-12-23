## What was wrong

`NightThief` walks on `CreatureNav.land`, which is "anything but deep water". `cada-cual-en-su-cubierta` gave it ground to shun (the ship's plates), and nobody named the water there. The chase did end at the water (`CreatureBrain.out_of_reach`), so a crab went home when its player got wet, and another that had wandered in was waiting there. `_pinch` asked how far the player was and not where they stood.

## Reference games

- **Brogue CE** (`Monsters.c`, `monsterAvoids`): each monster has terrain it will not step on, asked for every step, and one standing on it gets off first. Borrowed: the shunned ground, and wading out.
- **Shattered Pixel Dungeon** (`actors/mobs/Piranha.java`): a fish lives in the water and only there, so a step out of it is always safe. Borrowed, the other way round.
- **DCSS** (`mon-place.cc`, `monster_habitable_grid`): what grids a monster may stand on is its species' data. Borrowed: ours is in `land_crab.tres`.
- **Don't Starve Together** (wiki, "Ocean", "Spider"): most mobs of the land stop at the shore, and players use it. Borrowed.

## Decisions

1. **Data, not a rule for crabs:** SHALLOWS, BRACKISH and DEEP join the plates in `shunned_terrain`. Food lying in the water is let be for the same reason, as the raid does.
2. **No pinch across the water's edge.** Ankle-deep beside a crab on the sand was still in reach. The advice says "into the water", not "three steps into the water".
3. **The tide:** the grid follows it (`CreatureNav.set_tide_cell`), so a crab may find itself on a cell it may not stand on, where no path starts. It then may wade over the land grid to the nearest cell of its own within 8 tiles, and does nothing else until it is there.
4. **The rats are left alone:** nobody is told to flee a rat into the hold's water.

## What it does to the numbers

No number of the raid, of a pinch or of hunger is touched. The careful bot alone, seeds 1 to 40, on the same tree with and without this change (main 4e33d62b): it lands 35 of 40 before and 34 of 40 after. Most runs differ in something, because a crab that turns back at the water's edge walks another way and the dice after it fall anew; two seeds that landed no longer do (hunger and thirst on island 5) and one that did not now does, which is what two draws of forty look like. The bot already kept away from the beach at night, so the ones it helps are players who do what the notice says.

## Solo

Every test is one player offline.
