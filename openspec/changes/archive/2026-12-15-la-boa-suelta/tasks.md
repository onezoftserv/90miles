# Tasks: la-boa-suelta

- [x] 1 Tests: `test_la_boa_suelta.gd` (1 player offline: the spare is data; held at 42 it squeezes to 22 and lets go; held at 12 it lets go untouched; three unmashed holds from full leave them alive)
- [x] 2 `GrabData.spare_health`, the check in `HiddenAmbush._hold`, `spare_health = 15.0` on the boa
- [x] 3 Run bot: a pinned body mashes; the evade step backs away from a boa that has shown itself
- [x] 4 Lighthouse lane, careful solo, 40 seeds: no boa deaths
- [x] 5 Full GUT in CI (ticked at the archive, 2026-12-15: the change is on main, merged through its pull request's CI)
