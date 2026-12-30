## 1. The number and the card

- [x] 1.1 `Serie` (`NUMBER: int = 1`, `SINCE`: the date it was raised, a whole number such as 20270313, which the daily takes as the oldest day there can be; until the first card it is the date on which this is merged), with a comment that says when it goes up and where it is read. `RunTrail`'s first line says it (design D10).
- [x] 1.2 `serie_card.gd`: the parts of design D3, run on the source or on an exported program as `player.gd` is; no session, no network.
- [x] 1.3 `serie.py card | check | write`: makes it, compares it with `docs/release/serie.txt` naming the parts that moved and the data files that changed since its commit, and writes it. When a part that was on the last card moved, or with `--raise` (design D5), `write` also raises `NUMBER` by one and puts the day's date in `SINCE`; otherwise both stay. With the first card `NUMBER` stays 1 and only `SINCE` is set.
- [x] 1.4 Import, smoke and GUT pass.

## 2. In the build

- [x] 2.1 `build.py` makes the card from the commit it builds, leaves it beside the zip, says at the end how it compares with the last release, and refuses `--meets` when the series in the commit of a release named is not the source's (design D7).
- [x] 2.2 `check.py` and `check_android.py` read the exported program's card (through `override.cfg` on the desktop, from the log on Android; design D6) and compare it with the one made from the source; both workflows changed for it. (The desktop side was run on an exported pack; the phone's and the workflows wait for 4.2.)
- [x] 2.3 `docs/release/README.md`: the box for the series and the hour (design D8).

## 3. Tests

- [x] 3.1 `test_la_serie_solo.gd`, exactly 1 player, offline: the card of number 1 comes out the same twice, before and after a run was played in the same program, and with another language and other settings.
- [x] 3.2 `test_build.py`: a card with one changed line names that part; `--meets` with a release whose commit has another series, or none, is refused, also when the card was just written; `write` raises the number by one and moves `SINCE` when a part moved or with `--raise`, leaves both alone when nothing moved, and leaves the number at 1 with the first card; the date's numbers and the word list may not move.
- [x] 3.3 Import, smoke and GUT pass.

## 4. Documents and checks

- [x] 4.1 `docs/v2/daily-seeds-challenges.md` (built), `docs/v2/steam.md` (where it names the serie), `tasks/la-serie.md`.
- [x] 4.2 One run of *Build* and one of *Android* on the same commit, with the three cards side by side in the pull request.
- [x] 4.3 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
