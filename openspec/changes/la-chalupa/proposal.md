## Why

`docs/ISLANDS.md` lists "The patrol dinghy" as set piece 3 ("Coast": "Unattended during a squad search; steal it, Rodríguez remembers") and describes it in §"Set pieces": "a guardacostas dinghy left unattended on the beach while the squad searches. Steal it (escape route, but Rodríguez remembers)." `docs/ITEMS.md` names its find: "Patrol logbook page | Patrol dinghy | HW". Today a squad's dinghy lies on the landing beach for the whole search with nobody beside it, and nothing can be done with it. The game already has the parts: a route granted mid-stay whose carrier floats off the beach (`IslandRoutes.grant`, the sightings), the squad's dinghy and its synced state, the capture scene's dialogue states and run flags. This change builds the set piece from them: while the squad searches inland, the party can take the guard's own dinghy and row away, and Rodríguez does not forget it.

## What Changes

- **The set piece** (`set_pieces/patrol_dinghy.tres`, "La chalupa"):
  - It stands where a squad can land: the islands whose family has a patrol that lands squads (sandbar, coast cay, mangrove, reef, rocky key), read against the island's own family (`SetPieceSites.fits_family`, la-humareda's reading), from island 2. Never off the graph.
  - It stands on one stay in two, on dice of its own and never at run seed 0. A run that stole a dinghy never meets it again: the guard does not leave one alone twice (the host reads the run flag at the moment).
- **The dinghy left alone** (keeper `Chalupa`, a session child on every peer):
  - On an island where it stands, the first time a boat's squad is ashore and searching (not heading back) with every soldier more than 10 tiles from the beached dinghy while a player is on the island, the host grants the route `chalupa`: its carrier floats on the shore water beside the dinghy, already found.
  - Every player on the island reads where it lies, by the compass point from their own place: «La guardia dejó su chalupa sola en la orilla del norte. Con los remos puestos.»
  - When that squad heads back (or its boat leaves), the carrier goes, on every peer, and every player on the island reads «La guardia vuelve a su chalupa.» Once a stay: a later squad's dinghy is never offered.
- **Stealing it** (route `routes/chalupa.tres`, a SIGHTING route):
  - A player beside it holds 1 s: *Robar la chalupa de la guardia*. Nobody can while a soldier stands within 4 tiles of it (every peer reads the soldiers' synced places, as the captive's "Soltar" handle does). No boat sees this launch (the boat is watching its squad).
  - Up to four riders within 5 tiles go. It is a rowed boat: integrity 120, 75 to 90 s, sharks ×0.75, nothing beached on arrival: the raft stays where it stood.
  - A captive sitting in the dinghy, or led within reach of it, who is standing goes with it and is freed.
  - Starting it sets the run flag `set_piece:patrol_dinghy:robada` (its line on every screen: «Se llevaron la chalupa de la guardia. Rodríguez no se va a olvidar de esto.») and puts the patrol's logbook page in the thief's bag when there is room.
- **The boat without its dinghy** (`PatrolRoute`): its squad heads back at once; back at the landing, its soldiers go aboard with no row (the dinghy is gone from every screen, a synced `dinghy_stolen` on the boat), the boat resumes its lap, and it lands no squad again that stay (no dock, no sweep). Captives still sitting there are taken as at any row-out.
- **Rodríguez remembers** (`beat_la_captura`): in any capture of the run after the theft, he opens with the dinghy («¿Tú no eres el de la chalupa? Esa chalupa 'taba a mi nombre...»), and a Maestro's or Médico's plea no longer gets the party off: he sends them back as when the check fails. Marisol's and Caridad's letter still work.
- **The patrol logbook page** (`bitacora_guardia`, a found text): four handwritten entries of the boat's log in formal Spanish, one a read, and a hand-drawn icon.
- **Every peer**: the grant and the carrier's going reach clients and joiners through the routes' own messages; the "left alone" line reaches clients by the keeper's message, a joiner gets the state with no line; the theft from a client is its own hold, decided on the host.
- **Solo:** one offline player meets it, steals the dinghy alone and is remembered alone. Nothing needs a teammate.
- **The run bot** is not taught to steal it (it launches only its raft). Its tree is paused, so it steps the keeper as it steps the drone and the fire, and logs when a dinghy is left alone, which measures how often the piece is met.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: ADDED "The patrol dinghy".
- `escape-routes`: ADDED "Steal the guard's dinghy".
- `guardacostas-stealth`: ADDED "A boat whose dinghy was stolen", ADDED "Rodríguez remembers the dinghy"; MODIFIED "Persuasion check" (no release after the theft).
- `coop-networking`: ADDED "The guard's dinghy on every peer".
- `content-data`: ADDED "The patrol dinghy's data" (the set piece, its tuning, the route's two new fields, the logbook page).
- `art-pass`: ADDED "The patrol logbook page's icon"; the dinghy's carrier draws nothing of its own (the squad's dinghy is the look).

## Impact

- **Code:**
  - new `scripts/world/chalupa.gd` (the keeper: the roll, the dinghy left alone, the grant, the lines, the carrier's going, the theft's aftermath, the joiner) and `scripts/world/chalupa_tuning.gd`;
  - `scenes/levels/sandbar_island.gd` furnishes it after the creatures;
  - `scripts/data/route_data.gd` (`carrier_leaves`, `guard_radius_tiles`), `scripts/routes/island_routes.gd` (`leaves_with_riders` reads it), `scripts/routes/route_sighting.gd` (the guard radius);
  - `scripts/ai/patrol_route.gd` (`lose_dinghy`, no row, no more landings), `scenes/creatures/creature.gd` (`dinghy_stolen`, synced), `scenes/creatures/squad_look.gd` (no dinghy drawn once stolen);
  - `scripts/art/sighting_art.gd` (routes whose carrier another look draws);
  - `tests/helpers/run_bot.gd` steps the keeper.
- **Data:** `set_pieces/patrol_dinghy.tres`, `chalupa_tuning.tres`, `routes/chalupa.tres`, `items/bitacora_guardia.tres`, `dialogue/beat_la_captura.tres` (two states), `dialogue/survivor_one_liners.tres` (arrival lines), HUD text (prompt, lines, flag line), sighting art data.
- **Art:** `tools/art/fixes/items/bitacora_guardia.png` → `assets/art/items/bitacora_guardia.png`, both `License.txt`, `item_icons.json`.
- **Docs:** `ISLANDS.md` (row 3 and §"Set pieces"), `ITEMS.md` (the logbook row), `CONTENT_MANIFEST.md`, `TASKS.md`.
- **Tests:** `test_la_chalupa.gd` (data, roll, families, the moment, the guard radius, the theft's aftermath, the boat, the capture lines), `test_la_chalupa_solo.gd` (1 player, offline, through the shell), `test_la_chalupa_net.gd` (host and client, and a joiner).
- **Balance:** a new way off a patrolled island while a squad searches it, paid with the raft left behind and with no mercy at a later capture. The bot never takes it, so the bands should not move; they are measured, main against this.
