# Proposal: el-almendron

## Why

"The floating almendrón: a rusted 1950s car with its drive shaft: 4 drums, 4 rope, 6 nails, 4 driftwood, a propeller, and a fuel jug per crossing. Fastest and loudest: starting it is heard 25 tiles away; a squall swamps it (×1.5 damage). Everyone." (`docs/GAME_DESIGN.md` §7) is the last designed route not built. The crossing already draws and sails a CAR vessel (`vessel-car-board`), `la_captura` already plays the car variant on `almendron_a_bordo`, and `escape-routes` specifies "Almendrón route" as a build site on `coast_village`, which is not built. Missing: the car on an island, its parts, how it is made seaworthy, its start effects, and the companions' side (Tomás, who refuses rafts and boards, rides it: "¿En almendrón? Eso es otra cosa: los carros americanos no se hunden, los hunden.").

## What Changes

- **Items** `tanque_55` (a dented drum, small enough to carry: 2 weight, 4 a stack) and `propela` (the propeller). Hand-drawn icons through `tools/art/items.py` (`item_icons.json`, pin 109 → 111).
- **Route** `almendron`: a tended carrier (SIGHTING with care, as the wreck's launch): the car waits at the waterline; its seized drive shaft is freed with a 12 s hold (6 s with pliers in hand: a `car_shaft` tool verb), then it takes, one part a use, 4 drums, 4 rope, 4 driftwood, 6 nails, the propeller and the fuel drum (20 units; each step has its prompt). Then it carries everyone beside it (capacity all). Vessel CAR 160, not kept; 32–40 s; threat ×1.2, sharks ×0.6, squall ×1.5 and a squall throws the riders off; seen at launch. Starting it makes a 25-tile noise and sets the run flag `almendron_a_bordo`.
- **Route start effects**: `IslandRoutes.start_for` now applies a route's `on_start_effects` at the sender once the route is sure to leave (the field existed and was never read).
- **The beached car** (`almendron_varado` POI): on the beach two tiles from the water, a 3×3 shade (shade under the chassis), and under it the pliers, the propeller, 6 nails, 2 drums and 2 rope (ISLANDS.md); the rest (2 drums, 2 rope, 4 driftwood, the fuel drum) are the route's island finds, laid round the cay.
- **The car waits by its parts**: the beached car is laid by `la-red-fantasma`'s starter stage as the route's start, and the carrier waits on the shore water nearest it (`place_sightings` with `route_starts`), with the parts under it; the row is `starter_required`, so a car that fits nowhere takes the almendrón off the island.
- **Placement**: the reef chain gets an `almendron` row, weight 0.6 (ISLANDS.md, the village variant), starter POI `almendron_varado`. Rolled, never guaranteed: the raft stays first.
- **Companions**: a companion boarding a route calls out its `board_<route id>` line when its dialogue has one: Tomás's line from CHARACTERS.md, and two of Marisol's.
- **Art**: the car's sighting uses the crossing's car sheet (breaking, worn, whole for seized, being fitted, ready).

## Solo

Everything the car takes is on its island: `test_el_almendron_solo.gd` (exactly 1 player, offline, through the shell on a real reef that rolls the car) picks up the parts under the chassis and round the cay alone, frees the shaft with the pliers, fits the 20 units, starts it (heard, flag set), crosses and lands. The whole kit (26 weight) fits one bag.

## Out of scope

- The coast village and the storm-key resort (not built); the botija the old spec gave on start (no such item); the 50% patrol-alert roll (`patrol_alert_chance` is not interpreted anywhere; the start's 25-tile noise is heard by the patrol's own hearing instead).
- "Almendrón capture"'s generation side (a sunk car keeps the row off the regenerated island): chain rows have no generation-time conditions yet.
