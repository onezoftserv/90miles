Two pull requests. The first (part 1) is the thing in the picture: it needs `felo-y-el-tareco` and `donde-caimos` and nothing else, so it may go in any time after them. The second (parts 2 to 5) is the two businesses.

# The thing in the picture

## 1. The picture

- [ ] 1.1 `EndingArtData.thing_at` (`Vector2`, x below 0 for none, which is the default; `problems()` lets it be none). The four spots of design D9 in `assets/art/endings/`.
- [ ] 1.2 `EndingPicture.build`: the first `tareco:<id>` among the summary's flags, the drawing asked of that thing's row (`TarecoRow`), standing among the people by its feet; `tareco:gastado` and the tiers choose the frame. No shadow, as a prop. Not in the places' pictures.
- [ ] 1.3 Felo's ending roles: slot `beach` for endings 0 and 4, `credits` for 1 and 2. Read in *El Niño* right before the loss: read it there aloud once, and if it steps on it, back to `credits` for that one, with the reason in the pull request.
- [ ] 1.4 `capture_finales.gd`: an option for the run's flags. Captures of the four pictures with each thing, one person and nine, every hull, the longest caption, in both languages, in large letters and on a phone.
- [ ] 1.5 `test_cada_cosa_que_queda.gd` (the rectangle of each thing against people, chairs, hulls and the caption, for each party), `test_las_estampas.gd` (by flag; none without it; none in a place, in the album, in *Devuelto*), `test_las_estampas_solo.gd` through the shell with exactly 1 player, offline, `test_las_estampas_net.gd` (the same on two peers).
- [ ] 1.6 `docs/ART_RULES.md` (the rule and the spots), `tasks/el-frio-y-el-merengue-1.md`. Import twice, smoke, GUT, the Python tool suites, `openspec validate`.

# The fridge and the cake

## 2. Two more businesses

- [ ] 2.1 Rows `refrigerador` and `cake` at the end of `heavy_loads.tres`, weight 0. `HeavyRow.pair_factor` (0: the table's 1.0), read where two carry (`heavy_loads.gd`, the speed of a pair). 1,000 reefs roll what they rolled.
- [ ] 2.2 `FeloDeck`: the two ids, each with its roll; of 20,000 numbers, those that had one of the six and still do have the same one, and the rest went to the two.
- [ ] 2.3 Their signs, lines, names, losses and roles, from `lines.md`; four frames at the end of the sheet, so no number of a frame moves. The fridge's drawing starts from `refri.png` and the cake's from the wedding's table, which stay where they are.
- [ ] 2.4 Import, smoke and GUT pass.

## 3. The fridge

- [ ] 3.1 `Crossing._squall`, after the loose thing is lost: two `rain_cup` in the bag of each living rider aboard, what does not fit drunk (`use` of the item on the host), the row, and `CrossingResult.tareco` with "it filled".
- [ ] 3.2 `CrossingTuning.worn`: ten more with the fridge aboard, asked in `IslandTravel.arrival_integrity` of the result, never below 1 where it would not have been 0 without it; the notice, from the result, to whoever rode.
- [ ] 3.3 Import, smoke and GUT pass.

## 4. The cake

- [ ] 4.1 `SwoopSteal._find_target` and the reach branch of `_swoop`: the cake first, by its row's `gull_sight_tiles` from the nest, asked of `HeavyLoads.of(CoopSession.of(creature))`; the bite takes nothing and ends as a theft does. The first of a run told to all (a run flag, `tareco:probao`, cleared where the thing's others are).
- [ ] 4.2 `PerchRide._roll_theft`: with the cake aboard the roll that comes up takes from nobody; told with what is synced already (`theft_serial` up, `theft_peer` 0) and `PerchWatch` says the line instead of nothing.
- [ ] 4.3 `WildlifeView`: the three drawn gulls sit on it, by day, and leave it when they bolt today.
- [ ] 4.4 The tiers: `tareco:pisos:2`, `tareco:pisos:1` and `tareco:gastado`, in `kept_flags` and cleared as Felo lays it; one down in `Crossing._squall`, on the host.
- [ ] 4.5 Import, smoke and GUT pass.

## 5. Tests, measure and documents of the second

- [ ] 5.1 `test_el_frio_solo.gd`, exactly 1 player, offline, through the shell: Felo, the drag, a squall tied and loose, a full bag, leaving under a squall, five landings with it, a raft that the ten would have finished, sold on the way, the libreta, the last page. `test_las_amarras*.gd` and `test_los_restos*.gd` stay as they are.
- [ ] 5.2 `test_el_merengue_solo.gd`, 1 player, offline: gulls on both drawings of island 1, on the lighthouse and on a colony of the rocky cay, with the cake lying, dragged, far and with no tier; the feather; the night; the galleguito; three squalls; a run put down with two tiers; both lines of the last page. `test_las_gaviotas*.gd`, `test_gull_counters_solo.gd`, `test_perch_ride.gd`, `test_el_galleguito*.gd` and `test_wildlife.gd` stay as they are.
- [ ] 5.3 `test_el_frio_y_el_merengue_net.gd`: cups for each rider on their own screen, one in the water; two carry the fridge; the same tiers on a joiner; a gull at the cake on two screens.
- [ ] 5.4 `test_lo_pesao.gd` (three finds that roll and eight that do not), the readers of texts and voices with the new ones, and the lists of the first part.
- [ ] 5.5 The bot: `--tareco=cake` lays it by Felo and counts what gulls take on island 1 (2.3 coconuts today; 40 numbers); `--tareco=refrigerador`: the raft at each landing, mends, thirst. Alone and with four, against none. The table goes in the pull request and to the Duet chat with design D12.
- [ ] 5.6 Captures looked at one by one: both beside Felo on the two drawings of island 1, on the deck with four, beside a reef's old fridge, the three tiers and the lump; both sizes of letters.
- [ ] 5.7 `docs/GAME_DESIGN.md`, `docs/CHARACTERS.md`, `docs/ISLANDS.md` (island 1's gulls), `docs/v2/new-content.md` (built), `tasks/el-frio-y-el-merengue-2.md`.
- [ ] 5.8 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
