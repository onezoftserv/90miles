# Tasks

Built on 2026-12-10 in the shared wave-2 checkout, on top of `animo-auras` and `luto`.

## 1. Data

- [x] 1.1 `duelo_lines.tres` pools `epitaph` (6), `cruz_visit` (3), `cruz_before` (3); `duelo_tuning.tres` `cruz_aura_id`, `cruz_look`, `lines_id`. Verified by `test_luto.gd` (both languages, tone checks), `test_content_validator.gd`.
- [x] 1.2 `Perfil` `[cruz]` section, `has_cruz`, `keep_cruz`, `clear_cruz`. Verified by `test_la_cruz.gd` (round trip in a scratch file; the libreta's line survives).

## 2. The cross

- [x] 2.1 `AnimoPlaces.raise_cross`, `fell_cell`, `_on_died`. Verified by `test_la_cruz.gd` (on the cell, an epitaph of the pool, the sticks look, the aura beside it, none at sea).
- [x] 2.2 The visit: `LibretaKeeper` note hooks, `AnimoPlaces.visited`. Verified by `test_la_cruz.gd` through the shell.
- [x] 2.3 Two peers and a joiner: `receive_cross`. Verified by `test_duelo_net.gd`.

## 3. Solo

- [x] 3.1 Kept in the profile on a 1-player death; stands on its island in the next run; reading writes the line and clears it; a death in the water waits by the shore. Verified by `test_la_cruz.gd`, exactly 1 player, offline.

## 4. Not done

- [ ] 4.1 The cross holding the dead player's items.
- [ ] 4.2 A cross for a death at sea in co-op.
