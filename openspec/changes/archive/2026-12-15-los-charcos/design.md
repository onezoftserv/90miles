# Design: los-charcos

## Decisions

- **A crab, not a creature.** The pool leaves a raw crab to pick up, the same item a beach crab gives, not a live crab that pinches. It is food that needs cooking (raw is 30% poison), so it is a small reward for walking the shore at low tide.
- **Its own number, low.** 0.2 per pool per low tide. The sandbar has 3 drawn pools (dressings add a few), and the tide is low twice a day, so a party watching the shore finds about one crab per day. The chance lives in `TideTuning` for the difficulty pass.
- **One per pool, back at high tide.** A pool still holding a crab gets no second one, and the high tide takes back what is left, so crabs never pile up while the party waits on the raft.
- **The king tide holds them.** While the king tide is in, the low tide uncovers nothing, so pools get nothing.
- **Own dice.** The cave cache rolls from the keeper's dice when it is opened. The pools use a second generator so the cache's contents for a seed stay the same.

## Reference games

- Don't Starve Together (wiki page "Tidal Pool"): pools on the shore with fish and frogs nearby. Borrowed: the pool is a place to find food. Nothing else.
- Brogue CE: items generated on the level at set points (`populateItems`). Considered: a one-time roll at generation. Rejected: the point is that the pool follows the tide, so it rolls at each low tide.
- Shattered Pixel Dungeon: plants that regrow seeds over time (`Plant`, `Sungrass`). Borrowed: a spot that gives again after a while, one at a time.
- DCSS: no tide; ideas only.
