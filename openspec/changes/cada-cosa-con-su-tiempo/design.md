## What was wrong

Set pieces were written one at a time. Two that depend on the sky asked about it (`avioneta_keeper.gd`, `humareda.gd`) and two did not (`chapuzon.gd`, `drone_keeper.gd`). Fog came after both of them, and the patrol boat keeps to its lap in it.

## Reference games

- **Shattered Pixel Dungeon** (`actors/blobs/SmokeScreen.java`): smoke blocks the sight of everybody, hero and enemies alike. Borrowed: one rule of sight for whoever looks, a drone included.
- **Brogue CE** (`Time.c`, `updateEnvironment`): the state of a place decides each turn what may happen in it. Borrowed: the moment asks for the weather when it comes, not when the island is dealt.
- **DCSS** (`losparam.cc`): clouds that are opaque count the same for every line of sight. The same idea.
- **Don't Starve Together** (wiki, "Rain" and the birds' pages): creatures that depend on the weather stay away while it lasts and come back after. Borrowed: wait, not cancel.

## Decisions

1. **Wait, never cancel.** The dice said the piece stands, so it still comes if it can. For the boat the day's limit stays (14:00).
2. **The boat asks for sun, the drone for sight.** The captain's joke is the sun, so the boat reads `direct_sun`. The drone reads what the plane reads.
3. **A fog that comes in with the crew already in the water changes nothing.** They are in the water, and the crew still sees only three tiles and a half.

## Solo

Both tests have one offline player.
