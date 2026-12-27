## 1. A patrol on nearly every island

- [ ] 1.1 `resources/medidas/operativo.tres` with every text of `lines.md`, number 1, grade 2, clashes `temporada` and `expediente`, rule `operativo`, and its two values over `patrol_boat.tres` (`spawn_rules/2`: families 2 to 6, chance 0.999999); `on_saturdays` as task 5.1 finds.
- [ ] 1.2 A tool walks 400 islands of each family and variant with the rule on and prints those whose boat finds no way round or whose squad finds nowhere to land: none is allowed.
- [ ] 1.3 A party adds one boat at the most where the roll would have given none (design D12). `RunKind.carries_on` asks `Medidas.on(&"operativo")`. The run flag `medida:operativo`, and Caridad's line with its condition.
- [ ] 1.4 `Combustible.here` (design D5), and the row on the shipwreck and on the last island, once each, after what the landing says.
- [ ] 1.5 Import, smoke and GUT pass.

## 2. The fuel

- [ ] 2.1 `Combustible` (design D5) and `combustible_tuning.tres`.
- [ ] 2.2 `PatrolRoute.State.DRY` (design D6), every patrol but one that passes by, the jet-ski too, a docked and an anchored boat as they were; `LaunchSight.seen_in`: nobody sees; the clock of the stay holds; Tania's forecast; no row says that they watch the sea again before the fuel comes, and then one says it for both.
- [ ] 2.3 `RestKeeper`: the wait ends, and a siesta with the raft built, with their own notice.
- [ ] 2.4 The launch's first press in the gap with somebody missing. The sounds: an engine that coughs (three takes), a few people clapping, by `tools/audio`, with their writing.
- [ ] 2.5 Import, smoke and GUT pass.

## 3. The hour

- [ ] 3.1 The row at dawn, on landing by day and to whoever comes in by day, its three ways by turns, the hour in words in both languages; the row as they stop and as they start, by who reads it (raft built, none, lying down, chased).
- [ ] 3.2 `DayStripView`: the mark, a fuel drum lying down, 6×4, whose length is the gap, under the strip and before the marker; the game's red can of fuel, 7×8, in the place of the goal row's flag while the goal is one of the two of 3.3 (`docs/v2/art/operativo-nacional.md`, both as pictures of `ui_kit.json`).
- [ ] 3.3 `Objective`: two states more; the hint under the raft's prompt.
- [ ] 3.4 The three calls of a boat that stops, in the call windows; the libreta's line; the album passes over a dry boat.
- [ ] 3.5 `PatrolLook` (design D16): the crew of a dry boat and of a dry jet-ski, from the side, their clapping in the last 3 s, and the cough as pale smoke while the tank says `COUGHING`; the sheets, their frames, their rows and the credits.
- [ ] 3.6 Import, smoke and GUT pass.

## 4. Tests

- [ ] 4.1 `test_operativo.gd`: the hour over 20,000 numbers and ten days (range, half hours, spread, the first day's late); the tank at each edge; the same boats as without it over 1,000 numbers; every value back after the run.
- [ ] 4.2 `test_operativo_solo.gd` (exactly 1 player, offline, through the shell): a day on island 1 from dawn to the gap; the launch before, in it and after; a chase that ends; lying in the shade and at noon, with a raft and without; a squad on the sand, one rowing in and somebody already hauled aboard; a boat stopped for a swim that goes on after; a squall over the hour; the wreck, the last bar, the all-inclusive and the secret cay with none, the half-built hotel with its own; the lighthouse with both launches; the first patrol boat of a new album, dry and then not; let go on the island; Caridad.
- [ ] 4.3 `test_operativo_net.gd`: host and guest see the boats stop and start together; one who joins in the middle, and one in the morning; one at sea; a launch without somebody.
- [ ] 4.4 A day of a normal run is what it was: no mark, no row, no gap.
- [ ] 4.5 `test_las_medidas_hablan.gd` and the readers of texts and sounds with the new ones.
- [ ] 4.6 Import, smoke and GUT pass.

## 5. Measure, documents and checks

- [ ] 5.1 The bot with `--medidas=operativo`: careful, middling and novice, 40 numbers alone and 20 with four (with these, people taken and the longest stay too), against none, and each pair with the medidas already built, 20 numbers alone (the one to watch is Equipaje de mano: both wear on thirst); to the Duet chat. If the careful one lands less than half of the numbers it lands without it, it is not for Saturdays (`el-sabado-con-medida` D3).
- [ ] 5.2 Captures: the strip with its mark in both languages, a dry boat by day and at dusk beside the beach, its cough, the goal before and in the gap, at 640×360 and on the phone's size.
- [ ] 5.3 `docs/GAME_DESIGN.md` §9 and §14 (what this medida does; `las-medidas` took the old line out), `docs/v2/daily-seeds-challenges.md`, `docs/ISLANDS.md` (the chains' table and the lighthouse), `docs/CONTENT_MANIFEST.md`, `docs/JOKES.md`, `tasks/operativo-nacional.md`.
- [ ] 5.4 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
