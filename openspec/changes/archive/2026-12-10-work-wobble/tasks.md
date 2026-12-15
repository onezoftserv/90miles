# Tasks

Built on 2026-12-10 in the wave-3 checkout without waiting for owner answers. The calls are in proposal.md "Calls made without the owner".

## 1. Data and sounds

- [x] 1.1 `WorkFxRow`, `WorkFxTuning` and `game/resources/work_fx_tuning.tres` (three materials, ticks, wobble, chips, sound placement), `problems()`. Verified by `test_work_wobble.gd` (loads clean; every prompt id is one the game shows; every colour is in the master palette; every sound is a one-shot of the bank; work that is not labour has no row).
- [x] 1.2 `work_wood`, `work_sand`, `work_leaf` in `tools/audio/sounds.json`, rendered to `game/assets/audio/sfx/`, with `License.txt` and `CREDITS.md` entries and three entries in `sound_bank.tres`. Re-pinned on purpose with dated comments: `test_sound_bank.gd`, `tools/audio/test_sfx.py`, `tools/audio/test_recordings.py` (ids).

## 2. Showing it

- [x] 2.1 `InteractPrompt.held_target()` (read-only).
- [x] 2.2 `WorkFx`, attached by `GameShell` under the tint and bound to the HUD's prompt. Verified with exactly 1 player by `test_work_wobble.gd` (a take-down lands ticks, two or three chips in wood colours, a wobble of at most 2 px that comes home, the tick heard; the camera does not move; letting go stops it; "Reducir destellos" leaves the sound alone; a hold that is not labour shows nothing; a thing freed mid-wobble; a build whose progress rises with nobody holding, as a client sees it).
- [x] 2.3 It never changes the simulation. Verified by `test_work_sound_sim_invariance.gd` (480 frames with and without it, every frame equal; a view that writes is caught).

## 3. Not built

- [ ] 3.1 A work pose for the player (art pipeline).
- [ ] 3.2 Ticks for a timed bench recipe.

## 4. Left open

- [ ] 4.1 A client does not see a teammate's short hold that is not a build. Needs a synced "working on" state on the player (a simulation change, its own change).
- [x] 4.2 A host-and-client test (`test_work_wobble_net.gd`) over ENet: the build case is tested from the shared progress alone, not across a real connection. Done: `test_work_wobble_net.gd` over ENet (2026-12-15; its late-joiner case found a bug, fixed in `obra-vieja`).
- [ ] 4.3 Read how SPD, Brogue CE and DCSS show work or digging once `reference/` is cloned, and record it in design.md.
- [ ] 4.4 Look and listen in the running game: the beat, the chips' arc and the ticks' levels (-9 to -11 dB in the bank) were set by number.
