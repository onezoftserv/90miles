# Nobody trades a rope for a rope

## Why
Played as a beginner, alone, in Spanish and in English side by side (2026-12-23). With rope in hand Ramón's first row, the one already lit when the window opens, read "Soga x1: 2 Soga": two of the player's ropes for one of his. With fishing line in hand his second row did the same. A press on the lit row is the first thing a new player does there, and it threw a rope away.

## What changes
- **A row that gives the very thing held out is dimmed and says so** ("Soga x1: es lo mismo", "Rope x1: same as yours"). A press on it asks nobody and answers in the window: "Eso mismo es lo que tienes en la mano."
- **The host does not take it either**, should an ask for it arrive.
- **One is not many.** With a coin in hand the window read "Rope x1: 1 coins", and any gift "ropes x1". A price of one says "con 1 basta" / "one will do", and the gift names the thing as the top of the window does.
- Everything else about a trade stays: prices, wariness, stock, gifts.
- **Two texts beside it.** The yachts' sandbank says what "holds for three" means: it holds while three hatches are opened, and then it slides. The libreta says "on the flat", as every other text does.

## Impact
- Specs: `npcs-dialogue` (two added).
- Code: `TradeRules.is_same`, `TradePanel`, `TradeKeeper`; four texts of `hud_text.tres`, one of `libreta_lines.tres`.
