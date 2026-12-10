# Tasks

Built on 2026-12-10 without waiting for owner answers. The calls are in proposal.md "Calls made without the owner" and design.md "Decisions".

## 1. Data

- [x] 1.1 `DominoBoxTable`, `npc_domino_boxes.tres` (islands, dials, clue templates es + en, loot). Verified by `test_candado_de_domino.gd` (the table is data).
- [x] 1.2 `tool_verbs.tres`: forcing with pliers and with a machete. Verified by `test_tool_verbs.gd` (wear stays 1).
- [x] 1.3 `hud_text.tres`: the verbs "Probar" and "Forzar", the labels, the panel's lines. Verified by `test_hud_text.gd`.

## 2. Rules and host

- [x] 2.1 `DominoCode`. Verified by `test_candado_de_domino.gd` (the lock's sums: roll, shape, score, clue).
- [x] 2.2 `DominoKeeper`: box and clue placed from the seed, the clue read as a sign note, state to every peer and joiner. Verified by `test_candado_de_domino.gd` (solo: the box and its clue stand on the table's islands), `test_sign_note.gd` unchanged.
- [x] 2.3 Tries scored on the host; the code opens it quietly; contents dropped once. Verified by `test_candado_de_domino.gd` (solo) and `test_people_net.gd` (a client's tries are scored on the host).
- [x] 2.4 Forcing: the tool hold, the repeated noise. Verified by `test_candado_de_domino.gd` (solo: forcing it is slow and loud).

## 3. Panel and box

- [x] 3.1 `DominoDialPanel`, `DominoBox`.

## 4. Left open

- [ ] 4.1 Read the three roguelikes in `reference/` (not cloned here) and add file and function names to design.md.
- [ ] 4.2 A box sprite from the kit instead of drawn rectangles.
- [ ] 4.3 Sound: tiles turning, the lock giving, the forcing.
