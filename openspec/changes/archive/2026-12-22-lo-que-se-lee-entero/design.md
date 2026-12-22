# Design

## Decisions
- **When, in the clock's own words.** The refusal reuses the clock row's "en 2h" / "en 22m" (`DayStrip.span_text`), so the two never disagree. The words are made on the peer that reads them, from the climate it already holds: nothing new is sent.
- **Even pages.** `RouteWords.pages_of` keeps the number of pages it had. Among the cuts that keep it, it takes the one nearest an even share, and gives a sentence's end a pull of 40 glyphs. A line of one page does not change.
- **The nearest clear height.** `CallWindows.place` runs as before. Only when the window still covers something does it try over and under each piece on show, and take the nearest height that is clear. With none, it stays where it was.
- **The badge grows, the text does not shrink.** The font has one size. The badge stops at 194 px, short of the notes' column at x 200; every shipped need fits.

## Reference games
- **Brogue CE**, `printTextBox` in `IO.c`: a box whose text does not fit is widened until it does. Borrowed for the badge.
- **Shattered Pixel Dungeon**, `GameScene.prompt`: the prompt moves aside when it would touch the open inventory. Borrowed as the idea that the later, lighter window is the one that moves.
- **DCSS**, `can_rest_here` (asked from `main.cc`): resting is refused with a reason. Borrowed; ours adds the time, because here the reason ends by itself.
- **Don't Starve Together** (wiki pages "Siesta Lean-to", "Tent"): each is for one part of the day and the character says so at the wrong one. Same rule as ours; the hours left are our own addition, since our clock shows words and not numbers.
- Rejected: DCSS's message log, for anything missed. A log is one more thing to open; the lines should be readable the first time.

## Solo
Everything is drawn on the player's own screen, so one offline player gets all of it. The refusal test runs with exactly one.
