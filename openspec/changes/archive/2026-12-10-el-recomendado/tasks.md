# Tasks

Built on 2026-12-10 in the shared wave-3 checkout.

## 1. Data and text

- [x] 1.1 `BackgroundData.needs_win`, `voice_dialogue_id` (a validated reference); `backgrounds/el_recomendado.tres`. Verified by `test_el_recomendado.gd`, `test_data_classes.gd`, `test_content_validator.gd`.
- [x] 1.2 `dialogue/recomendado_lemas.tres`: 24 meter slogans and 8 quick-chat slogans, es + en, formal. Verified by `test_el_recomendado.gd` (every meter key has two, eight for the wheel, none repeated, no spoken contraction).
- [x] 1.3 Re-pinned with dated comments: `test_recetas_de_oficio.gd` (seven background files), `test_recetas_de_oficio_solo.gd` (the window's list).

## 2. The unlock

- [x] 2.1 `Perfil.won`, `keep_win`; `LibretaKeeper.close_run` keeps a landing. Verified by `test_el_recomendado.gd` (scratch profile, wiped; a run that lands, a run that does not).
- [x] 2.2 `OficioScreen`: listed last, "(cerrado)", the closed line, no pick until `won`. Verified by `test_el_recomendado.gd`.

## 3. The voice

- [x] 3.1 `Oficio.voice_id`, `voice_of`, `quick_line`, `take_voice`; `MeterVoices.lines_of`; `CoopSession.show_quick_chat`. Verified by `test_el_recomendado.gd` (exactly 1 player, offline: the thirst bubble and the quick-chat bubble are slogans; a Pescador keeps the common lines) and the existing `test_meter_voice.gd`, `test_meter_voice_net.gd`, `test_quick_chat_*.gd` unchanged.
- [x] 3.2 `CoopSession.tell_voice` / `receive_voice`, re-sent to a joiner. Verified by `test_el_recomendado_net.gd`.

## 4. Documents

- [ ] 4.1 `TASKS.md`, `docs/CHARACTERS.md` (the lead adds the lines from the wave report).
- [ ] 4.2 Read the three roguelike sources once `reference/` is cloned and name files and functions in design.md.
- [ ] 4.3 The full suite on the merged branch (run by the lead).

## 5. After playing (owner)

- [ ] 5.1 Is he hard enough to be a hard mode, or only a costume? Should the ending card and the death lines be slogans too? Read the 32 slogans aloud.
