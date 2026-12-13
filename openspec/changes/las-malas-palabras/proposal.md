# Proposal: las-malas-palabras

## Why

Milestone G lists "Profanity toggle". The data model has carried clean variants since the start (`DialogueLineData.text_es_soft`/`text_en_soft`, `TextEntryData.body_es_soft`/`body_en_soft`), and the companions' and death lines already have them written, but nothing in the game ever asks for them: `DeathLines.text(..., soft)` is always called with `soft = false`, and most screens pick `text_es`/`text_en` by hand. A player streaming the game, or playing with kids beside them, has no way to turn the swearing down. The Cuban voice swears on purpose (CLAUDE.md), so the default stays as written.

## What Changes

- **"Sin malas palabras" in Ajustes** (`GameSettings.soft_speech`, saved under `[text]`, off on a fresh install). The row is in the title's Ajustes and in the run menu's Ajustes, and applies at once.
- **One switch every text reads** (new `Habla`, a static like `HurtCues.reduce_flashes`). The shell sets `Habla.soft` from the settings at launch and on every change. `DialogueLineData.text_in(locale)` and `TextEntryData.body_in(locale)` pick the clean variant when it is on; `DeathLines.text`, the capture scene, the ending scene, quick chat, libreta entries and chest notes now go through them.
- **Every swearing line has a clean variant, and nothing else swears.** A test scans every shipped `.tres`: a line or found text whose Spanish or English holds a word from the list must carry a clean variant that holds none, and no other field may hold one. The jellyfish's album text was the only offender ("una sed del carajo" is now "una sed de madre").

## Capabilities

### Modified Capabilities
- `ui-shell`: ADDED "Sin malas palabras".
- `npcs-dialogue`: ADDED "Clean variants of swearing lines".

## Solo

Nothing needs a teammate: the setting is the install's own. `test_las_malas_palabras_solo.gd` launches the shell with the setting stored, plays a solo run offline with exactly 1 player, reads a shark line clean, and turns the swearing back on from the run menu.

## Impact

- Code: `scripts/text/habla.gd` (new), `scripts/data/dialogue_line_data.gd`, `scripts/data/text_entry_data.gd`, `scripts/run/death_lines.gd`, `scripts/run/libreta.gd`, `scripts/run/ending_scene.gd`, `scripts/stealth/capture_scene.gd`, `scripts/net/quick_chat_phrases.gd`, `scenes/ui/note_label.gd`, `scenes/structures/chest.gd`, `scripts/ui/game_settings.gd`, `scenes/shell/settings_screen.{gd,tscn}`, `scenes/ui/pause_menu.gd`, `scenes/shell/game_shell.gd`.
- Data: `resources/creatures/aguaviva.tres` (one word).
- Never synced: each peer reads its own setting, so two players in one run may see the same line in its two forms.
- Tests: `test_las_malas_palabras.gd`, `test_las_malas_palabras_solo.gd`.

## Out of scope

- A word filter for player names or quick chat typed by players (quick chat is a fixed phrase list).
- Bleeping voice clips (v1 has no voice acting).
