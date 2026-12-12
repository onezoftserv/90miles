# Design: el-roce

## References

- **Don't Starve Together** (the owner's ask for its animation patterns; the wiki has no page on it, so this is [unverified] and from the game as played): grass tufts and bushes play a short rustle when a character passes. Borrowed: the rustle on entering. Rejected: rustles on every step inside, which would read as jitter on a 16 px tile.
- **Shattered Pixel Dungeon** `levels/features/HighGrass.java` (`trample`: walking into high grass tramples it and puffs leaves): borrowed that entering the cell is the trigger. Rejected: trampling, which changes the cell.
- **Brogue CE** (`T_PROMOTES_ON_STEP` grass) and **DCSS**: tile changes on step; nothing visual to borrow beyond the trigger.

## Decisions

- D1. The trigger is a change of bush cell while the pose is WALK or RUN; CROUCH and CRAWL never rustle, so the careful gait stays quiet to the eye as it is to the ear.
- D2. The shake is `[0, 1, -1, 1, -1, 1, 0]` px, a step every 0.05 s: whole pixels, and its first step is 0 so a body placed in a bush (spawn, a test's `step(0)`) is drawn exactly at the cell.
- D3. `BushFront` is placed at its cell every frame and the shake is added after, so it can never drift.
