> v2. Last of the daily's ten changes (`docs/v2/README.md` has the order): the month's page and the line. Needs `lo-que-toca-al-grupo`. Steam's own row comes with the Steam changes (`docs/v2/steam.md`, change 7) and is not here. Written on 2026-12-22 against main `5f42786b`; check the file names again before starting.

## Why

"¿Quién es el último?" "Yo, detrás de la señora de la milla 52." A result by itself is worth little: one wants to see it next to the others. The others can be one's own of the month, which everybody has, or one's friends', which needs a store that keeps them.

The game must be whole without a store. So the month comes first, the line works with one's own trips, and there is one place in the code where a store's table plugs in, tried from end to end with a pretend one.

## What Changes

- **The month's page.** A card on the page of the day with a square a date, stamped with the mile, in blue for the other shore. A day not played is an empty square: there are no streaks to lose.
- **The line.** Over it, who is ahead. Without a store, one's own best trips: "la cola perfecta, nadie delante y nadie detrás". With one, one's friends of today, each with their row, those who set out and have not come back, and one's own place.
- **Where a store plugs in** (`ScoreTable`): the date, today's table, my entry, send, friends, those around me. The one that comes with the game answers nothing, and nothing waits for it.
- **What goes to a table:** a "set out" when the counted trip starts, and the result when it ends, by what the player's own game says. The page says it: «Aquí nadie revisa: se confía en tu palabra.»
- **A result made without a connection waits** in the profile and goes the next time.
- **A second computer knows.** If the table has my entry of today, a lone try is spent there too.
- **Solo:** the month and one's own line work offline, with no store and no account, which is how most copies will be.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ui-shell`: ADDED "The month's page", "Today's line".
- `core-services`: ADDED "Where a store's table plugs in", "What goes to a table", "The try on another computer".

## Impact

- New: `game/scripts/run/score_table.gd` (the seam, and what the game does with none), `score_row.gd`, `scenes/shell/month_grid.gd`, `scenes/shell/line_list.gd`, `game/tests/helpers/fake_score_table.gd`.
- Changed: `scenes/shell/daily_screen.gd` and `.tscn`, `game_shell.gd`, `scripts/run/daily_ledger.gd` (`sent`), `daily_date.gd`, `resources/set_pieces/la_cola.tres` (its Spanish name: "La cola del pozo", as the HUD already says), `tools/text/en_menus.json`, `locale/en.po`.
- About 1,130 lines: 440 of code, 50 of texts, 470 of tests, 170 of documents. No network: nothing here opens a connection.
