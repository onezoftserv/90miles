# Tasks

Built 2026-12-12 after `papo`, `dayana`, `el-chino` and `a-bordo`. The calls are recorded in design.md, with no owner answers.

## 1. The tool

- [x] 1.1 `tools/art/companions.py`: a part's frame 0 per facing from rows of palette keys, the walk by the bob, the made cells by `poses.build_sheet`, the rim over `body_man`, the invariant, and the refusals of design.md D3. Verified by `tools/art/test_companions.py`: six tracked pack hairs rebuild pixel for pixel, the three that sway are not claimed, two runs write the tracked bytes, and a refused part writes nothing.

## 2. The heads

- [x] 2.1 `tools/art/companions.json` with `hair_papo`, `hair_dayana` and `hair_el_chino`, built into `game/assets/art/characters/parts/` with a `LookPart` `.tres` beside each (hair layer). Verified by `test_companions.py` (tracked equals recipe, invariant) and `test_look_parts.gd` (the shipped list, frames in every pose, no key colour, the budget, the invariant).
- [x] 2.2 Licence block "90 Millas companion heads" in `parts/License.txt`, and the tool in `docs/ASSETS.md`. No CREDITS change: MetroCity is CC0 and credited already. Verified by `python3 -I tools/art/check.py game/assets/art/characters/parts`.

## 3. The looks

- [x] 3.1 `scenes/npc/looks/{papo,dayana,el_chino}.tres`: the new heads and clothing ramps (navy, scrubs teal, purple and pink). Verified by `test_caras_conocidas.gd`: own head in idle, crouch, swim, downed and dead frames, apart from the generic heads, from each other, from every slot and soldier, ramps apart from the slots and the olive, closed black outlines, and a solo player meeting Papo through the real shell.

## 4. Checks

- [x] 4.1 `openspec validate caras-conocidas`; import twice with no ERROR; smoke 0 problems.
- [x] 4.2 The look, portrait, companion and art-tracking GUT files one at a time: 148 files, 1372 of 1372 passing on 2026-12-12. `python3 -m pytest -q tools/art`: 290 passed. `python3 -I tools/art/check.py game/assets/art/characters/parts`: 0 problems.
- [x] 4.3 Contact sheet `companion-looks/caras_conocidas_contact_x4.png` (each companion before and after: standing down, side and up, a walk frame, crouched, swimming, downed), checked by eye.

## 5. Follow-ups (not built)

- [x] 5.1 Dayana's splint drawn while her ankle is broken (a look per status; design.md D10): built by `la-tablilla` (a status overlay over the standing figure, from the synced statuses).
- [x] 5.2 A tracksuit outfit part for El Chino, and Papo's flask as an item part: built by `mono-y-pomo` (the uniform's cut recoloured by the tool, and the first part on the item layer).
- [x] 5.3 Heads of their own for the companions not built yet: built by `caras-propias` (Yusnavy, Tania, Marisol, Alfredo, Tomás and Yunior, with clothing apart from the slots for all nine).
