> v2. The last of the ten changes of the challenges (`docs/v2/README.md`). After the daily's ten and after the medidas it deals from. Written on 2026-12-23 against main at `7106203d`; check the file names again before starting.

## Why

The day's trip is plain so that everybody is on the same sand, and after a few weeks of plain days one of the seven can be another thing. The medidas are eight, and most people never tick a box in a menu they did not need. On a Saturday, with more time, the day itself brings one: the same for everybody, also for whoever has never seen the list. It is how the news of them gets around, and the only day on which the message a friend sends you says what they had against them.

At home Saturday was the day of voluntary work, which was voluntary the way it always is.

## What Changes

- **On Saturdays the day's trip comes with one medida**, dealt by the date: the same alone and with friends, and the same for everybody whose copy has the same series. They go round like the oficios: none comes twice until all have come.
- **Only the ones a careful player can live with** are dealt. Each medida's file says whether it is, and the measure that says so is in its own change.
- **The page of the day says it before you press**, with its plain line, and opens its words for whoever wants the rest: the day has one try; the lobby says it to a party; the text you share says it after the date.
- **Landing gives the rubber stamp**, in the trip that counts. It is one more way to get one, and the only one alone for whoever has not opened the list.
- **The score does not change.** Everybody had it, so nobody needs a bonus.
- **Solo:** all of it, offline: the date is enough.

## Capabilities

### Modified Capabilities

- `medidas`: ADDED "Saturday's medida".
- `ui-shell`: ADDED "Saturday on the page of the day".
- `endings-progression`: ADDED "A Saturday's result says so".
- `build-verification`: ADDED "The Saturdays ahead".

## Impact

- New: `game/scripts/run/saturday_deck.gd` (static, beside the deck of the oficios).
- Changed: `scenes/shell/daily_screen.gd` and `medidas_screen.gd` (the page opens it to read), `lobby_screen.gd`, `title_screen.gd`, `scripts/run/share_text.gd`, `scenes/shell/game_shell.gd` (the one place of `_build_run` that asks the date), `tools/build/serie_card.gd`, `tools/build/daily_ahead.py`, `tests/helpers/run_bot.gd`.
- It changes what the date deals, so it raises the series.
- Documents: `docs/GAME_DESIGN.md` §14, `docs/v2/daily-seeds-challenges.md`.
- It reads `on_saturdays`, a field of `las-medidas` that each medida's change filled in.
- About 420 lines: 150 of code, 170 of tests, 100 of texts and documents. One pull request.
