# Proposal: el-mapa

## Why

The charts carry `REVEAL_LAYOUT` since content-batch-4 and ITEMS.md says what it is for: "island layouts for the chain". Nothing reads it, because the game has no map of an island: TASKS.md keeps "REVEAL_LAYOUT (the charts: waits on a map view of an island's places)" open, and the libreta page calls its route "the only map the game has". The bigger islands (islas-grandes) and the forks (los-rumbos) made it easy to lose the raft's site or the water on a reef. The owner listed the map view among the big v1 pieces still missing (2026-12-13).

## What Changes

- **"Mapa" in the run menu**, under "Libreta", and the **M key**, which opens the menu straight on it and closes it again (a gamepad opens it from the menu). A paper page like the libreta's: the island the player stands on, north up, its name, a legend; this player in red, the rest of the party in ink.
- **What you have seen.** Each peer remembers the island its own player has seen: the cells within 10 tiles by day, 6 at dawn and dusk, 3 at night, four times a second, for the stay. A new island starts blank. Nothing is sent; each player's map is their own.
- **The charts.** While a player carries the charts (any item with `REVEAL_LAYOUT`), their map knows the whole island at once, drawn lighter than what they walked, with the line "Con las cartas: la isla entera". The Maestro starts with them; anyone can be handed them.
- **Landmarks only.** The raft's site, the bench, shelters and huts, fresh water, tide pools, palms and signs. Never a pick-up, a hiding spot, a route's start or a creature, so no secret item, no unknown plant and no route discovery is given away. On the hidden cay the charts chart nothing; the secret map and compass are no charts.
- **Controles** lists "Mapa" with "M".

## Capabilities

### Modified Capabilities
- `ui-shell`: MODIFIED "Run menu" (six buttons), "Controles card" (the map row); ADDED "The map page", "The map page reads and changes nothing", "The map key", "What the map remembers", "The charts chart the island", "What the map marks", "Nothing secret on the map".

## Impact

- Data: `map_tuning.tres` (`MapTuning`: the seen radii, the look's period, the cell sizes, terrain and mark inks from the master palette, the page's words in Spanish and English); the input action `map` (M) in `project.godot`; "Mapa" in `tools/text/en_menus.json` and `game/locale/en.po`.
- Code: `MapKeeper` (session child, made by the run HUD on every peer; local memory), `MapPage` (`scenes/shell/map_page.tscn`), the run menu's "Mapa" button and map key, the Controles card's row.
- Tests: `test_el_mapa.gd` (the memory on a real reef, the charts, secrets), `test_el_mapa_solo.gd` (exactly 1 player, offline, through the real shell: the key, the page, the menu), `test_el_mapa_net.gd` (each peer its own map); `test_run_menu.gd` and `test_controls_card.gd` follow the new button and row.
- Docs: ITEMS.md (charts), TASKS.md (REVEAL_LAYOUT and the secrecy check for charts).

## Solo

The map is one player's own: one offline player opens it with M or from the menu, fills it in by walking and charts it with the charts in the bag. No teammate, no second peer. `test_el_mapa_solo.gd` runs with exactly 1 player, offline.
