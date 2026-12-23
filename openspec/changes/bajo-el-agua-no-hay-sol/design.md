## Reference games

- **Shattered Pixel Dungeon** (`actors/blobs/StormCloud.java`, `evolve`): rain puts out the fire of every cell it covers, whoever stands there. Borrowed as the idea that weather wins over heat; ours is a rate, not a cell.
- **Brogue CE** (`Time.c`, `extinguishFireOnCreature`) and **DCSS** (`cloud.cc`, `CLOUD_RAIN`): being wet ends burning at once, and rain does no harm to who is not made of fire. Rejected: Calor back to 0 with the first drop. The player who comes into the squall sunstruck should feel it pass.
- **Don't Starve Together** (wiki "Overheating", "Rain"; `docs/REFERENCE_DST.md`, Temperature): wetness pushes against overheating, and rain is a relief in summer. Borrowed: a squall is the one good thing about a noon without shade.

## Decisions

1. **One place says what direct sun is.** `MeterContext.in_direct_sun()` is what thirst, Calor, the burn and the drying of clothes already ask, so the sky goes in there and the four agree.
2. **From the weather's own data** (`WeatherData.direct_sun`, already false for the squall, the fog and the hurricane), not from whether it rains: a dry cloud would hide the sun too.
3. **Not in the warning.** The minute before the squall the sun is still out, drizzle and all, as it is for the still.
4. **Not under the norte.** `weather-daynight` "The norte's grey sky" says that no meter reads it, because the norte is there to make the party leave a reef, and a cool grey reef would invite them to stay.

## What it does to the difficulty

A squall lasts 120 s, and about one in three catches the party at midday. That noon the player saves up to 12 thirst and does not fall to sunstroke. Bot runs before and after are in tasks.md.

## Solo

With 1 player, offline, the same: the tests run with one.
