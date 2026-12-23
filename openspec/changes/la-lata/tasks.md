Two pull requests, in this order. The first (parts 1 to 3) is the tin itself, whole without the rest: the forks offer the right island nine times in ten with no help. The second (part 4) is the road to it.

## 1. The rules and the profile

- [ ] 1.1 `LataTuning` (`scripts/run/lata_tuning.gd`, not in `scripts/data`) and `resources/lata_tuning.tres`: `islands` 3 to 4, `from_trip` 6 (the book's `numbers` holds 6 or more, as `y-la-balsa` counts its four; it keeps 8, so no field is new), `max_weight` 1.5, `max_thirst` 10, `still_s` 1, how many of each thing, the six refused, `swap_share` one in three, the twelve swaps and the one for the rest with their notes.
- [ ] 1.2 `Lata` (`scripts/run/lata.gd`), pure: `fits(slot, item) -> bool`, `most(item) -> int`, `swap_of(item_id, run_seed) -> StringName` ("" two times in three; `IslandSeeds.rng_for` with a stage of its own), `kind_of(layout) -> StringName` (`IslandSource.source_id`; "" off the graph).
- [ ] 1.3 `Perfil`: section `guardao` with one field `tin: Dictionary` {`kind`, `island`, `item`, `count`, `uses`, `swap`, `run`, `own`}, `keep_tin`, `clear_tin`, its checks in `_load` (an unknown thing empties it; a kind that is never island 3 or 4 becomes the reef); in `SECTIONS` and `FIELDS`. `PerfilMerge` as it is: the last writer's, whole. `test_guardado_entero.gd` asks that every section be filled: `_full()` gets it. `RunKind`'s table gets the tin.
- [ ] 1.4 Import, smoke and GUT pass.

## 2. On the island

- [ ] 2.1 `LataKeeper` (`scripts/run/lata_keeper.gd`), a child of the travel hung by the shell after `LibretaKeeper` and before `NpcKeeper`, with its row in `RunSnapshot`. On `island_loaded`, on the host: whether there is one, its look, whether what is in it is from today (kept in memory alone, so an island built again finds it closed), and its cell: the nearest to the raft of `BuriedCaches.free_cells` that keeps off `ways_take()`, `finds_take()` and `RumboKeeper.cell_on(travel)` with the cells round it, and `clear_tiles` from `BuriedCaches.cells`, with a free cell beside it for the sign, which keeps off the same. `NpcKeeper.ways_take` then has both. `place` to everybody and to a joiner, as `ConsignaKeeper` does: the cell, the look and the note's row, never the thing.
- [ ] 2.2 `LataSpot` (`scenes/structures/lata_spot.gd`): the prompts of the host and of a guest, one press, two looks, `still_s` after each change; the sign is an `IslandSign`. One drawing of the tin, looked at on the sand of each kind of island.
- [ ] 2.3 Leaving and taking on the host, first the file that loses the thing. Leaving: the stack split, `save()`, and only if it was written `keep_tin`; the host's row when it was a guest. Taking out: `clear_tin`, and only if it was written the thing with its wear, `landed_with` when it is from another trip, and `save()`. What they landed with is never touched for a thing of today: `RunSave.worst` keeps the lesser of brought and still about, which is right wherever it came from (a bag, two bags, the raft's box). If the first file cannot be written the row says `RunSaveKeeper.REFUSED`; a run nobody keeps (a second window) has no file to lose it from, so only the profile is written. The note through `SignNote`, as the bottle's.
- [ ] 2.4 The libreta's three lines (`libreta_keeper.gd`, `hud_text.tres`).
- [ ] 2.5 Import, smoke and GUT pass.

## 3. The last page, the tests and the measure

- [ ] 3.1 `SummaryScreen`: the line under "Para el próximo viaje", to whoever hosted or played alone. It fits with the longest names, in both languages, in large letters.
- [ ] 3.2 `test_la_lata.gd`: the rule over every item, with the list of what fits written out, so a new item makes somebody look; the share of swaps and the same answer twice; every swap's two things and notes; the cell on 2,000 numbers of islands 3 and 4 (only the tin answers from it, nobody's place, off the find); a broken file; two windows.
- [ ] 3.3 `test_la_lata_solo.gd`, exactly 1 player, offline, through the shell: leave, drown, next run, open; the swap with its note; second thoughts; put down at each step, with the rope in the bag, in the raft's box and one in each (always as many as landed, counting the tin); gone on with, it stays closed; brought back by a patrol to the same kind and to another; a write that fails; the same run's next reef; abandoning the run; the fifth trip, and a veteran of v1 on their first; island 5; the daily and a clave; the libreta.
- [ ] 3.4 `test_la_lata_net.gd`, a host and two clients: a guest leaves and the host is told, a guest at a closed tin, both at once, a joiner before and after the note, the party's run put down after the host opened it.
- [ ] 3.5 The bot: `tin=<thing>` in `--meta-parts`, handed over as it lands on island 3. Careful at `--meta=0`, alone, 100 numbers each: nothing, a flare, a rope, a compass, an American ration, a machete; and the best of them with four, 40 numbers. Also four cups of the still, to write down why water does not go in. The table goes in the pull request and to the Duet chat.
- [ ] 3.6 If one of them passes 65% beyond what chance explains, it goes on the list of the refused, and 3.5 is done again without it.
- [ ] 3.7 Captures looked at one by one: the sign and the tin on each kind of island, the note, the last page, in both languages, in large letters and on a phone.
- [ ] 3.8 `docs/GAME_DESIGN.md` (section 14: the row "Items | None | None" gets its one exception), `docs/ISLANDS.md`, `tasks/la-lata.md`. Import twice, smoke, GUT, the Python tool suites, `openspec validate`.

## 4. The road (the second pull request)

- [ ] 4.1 `Lata.on_the_way(run_seed, kind) -> bool` over `Journey.offers` of islands 3 and 4; `QuienSigue.choose` passes over the numbers where it is false while something waits. Over 2,000 numbers for each kind: what it does to how often each neighbour, Felo, the raft's people and El amarillo come out.
- [ ] 4.2 The run flag `guardao:<kind>`, set or taken off by the host at every `island_loaded` and when the tin is opened. `RumboPost` hangs the tin and redraws with the flag; `RumboWords` adds its page after the small print's, with the thing on the host's screen and without it on the others'.
- [ ] 4.3 The solo and net tests grow: the page, the board, a fork that does not offer it, once it is opened; each one's words.
- [ ] 4.4 Captures: the board with the tin, the page, in both languages, in large letters and on a phone.
- [ ] 4.5 `docs/v2/new-content.md` (built). Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
