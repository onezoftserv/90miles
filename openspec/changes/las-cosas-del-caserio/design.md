# Design

## Decisions

- **D1 A coat by place.** The three houses are one scene stood three times (`el-caserio`). The scene's root names its pictures and the island tells it which place it has, north to south, so every peer sees the same street with nothing rolled or sent.
- **D2 The middle house keeps the picture it had.** `SetPieceLook` (`la-balsa-en-la-sala`) swaps that house's picture by the raft's state and gives back the one it found; its pictures are green, so place 1 is green.
- **D3 Same frame, same windows.** The new coats are painted over the same 48×48 house: same foot, same door, same glass, so the lit windows (`hay-gente`) need nothing.
- **D4 The dock is a wreck and lies flat.** Nobody can walk on the bay's cells, so a sound pier would promise a floor that is not there. It is drawn with the ground's flat pieces, under a swimmer. It is five tiles long: at high tide three and a half stand in the water, at low tide two and a half.
- **D5 Things are part of the people.** What the figures brought is a list beside theirs in the same look, sorted by the foot like them, and it goes when they go. A piece of the simulation would need a cell, a collision and a sync for something nobody can use.
- **D6 The lighthouse keeps its own ladder**: there it lies at the water's edge with the keeper's boat tied to it, which is what it was drawn for.

## Rejected

- Colouring the houses with a shader tint: the zinc, the door and the net would turn blue too, and a thatched roof is what tells one house from another at a glance.
- Letting a player take a jug from the queue: that is a rule, not art.

## Reference games

The clones in `reference/` are not on the machine this was built on and no page was looked up. It is scenery and no rule moves, so nothing is borrowed; `el-caserio`, `la-boda` and `la-cola` hold what the reference games gave to the village and its set pieces.
