# Proposal: deriva-a-la-vista

## Why

`tarp-sail` and `gulf-stream` made the trade wind and the Gulf Stream push a crossing east toward an overshoot line, but nothing on screen shows it: the drift is a number the host keeps, and the first a player learns of it is landing past the island, spent and without the raft. `wreck-repair` added the lancha varada, which is still drawn as the whole fishing boat at every stage. This change closes their follow-ups: tarp-sail 4.1 and wreck-repair 4.1.

## What Changes

- **The drift is seen at sea.** On a route that drifts, the crossing's sea and its crests slide west under the vessel by the drift's offset, so the vessel is seen carried east over the water. Drawing only (`CrossingArt.drift_shift_px`, `CrossingSea`, `CrossingArt.crests`); hazards, decks and collisions do not move.
- **Every peer knows why it drifts.** `CrossingDrift.Mode` (none, pushed, steered, held by a navigator, wrong wind) is the host's and travels in the play state as `"drift_mode"`, sent at once when it changes. Clients run the drift forward at that mode's rate between messages (`CrossingDrift.extrapolate`), as they already do for the steering, so the sea slides smoothly. The host's offset still wins on every message.
- **An overshoot warning on the crossing HUD.** On a route that drifts, the strip grows 4 px and draws a drift gauge under its track that fills east toward the line, orange and then alert red past the warn share (`DriftTuning.warn_share`, 0.6). The line row moves down under it. While the vessel is still pushed past the warn share, the line says "¡Nos vamos pa'l este!" ("We're going east, asere!"). When a navigator aboard starts holding the course, it says "¡Rumbo aguantao, asere!" ("Course held, asere!") for the usual line time. Coast routes keep the strip as it was.
- **Wreck art.** The lancha varada has its own sighting sheet (`creatures/wreck.png`, six 48x32 frames): half sunk until bailed, bailed with holes while its parts go in, and mended once it takes riders. `SightingArt.route_frames` names it by route id over its vessel's frames. At sea, wreck-repair's launch draws its own mended deck (`structures/launch_deck.png`, the boat deck with plank patches), named by `StructureArtData.route_decks`. Both are kitbashed by hand from our own fishing boat and boat deck sources, through `tools/art`.
- Data: `warn_share` in `drift_tuning.tres`; `drift_warn` and `drift_held` in `crossing_text.tres`; `route_frames` in `sighting_art.tres`; `route_decks` in `structure_art.tres`.

## Solo

Everything works with one player, offline. `test_deriva_a_la_vista.gd` drifts a 1-player tarp-sail raft and checks the sea and crests slide with it, the warning shows past the warn share and gives way to the navigator's tell, the gauge only grows on a drifting route, the wreck picks its stage frames and the launch sails on its own deck. `test_deriva_a_la_vista_net.gd` covers a host and a client.

## Impact

- `game/scripts/crossing/crossing_drift.gd`, `drift_tuning.gd`, `crossing_text.gd`; `game/scenes/crossing/crossing.gd`, `crossing_hud.gd`, `crossing_sea.gd`, `crossing_deck.gd`; `game/scripts/art/crossing_art.gd`, `sighting_art.gd`, `structure_art_data.gd`; `game/scenes/art/route_sighting_look.gd`.
- New art: `game/assets/art/creatures/wreck.png`, `wreck_frames.tres`; `game/assets/art/structures/launch_deck.png`, `launch_deck_frames.tres`; their hand sources in `tools/art/fixes/` and recipe rows.
- No new autoload, RPC or scene.
