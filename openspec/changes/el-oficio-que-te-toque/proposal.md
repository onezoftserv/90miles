> v2. Sixth of the daily's ten changes (`docs/v2/README.md` has the order). Needs `la-serie`, `que-viaje-es`, `soltar-no-es-llevar` (it changes what a Médico is worth) and the Ex-militar's breath (`el-aire-de-todos`, #554). Nothing a player can reach until `lo-que-toca-hoy`. Written on 2026-12-22 against main `5f42786b`; check the file names again before starting.

## Why

In a daily everybody starts equal, and the oficio is what one starts with most: the Pescador brings a line, the Ex-militar gets tired by breathing, the Maestro talks the coast guard round. If each player chose, the day would be decided at the first window and half the players would have read somewhere which one is good.

So nobody chooses. *Lo que te toque*, as with everything that is handed out.

## What Changes

- **The date deals the oficio.** The six that anybody can play are a deck, shuffled again every six days. Alone you never get the same one two days running, and each round of six days brings all six.
- **With friends, one each and none repeated.** Every party of two gets the same two that day, and whoever comes in later gets the first that nobody has.
- **El Recomendado is never dealt.** You win him by landing; the day cannot give him away.
- **The host deals and nobody argues.** What a player had chosen for their own runs stays saved and is not touched.
- **An oficio that hardly ever lands stays out of the deck**, by a tick in its file. The bot plays each one forty times first.
- **Solo:** the lone player gets the day's card, offline.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `endings-progression`: ADDED "The oficio the day deals".

## Impact

- New: `game/scripts/run/oficio_deck.gd` (static).
- Changed: `scripts/data/background_data.gd` (`in_the_deck`), `scenes/shell/game_shell.gd` (`_on_player_spawned`), `tools/build/serie_card.gd` (the oficios of ten dates), `tests/helpers/run_bot.gd` and `tests/manual/run_bot_table.gd` (`--oficio=<id>`, `--oficio=deal:<date>`), `docs/GAME_DESIGN.md` §10.
- About 300 lines: 60 of code, 140 of tests, 100 of documents, and one table of numbers.
