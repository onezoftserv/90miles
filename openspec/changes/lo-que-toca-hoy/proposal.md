> v2. Eighth of the daily's ten changes (`docs/v2/README.md` has the order): the daily itself, for one player. Needs `la-serie`, `que-viaje-es`, `la-clave`, `soltar-no-es-llevar`, `el-oficio-que-te-toque` and `la-cuenta-del-viaje`. With friends is the ninth, the month's page and the table are the tenth. Written on 2026-12-22 against main `5f42786b`; check the file names again before starting.

## Why

"¿Qué hay hoy?" "Lo que toca." At the ration shop everybody takes home the same, and the rest of the evening is spent comparing what each one did with it. That is the whole idea: one trip a day, the same islands for everybody, and one try that counts.

It gives a reason to open the game today, and something to write to a friend about. It needs no server, no account and no connection.

## What Changes

- **A button on the title, "Lo que toca hoy"**, once the player has finished a first run. It opens a page with the date, what oficio the day dealt, how long is left, and one thing to press.
- **The date makes the islands.** The day turns at 07:00 UTC: the small hours in Havana and Miami, breakfast time in Madrid.
- **One try counts.** It is spent when the trip starts. Closing the program, the light going out or "Abandonar" do not give it back.
- **It can be put down and gone on with**, in a file of its own that never touches the player's other trip. The result says in how many sittings it was done.
- **Giving up is a result too:** the mile where it stood.
- **Afterwards, as many times as one likes, "por amor al arte":** same islands, nothing counted.
- **A text to share**, copied with one button: mile, day, oficio and the line one died with. It never names an island.
- **The day's four words are kept back** until the day has turned, and those of the next 90 days open nothing.
- **Before each release, the bot plays the next 90 days**, so that a day nobody can leave is found by us.
- **Solo:** this change is the lone player's, offline.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `endings-progression`: ADDED "The day and its trip", "One try counts", "Again, for the love of it", "The result to share", "The day's words are kept back".
- `ui-shell`: MODIFIED "Title screen"; ADDED "The page of the day", "The daily in its menus".
- `core-services`: ADDED "The daily kept in a file of its own", "The days in the profile".
- `build-verification`: ADDED "Ninety days ahead".

## Impact

- New: `game/scripts/run/daily_date.gd`, `daily_ledger.gd`, `scenes/shell/daily_screen.gd` and `.tscn`, `tools/build/daily_ahead.py`.
- Changed: `scenes/shell/game_shell.gd`, `title_screen.gd` and `.tscn`, `summary_screen.gd` and `.tscn`, `report_screen.gd`, `scenes/ui/pause_menu.gd`, `scripts/run/run_save.gd`, `run_save_keeper.gd`, `perfil.gd`, `perfil_merge.gd`, `clave.gd`, `share_text.gd`, `serie.gd`, `tests/manual/run_bot_table.gd` (`--daily=<date>`), `tools/text/en_menus.json`, `locale/en.po`, `docs/GAME_DESIGN.md` §3 and §14, `docs/release/README.md`.
- About 1,750 lines: 690 of code, 110 of texts, 690 of tests, 260 of documents. If that is too much for one pull request, the seam is after group 3 of the tasks: the day, the try and its file first, with no button on the title; the page and the text after.
- A player who never presses the button notices nothing.
