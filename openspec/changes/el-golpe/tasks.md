# Tasks: el-golpe

## 1. The swing

- [x] 1.1 `attack_for` reads the weapon before the swing; `show_swing` carries `weapon_id` (design.md D2).
- [x] 1.2 `SwingArc.weapon` drawn at the arc's leading edge, turned along it; `weapon_point` (D3).

## 2. The bite

- [x] 2.1 `moray_bite` in `tools/audio/sounds.json`, built with `sfx.py --only moray_bite`; the bank entry; the alarm tier in `mix.json` and `mix.py --apply`; `License.txt` and `CREDITS.md` (D4).
- [x] 2.2 `morena.tres` plays it on SINK.

## 3. Housekeeping

- [x] 3.1 TASKS.md's patrol boat and pod sprite lines; la-morena 2.1 and 2.2; la-pelea 4.1 and 4.2.

## 4. Tests

- [x] 4.1 `test_el_golpe.gd`: the tool sweeps with the arc; a bare hand draws none; the moray's SINK sound and its bank entry; the art the task list waited for is loaded.
- [x] 4.2 `test_el_golpe_solo.gd`: exactly 1 player, offline, through the shell: a spear swing carries the spear's icon, a bare-hand swing none.
- [x] 4.3 Re-pinned `test_sound_bank.gd`, `tools/audio/test_sfx.py`, `tools/audio/test_recordings.py`; `python3 -I -m pytest -q tools/audio` (45 passed).
