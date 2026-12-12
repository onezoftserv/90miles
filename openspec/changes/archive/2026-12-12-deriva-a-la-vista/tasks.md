# Tasks: deriva-a-la-vista

Built on 2026-12-12 in the shared checkout, after `tarp-sail`, `wreck-repair`, `gulf-stream` and `fogon-a-bordo`. Closes tarp-sail 4.1 and wreck-repair 4.1.

## 1. Drift at sea

- [x] 1.1 `CrossingDrift.Mode`, `mode_of`, `rate_of`, `extrapolate`, `share`, `warning`, `line_for`, `read_mode`; play state `"drift_mode"`, dirty on a change; clients extrapolate
- [x] 1.2 `CrossingArt.drift_shift_px`; the sea slides by it and the crests by the offset

## 2. HUD

- [x] 2.1 `DriftTuning.warn_share`; `CrossingText.drift_warn`, `drift_held`
- [x] 2.2 `CrossingHud`: the strip grows a drift gauge on drifting routes, the line row moves down, the drift line last

## 3. Wreck art

- [x] 3.1 `tools/art/fixes/creatures/wreck.png` and recipe row; `creatures/wreck.png`, `wreck_frames.tres`; `SightingArt.route_frames`, `animation_for_route`; `RouteSightingLook` by route
- [x] 3.2 `tools/art/fixes/structures/launch_deck.png` and recipe row; `structures/launch_deck.png`, `launch_deck_frames.tres`; `StructureArtData.route_decks`; `CrossingDeck` by route
- [x] 3.3 Licences in both fixes folders and both asset folders; contact sheet in `art-pass/`

## 4. Tests

- [x] 4.1 `test_deriva_a_la_vista.gd` (10, exactly 1 player offline): sea and crests slide, coast never slides, the mode and the client's run forward, the warning and the navigator's tell, the gauge, the words fit, the wreck sheet, the wreck's stages, other routes unchanged, the launch's deck
- [x] 4.2 `test_deriva_a_la_vista_net.gd` (host and client): the mode reaches the client, held stands, steered runs forward and the client's sea slides
- [x] 4.3 `tools/art/test_creatures.py` names the wreck sheet
- [x] 4.4 Import clean twice, smoke run clean, `openspec validate deriva-a-la-vista`; ran alone every test file mentioning crossing, drift, sighting, wreck or hud
- [ ] 4.5 The full suite on the branch

## 5. After playing

- [ ] 5.1 Whether 0.6 warns early enough on the Stream, and whether the sliding sea reads at 2 tiles/s
