# Design: letra-entera

## Shape

- `HudStyle.wrap(text, glyphs)`: greedy rows broken at spaces, a longer word cut (the HUD font is monospaced, so a row's glyph count is its width). `CallWindows.rows` already did this for 30 glyphs; the helper is the same rule for any row. `HudStyle.ROW_PX` = 10, one thin row; two rows of the 8 px font measure 18 px, so two fit in 20.
- `CrossingHud`: `line_rows(text)` = `wrap(text, 40)` capped at `LINE_ROWS` (2). `_refresh` sets the label to the rows joined by newlines and `_place_line` sizes the window and its words to `line_rect()`, which is one or two rows tall and under the drift gauge when it shows. `current_line` still returns the line as written, so tests and callers read words, not rows.
- `EstrechoTuning.opening` holds pages (es, en, es, en); `opening_line(elapsed_s, locale)` picks the page for the time, `line_s / pages` each.
- `HudNotice`: `GLYPHS` 50, `ROWS_MAX` 2. `_set_text` keeps the line as given (`shown_text`, `rest_text`) and lays the label out in rows; `_place` grows the window up by a row, keeping its bottom at 316 over the selected item's line, with el-aviso's pop and fade unchanged.
- `CoopSession.off_island(peer)`: `has_left(peer)` (launched: at sea, or waiting on the next shore) or the body's `left_island` (held: a taken captive, a rider whose crossing ended). `RaidWarning`, `CallWindows`, `PatrolHorizon` and `PatrolCues` (landing steps) skip while their viewer is off the island. Each is bound with the HUD's local peer.

## Reference games

`reference/` cloned. Ideas only.

- **Shattered Pixel Dungeon** (`ui/GameLog.java`: each entry is a `RenderedTextBlock` given the log's `maxWidth`, so a long message wraps onto more lines instead of being cut). Borrowed: wrap to the space you have. Rejected: a scrolling log; the crossing has one row that changes every few seconds.
- **Brogue CE** (`src/brogue/IO.c`, `message` and `wrapText`: messages are wrapped to the message area's width; `src/brogue/Combat.c`, `combatMessage` callers check `canSeeMonster` before reporting). Borrowed: the width rule, and the rule that you are told only about what you can perceive. A boat on an island you left is not something you can see.
- **DCSS** (`crawl-ref/source/message.cc`: messages wrap in the message window, and a silenced player gets no noise messages). Borrowed: what reaches the player depends on where the player is.
- **Don't Starve Together** (wiki *Quotes*: examine and speech lines show over the character on several lines; wiki *Boat*: at sea you see and hear your boat's world, not the camp you left). Borrowed: a long line breaks into lines rather than shrinking or cutting; what happens at the camp stays at the camp.

## Decisions

- **Two rows, not shorter lines everywhere.** The cutter's loudhailer is satire in formal Spanish, and its length is part of the joke; the reviewer asked to keep it. Two rows hold every line but two, which are shortened. A data test keeps future lines inside two rows.
- **The crossing row grows down, the notice row up.** Under the crossing row is sea; over the notice row is the world view (world marks already avoid HUD panels, so they keep clear of the taller row). Under the notice row is the selected item's line.
- **The Strait's opening is two pages, not one shorter line.** It names the four things the final crossing brings and ends on Florida; cutting it to two rows would drop one of them. 4 s a page reads at about 18 glyphs a second.
- **Off the island means launched or held**, not "far away": a rider at sea is in the crossing's world, and the island's creatures stay in the session only for the teammates still on it.

## Risks

- A future line longer than two rows is cut at the second row's end; the data test catches the known sources, not lines built at run time (refusals with names, confiscation lists), which have 100 glyphs in two rows.
