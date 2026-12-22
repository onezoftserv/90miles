# Design

## Decisions

- **D1 The picture is as wide as the rule.** The spout's ring of spray is 48 px, its three-tile lane; the mat is 80 px, its five tiles. What a player steers clear of is what hits.
- **D2 The foot is the beat.** The spout stands with the middle of its ring on the beat's point, 78 px down an 88 px frame, so the column rises off the place that hurts and never seems to reach the raft before it does.
- **D3 Behind, then before.** The hazards are drawn under the deck, which is right for a rock and for a mat. A column taller than the raft must pass in front once its foot is south of the deck's middle, so the spouts there are drawn by a child node over the vessel and its riders. A bubble and the notices still draw over it.
- **D4 A shape by its place in the plan.** Which mat a beat wears comes from its index in the plan every peer already has. Nothing is rolled or sent.
- **D5 No pure white.** The foam uses the two greys the rock's collar uses: `#ffffff` on the water belongs to the shark's fin.
- **D6 The bubble counts its own rows.** The label only knows its rows a frame after it gets its width, and until then keeps the height its words took at the scene's own 96 px. Measured: 2 rows were given 28 px where 18 do, 5 rows 78 for 48, 8 rows 128 for 78. The bubble now asks the font how many rows the words take at the final width and is that tall, with the 4 px the one-row bubble always had for the accent on a capital.

## Rejected

- Waiting a frame and shrinking the bubble: it would open wrong and jump, and bubbles that stack ("Speech bubbles keep clear of each other") would be placed by the wrong size.
- A shader for the column: six frames say the same in the game's own pixels, and cost nothing to draw.

## Reference games

The clones in `reference/` are not on the machine this was built on and no page was looked up. No rule moves, so nothing is borrowed; `la-tromba` and `el-sargazo` hold what the reference games gave to the two hazards.
