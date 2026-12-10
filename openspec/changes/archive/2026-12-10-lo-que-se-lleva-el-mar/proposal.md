# Proposal: lo-que-se-lleva-el-mar

## Why

Falling off the raft costs 10 energy and a 3 s climb, and nothing else. The study's row for this idea ("Lo que se lleva el mar": chase what you dropped or climb back aboard) asks for a second, sharper cost that is also a choice: the thing in your hand goes into the water with you and floats away for a few seconds. A swimmer then decides between the item and the deck, with the shark, the leak and the paddle all waiting.

## What Changes

- **The held item drops.** A rider who goes from a deck into the water (a squall, a shark's dump, a swell, a broken vessel, or walking off the edge) lets go of the item in their hand (`held_slot`): the whole stack leaves their inventory and floats.
- **It floats astern, in their lane, for about 6 s.** It lands 1.25 tiles astern of the deck in the lane the rider fell in, falls 0.2 tiles a second further astern, blinks through its last 2 s and then sinks for good.
- **Chase it or climb back.** A swimmer who touches it (within 0.6 tiles) has it back, as worn and as fresh as it was. Climbing back aboard is still the 3 s hold at the deck's edge; there is not time for both from far away.
- **A mate can save it.** A rider aboard at the stern fishes it out with a 0.5 s hold while it floats within an arm's length; that takes about the first second and a half. This press outranks pulling the swimmer, who can still be pulled after.
- **What never drops.** Keepsakes (by class, category or tag) and any item whose data sets `kept_overboard` (the knife).
- **Lines.** The rider reads "¡Se te fue! Búscalo a nado o súbete." when it goes and "Se lo llevó el mar." if it sinks.

## Solo

Every rule is a one-player rule: the lone rider drops, chases by swimming, or climbs back. The mate's fish-out is a bonus for a party, not a requirement; solo simply has no second pair of hands at the stern. Riders of a swimmers' route start in the water and drop nothing. Tests run with exactly 1 player offline (`test_lo_que_se_lleva_el_mar.gd`) plus host and client (`test_crossing_sea_changes_net.gd`).

## Numbers (provisional, all data: `game/resources/overboard_tuning.tres`)

| What | Value |
| --- | --- |
| Afloat | 6 s, blinking the last 2 s |
| Lands | 1.25 tiles astern of the deck, in the rider's lane |
| Drift | 0.2 tiles/s astern |
| Swimmer's touch | 0.6 tiles |
| Mate's fish-out | 0.5 s hold, point 0.5 tiles nearer the deck, priority 4 |
| Never drops | keepsakes; `kept_overboard` (knife) |

## Calls made without the owner (review after playing)

1. The whole stack in the hand drops, not one unit.
2. Walking off the deck on purpose also drops the held item (a fall is a fall).
3. An empty hand loses nothing; nothing else in the inventory is ever at risk.
4. The mate's fish-out outranks the pull handle for the moment it is offered.
5. No sound; the dropped item is its own icon bobbing, with no new art.
