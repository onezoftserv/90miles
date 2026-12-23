## Reference games

- **Shattered Pixel Dungeon** (`journal/Document.java`, `unreadPage`, `readPage`, `isPageRead`; `ui/MenuPane.java`, `flashForPage` and its journal button): a page found is one thing and a page read another, and the journal button flashes until the new one is opened. Borrowed: won and looked at are kept apart, and the button that leads there says so. Rejected: the flashing. A still tag with a "!" is easier on the eyes and says the same.
- **Don't Starve Together** (wiki, "Scrapbook"): what is not known yet is on show with the rest, without its colours. Borrowed: closed rows stay in the list, paler, and can be read.
- **Brogue CE** (`Items.c`, `itemDetails`) and **DCSS** (`describe.cc`): the words under the cursor answer the question the player has at that moment. Borrowed: a boost out of reach says how much is missing, one bought says what giving it back returns.

## Decisions

- **The profile keeps what has not been looked at**, not when it was won: a player who quits on the summary finds the mark a week later. It is one list for keepsakes and endings, whose ids never meet.
- **A side of the page counts as looked at when it shows.** Asking for a visit to every row would leave marks standing for ever. The marks stay on screen until the page closes.
- **Looks and hats are not in it**: "Tu pinta" says what was won on its own window (`pelos-ganados`), and naming them here would break its rule.
- **The badge has a shape and a "!"**, so it does not depend on telling yellow from blue (`comfort-in-play`).
- **Dark letters on a pale row, not half of everything.** Dimming the whole button took the letters with it. The row is still plainly not a button to press.
- **No price on the row**: "Cuero curtido 0/1" already fills it. The price is one focus away and now says what is missing.
- **6 px for the bar**: the art's own width. The 3 px beside it are the theme's `scrollbar_h_separation`, so no screen sets its own.
- **Solo**: everything here is one player's own page, offline. In co-op each peer reads its own profile, and nothing is sent.
