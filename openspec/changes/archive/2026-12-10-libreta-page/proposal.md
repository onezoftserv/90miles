# libreta-page

## Why

`la-travesia` gave each player a libreta, but its lines show once on a card and are gone until the run ends; its tasks left "a Libreta button in the run menu" open. The game also has no map: the journey row is the only place that says where the party is, in 228 px. A player who missed a line, or who wants to know how far land is and what comes next, has nowhere to look.

## What changes

- The run menu gains "Libreta", under "Seguir": a paper page with the promise, every libreta line so far under its "Día n · Milla m" header, and the route (a mark and its miles per stop, the acts' names, land, and the party in red). Read-only and local; it follows the run while open.
- The libreta's card moves from the sign note's place to under the objective row, so the opening promise no longer hides the miles and the goal for the run's first 12 s. At sea it keeps the sign note's place.
- Loose ends of `la-travesia` and `coop-hands` closed with it: a crossing to or from an off-graph cay sails no miles on the journey row; the Controles card lists the give button; host and client tests of the journey row, the raft chip and a late joiner's HUD.

## Impact

- Specs: `ui-shell` (new "Libreta page"). The HUD layout, journey row and objective row wording is edited in `la-travesia`'s own `ui-shell` delta and the menu's button list in `run-menu`'s, since neither is archived yet; `la-travesia` also gains its `coop-networking` "Difficulty scaling" delta.
- Code: `game/scenes/shell/libreta_page.*` (new), `game/scenes/ui/pause_menu.*`, `libreta_card.gd`, `run_hud.gd`, `journey_row.gd`, `game/scenes/shell/controls_card.gd`, `game/resources/hud_text.tres`.
- No new autoload, no new RPC, nothing synced, nothing saved. Solo: the same page with exactly 1 player, offline, while the run is paused.
