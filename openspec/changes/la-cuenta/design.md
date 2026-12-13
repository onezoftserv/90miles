# Design: la-cuenta

## Shape

- `EndingScene.pick(landed, devuelto, survivors, met, lost, dead)`: Devuelto, then Solo for one survivor, then Todos when `met > 0 and lost == 0 and dead == 0`, else Los que llegamos.
- `EndingScene.pages(ending, catalog, locale, fates, vessel, dead)` walks the scene's `scene` state. A `vessel` slot becomes `vessel_lines(scene, vessel)`: the scene's state `vessel_<kind>` (DataEnums.Vessel name, lower case), else `vessel_any`. A `loss` slot becomes the scene's `loss` state when `dead > 0` or any companion in `fates` was not ARRIVED. Every other slot is a companion slot as before.
- `EndingScene.fill` counts the dead entries of the summary (dead players and removed ones), and finds the vessel with `vessel_of(summary)`: among living survivors with a `route_id`, the route most of them left by, the first on a tie; its `RouteData.vessel`.
- The raft lines keep their ids (`ending_todos_down`, `ending_los_que_llegamos_push`, `ending_solo_shore`, `ending_los_que_llegamos_chair`), so a later translation pass finds them.

## Reference games

`reference/` cloned. Ideas only.

- **Shattered Pixel Dungeon** (`windows/WndRanking.java` and `Rankings.java`: a finished run's record keeps how it ended, the hero class and what killed them, and the window tells it back; `Badges.java` reads the same record). Borrowed: the end screen reads what happened, not a fixed text.
- **Brogue CE** (`src/brogue/RogueMain.c`, `victory(superVictory)` and `gameOver(killedBy, ...)`: the closing text differs between an escape with the Amulet and the deeper "super victory", and the death line names the killer). Borrowed: the ending text branches on the facts of the run. Rejected: a score table.
- **DCSS** (`crawl-ref/source/hiscores.cc`, `scorefile_entry::death_description`: the description is built from the run's facts, how the character died or how they left the dungeon, with or without the Orb). Borrowed: the ending sentence is composed from parts chosen by the facts.
- **Don't Starve Together** (wiki *Death*: the death screen names what killed you and how many days you lived; wiki *Boat*: a crossing is the boat you built). Borrowed: the screen that closes a run tells you how it went. Rejected: a number for days survived in the ending scene; the summary already shows the days.

## Decisions

- **Five vessel lines per ending, not eight routes.** The sail and the Gulf Stream are rafts, and the fishing boat and the wreck are boats (`RouteData.vessel`), so their landing reads the same. Each route keeps its own arrival one-liner under the player's name, where the difference is told.
- **`vessel_any` instead of the raft as the fallback.** The car and the board are vessels with no route yet; a fallback that names nothing cannot be wrong.
- **A removed player is a loss.** They are on the summary as not arrived; Todos is a promise that everyone who set out is on the beach.
- **The most-used route names the vessel.** One ending is told for the party; most survivors decide it, and each one's own route still shows on their row.
- **Todos still needs a companion met** (the design's rule): a party of four that all land without meeting anyone gets *Los que llegamos*, which now reads plainly without the empty chair.

## Risks

- A new route with a new vessel kind gets the `vessel_any` line until its lines are written; the test lists the kinds written.
