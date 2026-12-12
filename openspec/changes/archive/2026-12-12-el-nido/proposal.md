# Proposal: el-nido

## Why

`turtle-route` left two follow-ups (its tasks 4.2 and 4.3, `TASKS.md` under `turtle-route`). `docs/ISLANDS.md` gives both: the set piece "The turtle nest: eggs in the sand; taking them gives food but Vieja will never follow you" (sandbar, reef), and the reef POI "The ghost net: Vieja the turtle, tangled, 70%". Today Vieja is offered on every reef that rolls her, and nothing on any island asks the player to choose between food now and the safest crossing for two.

## What Changes

- **The turtle nest** (new `RouteData` group "Nest": `nest_item_id`, `nest_count`, `nest_hold_s`, `nest_chance`, and `RouteData.has_nest()`): on an island that offers a route with a nest and whose carrier was placed, `IslandRoutes.place_nests` lays a `TurtleNest` on the free, dry beach cell nearest the carrier, at the same path (`Nest_turtle`) on every peer, when the island's own roll (`nest_chance`, seeded from the layout) gives one. Holding interact for 4 s by hand digs it up once: the host lays the eggs beside the hole as a pick-up, and from then on Vieja carries nobody on that island, at any stage (`RouteSighting.spurned`): her prompt is her refusal ("No te carga la Vieja: le sacaste los huevos") and `start_for` refuses. The nest's prompt names the price before the dig ("Sacarle los huevos a su nido (y la Vieja no te carga)").
- **The dig reaches everyone** through `IslandRoutes` (the node every peer has): `receive_nest` (authority, reliable) to every client, and to a joiner in `send_progress`. Host signal `nest_dug(route_id, peer)`.
- **Turtle eggs** (`turtle_eggs`, `turtle_eggs_cooked`): raw eggs feed a little (hunger +8) with a 20% upset stomach, and name their cooked form (`cooks_into`); roasted they feed +15 with no risk; both go in the pot as "carne" (`caldero.tres`). Four eggs a nest, never scaled by party.
- **The ghost net's 70%**: `PoiPlacer._roll_routes` now reads `ChainRouteEntryData.chance`, which was declared and never read: a picked row whose chance is under 1 rolls it with its own dice (`PoiPlacer.carrier_here`, seeded by the island's route seed and the route id); when it fails the route is not offered and the draw goes on among the rows left. The reef's `turtle` row sets `chance = 0.7`.
- **Art**: `structures/turtle_nest.png` (two 16x16 frames: the sand mound and the dug pit with broken shells) and the two egg icons, hand drawn in the master palette through `tools/art` (`structure_sheets.json`, `item_icons.json`).
- **Words**: `nest_turtle` and `spurned_turtle` in `hud_text.tres`.

## Solo

Exactly one offline player finds the nest, digs it alone (a 4 s hold by hand, no tool needed), eats the eggs raw or cooks them in the pot alone, and then cannot ride Vieja on that island; the raft is still guaranteed. Nothing needs a teammate. `test_el_nido_solo.gd` digs, eats, cooks and is refused with one offline player.

## Out of scope

- A nest on islands where Vieja is not offered, and a run-long grudge (design.md D2).
- The ghost net as a generator POI with its own footprint (design.md D5): the net is still drawn with Vieja at her sighting.
- Hatchlings, a nest guarded by its mother, or a morale cost for robbing it.
