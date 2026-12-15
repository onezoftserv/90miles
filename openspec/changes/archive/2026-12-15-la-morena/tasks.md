# Tasks

Third DST pass, built 2026-12-11 without owner answers (calls in proposal.md). Depends on `la-pelea`.

## 1. Brain and data

- [x] 1.1 `HiddenAmbush` brain. Verified by `test_la_morena.gd` (1 player, offline).
- [x] 1.2 `morena.tres` and its reef spawn rule. Verified by `test_la_morena_solo.gd`, `test_creature_content.gd`, `test_creature_spawner.gd`, `test_content_validator.gd`.
- [x] 1.3 Drawn shape (bubbles, head). Verified by `test_creature_art.gd`, `test_creature_anim.gd` (no art entries broken).
- [x] 1.4 The full suite and the run bot on the branch. (ticked at the archive, 2026-12-15: the change is on main, merged through its pull request's CI)

## 2. After playing

- [x] 2.1 A bite sound and a splash as it sinks: `moray_bite` on SINK (`el-golpe`, 2026-12-13).
- [x] 2.2 Sprite frames from DawnLike or kitbashed, to replace the drawn shape: hand-drawn by `art-bestiario` (#187).
- [ ] 2.3 Lionfish and sea snake as more `HIDDEN_AMBUSH` files (BESTIARY 19, 23).
