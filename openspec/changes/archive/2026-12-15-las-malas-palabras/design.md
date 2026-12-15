# Design: las-malas-palabras

## Decisions (each with its reason)

- **D1 A static switch, like "Reducir destellos".** `Habla.soft` is read wherever a line is drawn, the way every hit cue reads `HurtCues.reduce_flashes`. A per-session field would need the setting threaded through every keeper and panel that already takes a `locale` argument, and the switch is the install's, not the run's. The shell owns writing it (`GameShell.apply_speech`).
- **D2 Pick at draw time, on the viewer's peer.** The host never sends a softened line; every line is picked from data on the peer that shows it. Two players may read the same line in its two forms, which is what each of them asked for.
- **D3 Handwritten clean variants, never a word mask.** The data model already asks for a hand-written `_soft` field, so a softened line still reads as Cuban speech ("¡Tiburón, caballero!") instead of "¡Tiburón, ****!". A missing variant falls back to the normal line, and the test makes sure no swearing line ships without one.
- **D4 Default off.** The swearing is intended (CLAUDE.md "Cuban voice"); the toggle is for players who ask for it.
- **D5 Fields with no clean variant may not swear.** Item, creature and NPC descriptions, tuning lines and signs have no `_soft` field. Rather than add one to every resource, the test forbids the words there. Only one album text swore; it was reworded in the same voice.
- **D6 Libreta entries carry their variants.** A libreta entry is a dictionary that outlives its line (the profile keeps the last one), so `_entry` now stores `es_soft`/`en_soft` beside `es`/`en`, and an entry saved before this change still reads its normal text.
- **D7 The word list lives in the test.** It is a content check, not a runtime filter, so it never changes what a player sees.

## Reference games

- **Shattered Pixel Dungeon** (`reference/shattered-pixel-dungeon`), `SPDSettings.java` (`language()`, `KEY_LANG`) and `messages/Messages.java`: every text setting is one install-wide value read when a message is fetched, not when it is stored. Borrowed: the install-wide switch read at draw time (D1, D2).
- **Dungeon Crawl Stone Soup** (`reference/crawl`), `crawl-ref/source/lang-fake.cc` and `options.h` (`fake_langs`): optional speech filters applied to messages on display only, leaving the game's text untouched. Borrowed: display only. Rejected: a mechanical filter; our variants are written by hand (D3).
- **Brogue CE** (`reference/BrogueCE`): no text options and no swearing; nothing to borrow.
- **Don't Starve Together**: Klei's support article "Don't Starve Together Steam Chat Filtering" (support.klei.com) describes chat filtered on each viewer's own client by that player's Steam setting, so players in one server read the same message differently. Borrowed: the viewer's choice, on the viewer's peer (D2). Rejected: masking words with symbols (D3).

## Risks

- A line written later with a new swear not in the list would pass the test. The list covers the words the game uses today; extend it when a new one is written.
- Text already on screen when the setting changes keeps its old form until it is drawn again (the next line, the next note).
