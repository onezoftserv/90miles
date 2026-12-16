# Proposal: el-almendron-flotante

## Why

`el-almendron` (2026-12-12) built the car as a tended carrier: free the shaft, fit 20 parts, pour in a fuel jug, and everyone rides. The car is then lost on arrival (`vessel_kept_on_arrival` false), though GAME_DESIGN gives it "a fuel jug per crossing" and calls the jug contested. TASKS.md (content-batch-11) keeps one box open: "Beach the car at its own site on the next island (needs the `almendron_flotante` structure)". `el-almendron`'s design rejected a second build-site structure for the car, so this change beaches it the way it was built: as the route's own tended carrier, offered on the next island.

## What Changes

- **The car lies off the next landing.** A car crossing that ends whole (not sunk, not carried past the island, not a capture's landing) offers the almendrón on the island it lands on, through the same grant every peer and a joiner already hear (`IslandRoutes.grant`). The car floats on the shore water nearest the raft site (the solo spawn on an island with none).
- **Its fittings stay; it wants fuel.** The beached car is freed and has every care step but its last in: one fuel jug and it sails again. One fuel jug is laid on the island as the route's find, so a lone player can always go on.
- **Data.** `RouteData.beached_on_arrival` (off by default), on for the almendrón only.
- **Unchanged.** An island that already offers its own car keeps it and gets no second one; the journey's last island offers no car, as before; the car is never beached as a raft, so the raft site and its rules are untouched; a new crossing starts at the car's full integrity.

## Capabilities

### Modified Capabilities

- `escape-routes`: ADDED "The almendrón beaches on arrival".

## Impact

- Code: `RouteData.beached_on_arrival`, `IslandTravel._beach_carriers` (host, after the pick-ups are laid), `RouteFinds.lay_one`.
- Data: `routes/almendron.tres`.
- Tests: `test_el_almendron_flotante_solo.gd` (1 player, offline, through the shell).
- Docs: `docs/GAME_DESIGN.md` §7, `TASKS.md`.
- No new autoload, art or sound. Solo: the lone player finds the car and its jug on the next island.
