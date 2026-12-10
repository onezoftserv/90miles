# Tasks

Built on 2026-12-10 without waiting for owner answers. The calls are in proposal.md "Calls made without the owner" and design.md "Decisions".

## 1. Data

- [x] 1.1 `InspectorData`, `npc_inspector_garrido.tres`.
- [x] 1.2 NPC `garrido.tres` (island 3, lobster traps), his look and `garrido_talk.tres`, handwritten es + en, formal voice. Verified by `test_el_inspector.gd` (he is data with handwritten lines).
- [x] 1.3 Ramón's `watched_` states appended to `ramon_talk.tres` (chat, offer, active, done, after), es + en.

## 2. Rules and host

- [x] 2.1 `InspectorData.turns_up` and the `is_gone` hook. Verified by `test_el_inspector.gd` (he turns up on some runs by the seed; a run without him).
- [x] 2.2 `InspectorRules` (carried, the fine). Verified by `test_el_inspector.gd` (the fine is the cheapest way to pay).
- [x] 2.3 `InspectorKeeper` (role "Inspector"): stops, the inspection, loose contraband, running and the patrol, the bribe, `set_state` to every peer and joiner. Verified by `test_el_inspector.gd` (solo: taken with a fine; running brings the patrol; a bribe buys the day; dropped in front of him and left far off).
- [x] 2.4 `NpcRole.reword` and Ramón's watched lines. Verified by `test_el_inspector.gd` (solo: Ramón says his watched lines while he is watched) and `test_first_voices*.gd`, `test_recetas_de_oficio*.gd`, `test_trade.gd` unchanged.
- [x] 2.5 Host and client: `test_people_wave3_net.gd` (the client's lobster is taken from the host's copy; the call reaches the client).

## 3. Balance

- [x] 3.1 `test_run_bot.gd`: 5/5 on 2026-12-10 with the inspector on seed 1's run; attentive solo wins (6 islands).

## 4. Left open

- [ ] 4.1 Read the three roguelikes in `reference/` (not cloned here) and add file and function names to design.md.
- [ ] 4.2 A sound of his own (silent now) and a HUD line for the player who was fined (his call over his head is the only tell).
- [ ] 4.3 A turtle item, when there is one, added to `contraband_ids`.
- [ ] 4.4 An ending or later line that reads his flags.
