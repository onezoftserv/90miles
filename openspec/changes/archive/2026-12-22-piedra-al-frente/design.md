## Reference games

- **Brogue CE** (`playerMoves` in `Movement.c`): stepping where harm is known asks first, and a safe step says nothing. Borrowed: only what would hit is spoken of.
- **Shattered Pixel Dungeon** (`Tengu.java`, `TargetedCell`): the cells about to be hit light up a turn before. Borrowed: the warning comes with the time to act on it.
- **DCSS**: a step into a known danger is confirmed. The same idea as Brogue's.
- **Don't Starve Together** (wiki: *Boats*, *Steering Wheel*): a boat meets rocks with only the sight of them to go by. Rejected: there the sea is wide and the boat slow; here the lane has five seconds.

## Decisions

- **D1, on the course means with nobody paddling from now on.** The current pulls the vessel back to its line, so "clear" is where letting go is safe. It tells the rider when they are done.
- **D2, the way round is the shorter one that fits.** Hazards within 1.5 s are dodged together, so the reef line's two rocks send the raft through the gap, and never past its 6 tiles.
- **D3, a call like the others.** It joins `danger_line` with its time of landing, so a fin and a rock share the row by the rule that is there.
- **D4, the lookout's lines go.** They named rocks that passed wide and never a side. The mark at the edge and the 2 s stay.
- **D5, the word after a hit teaches, it does not count.** The vessel's points are on the strip.
- **Solo.** One player offline reads the same; every test plays it alone, and the crew's split is in `test_coop_hands.gd`.
