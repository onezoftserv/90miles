# Proposal: wreck-repair

## Why

"Repair the wreck: boat in mangroves + nails, resin, oars or fuel; quest-heavy; safest crossing; everyone" (`docs/GAME_DESIGN.md` §7) is one of the last three routes. `DataEnums.Vessel.BOAT` exists (the fishing boat sails it at 200), the turtle built tended carriers (a hold, then items one a use), and `nails`, `resin`, `shovel_oar` and `bidon` are items. But a carrier takes only one kind of item, and resin is laid nowhere in the game: a rolled wreck would ask for what the island does not hold.

## What Changes

- **Care steps** (`CareStepData`, a pure `DataPart`; `RouteData.care_steps`): after the route's feeding, steps in order, each taking `count` units of any one of its `item_ids` from the user's own hands, one a use, with its own prompt. `RouteData.care_units`, `care_items_at`, `care_prompt_at`. The care's wire format is unchanged (freed, units given, gone), so `IslandRoutes.share_care` / `receive_care` and the joiner's copy need nothing new.
- **`RouteSighting`** (logic only): FEED lasts until every unit of the feeding and the steps is in; the prompt follows the step; only a player carrying one of the step's items is offered it; the host takes the first of the step's items the user carries.
- **Route finds** (`RouteData.island_finds`, `RouteFinds`): an island that offers a route lays what it asks for as ordinary host pick-ups, one stack per item, on land walkable from the landing, at least 10 steps out and 8 apart, from the island's own dice after everything else. `SandbarIsland.place_pickups` calls it.
- **Route `wreck_repair`** (`game/resources/routes/wreck_repair.tres`, "La lancha varada"): a SIGHTING carrier `lancha_varada` on the water by the beach, there at any hour, found within 12 tiles. Bailed in a 10 s hold, then 4 nails ("Clavarle una tabla"), 2 resin ("Calafatear"), 1 oar or fuel drum ("Ponerle remo o combustible"). The island lays 4 nails, 2 resin and a fuel drum. Capacity all within 6 tiles; vessel BOAT 200, not beached, 60–75 s, threats ×0.5, sharks ×0.5, squall damage ×0.5, no dumps; seen at launch (a boat leaving is a launch). Gone after one trip.
- **Words**: `route_`, `free_`, `nail_`, `caulk_`, `oar_wreck_repair` verbs and "la lancha" in `hud_text.tres`; the boat's tie-down words exist.
- **The reef chain rolls it**: a `wreck_repair` row in `reef_traps.tres` (weight 1, with a hint).

## Solo

One offline player walks the island for the laid parts, bails the launch alone, hands over all seven units and sails it alone (capacity all). `test_wreck_repair_route_solo.gd` (6 tests) finds, prepares, starts and lands on the next island through the real shell; `test_wreck_repair_route_net.gd` checks the care and its step on a client and a joiner.

## Out of scope

- Mangroves on the reef (the wreck lies in the beach's shallows), real wreck art (the sighting draws the boat placeholder), and a Mecánico bonus on the repair.
