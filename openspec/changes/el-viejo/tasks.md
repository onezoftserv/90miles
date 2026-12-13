# Tasks: el-viejo

Milestone G "Bosses: old crocodile nest", built 2026-12-13. The calls are in design.md.

## 1. The boss

- [x] 1.1 `CreatureData.Behavior.NEST_GUARD`; `scripts/ai/nest_guard.gd` (D1 to D5).
- [x] 1.2 `resources/creatures/el_viejo.tres`, the crab counter, apunte, feat lines.
- [x] 1.3 The spawner reads `chain_ids` and `poi_ids` (D6).
- [x] 1.4 Art: `el_viejo.png` via `tools/art/creatures.py`, frames, creature art entry, licence lines (D7).

## 2. Tests and checks

- [x] 2.1 `test_el_viejo.gd`: every rule with exactly 1 player, offline, and the POI placement.
- [x] 2.2 Pins: `test_creature_content` (last behaviour), `tools/art/test_creatures.py` (sheet ids).
- [ ] 2.3 Once the mangrove is on main: the content validator passes and a solo run lands on the mangrove and finds El Viejo by the skiff (`test_el_viejo_solo.gd`).
