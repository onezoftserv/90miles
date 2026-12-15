# Tasks: el-cinto

## 1. The inventory

- [x] 1.1 `Inventory.capacity`, `_refit` as the first `changed` listener, `MAX_EXTRA_SLOTS` (design.md D1, D3).
- [x] 1.2 Shrinking moves stacks into empty slots, the rest overflows (D2); `wear` refuses taking off gear whose pockets do not fit; `pockets_full`.
- [x] 1.3 `from_net` takes the host's slot count up to the cap (D3).

## 2. The player

- [x] 2.1 `ItemUser.check` reads full pockets as nothing to do; the strip says `pockets_full` (D5).
- [x] 2.2 The Ex-militar's kit has the belt; kit wearables start worn (D4).

## 3. Tests

- [x] 3.1 `test_el_cinto.gd`: twelve base slots; worn +2, carried none; full pockets keep it on, then it comes off with nothing lost; a worn belt that leaves overflows what does not fit; two belts add two; a client follows the host's count; the refusal line.
- [x] 3.2 `test_el_cinto_solo.gd`: exactly 1 player, offline, through the shell as the Ex-militar: the belt worn from the start, fourteen slots on the strip, Quitarse refused with full pockets and its line, taken off with room, twelve again.
- [x] 3.3 Re-pinned kits: `test_oficio_cierto.gd`, `test_oficio_cierto_solo.gd`; `test_item_sources.gd` (the belt has a source).
