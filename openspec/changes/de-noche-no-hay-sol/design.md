## What was wrong

- `NorteWatch._announce` asks for the level's line and never for the hour. Level 2 comes minutes after the landing, whatever the clock says, so about as often by night as by day.
- `MeterVoices._know_how_key` got the sky's half of the question in `el-destilador-a-su-hora` (sun, ashore, out of the water) and not the ground's. `SitePlacer.ground_fits` knows it: it is what the crafter asks when the player builds.

## Reference games

- **Brogue CE** (`Time.c`, `playerFalls`, `updateEnvironment`; `Items.c`): a message is written for the state it is printed in, and an item that cannot be used here says so only when it is tried. Borrowed: the words fit the state. Rejected: finding out by trying, since our tip is what sends the player to try.
- **Shattered Pixel Dungeon** (`levels/Level.java`, feelings told on arrival): one text for each feeling of a level, day or night not being a thing there. Nothing to borrow.
- **DCSS** (`mon-speak.cc`): the most particular key first, then the common one. Borrowed for `norte_2_noche`.
- **Don't Starve Together** (wiki, "Day-Night Cycle", "Rain"): characters announce rain and dusk in words that belong to the hour. Borrowed.

## Decisions

1. **Only the level that closes the sky** has night words. The first speaks of clouds and waves, the third of the wind; both are true at any hour.
2. **The first night way stays with the numbers** (`norte_tuning.tres`), the other two in `voz_propia.tres`, as for all news.
3. **The ground is asked under the player's feet**, not over the island: one lookup on the frames a tip would be said, and on the buoy no cell takes a still anyway. On the wet band of the shore the tip waits for a step inland.
4. **A squall, a hurricane or fog on its way holds the still's tip** as rain does: the sheet would get a minute of sun. The hurricane's warning is shorter than one cup takes, and the storm carries the still off with its jug and its nailon.
5. **One rule for the tips**, the one there was (`Spoken water know-how`), with the ground and the announced weather in it, and not a second one beside it that says otherwise.

## Solo

The same alone and in company. Every test is one player offline.
