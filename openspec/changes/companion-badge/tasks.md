# Tasks

Built on 2026-12-10 in the wave-2 checkout without waiting for owner answers. The calls are in proposal.md "Calls made without the owner".

## 1. Contract and rules

- [x] 1.1 `CompanionState` (`game/scripts/npc/companion_state.gd`): the fields, `starting`, `from_variant`, `of_node`, `to_dict`, the group and method names. Verified by `test_companion_badge.gd` (round trip, bad answers, clamping).
- [x] 1.2 `CompanionNeed` (`game/scripts/npc/companion_need.gd`) and `CompanionBadgeTuning` with `game/resources/companion_badge_tuning.tres`. Verified by `test_companion_badge.gd` (the order of needs, the cure's item name in both languages, no meters).

## 2. On the HUD

- [x] 2.1 `CompanionBadge`, `CompanionBadges`, and `RunHud`'s wiring (made in `bind`, placed in `refresh_raft`, hidden by `set_screen_shown`). Verified by `test_companion_badge.gd` with exactly 1 player and a stub NPC (a badge with bars and need, the dictionary form, at most 3, under the meters and clear of every other window, only this run's nodes, freed nodes and a freed session, hidden under a screen, reads only) and the existing `test_run_hud.gd` and `test_hud_windows.gd`.

## 3. Not built (stated in proposal.md "What is missing")

- [ ] 3.1 Followers: an NPC with a companion block, a node that follows and answers the contract, the host's meters, statuses and sync, `JOIN_PARTY` and `LEAVE_PARTY`. Until then no real run shows a badge.
- [ ] 3.2 Read how SPD, Brogue CE and DCSS show allies' state once `reference/` is cloned, and record it in design.md.
- [ ] 3.3 A host-and-client test once a real follower syncs its state.
- [ ] 3.4 The companion's status name (`CompanionStatusData.name_es`) on the badge: today only the need line shows.
