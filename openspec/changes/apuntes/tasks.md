# Tasks

Built on 2026-12-10 in the shared wave-3 checkout.

## 1. Data and text

- [x] 1.1 `Apunte`, `ApuntesTable` (`game/scripts/apuntes/`) and `game/resources/apuntes.tres`: 11 handwritten entries (es + en), six perks. Verified by `test_apuntes.gd` (every creature file has a row, texts in both languages and unique, every state named is a state of that kind's brain).
- [x] 1.2 `hud_text.tres`: `apuntes_title`, `apunte_no_perk`. Verified by `test_hud_text.gd` and `test_apuntes.gd`.

## 2. Watching and writing

- [x] 2.1 `Apuntes` (pure): ten unbroken seconds, once a run, three in use, toggle. Verified by `test_apuntes.gd`.
- [x] 2.2 `ApuntesKeeper`, attached by `LibretaKeeper.attach`; the entry through `LibretaKeeper.note`. Verified by `test_apuntes.gd`, exactly 1 player, offline, through the shell (still or crouched, within sight, not on to anyone, not from the ground; the patrol only with the eye shut) and the existing `test_libreta*.gd` unchanged.

## 3. Perks and the page

- [x] 3.1 The aware mark and the landing mark, for notes in use only. Verified by `test_apuntes.gd`.
- [x] 3.2 `LibretaPage`: the notes section and its buttons. Verified by `test_apuntes.gd` and `test_libreta_page.gd` unchanged.

## 4. Documents

- [ ] 4.1 `TASKS.md`, `docs/BESTIARY.md` (the lead adds the lines from the wave report).
- [ ] 4.2 Read the three roguelike sources once `reference/` is cloned and name files and functions in design.md.
- [ ] 4.3 The full suite on the merged branch (run by the lead).
- [ ] 4.4 A host and client test: none was written, because nothing is sent; the client side reads only synced creature state. Add one if a perk ever needs the host.

## 5. After playing (owner)

- [ ] 5.1 Is ten seconds right? Should sight use the FOV? Do the five kinds with no perk want one? Read the 11 entries aloud.
