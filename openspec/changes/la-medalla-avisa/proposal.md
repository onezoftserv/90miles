## Why

The Medalla de la Caridad stands its holder up once a run when Salud reaches 0, and says so when it does (`la-caridad-te-levanto`). The line is on the screen for five seconds, in the middle of a bite. After it the medal stays in the bag and its card goes on promising "Una vez por viaje te levanta sola", so a player who missed the line, or who goes on with the run another day, counts on a medal that is spent.

The thing to try next (`una-meta-a-tu-alcance`) is on the summary and on the title. Once the run begins it is nowhere: a player who set out to win the fisherman's knot cannot check what it asked for, nor how many crossings are left.

## What Changes

- The medal's card says it is spent, for the rest of the run and after a run kept for later.
- The libreta has a block "Pa' ganarte esta vez" with the goal the title named, counting what the run has done so far; a keepsake whose record the run has completed reads as done, and the next goal comes under it.

## Impact

- Specs: `inventory-hud`, `ui-shell`.
- Code: `survival_meters.gd` (`free_revive_spent`, `hear_free_revive`), `coop_session.gd` (the message that already tells the saved player's peer marks it), `item_card_text.gd`, `keepsake_data.gd` and `medalla_caridad.tres` (`spent_es/en`), `recuerdos.gd` (`goal_lines`, `progress` with the run's own counts), `recuerdos_keeper.gd`, `libreta_page.gd`, `run_snapshot.gd`. When the medal works, how much it gives and what opens a keepsake do not change.
