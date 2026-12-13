# Tasks: mono-y-pomo

Built 2026-12-13 after `caras-conocidas` and `la-tablilla`. The calls are in design.md, with no owner answers.

## 1. The tool

- [x] 1.1 `tools/art/companions.py`: `item_…` part ids, drawn like a head; a `recolours` list (`id`, `from`, `over`, `map`) that swaps the mapped colours of a tracked outfit sheet and keeps the rest; the refusals of design.md D6; everything built before anything is written.

## 2. The parts

- [x] 2.1 `outfit_tracksuit` (from `outfit_uniform`, design.md D2) and `item_flask_papo` (design.md D4, D5) in `tools/art/companions.json`, built into `game/assets/art/characters/parts/` with a `LookPart` `.tres` beside each (outfit and item layers).
- [x] 2.2 `parts/License.txt`: the tracksuit in the MetroCity block's modified files, and a "90 Millas companion items" block for the flask; `docs/ASSETS.md` describes item parts and recolours.

## 3. The looks

- [x] 3.1 `scenes/npc/looks/el_chino.tres` wears `outfit_tracksuit`; `scenes/npc/looks/papo.tres` carries `item_flask_papo`. `NpcLookData`'s doc comment names them.

## 4. Tests

- [x] 4.1 `tools/art/test_companions.py`: `ItemTest` (at the hip in every walk frame, raised by the bob, the left hip front and back, its colours, a frame in every made cell) and `RecolourTest` (the recipe's, only the mapped colours swapped, the key ramp with white and no olive, the invariant, two runs, the command, and seven refusals).
- [x] 4.2 `test_mono_y_pomo.gd` (6): the looks and the layers, the whole flask in every pose, the tracksuit in his shades in every pose, no olive and apart from the three soldiers, nobody else, the flask at the hip under the hands.
- [x] 4.3 `test_mono_y_pomo_solo.gd` (2, exactly 1 player offline, through the shell): Papo with his flask standing, in the talk panel and after he joins; El Chino in his tracksuit standing and after he joins.
- [x] 4.4 `test_look_parts.gd` lists the two parts and reads the item layer from the prefix.

## 5. Checks

- [x] 5.1 `openspec validate mono-y-pomo`; import twice with no ERROR.
- [x] 5.2 The look, companion and art GUT files one at a time: 58 files, 615 of 615 passing on 2026-12-13. `python3 -I -m pytest -q tools/art`: 323 passed. `python3 -I tools/art/check.py game/assets/art/characters/parts`: 0 problems.
- [x] 5.3 Contact sheet in project files (`companion-looks/mono_y_pomo_contact_x4.png`, from the game's own composer): each of the two before and after, standing down, side and up, a walk frame, crouched, swimming and downed, checked by eye.

## 6. Later

- [ ] 6.1 Heads, clothes and items of their own for the companions not built yet (caras-conocidas 5.3).
