# Tasks: las-malas-palabras

Milestone G "Profanity toggle", built 2026-12-13. The calls are in design.md.

## 1. The switch

- [x] 1.1 `scripts/text/habla.gd`: `Habla.soft` and `Habla.pick` (D1).
- [x] 1.2 `DialogueLineData.text_in`, `TextEntryData.body_in`; `DeathLines.text`, `CaptureScene.current_text`, `EndingScene._text`, `QuickChatPhrases.text` go through them (D2).
- [x] 1.3 `Libreta` entries keep `es_soft`/`en_soft` (D6); `NoteLabel.show_in` and the chest take the clean bodies.

## 2. The setting

- [x] 2.1 `GameSettings.soft_speech` under `[text]`, off by default (D4).
- [x] 2.2 "Sin malas palabras" check box in `settings_screen.tscn`, `speech_changed`; the run menu relays it; `GameShell.apply_speech` at launch and on change.

## 3. Content

- [x] 3.1 The jellyfish's album text reworded (D5).

## 4. Tests and checks

- [x] 4.1 `test_las_malas_palabras.gd`: the content scan, the word list, the pickers, the setting and the Ajustes row.
- [x] 4.2 `test_las_malas_palabras_solo.gd`: exactly 1 player, offline, through the shell.
- [x] 4.3 Related GUT files one at a time; import clean; smoke.
