# Design: la-marea-baja

## Decisions

- **Refuse, don't wash.** A structure on the band could be washed away or put out at high tide instead. Refusing is clearer: the player learns the band is the sea's before spending the wood, and nothing needs syncing when the tide turns. The band is one tile wide, so the beach beside it still takes everything.
- **The king tide's ground counts all day on its run.** On a king-tide run the cay floods from midday to dusk. A fire laid there at dawn would be standing in the water by noon, so the whole flood ground is refused for the run, not just while it is wet. Runs without the flag build there freely.
- **Follow the flag both ways.** The host sets or clears the run flag in each island's `place_pickups`, after the tide keeper is made, so the keeper reads it every step and unmarks the cells when it clears.
- **King tide ground by layout.** The flag belongs to the run, but only the sandbar has flood cells, so a flag left over from the sandbar finds nothing to flood on the coast cay.
- **The creatures' grids.** The king tide's cells are pushed with the band, the chamber and the bar's drowned sand, so the same `_unstick` moves a crab off a cell that has turned to water.

## Reference games

- Don't Starve Together (wiki page "Flooding"): the puddles of the rainy season put out fires and stop some building on flooded ground. Borrowed: no building on ground the water takes. Their puddles grow and shrink over time; ours are fixed bands, so no growth.
- Brogue CE: deep water and flooding traps (`DF_FLOOD`) wash away items on the floor. Considered for structures and rejected: items wash on the king tide already (`_wash`); a structure lost to the tide with no warning would feel unfair.
- Shattered Pixel Dungeon: nothing can be placed in water. Borrowed: no placing on water, extended here to water-to-be.
- DCSS: shallow water allows most actions but not some (no reading scrolls). Ideas only; nothing taken.
