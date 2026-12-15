# Tasks: las-cartas

Built on 2026-12-12 after `la-pala`, from the todo-aparece follow-up "Then: the compass, charts and shovel-oar capabilities".

## 1. Capabilities
- [x] 1.1 `DriftTuning.navigator_capabilities` (STEER, NAVIGATE_STREAM) replaces the two item ids; `CrossingDrift.is_navigator` asks `capability_slot` for each
- [x] 1.2 `gulf_stream.tres`: the sender's compass and charts and the finder's charts as HAS_CAPABILITY conditions
- [x] 1.3 rutas-claras' refusal words a missing capability (`RouteRefusal.TOOL`, HUD refusal `route_tool`: "Te falta con qué %s."), so a refused stream names the tool, not "Ahora no se puede." (2026-12-13, after #205)

## 2. Tests
- [x] 2.1 `test_las_cartas_solo.gd` (1 player, offline): an item that steers and is not the compass counts with the charts for the drift and the route, the compass or the charts alone never, the secret pieces never; a refused stream names the tool it wants
- [x] 2.2 The Gulf Stream, drift, tarp sail and gear tests unchanged; `test_rutas_claras.gd` checks the new line in both languages

## 3. Follow-ups
- [ ] 3.1 REVEAL_LAYOUT: the charts show an island's places, with the map view that Experiencia's map knowledge also needs
