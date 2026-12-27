> v2. Change 7 of `docs/v2/steam.md`. Needs `la-cola-de-hoy` (the seam, the page and what waits), `la-copia-de-steam` (who starts Steam) and `logros-en-steam` (whose the profile is). It is built and tried with the pretend Steam; the ten cases by hand need the account. Written on 2026-12-23 against main at `6b8b3e081`; check the file names again before starting.

## Why

"La cola de hoy" is written, page and all, for a store that keeps the table, and no copy has one. This is Steam's: with it, whoever opens "Lo que toca hoy" sees, under the heading "La cola de hoy", Yuni at mile 52, Papo who set out and has not come back, and their own place behind them. There is no server of ours, nothing to pay each month and nothing to sign in to.

It is small, and all of it is in the details. Steam's tables keep the best result of each person and not the first, so a second try on another computer wins unless somebody asks before. The add-on answers "there is nothing" and "something went wrong" with the same empty list. It loses an answer when two questions go out together. And it sends by default in the way that throws the better result away.

## What Changes

- **One class, `SteamScores`**, that answers what `la-cola-de-hoy` asks: Steam's hour, today's table, my entry, send, my friends, those around me.
- **One question at a time.** Whatever the page, the title and the end of a trip ask goes in one line, and the next goes out when the last was answered or given up.
- **"There is none" is asked twice**, in two ways, before a result is sent.
- **Names as they are**, cleaned by the same rule as the friends' list, and "Alguien" / "Somebody" for one that Steam does not say in time.
- **Two people on one computer** each send their own, also for a trip that began with Steam closed.
- **Solo:** the lone player's table and the group's are two. Offline, or with Steam closed, the page shows one's own line as in any other copy, and what was won waits.

## Capabilities

### Modified Capabilities

- `core-services`: ADDED "Steam keeps the day's tables", "What Steam cannot say is not a no"; MODIFIED "What goes to a table" (of `la-cola-de-hoy`: a trip begun with nobody in, and one too old). "Where a store's table plugs in" and "The try on another computer" stay as they are: this is what answers them.

## Impact

- New: `game/scripts/store/steam_scores.gd`.
- Changed: `scenes/shell/game_shell.gd` (which table this copy has), `tests/helpers/fake_steam.gd` (of `la-copia-de-steam`: tables that keep the best, answers held back), `tools/build/steam_names.json`. Of `la-cola-de-hoy`, only if what 1.1 or 1.2 finds asks for it: `score_table.gd` and `scripts/run/daily_ledger.gd`.
- No network message, no new text but one word, nothing in a run.
- Documents: `docs/v2/steam.md`.
- About 560 lines: 210 of code, 320 of tests, 30 of documents. One pull request.
