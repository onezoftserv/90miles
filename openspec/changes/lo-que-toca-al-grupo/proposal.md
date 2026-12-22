> v2. Ninth of the daily's ten changes (`docs/v2/README.md` has the order): the daily with friends. Needs `lo-que-toca-hoy`. Written on 2026-12-22 against main `5f42786b`; check the file names again before starting.

## Why

The day's trip is for talking about, and nobody talks about it more than four friends who went together and only two arrived. It has its own islands, so whoever went alone at noon can go with friends at night knowing nothing.

What makes it hard is not the islands. It is that four computers have to agree on who has already been, who came in halfway, and what happened, when any of them can lose its line at any moment.

## What Changes

- **A second trip each day, for two to four players.** From the day's page, or from the lobby with everybody already in it: nobody has to leave to play the day's.
- **Everybody's try is spent when it starts**, each in their own profile.
- **Somebody already went?** The lobby says who, and the trip is "por amor al arte" for all: one who knows the way is a map. It spends the day of whoever had not been, who will know the way too, and the lobby tells them so before leaving.
- **The oficios are dealt**, a different one each, and the lobby tells everybody theirs before leaving.
- **The result is the party's**, the same for whoever started, dead or alive, made by the host and written by each in their own profile.
- **Whoever comes in halfway plays**, and has spent the day's try, because they saw the islands. Whoever had already been with other people can't come into one that counts.
- **The host can put it down** in a file of its own, and it says when they go on. Giving up is a result for everybody, and everybody is told. A guest who leaves by the menu ends nothing.
- **Nobody ever knew how it ended?** Then that is what the day says.
- **Solo:** the lone player's trip does not change. One player hosting alone can't start the group's: theirs is the other one.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `coop-networking`: ADDED "The day's trip for a party", "Whoever already went", "Coming in halfway", "The party's result".
- `ui-shell`: ADDED "The party's half of the page", "The day's trip in the lobby", "The party's daily in its menus".
- `core-services`: ADDED "The party's daily kept by its host".

## Impact

- Changed: `scenes/net/coop_session.gd` (`request_join` gets the days gone, `receive_trip` the names and the seat, `began` in the world's state, the host's mark with the count, one more refusal), `scenes/shell/game_shell.gd`, `lobby_screen.gd` and `.tscn`, `daily_screen.gd`, `summary_screen.gd`, `scenes/ui/pause_menu.gd`, `scripts/run/daily_date.gd` (the `grupo` number is already there), `daily_ledger.gd`, `perfil_merge.gd`, `share_text.gd`, `scripts/net/net_failure.gd` (one more `Reason`, at the end), `resources/net_backends.tres` (its line in both languages), `tools/text/en_menus.json`, `locale/en.po`, `docs/GAME_DESIGN.md` §3.
- `request_join` changes, so a copy from before can't join one from after; the stamp of `NetVersion` says so by itself.
- About 1,330 lines: 460 of code, 70 of texts, 610 of tests, 190 of documents.
