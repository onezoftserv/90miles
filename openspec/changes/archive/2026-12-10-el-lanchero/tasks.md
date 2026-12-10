# Tasks

Built on 2026-12-10 without waiting for owner answers. The calls are in proposal.md "Calls made without the owner" and design.md "Decisions".

## 1. Data

- [x] 1.1 `BoatmanData`, `npc_boatman_yoyo.tres`.
- [x] 1.2 Items `spark_plug`, `fuel_hose` with hand-drawn icons in the master palette. Verified by `test_content_validator.gd`, `test_art_tracked.gd`, `test_art_palette.gd`.
- [x] 1.3 NPC `yoyo.tres` (island 5), his look and `yoyo_talk.tres`, handwritten es + en. Verified by `test_el_lanchero.gd` (he is data with handwritten lines).

## 2. Rules and host

- [x] 2.1 `BoatmanJob`. Verified by `test_el_lanchero.gd` (his favour as pure state).
- [x] 2.2 `BoatmanKeeper`: scattered parts, hand-over with the hold, the hurry call, leaving at dusk, the consolation, state to every peer and joiner. Verified by `test_el_lanchero.gd` (solo: parts fix the motor and set the tow; he hurries and leaves at dusk) and `test_people_net.gd`.
- [x] 2.3 Heavy finds beside him count for two. Verified by `test_el_lanchero.gd` (solo: a heavy find dragged beside him).

## 3. The tow

- [x] 3.1 `LancheroTow` and its one call in `crossing.gd`. Verified by `test_el_lanchero.gd` (the tow cuts the start of a plan), `test_crossing_plan.gd` and `test_crossing_solo.gd` unchanged.

## 4. Left open

- [ ] 4.1 Read the three roguelikes in `reference/` (not cloned here) and add file and function names to design.md.
- [ ] 4.2 A HUD line or a drawn launch at the start of a towed crossing.
- [ ] 4.3 Sound: his motor catching, his leaving.
