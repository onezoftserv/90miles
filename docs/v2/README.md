# v2: where everything is

v2 comes after v1 on Windows and 1.5 on Android (owner, 2026-12-22). Until then nothing here is built. The plans say what and why; the OpenSpec changes say exactly what to build. Where the two differ, the change is right.

| Plan | What it covers |
| --- | --- |
| `docs/v2/new-content.md` | What each run brings that is new: the base, the six pieces and the hotel |
| `docs/v2/daily-seeds-challenges.md` | The daily run, a run's number shared as four words, and the challenges |
| `docs/v2/steam.md` | Joining a friend through Steam, achievements, score tables |

## Changes already written

One row, one pull request to build it. Before starting any of them, check its file names against main: they were written against the code of 2026-12-22.

| Order | Change | What a player notices | Needs |
| --- | --- | --- | --- |
| 1 | `quien-es-el-ultimo` | A run never opens like the one before, and what has not come out for a long time gets its turn | Nothing |
| 2 | `vecinos-de-mar` | In every second run somebody comes alongside on one of the first two crossings and asks for one small thing | `quien-es-el-ultimo` |
| 8 | `vecinos-que-vuelven` | Two more neighbours, whom you find again on the next beach | `vecinos-de-mar` |

The order is the one of the building table in `docs/v2/new-content.md`. The daily's changes are being written and will have a table of their own here.

## Things every change of v2 keeps

- **Numbers that make a run easier or harder** go to the project's Duet chat, which owns difficulty, in the pull request that brings them. The merge does not wait for the answer.
- **What a number deals.** A change that moves what a run's number brings (a new neighbour, a new scene) says so in its proposal, because two copies that share a daily or a number must deal the same.
- **The words.** Spanish first, one player at a time (tú), and people who laugh at their own troubles (`docs/LORE.md`, `CLAUDE.md`). Every line of a change is in its `lines.md`, or in the requirement that shows it, in both languages.
