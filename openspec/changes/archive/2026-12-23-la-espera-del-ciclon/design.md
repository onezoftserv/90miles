## Reference games

- **Shattered Pixel Dungeon**: `Hunger.java` asks `Dungeon.level.locked`, and `LockedFloor.java` does the like for healing: on a boss floor whose doors are shut, hunger stops counting, since the hero cannot leave. Borrowed: the very same rule.
- **Brogue CE**: `Time.c` counts every turn, and no level is ever closed; nothing to take.
- **DCSS**: Zot's clock (`_zot_clock_active_in` in `zot.cc`) hurries whoever lingers, and does not run in the Abyss, which the player cannot simply walk out of. Borrowed: the same.
- **Don't Starve Together**: seasons and hound waves run whatever holds the player (`docs/REFERENCE_DST.md`); rejected, since here the clock is the price of a choice and there is none.

## Decisions

1. **The clock holds; it is not set back.** Nothing counted before the warning (it comes with the landing), so on the storm key it reads 0 when the storm goes.
2. **Both readers of the stay** (the norte and the guard's vigilance) get it, as they do for the wait for the dark.
3. **The numbers of the hurricane stay.** Its 150 s and 240 s were tuned for what they ask of the party (the tie, the roof), not for the crossing after.

## Solo

One offline player on the storm key is the test: 0 while it is warned, 0 while it blows, calm when it goes, and counting from then on.
