# Tasks

Built on 2026-12-10 without waiting for owner answers. The calls are in proposal.md and design.md.

## 1. Data and rules

- [x] 1.1 `SmoulderTuning`, `smoulder_tuning.tres`, `SmoulderRules`. Verified by `test_smouldering_scrub.gd` (the numbers, the sky, the place by seed, by fire and away from players).
- [x] 1.2 `hud_text.tres`: the verb "Pisar" and the label "el humo" for `stamp_out`.

## 2. The patch

- [x] 2.1 `SmoulderPatch` and the keeper's roll, window, flare, burn-out, rain and travel. Verified by `test_smouldering_scrub.gd` (one patch and never a second, one a day, nothing off midday, in the wet, on island 1 or at no odds; the fire's odds and place; the 2 s stamp; flared smoke is a smoke source the patrol's own rule alerts on once a lap; it burns out; the squall; travel).
- [x] 2.2 Host and client. Verified by `test_lights_net.gd` (the patch, its prompt and its flare on the client; a client's stamp reaches no one; gone when the host stamps it).
- [x] 2.3 The run bot still wins seed 1 (`test_run_bot.gd`).

## 3. Documents

- [ ] 3.1 `docs/GAME_DESIGN.md`, `TASKS.md` (the lead's; lines in the report).
- [ ] 3.2 The full suite on the merged branch.

## 4. After playing (owner)

- [ ] 4.1 Are 45 s and 20 % right? Does it come too often after a night by the fire?
- [ ] 4.2 Decide: a notice line and a crackle, a cost for stamping barefoot, only cells the patrol can see.
- [ ] 4.3 Clone `reference/` and read Brogue CE's burning terrain; record it in design.md.
