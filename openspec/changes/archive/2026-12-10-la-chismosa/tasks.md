# Tasks

Built on 2026-12-10 without waiting for owner answers. The calls are in proposal.md "Calls made without the owner" and design.md "Decisions".

## 1. Data

- [x] 1.1 `LightKind`, `LightTuning`, `light_tuning.tres`. Verified by `test_la_chismosa.gd`.
- [x] 1.2 Items `bidon`, `chismosa`, `chismosa_seca`, `torch`; recipes `chismosa`, `torch`, `raft_farol`; their icons (`tools/art/fixes/items/`, `tools/art/item_icons.json`). Verified by `test_la_chismosa.gd`, `test_item_icons.gd`, `test_content_validator.gd`.
- [x] 1.3 `PatrolData.light_sight_factor`, `soldier_light_sight_factor` and their values in `patrol_boat.tres`; `ThreatTuning.lights_hold_raiders`.
- [x] 1.4 `buried_caches.tres`: bidón and dry chismosa rows.

## 2. Lights

- [x] 2.1 `LightSpot`, `LightKeeper` (in hand, fuel, set down, the ground, the raft, marks), `EffectApplier` DECOY. Verified by `test_la_chismosa.gd` (lit at night only, not in the bag or the water, one unit at a time to a dry lamp, the squall, set down and picked up with its fuel, not in water, the farol).
- [x] 2.2 Host and client. Verified by `test_lights_net.gd`.

## 3. Readers

- [x] 3.1 The raid: `RaidLights`, `NightRaid`, `CreatureWorld.is_sheltered`. Verified by `test_la_chismosa.gd` (never inside the radius, leaves new light, food in it is safe, the data switch) and `test_night_raid.gd` unchanged.
- [x] 3.2 The patrol: `LightSight`, `PatrolWatch`. Verified by `test_la_chismosa.gd` (the rule; a boat on its lap spots a lamp carrier out of its beam, not one in the dark, not beyond the reach; no hiding with a lit lamp) and the patrol tests unchanged.
- [x] 3.3 The darkness: `NightDarkness`, its shader, `LightLook`; the shell adds it beside the tint. Verified by `test_la_chismosa.gd` (the shade rule, the clear places, a pick-up in the dark is still taken).

## 4. Documents

- [ ] 4.1 `docs/ITEMS.md`, `docs/GAME_DESIGN.md`, `game/assets/CREDITS.md` (the five own-work icons), `TASKS.md` (the lead's; lines in the report).
- [ ] 4.2 The full suite on the merged branch.

## 5. After playing (owner)

- [ ] 5.1 Is 2.5 tiles of bare-eyes sight right? Is 0.8 too dark on a real screen?
- [ ] 5.2 Clone `reference/` and read how Brogue CE and SPD treat carried light; record it in design.md.
- [ ] 5.3 Decide: bidón and lamp on wrecks and the flotsam line (moves island hashes), a ground recipe for the lamp, the farol only at night at sea, a lamp sound.
