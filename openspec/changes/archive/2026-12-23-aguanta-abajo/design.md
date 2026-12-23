# Design

## D1. Where it lives
`DiveWatch` already writes the news of the counted dives on the notice row. It now also looks at its own viewer: whether they swim over the hole of a `HoleDive` that has not given its prize, or over a hatch of `SunkenVaults` that is still shut. Both already answer `in_reach`, so the hint shows exactly where a dive would work. Nothing is sent.

## D2. When it stops
The first line is said every 12 s at most and only until a dive has worked on the island, by anybody: after that the count itself ("un tirón más, 1 de 3") teaches. The second is said each time, because it answers a press.

## Alternatives
- A ring over the head as for holds ashore: rejected, the breath bar is already there while diving, and two gauges for one button are hard to read.
- A dive that counts on a tap: rejected, the breath spent is the price of what lies below.

## Reference games
- Shattered Pixel Dungeon says why an action did nothing at the moment it is refused (`Wand.tryToZap`, which logs that it fizzled). Borrowed as an idea: the short dive answers.
- Brogue CE names what the player stands over as they step on it (`updateFlavorText` in `Time.c`, `tileFlavor` in `Movement.c`). Borrowed as an idea: the hint belongs to the place.
- DCSS: nothing to borrow, its deep water is a wall for most characters.
- Don't Starve Together (wiki, "Underwater Salvageables"): what lies under water is brought up with a tool from a boat, and the action names itself over the spot. Borrowed: name the action at the spot.

## Alone and together
The same for a player alone, who sees it on the same row. With friends each peer reads its own.
