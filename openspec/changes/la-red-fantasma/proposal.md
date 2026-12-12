# Proposal: la-red-fantasma

## Why

`ChainRouteEntryData.starter_poi_id` has said since content-data "a rolled route forces its starter POI into the island", and nothing reads it. Three follow-ups wait on it: `TASKS.md` ("The ghost net as a generator POI once `starter_poi_id` forcing exists"), `turtle-route` 4.3 and `el-nido` 5.1. `docs/ISLANDS.md` lists the ghost net as a reef POI ("Vieja the turtle, tangled, 70%"), but today Vieja waits in the water by the raft site and the net is only drawn on her sprite. The 70% itself was built by `el-nido` through the row's `chance`; what is missing is the place.

## What Changes

- **The generator's starter-POI step** (`PoiPlacer.place_starters`): after every other step, on a stage of its own (`starters`, the seventh stream of `IslandGenerator.STAGES`), each route the island offers whose chain row names a `starter_poi_id` gets that POI, placed by the usual POI rules (anchor terrain and placement, walk band from `poi_walk_s`, pieces), at least its minimum distance from every POI. It is kept off the island's POI list (`PoiPlacer.starters`), so the zone count, spacing, spread and walk checks never see it and it never costs an attempt. One that fits nowhere is skipped: its route stays offered and its carrier waits by the raft site as before. Nothing placed before moves.
- **The island text records it**: `IslandLayoutData.route_starts` (route id to the anchor cell) and `route_start_pois` (route id to the POI id), written as `start <route> <poi> <x> <y>` lines after `routes`, in route-id order. An island without a starter keeps its text and hash byte for byte. `parse` refuses a malformed, repeated or unknown-POI start; `IslandLayout` reports a start of a route the island does not offer or off the map.
- **The ghost net** (`resources/pois/red_fantasma.tres`, "La red fantasma" / "The ghost net"): on the shoreline rock beside the shallows, at least 12 tiles from every POI, in the walk band 12–36, 12–40, 12–50 and 14–60 s on islands 3 to 6 (template 12–40). No loot. The reef's `turtle` row names it (`starter_poi_id = &"red_fantasma"`) and its hint says where she is.
- **Vieja at her net**: `IslandRoutes.place_sightings` places a route with a start before the others, on the water cell nearest its start (beside the net's rock), instead of by the raft. Her nest follows her as before.
- **The net is drawn on every peer from the layout**: `IslandLayout` puts each start in `decor` under its POI id, so `DecorView` draws it from its look (`structures/decor_art.tres`), and every keeper that keeps clear of standing scenery (buried caches, heavy finds, the tide band, the manual, the nest, raids, wildlife, the hidden pieces) keeps clear of it. Drawing only.
- **Art**: `structures/red_fantasma.png` (one 32x16 frame), hand drawn in the master palette through `tools/art` (`structure_sheets.json`, `structures.py`), licence lines and a `docs/ASSETS.md` row.

## Solo

Exactly one offline player finds Vieja tangled beside her net on the reef's rock shore, frees her alone (8 s by hand, 3 s with a blade), feeds her three fish and rides her alone, as before; nothing about the net needs a teammate, and the raft is still guaranteed. The starter step reads no party size. `test_la_red_fantasma_solo.gd` does it with one offline player on a real generated reef.

## Out of scope

- Loot on the net (design.md D6) and cutting the net apart once she is free.
- Other starter POIs: the wreck of `wreck-repair` (its 4.2) and Ramón's camp can now name one in their chain rows; each is its own change.
- A map icon for POIs.
