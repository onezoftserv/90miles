# Tasks

Built on 2026-12-10 without waiting for owner answers. The calls are in proposal.md "Calls made without the owner" and design.md "Decisions".

## 1. Data

- [x] 1.1 `InformerData`, `npc_informer_eusebio.tres`.
- [x] 1.2 NPC `eusebio.tres` (island 5), his look and `eusebio_talk.tres`, handwritten es + en, formal voice. Verified by `test_el_chivato.gd` (he is data with handwritten lines).

## 2. Rules and host

- [x] 2.1 `InformerWatch`. Verified by `test_el_chivato.gd` (his day as pure state: grace, two tells, informing, signals, a new day).
- [x] 2.2 `InformerKeeper`: noticing by sight and reach, the tribute paid with the hold, state to every peer and joiner. Verified by `test_el_chivato.gd` (solo: unseen owes nothing; seen, the grace runs; the tribute lasts the day; a late tribute stops the signal) and `test_people_net.gd`.
- [x] 2.3 Informing: boats to the horizon, `CreatureSpawner.call_patrol()`, the signal noise. Verified by `test_el_chivato.gd` (solo: informing brings the patrol boat sooner), `test_creature_spawner.gd`, `test_patrol_solo.gd` unchanged.

## 3. Balance

- [x] 3.1 `test_run_bot.gd`: 5/5 on 2026-12-10, seed 1 attentive solo wins.

## 4. Left open

- [ ] 4.1 Read the three roguelikes in `reference/` (not cloned here) and add file and function names to design.md.
- [ ] 4.2 A sound of his own for the warnings and the signal (silent now).
- [ ] 4.3 An ending or later line that reads the `chivato_informed` flag.
