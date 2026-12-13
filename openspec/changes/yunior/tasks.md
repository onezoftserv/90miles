# Tasks: yunior

## 1. Data

- [x] 1.1 `NpcSpawnRuleData.own_roll`; `CompanionData.panic_creature_ids`, `panic_tiles`, `panic_morale`.
- [x] 1.2 `npcs/yunior.tres`: rule (own roll, 0.4, islands 2 to 5, scrub or dune), block (FIRST_FEEDER, 60 health, ×0.5, start 15, flask 40, company, seats 0, swim 12, left behind −20, sharks), arrival ending 4, roles (chair, Solo's last wall), flags.
- [x] 1.3 `dialogue/yunior_talk.tres` (greet, ask_food, join, prompt, prompt_flask, chat, flask lines, hunger lines, shark_panic, refuse_vessel, ending lines) and `yunior_libreta.tres`; `scenes/npc/looks/yunior.tres`.

## 2. Code

- [x] 2.1 `CompanionLot`: an own-roll rule is out of the lot and its count; `own_island(run_seed, npc)`.
- [x] 2.2 `NpcKeeper._place_all`: an own-roll companion stands only on its own island.
- [x] 2.3 `CompanionKeeper`: the FIRST_FEEDER talk (greet, ask, refuse, join fed), the standing figure's feed prompt, `_join` with a gain and a feeder, `Member.feeder` and its walk, the next feeder, the fear of sharks.

## 3. Tests and checks

- [x] 3.1 `test_yunior.gd`: the data, the own roll (deterministic, out of the lot, never counted), the boarding rule, the fear rule, the follow, the ending pick, his lines in both languages.
- [x] 3.2 `test_yunior_solo.gd` (exactly 1 player, offline, through the real shell): found hiding, asks, refuses raw fish, joins fed, follows, a reef shark costs 10 morale once.
- [x] 3.3 `test_yunior_net.gd`: a client's player feeds him through the host; his body reaches the client; he follows the client's player; the fear's call is heard on the client.
- [x] 3.4 `openspec validate yunior`; import twice with no ERROR; smoke 0 problems; companion, lot and ending suites. (2026-12-13: 130 files, 990 tests pass, `test_run_bot` included: its seed 7 stands him on island 3.)
- [x] 3.5 Docs: CHARACTERS (what is built), GAME_DESIGN, TASKS.md.
