# Tasks: la-pinta

Milestone G "choosing your look in the lobby", built 2026-12-13. The calls are in design.md.

## 1. The look

- [x] 1.1 `scripts/art/pinta.gd`: make, checked, parts, from_look, apply, stepped, words (D1, D2, D4).
- [x] 1.2 `PlayerBody.pinta`; `PlayerLook` composes `Pinta.apply(slot look, pinta)` and recomposes when it changes (D3).

## 2. Sync

- [x] 2.1 `CoopSession.local_pinta`, the join request's fourth argument, `_pintas`, the spawner's `pinta` (D5).
- [x] 2.2 `change_pinta`, `request_pinta` (lobby only), `pinta_of` (D6).

## 3. The window

- [x] 3.1 `scenes/shell/pinta_screen.{gd,tscn}`: three rows, the figure, "La de siempre", "Volver"; saved at every step (D7, D8).
- [x] 3.2 "Tu pinta" in Ajustes (hidden in the run menu) and in the lobby; the shell sets `local_pinta` and passes lobby changes to the session.
- [x] 3.3 English lines in `tools/text/en_menus.json`.

## 4. Tests and checks

- [x] 4.1 `test_la_pinta.gd`: rules, every combination composes with no fallback, words in both languages, the setting, the window, a host and client over ENet.
- [x] 4.2 `test_la_pinta_solo.gd`: exactly 1 player, offline, through the shell.
- [x] 4.3 Related GUT files one at a time; import clean; smoke. Every body, skin and hair combination composes with no fallback (test_la_pinta.gd); a contact sheet was checked by eye during the work.
