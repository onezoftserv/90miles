# Design: el-ingles

## Decisions (each with its reason)

- **D1 Godot's translation server for menus, with Spanish msgids.** A Control translates its `text` when drawn (`auto_translate_mode` inherit), so every menu scene, and every Spanish constant assigned to a label, needs no code change once en.po has its line. Spanish stays the source, as CLAUDE.md asks, and a missing entry shows Spanish instead of a key. Rejected: key-style msgids (every scene and test would change), and a second `_EN` constant beside each one (doubles the shell code; the HUD's tables already do this where it was built).
- **D2 Formats translate before they format.** `Habla.t(FORMAT) % args`: the formatted result never matches a catalog line, the format does. The test checks every entry keeps its placeholders, in order.
- **D3 Data keeps its own `_en` fields.** `Habla.field(source, "name")` reads `name_en` in English when it's not empty, else `name_es`. The catalog is only for menu strings. Content stays where it is edited.
- **D4 One language per install, applied at once.** `GameShell.apply_language` sets `Habla.locale`, `TranslationServer` and the live session's `locale`. A HUD row redraws on its next refresh. A dialogue line already open keeps its language until the next line.
- **D5 Defaults follow the setting.** The 96 `locale: String = "es"` parameters default to `Habla.locale` (GDScript evaluates a default at call time), so a call that never passed a locale now speaks the player's language. Tests run with `Habla.locale = "es"`, so they read as before.
- **D6 Spanish at boot and as fallback.** The OS locale never leaks: `GameState._ready` sets it, and `internationalization/locale/fallback` is `es`. Godot's own default fallback is `en`, which would have translated everything for a Spanish player.
- **D7 The catalog is generated from JSON.** `tools/text/en_menus.json` is easy to diff and review. `build_po.py` writes a sorted `en.po` so a new line is one line in the diff.
- **D8 Kept untranslated:** "Recuerdos", "Libreta" and "Oficio" stay as names (the English keeps key Cuban words, CLAUDE.md "Writing"), and so do the title "90 Millas" and the name placeholder "Balsero".

## Reference games

- **Shattered Pixel Dungeon** (`reference/shattered-pixel-dungeon`): `SPDSettings.language()` (`KEY_LANG`) stores one language per install. `messages/Languages.java` lists each language by its own name. `Messages.get` looks every string up at use. Borrowed: an install-wide language, each listed in itself (D4, the "Idioma" items), and a lookup at draw time (D1). Rejected: SPD defaults to the system locale (`Languages.matchLocale(Locale.getDefault())`); we start in Spanish, because Spanish is the game's own voice (D6).
- **Dungeon Crawl Stone Soup** (`reference/crawl`): `options.h` `language`/`lang_name` choose a translation database by option, and text without a translation falls back to the English source. Borrowed: a missing line falls back to the source language, Spanish for us (D1).
- **Brogue CE** (`reference/BrogueCE`): English only. Nothing to borrow.
- **Don't Starve Together**: translations are client-side language packs. Klei's forum has a "Language Packs" file category, and in 2024 a fan Japanese translation became the official one on Steam. A player reads their own language on any server. Borrowed: each client reads its own language (proposal "Never synced"). Rejected: string keys (D1).

## Risks

- **A Spanish string that is also a data value is translated if it matches a catalog line.** The catalog holds menu words. A data string equal to one of them (an item named "Libre") would draw in English, which is what the player asked for anyway.
- **Missed constants.** A Spanish constant shown by a Control with no catalog entry stays Spanish. The shell-scene test catches scene texts. Code constants are listed in en_menus.json by hand, and the extractor in design history found 151.
