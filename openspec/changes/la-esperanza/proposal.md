# Proposal: la-esperanza

## Why

`docs/ISLANDS.md` gives the sandbar three escape routes: the raft, binoculars-and-swim, and "signal the fishing boat (Ramón, 30%)". The fishing boat was built for the reef chain only (`fishing-boat`), and its task 4.3, "Ramón as the sandbar's carrier, and the chain row's `chance`", is still open. The sandbar is a drawn island, so it offers a fixed list (`route_ids`) and has no way to offer a route on only some runs. A chain row has that (`ChainRouteEntryData.chance`, whose own comment says "Ramón 0.3"), but only generated islands read chain rows.

There is a second gap. When a hailed boat does not stop (its hourly roll, `Carriers that may not stop`), the host emits `carrier_passed` and nothing listens. The player lit a fire, waited for the hour, held the button, and nothing happened. They cannot tell a boat that went past from a broken prompt.

## What Changes

- **A drawn island can roll routes.** `IslandLayoutData.route_rows` holds rows of the chain kind. Each row's carrier `chance` is rolled once for the run's own island, after `route_ids`. The roll uses el-nido's carrier dice (`PoiPlacer.carrier_here`), seeded by the island hash. Every peer holds the same hash, so every peer offers the same routes with nothing sent. The island as drawn (run seed 0, and every test copy without a hash) offers its `route_ids` alone.
- **Ramón's boat off the sandbar.** The sandbar gets one row: `fishing_boat`, chance 0.3, carrier `ramon`. On about three runs in ten, the boat's lamp shows off the sandbar's beach in its two hours. Otherwise the route works as on the reefs: a fire within 3 tiles, a 60% chance each hour, everyone within 6 tiles aboard, and no boat beached on the coast cay. The raft stays guaranteed.
- **A boat that goes past is said by name.** `rutas-claras` (#205) already tells the hailer, and only the hailer, that the boat went past, on their own notice row. When the island's row names a carrier, that line names him: "Ramón siguió de largo. ¿No te vio, o no quiso?" A nameless boat keeps "El barco siguió de largo."

## Capabilities

### New Capabilities
- (none)

### Modified Capabilities
- `escape-routes`: ADDED "Rolled routes on a drawn island", "Ramón's boat off the sandbar" and "The hailer hears the carrier go past".

## Impact

- Data: `IslandLayoutData.route_rows`, `sandbar.tres` (one row), and one HUD refusal line (`route_passed_by`). The content check refuses a rolled row that is always offered or has a chance outside (0, 1).
- Code:
  - `IslandRoutes.offered_ids`, `carriers` and `passed_reason`, and `RouteRefusal.PASSED_BY` (rutas-claras' refusal names the carrier; no new message);
  - the island level offers `offered_ids(layout)`.
- The run bot's runs do not change. It never takes the boat, and of the seeds the tests pin, only seed 14 rolls it; its six bot runs are identical with the boat there. Seed 39, the current pin, does not roll it.
- Tests:
  - `test_la_esperanza_solo.gd` (exactly 1 player, offline): the row, the content check, the 30% rate over 400 island hashes, the island as drawn, the run seed deciding, the lines, and a real solo run through the shell that hails Ramón, hears him go past, then rides to the coast cay;
  - `test_la_esperanza_net.gd` (host and client): the same roll and cell on both peers, and only the client who hailed hears it.
- No new autoload, art or item.
