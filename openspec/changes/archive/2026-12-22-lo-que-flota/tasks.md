# Tasks: lo-que-flota

## 1. Data

- [x] 1.1 `crossing_tuning.tres`: append `bidon`, `chismosa_seca`, `flare` to `flotsam_items`, 0.25 each in `flotsam_weights`.
- [x] 1.2 `pois/lancha_turistica.tres`: one `flare`, group `lancha`, within 3 tiles.
- [x] 1.3 `pois/balsa_vacia.tres`: one `chismosa_seca`, group `wreck`, within 4 tiles on rock.
- [x] 1.4 `pois/flotsam_line.tres`: `bidon` and `flare`, chance 0.25 each, group `flotsam`, on sand within 6 tiles, no respawn.

## 2. Docs and tests

- [x] 2.1 `test_lo_que_flota.gd` (the tables, the rolls, the tour boat, the empty raft, the flotsam line, no respawn) and `test_lo_que_flota_solo.gd` (1 player offline takes each piece at sea).
- [x] 2.2 `docs/ITEMS.md` sources; `TASKS.md`.
- [x] 2.4 Re-pin and re-record the tests the moved reefs change (design "Risks"); measure the run bot with and without the change (design "Measured").
- [x] 2.3 Archive after review. (ticked at the archive, 2026-12-22: the change is on main, merged through its pull request's CI)
