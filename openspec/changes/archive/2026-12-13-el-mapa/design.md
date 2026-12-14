# Design: el-mapa

## Reference study

- **DCSS**, `map_cell` (map-cell.h: "what the player knows about a cell"), `magic_mapping` (map-knowledge.cc) and the level map screen `show_map` (viewmap.cc): the game keeps a per-cell memory of what the player has seen, a map screen draws that memory, and magic mapping fills it with the layout but no items or monsters. Borrowed: a per-cell memory per player, a map screen that draws only it, and a "mapping" that gives the layout and nothing that lies on it.
- **Brogue CE**, `magicMapCell` (Items.c) and the `DISCOVERED` / `MAGIC_MAPPED` cell flags (Rogue.h): a magic-mapped cell is drawn apart from one the player has seen, so the player can tell remembered ground from ground only read about. Borrowed: the charts' cells drawn lighter than the walked ones.
- **Shattered Pixel Dungeon**, `ScrollOfMagicMapping.doRead` (items/scrolls): maps every discoverable cell and also discovers the level's secrets. Rejected for the charts: nothing secret is ever shown by the charts (ITEMS.md "Secret items"), so they map terrain and landmarks only and never the hidden cay.
- **Don't Starve Together** (wiki "Map", "Map Scroll"): the world map fills in where the player has been, opened with a key, and a Map Scroll records it to share. Borrowed: the map fills in by walking and opens with a key. Rejected: sharing a filled map between players (each player's map is their own; the charts are carried and handed over like any item, coop-hands) and a map that keeps the whole world (ours is one island at a time: a new island, a new map).

## Decisions

### D1. A page of the run menu, opened by a key
The libreta page already is the run menu's paper view and closes one layer with Esc; the map is its sibling ("Mapa" under "Libreta"), so it inherits the menu's rules: solo freezes the run under it, co-op holds this peer's player and the run goes on. The M key (`map`) opens the menu straight on the map and closes it again; a gamepad has no free button (every face, shoulder and D-pad button is taken), so it opens the map from the menu. The Controles card shows "Mapa" with M and no button.

### D2. Each peer remembers its own player's island
A `MapKeeper`, child of the session (made on first ask; the run HUD asks when it is bound), keeps one byte per cell of the island this peer's player stands on: unseen, charted, seen. It reads the island every peer builds from its seed (the island keeper's `built` layout, by name, as the HUD's objective row reads it) and its own player's position. Four times a second (`scan_s` 0.25) it marks seen every cell within `seen_tiles` of the player's cell: 10 by day (most of the 640×360 view's half width), 6 at dawn and dusk, 3 at night (about the night's sight). A different island (a new `built`) starts a blank map; the stay's map is kept until then. The island keeper frees an island's furniture from the session at each crossing (`IslandTravel.SESSION_NODES` keeps the session's own nodes), so the keeper is listed there and crosses with the party; found while building this, the identify game's keeper (fruta-roja) was freed the same way, forgetting the named plants at each crossing, and is listed too. Nothing is synced: the map is drawing and memory, never the simulation (CLAUDE.md "Art is client-side drawing"), and a client's own player is predicted on that client.

### D3. The charts chart the island
While the player carries an item with `REVEAL_LAYOUT` (`Inventory.capability_slot`), every cell still unseen becomes charted at each look. A charted cell is drawn at `charted_alpha` (0.45) of its ink; a seen one at full ink. Charted cells stay for the stay when the charts leave the bag (the player has looked at them). The page's line says "Con las cartas: la isla entera". The charts are one player's: a teammate sees the island once they are handed the charts.

### D4. What is drawn
Terrain in inks of the master palette (DB32: the deep water, the shallows, sand, dune, scrub, rock...), one square of 1 to 6 px per cell (the largest that fits the page). Landmarks from the island's layout, only where the map knows the cell: the raft's site, the bench, shelters and huts, the drink spots, tide pools, palms and signs, each a small square in its ink, outlined in the note ink. This player's mark (red, the libreta's party colour) and every other living player on the island (ink): the party always knows where its own are (the HUD's teammate pointers already show it). A legend under the chart.

### D5. Nothing secret
The map draws terrain and the listed landmarks and nothing else: never a pick-up (so no secret item, no concealed item, no unknown plant's spot), never a hiding spot, never a route's start (route discovery stays a find: Tomás, *Pedazo de mapa*), never a creature or an NPC. On a secret island (`IslandLayoutData.secret`, the hidden cay) the charts chart nothing. The secret pieces never count as charts: `mapa_sin_norte` carries no capability and `brujula_rota` only `POINT_TO_SECRET`, neither `REVEAL_LAYOUT`.

### D6. What the bot does
Nothing: the map changes nothing of the run, and the run bot never opens the menu.

### D7. Later
The Experiencia's map knowledge (GAME_DESIGN 14: layouts reached show their icons on arrival next run) and the islands' named POIs (el-faro's lighthouse, the mangrove's skiff) can mark the same page later with no change to its rules: a keeper that knows a cell before the player sees it, and more landmark kinds in the tuning.

## Numbers (provisional, all data: `map_tuning.tres`)

| Field | Value | Why |
|---|---|---|
| `seen_tiles_day` | 10 | about what the view shows round the player |
| `seen_tiles_dusk` | 6 | the light going |
| `seen_tiles_night` | 3 | about the night's sight |
| `scan_s` | 0.25 | a walker crosses a tile in about 0.25 s |
| `cell_px_max` / `cell_px_min` | 6 / 1 | the biggest islands still fit the page |
| `charted_alpha` | 0.45 | the charts' ground reads lighter than walked ground |
