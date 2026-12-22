## Context

The functions that deal a run are few and can be asked without playing (`v2-specs/facts/d1-loose-dice.md`, section 7, with what each costs): `Journey.offers`, `IslandSource.resolve` and `text_of` (the land, 2 to 5 seconds a run number), `IslandLayout.build`, `SetPieceSites.rolled` and `standing`, `HeavyLoads.laid_cells`, `Matas.plan_for`, `CompanionLot`, `NpcPlacement.rolls_in`, `WeatherCycle.roll_seed`, `SquallPressure.goal_for`, `SeaDice.seed_for`, `CrossingPlan.roll`. 57 of the places that make dice use Godot's own `hash()`, which another version of Godot may change without a line of ours moving.

Builds are made by hand (`tools/build/build.py`, workflow *Build*), and the program inside the zip is played there on Windows (`check.py`, `player.gd`).

## Goals / Non-Goals

**Goals:** nobody publishes a copy that deals other islands under the old number; whoever publishes is told which part moved; Windows, Linux and Android agree.

**Non-Goals:** keeping old deals alive (a series goes up, it is not kept); judging difficulty; checking anything in a pull request but that the tool works.

## Decisions

- **D1. The number is ours and raised by hand; the tool says when.** It could be worked out by the build from the last card, but then the same commit would make two different copies depending on what had been published. One constant in the source, one line in the release's pull request.
- **D2. At a release, not in every pull request.** A test of hashes in CI was the plan's first idea. Measured against how this repository works, it would make every change of an island edit one file that every other open pull request also edits, to protect a promise nobody has made yet between two releases. What CI keeps is the tool: that it runs, and that it gives the same card twice.
- **D3. The card.** First line `serie <n>`, second `commit <the commit of main it was made on>` (`git merge-base HEAD origin/main` when `write` ran: a file cannot hold the hash of the commit that carries it, and the branch's own hash is lost when it reaches main as one commit), then one line a part: name, how many numbers it read, hash (SHA-256, 16 digits). Land and what lies on it for numbers 1, 2 and 3, every island on offer at each fork, about 15 seconds; the rest for 1 to 100, under 3 seconds. One line a part, so that a difference says "the seas moved" and not "something moved". The suite's own holds (`tests/hooks/pre_run.gd` turns set pieces and people off and pins three chains) are not in the tool, which is not a test.
- **D4. The daily's own arithmetic goes on the card** when it exists: the numbers of ten dates, and the word list of the clave. Both must never move, not even with the series: the tool refuses to write a card where they did. The dates' numbers are the ones the rule gives before any day is dealt again; the list of the days dealt again (`lo-que-toca-hoy`, D17) is a line of its own, which may move with a new series. The oficios of ten dates (`el-oficio-que-te-toque`) are one more line, which may move with a new series.
- **D5. Numbers of difficulty.** A crab that hits harder does not move an island and does not raise the series by itself. The tool lists the data files that changed since the last card's commit, and the person decides. If the trip got clearly easier or harder, they raise it: two copies on one table should be playing the same trip.
- **D6. The program inside the zip makes a card too**, on Windows and on the Android emulator, compared with the one the source made during the same build. It is how we learn that a decimal comes out differently on another machine; until now that was checked once, by hand, x86 against ARM on Linux. On Windows and Linux the program is asked through `override.cfg`, as with `player.gd`. An APK has no folder beside it, so for `android-emulator` `build.py` copies `serie_card.gd` into its temporary project and adds it there as an autoload: it writes the card to the log once, on the first start, and `check_android.py` reads it from logcat. `build.yml` uploads the card as a second artifact beside the zip (`archive: false` takes one file), so that the Windows job has it; `android.yml` makes its own card from the source in its own run and compares there.
- **D7. `--meets` and the series.** `build.py` refuses to name a release whose own series is not the source's: it reads `Serie.NUMBER` in that release's commit (its version ends in the count of commits on main, or in the commit itself off main) and refuses one that has no `serie.gd`. The card can't tell it, since `serie.py write` has already put the new series on it. `docs/v2/steam.md` asks for exactly this ("a release with another serie names nobody before it").
- **D8. When it goes out.** A release that raises the series goes out just after 07:00 UTC, when the daily turns. Written in the release's list, not in code.
- **D9. The first card is written by the release that brings the clave**, the first thing that says the number to a player. Until then the constant is 1 and the file does not exist.
- **D10. The game's log says it.** The first line `RunTrail` writes (`contar-un-fallo`, #551) names the version; it names the series too, because the seed in somebody's report opens the island they were on only in a copy with that series.

## References

- **Brogue CE** (`SeedCatalog.c`, `printSeedCatalog`; `test/compare_seed_catalog.py`, `test/seed_catalogs/`; `.github/workflows/test.yml`; `gameConst->patchVersion` against `versionString` in `Recordings.c`): what 25 seeds hold, through all 40 floors, is written in a file, CI compares it only in pull requests into the `release` branch, and the "dungeon version" is a number apart from the program's. Borrowed: the list of what a seed deals, compared by a machine at the release and not on every push (D2); a version of the deal apart from the program's.
- **Shattered Pixel Dungeon** (`ShatteredPixelDungeon.java`'s version constants; `GamesInProgress` refuses games older than one of them): one build number for everything, and a daily of two versions on one day is simply two dungeons. Rejected: that is the hole this closes.
- **DCSS** (`tag-version.h`; the `vsav` field in `hiscores.cc`, `set_base_xlog_fields`; `scripts/seed_explorer.lua`): the version a dungeon was made with is written in the save and in the score line, and a tool lists what a seed holds. Borrowed: the deal's version travels with the result. Rejected: keeping code for old saves.
- **Don't Starve Together**: worlds are kept, not dealt again (`docs/REFERENCE_DST.md`, "Seeds"); nothing to borrow.

## Risks / Trade-offs

- **Somebody forgets the box.** `build.py` always says at the end whether this copy deals what the last release dealt, and names the parts that moved.
- **A rare branch nobody hashed.** Three numbers of land do not hold every variant. The card is a net, not a proof; the parts with many numbers catch the dice themselves.
- **An upgrade of Godot** will probably move most lines at once. It is one release with a new series, and the upgrade's own change says so.
