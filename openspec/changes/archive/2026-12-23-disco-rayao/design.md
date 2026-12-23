## Context

`con-otros-ojos` (`OtrosOjos`), `atencion-atencion` and `lo-que-trae-el-mar` (`LineWays`, `CoopSession.way_of`) already let each screen show the way its player has not read. This change adds ways where the count of the screen (`tests/manual/label_watch.tscn`, 21 runs) still found the same words in two runs running, and takes four lines into that memory that were outside it.

## Decisions

- **D1. As many ways as a run asks for, twice over.** The norte's first two levels, lightning and smoke are said 1.1 to 1.4 times a run, and up to twice. With three ways the third run began again. With six, a line comes back after four runs or more.
- **D2. The ropes start where the player left off.** `CrossingRopes` took the hit's number on this crossing as the way, so all of them began with "¡Aguantó! Soga vieja, nudo nuevo." and few reached the fourth: 19 of 21 runs read the first. The number is now where the search starts (`LineWays.chosen`), and the first one never read shows. Spanish and English stay two lists in one order, as they were.
- **D3. The gull's tip teaches in every way.** Shoo it first, or carry the food in a tied bundle; the joke goes before. The tip still comes once a run. `theft_tip_more` lives with the creature, so another thief gets its own by editing data.
- **D4. The cave the tide opens has three ways, and its two alarms keep one.** Eight of the 21 runs had it, more than was thought in `con-otros-ojos`. "The water's coming in! Out" is an order.
- **D5. What stays.** "Overboard! Climb up: your item floats", the fins, the rocks, the sticks and the side a waterspout comes from: orders. The notices of a skill gained, of the routes and of what the island holds: facts looked up by their words.

## Reference games

These are what earlier changes noted from them; nothing new was read for this one.

- DCSS (`dat/database/monspeak.txt`, noted in `el-galleguito`): several texts for one event, drawn by chance. Borrowed: several texts. Rejected: chance, which repeats by luck.
- Shattered Pixel Dungeon and Brogue CE (noted in `por-que-vinieron`): what must be seen at once does not change its looks. Kept for the orders (D5).
- Don't Starve Together (wiki *Hounds*, same note): the coming danger is always announced in the same words. Rejected for the norte and the squall far off, which leave time to read; kept for the squall that is here.

No code or text was taken from any of them.

## Risks

- A player who learned the norte by its words meets others. Each way names the sea and the clouds or the norte itself, and the sky, the music and the sound are the same.
