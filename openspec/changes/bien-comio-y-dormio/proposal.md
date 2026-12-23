## Why

Health hardly comes back (`docs/reviews/2026-12-22-hurt-and-well-review.md`, "For the difficulty work"): no food gives any, neither does a night's sleep, and aloe, noni and the serum are few. `docs/GAME_DESIGN.md` §4 has listed rest as a way to recover since the start, and the game never did it. A player hurt on island 3 carries the wound to the end of the run, whatever they do about it.

The goal: a hurt player who eats and rests well can get back into shape before the next crossing, with every win rate still on its target.

## What Changes

- **Well fed, a body mends.** Ashore, with hunger and thirst both at 50 or more and nothing still hurting, 6 health come back a minute.
- **Lying down heals faster.** A siesta and a night's sleep add 12 a minute, thirsty or not, while there is food in the stomach.
- **It is paid in food.** Each point of health costs a quarter of a point of hunger.
- **Hot food heals a little at once.** 5 for a small bite, 10 for a roast, 15 for a pot dish; raw, dried and canned food none.
- The run bot rests a hurt off (`--rest`), so the win rates count a player who uses all this.

Energy, the oficios, the art, the HUD, the menus, the sound, the dialogue and the saved run do not change.

## Impact

- Specs: `survival-meters`, `crafting-inventory`, `npcs-dialogue` (Dayana's share comes on top).
- Code: `survival_meters.gd`, `survival_tuning`, `rest_keeper.gd`, `rest_tuning`; nine food items' data.
- Tests: `run_bot.gd`, `run_bot_table.gd`.
- Docs: `GAME_DESIGN.md` §4, `ITEMS.md`.
