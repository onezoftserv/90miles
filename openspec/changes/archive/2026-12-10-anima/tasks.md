# Tasks

## 1. Data

- [x] 1.1 `AnimaTuning` and `anima_tuning.tres` (cooldowns, gap, reach, warn radius, nudge limits, mark, cue, hint).

## 2. The host's rule

- [x] 2.1 `Anima`: who may ask, where, how often; point, warn, nudge. Verified by `test_anima.gd` (a dead solo player refused; the living refused; reach; cooldown and gap; a warning only with a real threat; the nudge's distance, direction and limits; never into water).
- [x] 2.2 `CoopSession.ask_anima`, `request_anima`, `show_anima`, `anima_shown`. Verified by `test_anima.gd` and `test_anima_net.gd` (a dead client's point reaches the host and the client; a living client's ask and a repeat are not answered).

## 3. What players see and press

- [x] 3.1 `AnimaView`: the ring, the gust, the puff, the local cursor. Verified by `test_anima.gd` (a mark fades and goes; a made-up act draws nothing).
- [x] 3.2 `AnimaControl` in `RunHud` for co-op: active only for a dead player who watches; the hint line. Verified by `test_anima.gd` (co-op HUD; a solo HUD has neither keys nor view).

## 4. Not done

- [ ] 4.1 A sound for the gust (`anima_gust` is silent until the bank has it).
- [ ] 4.2 A hand check with two windows: the cursor with a mouse and with a gamepad, the marks over a real island.
- [ ] 4.3 The full suite on the merged branch (run by the session that merges the parallel slices).

## 5. After playing (owner)

- [ ] 5.1 Are 6, 20 and 30 s right? Should a warning also call a rock or a fin at sea?
