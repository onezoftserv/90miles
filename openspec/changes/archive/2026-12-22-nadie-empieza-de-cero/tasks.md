## 1. Memory

- [x] 1.1 `Perfil.heard_lines` (kept, merged between two windows, bounded) and `RecuerdosKeeper` noting what is said.
- [x] 1.2 `YaDicho`; `CoopSession.ask_carried` brings the list to the host; a saved run keeps it.

## 2. Talk

- [x] 2.1 `NpcTalk`: rotating lists start at what the player has not heard; tied variants with the same conditions take turns.

## 3. Checks

- [x] 3.1 `test_nadie_empieza_de_cero.gd` (one player, offline, two runs on one profile) and `test_nadie_empieza_de_cero_net.gd`.
- [x] 3.2 `tests/manual/voices_census` and `tools/text/voices.py`, which plays several profiles and adds them up; before and after in `docs/reviews/` with the last change of this row.
- [x] 3.3 Import, smoke, the talk, profile and snapshot tests; the full suite in CI.
