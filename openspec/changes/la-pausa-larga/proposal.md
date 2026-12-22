# Change: la-pausa-larga (leave a solo run and go on another day)

## Why
A solo run takes from half an hour to over an hour, and nothing of it was kept: quitting, a crash, a power cut or a laptop that ran out of battery lost it all. The owner asked for a way to stop that keeps a death final and can't be used to undo mistakes.

## What Changes
- The run menu offers "Guardar y salir" in solo, and the title "Seguir el viaje" while a run waits.
- The game keeps the solo run by itself every three seconds, so a crash or a closed window costs what "Guardar y salir" costs.
- Going on begins the island the player was on again, from the shore: what they lost there stays lost, what they gained there is not kept, and the clock never goes back.
- A run that ends or is abandoned takes its file with it.

## Impact
- Specs: ui-shell (Title screen, Run menu, Leaving a run for later), core-services (The solo run kept in a file).
- Code: `scripts/run/run_snapshot.gd`, `run_save.gd`, `run_save_keeper.gd`, `run_save_tuning.gd`; `IslandTravel.landing_due` and `land_again`; `GameShell.go_on_solo`; the title and the run menu.
- Not in this change: co-op runs. A host's run needs every player's part kept and given back.
