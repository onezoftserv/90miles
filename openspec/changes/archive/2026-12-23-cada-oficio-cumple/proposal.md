## Why

A review of what the game tells the player against what the code does (2026-12-22) found about twenty promises the run does not keep, all about the oficios, the tools, the keepsakes and the notes. A Mecánico standing beside the one who talks does not count as "in the party", so four nails go for nothing. The Ex-militar's quiet steps wake a nest as fast as anyone's. "Mends twice as fast" and Construcción's 7% are true at the raft and nowhere else, and the pliers are true everywhere but at the raft. A lighter lights nothing while a flint sits in an earlier slot. The compass says it steers and changes nothing without the charts, which its card never says. The recipe says to wait for the small hours, and at noon it gives the same cup. The guard's note marks him once he has stopped, and the crab's marks it while it bothers nobody.

## What Changes

- **The trades.** A Mecánico anywhere in the party starts the motor of the raft that is not yours. Every repair hold goes at the pace the same player mends the raft (their oficio, its manía, Construcción, a song). An Ex-militar's steps stir animals half as much and a lock he forces is heard half as far. The maracas lift everyone near, as the botija does.
- **The Músico.** He builds at 0.9 of the base speed instead of 0.8: alone he fell far behind the other oficios (see `design.md`). The run bot plays his maracas now; until this change it never did.
- **The tools.** The pliers in hand halve the raft's mend too. Of two tools that light a fire, the one in hand lights it, else the quickest carried, and that one spends the use. *Foto de la familia* slows the Ánimo a manía takes.
- **The words of the tools.** The compass and the charts say that they hold the course together; what wants a knife says a knife; the sunglasses promise the glare and no shade.
- **The recipes and the food.** Agua de sereno is made at any hour, and Salar la pesca takes fish, lobster or crab with no salt and no sun: the recipe, the page and Ramón say so. Raw hutía and iguana spoil as raw fish does, and the tip on roasting is true of everything that roasts.
- **What the install keeps.** The Recuerdos page says whose level counts in somebody else's run. The record, the oficio window and the prize speak of the runs that landed, for a player who died on the way too. The feather, the line of *Todos* and the libreta's arrival lines say what is so, whatever you came in.
- **The notes.** The guard is marked from his first step to the point; the night crab when it is about to pinch or chases, and its note says what it goes for and whom it pinches.

## Impact

- Specs: `npcs-dialogue`, `creatures-ai`, `island-generation`, `escape-routes`, `crafting-inventory`, `inventory-hud`, `survival-meters`, `endings-progression`, `ui-shell`, `libreta`.
- Code: a new `scripts/crafting/repair_work.gd`; `crafter.gd`, `well.gd`, `generator.gd`, `route_sighting.gd`, `stir.gd`, `domino_keeper.gd`, `survival_meters.gd`, `run_prize.gd`, `recuerdos_keeper.gd`, `recuerdos_screen.gd`, `oficio_screen.gd`. Nothing new is sent between peers.
- Data and words: `los_del_motor`, `maracas`, `medico`, `hutia_raw`, `iguana_raw`, `apuntes`, `hud_text`, `libreta_lines`, `death_tips`, `ending_todos`, `ramon_talk`, two recipes and four items.
- Balance: several repairs get shorter for some players and longer for two; see `design.md`.
