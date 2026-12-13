# Proposal: el-varadero

## Why

`wreck-repair` 4.2 has waited for "a wreck POI with its own placement, once rolled routes force their starter POI". `la-red-fantasma` built that step: a route the island offers whose chain row names a `starter_poi_id` gets that POI by the usual POI rules, and its carrier waits beside it. Until now only the turtle's ghost net uses it. The stranded launch (`wreck_repair`, "La lancha varada") still lies on whatever shore water is nearest the raft site, and Papo, whose rule follows the launch, stands wherever that happens to be. Nothing on the beach says why a fishing launch would lie there, and the reef hint only says "on the shore".

## What Changes

- **The haul-out** (`resources/pois/varadero.tres`, "El varadero" / "The haul-out"): a few log rollers, a coiled rope and a tar can on the beach sand where fishermen used to drag their boats up. Placement SHORELINE on a BEACH anchor beside the shallows, at least 12 tiles from every POI, walk band 6–36, 6–40, 6–50 and 6–60 s on islands 3 to 6 (template 6–40). No loot: the route's own finds already lay the nails, the resin and the fuel drum.
- **The reef's wreck row names it** (`starter_poi_id = &"varadero"`), and its hint says the launch lies at the haul-out, beside the rollers on the beach.
- **No new generator code**: `PoiPlacer.place_starters` places it, the island text records it as `start wreck_repair varadero <x> <y>`, `IslandLayout` stands it as decor, and `IslandRoutes.place_sightings` puts the launch on the water beside it. Papo, whose rule names the wreck, stands beside the launch as before, so he stands at the haul-out.
- **NPCs never stand on scenery**: `NpcPlacement` counts the island's decor cells as taken, so Papo stands beside the rollers, never on them (without this he took the haul-out's own cell, the first in reading order next to the launch). A role's boxes, signs and pick-ups (`free_cells`) keep off scenery too.
- **Art**: `structures/varadero.png`, one 32x16 frame drawn by hand in the master palette through `tools/art` (`structure_sheets.json`, `structures.py`), its look in `structures/decor_art.tres`, licence lines and a `docs/ASSETS.md` row.

## Solo

Exactly one offline player lands on a reef that rolled the wreck, finds the launch beside the haul-out and Papo standing by it, and alone bails, nails, caulks and fuels the launch and sails it, as before. Nothing about the haul-out needs a teammate, and the raft stays guaranteed. `test_el_varadero_solo.gd` does it with one offline player on a real generated reef through the real shell.

## Out of scope

- Mangroves (no mangrove chain exists) and loot on the haul-out.
- Ramón's camp as a starter POI (fishing-boat 4.3), and a map icon for POIs.
