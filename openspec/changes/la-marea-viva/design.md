# Design: la-marea-viva

## Decisions

- **A run flag plus the shared clock.** Like the red tide (`la-marea-roja`), the full moon is a run flag the host sets as the sandbar lays its pick-ups; every peer's tide keeper reads it with the clock it already shares, so every peer floods the same cells at the same second with nothing new sent. The run seed rolls it, so seed 0 (the islands as drawn, the tests' runs) never floods.
- **When: midday to dusk, every day of the stay.** The bestiary says half a day. The sandbar's tide turns at 90, 270, 450 and 630 s; the king tide joins the 270 high water to the 630 one by holding back the 450 low: 360 s, half of the 720 s day. It comes by day so it is seen, and the existing tide warning (the mark's ticks, 45 s) plus one spoken line warn first. A party that leaves the sandbar early never meets it, which is fine: it punishes camping on the sand, not passing through.
- **What stays dry.** "Hang everything in the palms; climb" becomes the ground within one tile of a palm, the hut, the bench, the raft's site, the chest, the drinking spots and the tide pools. Those are the places a balsero would carry things to, and they keep the bench, the raft and water usable. Players on flooded cells simply wade (shallows), so nobody drowns or is stranded, solo included.
- **What washes away.** Pick-ups on flooded cells and a pit's stash, once, as it comes in. Built structures (fires, shelters) are not touched: the bestiary names stashes, and losing a fire to the tide would be a second rule to learn.
- **The keeper paints it.** The tide keeper already owns the live ground, the creatures' grids and the redraw, so the flood is a second layer it paints (`flood` cells) rather than a new node.

## Reference games

- DCSS: the Shoals' tide (`dgn-shoals.cc`, `shoals_apply_tides`): the level's water rises and falls over shallow ground on a clock, and items on flooded ground are carried. Borrowed: a timed flood over the low ground with the high ground as refuge.
- Brogue CE: deep water makes the player drop items that drift away (`checkForMissingKeys`, `T_IS_DEEP_WATER` item swept in `updateEnvironment`). Borrowed: the water takes what is left on it. Rejected: losing what is carried; here only what lies on the ground goes.
- Shattered Pixel Dungeon: no flooding rule; nothing borrowed.
- Don't Starve Together (wiki pages "Moon Cycle" and, from Shipwrecked, "Flood"): a full moon changes the world for a night, and puddles flood the ground in one season. Borrowed only as the idea that the moon brings a world change you plan around; nothing else.
