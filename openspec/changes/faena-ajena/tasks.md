# Tasks

Built on 2026-12-14 from the wave-3 leftovers (work-wobble tasks.md 4.1) without waiting for owner answers. The calls are in proposal.md "Calls made without the owner".

## 1. The synced row

- [x] 1.1 `WorkShown` (`game/scripts/net/work_shown.gd`): `to_net`, `hold_fraction`, `valid`, `take`, `fraction` with the local clock.
- [x] 1.2 `PlayerNet.net_work`, written in `_write_shadow`, taken in `apply_host_state`; `StateSync` property 32 (always, at spawn; 29 until 2026-12-15, when `cuenta-regresiva` took 29 to 31). Re-pinned `test_player_state_sync.gd`'s field list on purpose, with a dated comment.
- [x] 1.3 `PlayerBody.work_shown` and `work_fraction()`.

## 2. Showing it

- [x] 2.1 `HudRing.draw_on`, used by the prompt's ring and by `BodyMarks`.
- [x] 2.2 `BodyMarks`: a teammate's hold ring (not over this peer's player; below the rope and the eyes; counted by `has_marker`). `RunHud` binds it with the local peer.
- [x] 2.3 `WorkFx`: a teammate's synced hold lands on a client.

## 3. Tests

- [x] 3.1 `test_faena_ajena_solo.gd`, exactly 1 player, offline: the row follows the hold and empties on release and on completion; no ring over the lone player; the row's validation; the run is the same with and without the row read.
- [x] 3.2 `test_faena_ajena_net.gd`, a host and a client over ENet: the client sees the host's take-down as a filling ring over the host's player and its work landing, and loses both when the host lets go; the host sees the client's hold as a ring over the client's player; neither peer draws a ring over its own player.
- [ ] 3.3 Hand test, host and client as two processes: a teammate's ring over a palm climb and a take-down, by eye. Needs a person at both windows.

## 4. Left open

- [ ] 4.1 A work animation for the player (art pipeline), which would let the ring go.
