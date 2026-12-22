# Design

## Decisions

- **D1 The wave is a picture, not a wall of water.** From above, a swell is a line of foam with a dark face. A stretch of 96 px joins on to itself; the sea's height is filled with copies of it, and four frames move the foam. The picture is mirrored for a swell from the east.
- **D2 It still marks the time.** The lip stands where the old line stood at every moment, so whoever learned when to take hold of the lashings loses nothing. The three arrows ahead of it stay.
- **D3 It does not stop at the raft.** The line used to vanish as it landed, when the raft was shoved. Now it goes on the way it was going, under the deck, and fades in 1.8 s: it is seen to be what did the shoving. Only this peer's look keeps that clock; the host's swell is over when it lands, as before.
- **D4 The trail is 16 shapes.** Each cut cell looks at its four sides, as the cave's chamber does (`el-farallon`), so a path reads as one path. A second row has the same shapes with other marks, by the cell, so every peer draws the same.
- **D5 The mud is the brown of the mangrove's own roots**, from the master palette, whole and not see-through: the old squares were half clear and sank into the new ground.
- **D6 The trail's picture is data**, in `trocha_tuning.tres`, where its colours were.

## Rejected

- Raising the raft on the swell: the deck is where players stand and aim, and moving it for a look would move their feet.
- Letting the trail cut the roots' picture back in the cells beside it: a cell that hides a player must look like one.

## Reference games

The clones in `reference/` are not on the machine this was built on and no page was looked up. No rule moves, so nothing is borrowed; `el-golpe-de-mar` and `la-trocha-y-el-alicate` hold what the reference games gave to each.
