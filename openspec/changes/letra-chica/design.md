## Decisions

- **D1. The waterspout gets its own cause id** rather than a softer rock label. It is a rock beat inside (`CrossingBeat.extra`), but the player saw a waterspout.
- **D2. The tiger moves, not the cutter.** The cutter's window is already placed around the squall and clears its own hazards; the tiger's pass is one beat added last. The closed windows are walked in order of time, so leaving the cutter's cannot land inside a squall right behind it. Rejected: dropping the pass, which would reward launching under her nose when a cutter happens to come.
- **D3. A full moon.** At 5x5 a crescent and a C share the same pixels. A disc with craters keeps the size and the palette.
- **D4. The test reads `DeathCause.FIXED`**, so the next cause without English fails.

## References

- **DCSS** (`kill-method-type.h`, `kill_method_type`): one id for each environmental death, water and lava apart, the same idea as D1.
- **Brogue CE** (`Time.c`, the `gameOver` calls): each hazard names itself on the death screen.
- **Shattered Pixel Dungeon**: nothing borrowed.
- **Don't Starve Together**: not consulted; no rule here comes from it.
