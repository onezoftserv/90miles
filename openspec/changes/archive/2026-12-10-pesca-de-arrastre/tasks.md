# Tasks

Built on 2026-12-10 in the shared checkout (wave 3), without waiting for owner answers. The calls are in proposal.md.

## 1. Data

- [x] 1.1 `TrollTuning` and `resources/troll_tuning.tres` (numbers and four lines, es/en).
- [x] 1.2 `hud_text.tres`: verbs "Echar" and "Recoger", labels "el cordel por la popa" and "el cordel". Verified by `test_hud_text.gd`, `test_pesca_de_arrastre.gd`.

## 2. Crossing

- [x] 2.1 `CrossingTroll` and `TrollPoint`: pay out, bite, reel and ease, landed, parted, got away, the drawn line. Verified by `test_pesca_de_arrastre.gd` (1 player, offline; one two-rider test).
- [x] 2.2 Bites rolled 1 or 2 a crossing with their own generator. Verified by the same file.
- [x] 2.3 Blood: `draw_shark`, `CrossingPlan.append_late` / `late_array` / `read_late`, the third value of `to_array`. Verified by `test_pesca_de_arrastre.gd` and `test_crossing_sea_changes_net.gd` (host and client: same index, fin on the client).
- [x] 2.4 Play state `"troll"` and `"late"`; HUD lines.

## 3. Checks

- [x] 3.1 Every `test_crossing_*.gd` file (plans, pacing, snapshot, shark, shoo unchanged), `test_el_lanchero.gd`, `test_run_bot.gd`, the import and the smoke run.
- [ ] 3.2 The full suite on the merged branch (the lead).

## 4. After playing (owner)

- [ ] 4.1 Is the rhythm readable without sound; is 2 fish right; should the bot fish?
- [ ] 4.2 A reel sound and a splash; a bigger fish item of its own.
