# Tasks: el-ingles

Milestone G "English localization pass", built 2026-12-13. The calls are in design.md.

## 1. The setting

- [x] 1.1 `GameSettings.language` (`[text]`, Spanish by default, refuses other values).
- [x] 1.2 "Idioma" picker in `settings_screen.tscn` (not translated), `language_changed`; the run menu relays it; `GameShell.apply_language` at launch and on change, and on the live session.
- [x] 1.3 `Habla.locale`, `set_locale`, `t`, `field`; `GameState._ready` boots in Spanish; `locale/fallback = es` (D6).

## 2. The catalog

- [x] 2.1 `tools/text/en_menus.json`, `tools/text/build_po.py` → `game/locale/en.po`, registered in `project.godot`.
- [x] 2.2 Shell formats through `Habla.t`: lobby, summary, Recuerdos, oficio, Ajustes, credits, controls card; death-cause labels.
- [x] 2.3 Shell data through `Habla.field`: oficio, recipes, items, keepsakes, routes, credits.
- [x] 2.4 `locale` parameters default to `Habla.locale` (D5); `CoopSession.locale_of` falls back to it; `Herencia.kept_line` uses it.

## 3. Tests and checks

- [x] 3.1 `test_el_ingles.gd`: boots Spanish, shell scene coverage, placeholders, formats, data fields, the setting and the row.
- [x] 3.2 `test_el_ingles_solo.gd`: exactly 1 player, offline, through the shell.
- [x] 3.3 Full GUT; import clean; smoke.

## 4. Follow-ups

- [ ] 4.1 Credits lines (`ArtCredit.line_es`) have no English field yet; they show in Spanish.
- [ ] 4.2 Host-built strings sent to clients (summary route names, the log's death cause) keep the host's language.
