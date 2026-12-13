# Tasks: caras-propias

Built 2026-12-13 after `los-encargos`. The calls are recorded in design.md.

## 1. The heads

- [x] 1.1 `tools/art/companions.json`: `hair_yusnavy`, `hair_tania`, `hair_marisol`, `hair_alfredo`, `hair_tomas` and `hair_yunior` after Papo's flask, built by `python -I tools/art/companions.py` into `game/assets/art/characters/parts/`, each with a HAIR `LookPart` `.tres` (Spanish and English names) and its `.import`; verified by `tools/art/test_companions.py` (the recipe list, tracked equals recipe, the invariant over `body_man`, a `.tres` on its layer, two runs write the tracked bytes)
- [x] 1.2 Licence block "90 Millas companion heads (caras-propias)" in `parts/License.txt`; verified by `python3 -I tools/art/check.py game/assets/art/characters/parts` (0 problems)

## 2. The looks

- [x] 2.1 `scenes/npc/looks/{yusnavy,tania,marisol,alfredo,tomas,yunior}.tres` name their heads; Tania, Marisol, Alfredo, Tomás and Yunior get the clothing ramps of design.md D8; verified by `test_caras_propias.gd`

## 3. Tests

- [x] 3.1 `test_caras_propias.gd`: each of the six wears their head with no fallback part; every pose (standing, seated, swimming, downed, dead) shows every pixel of it and differs from the old pack head; the standing frame is the portrait; each head reads apart from the other eight companions, the four slots and the three soldiers; nobody else wears these heads and *Tu pinta* offers none; the clothing of all nine passes the slot rule; closed black outlines and no key colour; a solo player, offline, meets Yunior on the coast cay drawn as himself, with the same frame in the talk panel
- [x] 3.2 `test_look_parts.gd`'s shipped list (eighteen hairs)

## 4. Checks and docs

- [x] 4.1 `OPENSPEC_TELEMETRY=0 openspec validate caras-propias`; import twice with no ERROR; smoke 0 problems
- [x] 4.2 The look, companion, NPC and art GUT files (the six companions' own tests, `test_caras_conocidas`, `test_mono_y_pomo`, `test_look_parts`, `test_look_composer`, `test_first_voices`, `test_caras_propias`) pass; `python3 -I -m pytest -q tools/art` passes
- [x] 4.3 `docs/CHARACTERS.md` (each of the six drawn as built), `TASKS.md` (the `caras-propias` entry, and `caras-conocidas` 5.3 ticked)

## 5. Follow-ups (not built)

- [x] 5.1 Yunior's smaller body: a body part of his own with pose rules per body (design.md D11); built by `el-chama` (2026-12-13)
- [x] 5.2 Marisol drawn seven months pregnant (a body shape); built by `la-panza` (2026-12-13)
