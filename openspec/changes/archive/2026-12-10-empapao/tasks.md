# Tasks

Built on 2026-12-10 in the wave-3 shared checkout. The calls are in proposal.md "Calls made without the owner".

## 1. Data

- [x] 1.1 `SoakTuning` and `game/resources/soak_tuning.tres`. Verified by `test_empapao.gd` (`test_the_numbers_are_data`).
- [x] 1.2 `DataEnums.Status.SOAKED` (appended); `hud_text.tres` status word "ropa mojá" / "wet clothes" and the wasted line. Verified by `test_hud_text.gd`.

## 2. The status

- [x] 2.1 `SurvivalMeters.wetness`, `set_wetness`, `wetness_ratio`, `_soak`, `_soaked_heat`; `MeterContext.raining`, `drying_fire`; `ClimateState.rain` from `WorldSky`; `PlayerBody._meter_context`. Verified by `test_empapao.gd` (a swim, a deck, rain and a roof, the sky's flag, the drying order, the fire, Calor).
- [x] 2.2 `Crafter.recipe_time` through `_wet_hands`. Verified by `test_empapao.gd` (`test_wet_hands_light_a_fire_slower`).
- [x] 2.3 `player.tscn` syncs `SurvivalMeters:wetness`. Re-pinned: `test_player_state_sync.gd` (one more field).

## 3. Seen

- [x] 3.1 The "Mojao" row in `meters_hud.tscn` and `MetersHud`; `SoakLook.icon()`. Verified by `test_empapao.gd` (`test_the_hud_shows_mojao_with_the_wetness_as_its_bar`).
- [x] 3.2 Drips in `BodyMarks`; `SoakLook.drip_offset`. Verified by `test_empapao.gd` (the drips test and the solo run).

## 4. Checks

- [x] 4.1 Exactly 1 player, offline, on the real sandbar: `test_solo_a_swim_soaks_and_the_noon_sun_dries`.
- [x] 4.2 The existing survival, status, meters HUD and fire tests.
- [ ] 4.3 The run bot's pinned seed (see the build report for the result on the shared checkout).
- [x] 4.4 A host-and-client test that the client's "Mojao" bar follows the host's (the status bit and the float use the synchronizer the bleeding time uses, pinned by `test_player_state_sync.gd`; no own net test was written). Done: `test_empapao_net.gd` over ENet (2026-12-15).
- [ ] 4.5 The full suite on the merged branch (run by the session that merges the parallel slices).

## 5. After playing (owner)

- [ ] 5.1 Is ×0.6 on Calor too kind, and ×1.5 on the fire too mild to notice?
- [ ] 5.2 Clone `reference/` and check how SPD, Brogue CE and DCSS treat water and fire on the player; record it in design.md.
- [ ] 5.3 Decide: soaked tinder (kept dry in a sealed container), faster spoilage of open food while soaked, a towel item.
