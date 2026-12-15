# Tasks: el-apagon

## 1. Data

- [x] 1.1 `GeneratorData` and `PoiData.generator`; `LightSpot.Source.FIXED` appended; LIGHTS_OUT's comment (D1, D4, D6); verify: the data test loads them
- [x] 1.2 `pois/planta_electrica.tres` (its generator, its description) and `set_pieces/el_apagon.tres` (anchored at the shed, chance 0.5, from midnight, LIGHTS_OUT); the content check's reports (content-data); verify: the catalog loads both with no errors, and the check reports a bad fuel item, light, light POI and piece

## 2. The generator

- [x] 2.1 `Generator` (`scenes/levels/generator.gd`) stood by `PoiFittings` on every peer: states, holds, prompts, fuel (D2, D3); verify: unit tests of a start with a jug, none without, stop and start again, the fuel running out, the fix's hold with a companion
- [x] 2.2 The fixed light: `LightKeeper` reads the group `fixed_lights` (D4); verify: a light on the hotel's anchor at night while running, none by day, stopped or cut; the dogs keep 5 tiles off it
- [x] 2.3 The apagón (D5): the roll, the trigger (a pack hunting, or midnight), LIGHTS_OUT, once a stay; verify: cut when a dog sets out, cut at midnight with no hunt, never on a stay without it or at seed 0, fixed and not cut again
- [x] 2.4 The network (D9): state to clients, the joiner's state, the lines (D7); the look at the shed (D8)

## 3. Tests and docs

- [x] 3.1 `test_el_apagon.gd` (data, fuel, holds, light, apagón), `_solo.gd` (1 player, offline, through the shell: start at nightfall, the dogs off the lit hotel, the cut, the fix), `_net.gd` (a client starts it, both see the light, a joiner after the cut); verify: all pass
- [x] 3.2 The run bot (D10): paired resort runs equal
- [x] 3.3 Docs: `docs/ISLANDS.md` (set piece 8 built as, the resort's generator), `docs/ITEMS.md` (the jug's new use), `TASKS.md`
- [x] 3.4 Final checks: import twice clean, smoke 0 problems, the art and audio tool tests, `openspec validate el-apagon`, the 39 affected test scripts locally (the data-class test re-pinned for `GeneratorData`), the full suite in CI's three shards
