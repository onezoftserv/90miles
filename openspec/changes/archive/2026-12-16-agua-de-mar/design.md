# Design: agua-de-mar

## Decisions

### D1. A verb of the hand, not a station
The sea is everywhere on an island, so the cup comes from what the player holds where they stand, the same shape as `la-pesquera`'s spear and line (`HandWork`). SCOOP sits after SET in `verb_for`: a jug carries none of the other capabilities, so the order only matters for content that does not exist yet.

### D2. Where and with what
SHALLOWS and REEF_FLAT, the open sea at the player's feet. Not BRACKISH (a river mouth is half fresh) and not DEEP (the player is swimming). The plastic jug is the only container today (`agua-dulce` uses it at the pot and in the still); the list is data so a later bottle or can joins without code.

### D3. Cost
A 2 s hold, no energy, no use: scooping water costs nothing but standing still, and the cup's own drain (−30 over 120 s) is the price. The jug is not used up, so one jug fills as many cups as the bag holds. Nothing limits this on purpose: the cup is a trap, not a reward.

### D4. Host's work, every peer sees the bag
`HandWork.work` adds the cup on the host; nothing new is synced. A client's own call does nothing (as for every hand verb).

## Reference games

`reference/` is not cloned in this checkout. No code, data, number or text is copied from any game.

- **Don't Starve Together** (wiki "Salt Water", "Desalinator"): sea water can be scooped with a container and must be made fresh before it is safe. Borrowed: the sea is a source you reach with a container you already carry.
- **The Long Dark** (from memory, unverified): unsafe water drunk raw makes you sick later. Borrowed in spirit only: the cup helps now and costs more later.
