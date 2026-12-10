# Tasks

Built on 2026-12-10 without waiting for owner answers. The calls are in proposal.md and design.md.

## 1. Data

- [x] 1.1 `items/flare.tres` (THROW, one DECOY effect), its icon, `FlareTuning`, `flare_tuning.tres`, a buried-cache row, `PatrolData.decoy_sight_tiles` and its value in `patrol_boat.tres`. Verified by `test_bengala.gd`, `test_item_icons.gd`.
- [x] 1.2 `EffectApplier` and `EffectLine` know DECOY. Verified by `test_effect_line.gd`.

## 2. The throw

- [x] 2.1 `FlareThrow`, the keeper's facing, `throw_flare`, the burn, the squall, the limit. Verified by `test_bengala.gd` (the landing along the facing, over water, at the shore, lost at sea; out of the hand, 40 s, gone; the facing kept while standing; the squall and the limit).
- [x] 2.2 Host and client. Verified by `test_lights_net.gd` (a client's use, the host's spot, burning and burnt out on both; a client throws nothing itself).

## 3. The patrol

- [x] 3.1 `DecoyRules`, `PatrolRoute._watch_decoy` and `decoyed`. Verified by `test_bengala.gd` (which flare; a boat on its lap alerts once with cause `flare`; no spot while it burns and a spot after; a lock broken; fog and a boat on the horizon ignore it) and the patrol tests unchanged.

## 4. Documents

- [ ] 4.1 `docs/ITEMS.md`, `docs/GAME_DESIGN.md`, `TASKS.md` (the lead's; lines in the report).
- [ ] 4.2 The full suite on the merged branch.

## 5. After playing (owner)

- [ ] 5.1 Is 40 s too generous? Should a flare on a quiet lap call the squad at all?
- [ ] 5.2 Decide: soldiers blinded too, an aim preview, a thrown bottle as the cheap noise twin, a sound.
- [ ] 5.3 Clone `reference/` and read DCSS's noise and Brogue CE's lures; record it in design.md.
