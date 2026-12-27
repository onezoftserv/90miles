# Nobody trades a rope for a rope

## Why
Played as a beginner, alone, in Spanish and in English side by side (2026-12-23). With rope in hand Ramón's first row, the one already lit when the window opens, asked five of the player's ropes for one of his. With fishing line in hand his second row asked two for one. A press on the lit row is the first thing a new player does there, and it threw four ropes away.

## What changes
- **A row that gives the very thing held out is dimmed and says so** ("Soga x1: es lo mismo", "Rope x1: same as yours"). A press on it asks nobody and answers in the window: "Eso mismo es lo que tienes en la mano."
- **The host does not take it either**, should an ask for it arrive.
- **One is not many.** With a coin in hand the window read "Rope x1: 1 coins", and any gift "ropes x1". A price of one says "con 1 basta" / "one will do", and the gift names the thing as the top of the window does.
- Everything else about a trade stays: prices, wariness, stock, gifts.
- **An unknown plant is priced as before.** Ramón sells the beach mushroom, and "that's the same thing" would tell whoever holds one they have not named what it is.
- **A long name is cut, not the number after it.** "You offer: Suero casero (homemade rehydration drink) (worth 2)" lost its worth at the window's edge.
- **Texts beside it.** The yachts' sandbank says what "holds for three" means: it holds while three hatches are opened, and then it slides; and that note, told once a stay, stays up 12 seconds where the next one covered it after 4.5. The libreta says "on the flat", as every other text does. In English a run earns what it earned, won or lost, in the friends' window too.

## Impact
- Specs: `npcs-dialogue` (two added), `endings-progression` ("Rematch from a co-op summary" modified: one English quote).
- Code: `TradeRules.is_same`, `TradePanel`, `TradeKeeper`, `SunkenVaults.HOW_GAP_S`; four texts of `hud_text.tres`, one of `libreta_lines.tres`.
