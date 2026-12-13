## 1. Data

- [x] 1.1 `items/snare.tres`: `trap_catches` `[land_crab, hutia]`; the net unchanged; verified by `test_la_jutia.gd`
- [x] 1.2 `practica_tuning.tres`: `hutia_raw` joins `trap_catches`; verified by `test_la_jutia.gd`
- [x] 1.3 `creatures/hutia.tres`: the hint's added sentence, Spanish and English

## 2. Tests

- [x] 2.1 `test_la_jutia.gd` (1 player, offline, a real reef): the data; a hutía by the snare through the night is raw hutía at dawn with a 1 s hold, the snare wears a use, and taking it is Pesca practice; the net with a hutía beside it catches nothing; a snare that noted a crab and a hutía catches one, as the second roll picks
- [x] 2.2 Import twice, smoke run, `test_la_jutia.gd`, `test_el_lazo.gd`, `test_el_lazo_net.gd`, `test_la_practica.gd`, `test_gear_items.gd` (its trap check now names the hutía on the snare) and the hutía's tests pass

## 3. Docs

- [x] 3.1 TASKS.md: the `la-jutia` entry, and content-batch-2's "`hutia` joins the snare's `trap_catches`" marked built
- [x] 3.2 `OPENSPEC_TELEMETRY=0 openspec validate la-jutia` passes
