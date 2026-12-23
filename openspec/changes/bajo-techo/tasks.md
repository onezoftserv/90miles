## 1. Inside is inside

- [x] 1.1 `HOUSE_ROWS` and `HOUSE_SIDE` on `IslandLayout`, shared with `NpcPlacement`; `inside` on `PoiData` and `ParajeData` with its value on the buildings of another size; `roof_back_rows` gone.
- [x] 1.2 `GridTerrain.indoors` and `is_indoors`, read by the shade, the shelter, the wetness, the rest and the two weather overlays; the tide's copy of the ground keeps it.
- [x] 1.3 The shallows under a building kept in `indoors` and the water asked of the ground of the moment; `RestKeeper` gets up whoever the sea reaches.
- [x] 1.4 `cells_inside`: nobody beside a wide roof or past a house's corners is inside; `inside` in blocks, so a building names its shape.

## 2. A palm is no roof

- [x] 2.1 The palm lines, `palm_tiles` and the swap in `MeterVoices`; the coast cay lady's three lines promise no shade.

## 3. Checks

- [x] 3.1 Every building's picture against its ground on sixteen islands, at high tide and at low; what an island holds with that ground and without; a before and after dump of 15 islands with 3 seeds each.
- [x] 3.2 One-player offline tests: noon, siesta, rain, the wait, the night, the hurricane, the low tide in the kiosk, the surge in the house, beside the hut, the palm. Each fails with its part undone.
- [x] 3.3 Played solo before and after: the hut at noon and in a squall, beside it, and the kiosk at the noon tide.
- [x] 3.4 Import, smoke, `openspec validate bajo-techo --strict`.
