# Tasks

Built 2026-12-12, with the calls made in design.md (no owner answers). Ships before `el-estrecho`, which reuses the pass.

## 1. The plan

- [x] 1.1 `CrossingBeat.Kind.CUTTER` (appended) with sides and "in port". `from_array` checks them. Verified by `test_el_guardacostas.gd`.
- [x] 1.2 `CutterTuning` and `cutter_tuning.tres` (numbers and lines, Spanish then English, the loudhailer in formal Spanish).
- [x] 1.3 `CutterPass`: the window, the squall and the tow; `IslandTravel.closes_act()`; `Crossing.launch` applies it after the bottle. Verified by `test_el_guardacostas.gd` and `test_el_guardacostas_solo.gd` (the coast cay's crossing has it, the sandbar's does not).

## 2. The pass

- [x] 2.1 `CrossingCutter`: the call, the sweep, the spot, the chase, the ram, the lines and the play state. Verified by `test_el_guardacostas.gd` (1 player: tie down, paddle away, spotted then lost, ignored then caught, a swimmer unseen; 2 players: one standing shows the raft; malformed state).
- [x] 2.2 `Crossing.catch_all()` and `CrossingResult.caught`. The ram hands off to La captura through the existing keepers. Verified by `test_el_guardacostas_solo.gd` (caught, the scene plays, back to the sandbar with no raft).
- [x] 2.3 `CrossingCutterLook` (drawn shapes in the master palette) and the HUD line.
- [x] 2.4 Sync through the `Crossing` node every peer has. Verified by `test_el_guardacostas_net.gd` (host and client: the chase, the beam, the caught result and the capture reach the client).

## 3. The run bot

- [x] 3.1 The bot ties down for the sweep and paddles to the dark side once spotted (`tests/helpers/run_bot.gd`). `test_run_bot` re-pinned to a new seed (see its dated comment).

## 4. After playing

- [x] 4.1 The cutter's pixel art (hull, light, beam) through `tools/art`. Done in `a-bordo`: `creatures/cutter.png` (4 frames of 96x48) with the beam still drawn in code from its lens. The sound and voice pass moved to 4.4.
- [ ] 4.2 Dropping flotsam as a decoy, once riders can drop things at sea on purpose.
- [ ] 4.3 A warning on the coast cay itself (an NPC's line or a sign) before the party sets out.
- [x] 4.4 An engine and loudhailer sound for the cutter (built by `el-megafono`, 2026-12-12: the motor, the loudhailer on each line, a siren at the spot). Its lines are written; a read-aloud pass comes with the hand playtest.
