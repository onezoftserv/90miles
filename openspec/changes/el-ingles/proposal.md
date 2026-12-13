# Proposal: el-ingles

## Why

Milestone G lists the "English localization pass". Nearly all data already has English (every `DialogueLineData` has `text_en`, items, creatures, NPCs and tuning tables carry `_en` fields, and the HUD's text tables take a `locale`), but nobody can choose it: `CoopSession.locale` is always `"es"`, the shell's menus are Spanish constants and scene texts, and the title, lobby, Ajustes, Recuerdos, oficio and summary screens read `name_es` directly.

## What Changes

- **"Idioma" in Ajustes** (`GameSettings.language`, `"es"` or `"en"`, Spanish on a fresh install, saved under `[text]`). Its two items name each language in itself ("Idioma: Español", "Language: English"). It's in the title's Ajustes and the run menu's Ajustes and applies at once.
- **`Habla.locale`**, set by the shell (`GameShell.apply_language`), drives three things:
  - `TranslationServer`, so every menu Control draws its Spanish text in English through `game/locale/en.po`. The msgids are the Spanish strings, generated from `tools/text/en_menus.json` by `tools/text/build_po.py`.
  - The run's `CoopSession.locale`, which every keeper, panel and HUD row already reads.
  - The default of every `locale` parameter (96 functions defaulted to `"es"`; they now default to `Habla.locale`).
- **The shell's formatted lines go through the catalog** (`Habla.t(FORMAT) % args`), and the data the shell shows (oficio, recipe, item, keepsake, route, credit names and texts) goes through `Habla.field(data, "name")`.
- **The game starts in Spanish whatever the OS says.** `GameState` sets the locale at boot and the fallback is Spanish, so a tester's English system never mixes the two.

## Capabilities

### Modified Capabilities
- `ui-shell`: ADDED "Idioma".

## Solo

The setting is the install's own. `test_el_ingles_solo.gd` launches the shell set to English, sees the title in English, plays a solo run offline with exactly 1 player and an English HUD, and switches back to Spanish from the run menu.

## Impact

- New: `game/locale/en.po`, `tools/text/en_menus.json`, `tools/text/build_po.py`; `Habla` grows `locale`, `set_locale`, `t`, `field`.
- Code: `project.godot` (`[internationalization]`), `game_state.gd`, `game_settings.gd`, `settings_screen.{gd,tscn}`, `pause_menu.gd`, `game_shell.gd`, `coop_session.gd` (`locale_of` falls back to `Habla.locale`), the shell screens, `death_cause.gd`, `run_summary.gd`, `recuerdos_keeper.gd`, `herencia.gd`, and the `locale` defaults in 54 files.
- Never synced: each peer reads its own language. Text the host builds once and sends to everyone keeps the host's language (a summary's route name, a death cause in the log).
- Tests: `test_el_ingles.gd`, `test_el_ingles_solo.gd`.

## Out of scope

- A read-aloud pass of the English (with the hand playtest, TASKS.md).
- Languages other than Spanish and English.
- Host-built strings sent to clients in the host's language (listed above). They are rare, and each needs an id on the wire to fix.
