Two pull requests. The first (part 1) is the thing in the picture: it needs `felo-y-el-tareco` and `donde-caimos` and nothing else, so it may go in any time after them. The second (parts 2 to 5) is the two businesses.

# The thing in the picture

## 1. The picture

- [ ] 1.1 `EndingArtData.thing_at` (`Vector2`, x below 0 for none, which is the default; `problems()` lets it be none). The four spots of design D9 in `assets/art/endings/` ("The last picture" of `docs/v2/art/el-frio-y-el-merengue.md`, with its boards).
- [ ] 1.2 `EndingPicture.build`: go through the `TarecoRow`s of `heavy_loads.tres` and take the one whose flag `tareco:<item_id>` holds (never the first flag that begins with `tareco:`: `atado`, `gastado`, `vendido:*` and the cake's begin the same and come earlier); that row's drawing, standing among the people by its feet, on the anchor of the page (a centred `Sprite2D` at (0, −18) from the spot), as it landed: the mattress wet if a squall hit it, the backdrop open, no rope. No shadow, as a prop. Not in the places' pictures.
- [ ] 1.3 Felo's ending roles: slot `beach` for endings 0 and 4, `credits` for 1 and 2. In *El Niño* that slot is filled in the order of the people's ids, after Yunior's first step: read it aloud there with Dayana, El Chino, Papo and Tomás ashore, and if it steps on the kid, `credits` for that one, with the reason in the pull request.
- [ ] 1.4 `capture_finales.gd`: an option for the run's flags. Captures of the four pictures with each thing, one person and nine, every hull, the longest caption, in both languages, in large letters and on a phone, beside the page's `merengue_finales_ocho`.
- [ ] 1.5 `test_cada_cosa_que_queda.gd` (the rectangle of each thing against people, chairs, hulls and the caption, for each party), `test_las_estampas.gd` (by flag; none without it; none in a place, in the album, in *Devuelto*), `test_las_estampas_solo.gd` through the shell with exactly 1 player, offline, `test_las_estampas_net.gd` (the same on two peers).
- [ ] 1.6 `docs/ART_RULES.md` (the rule and the spots), `tasks/el-frio-y-el-merengue-1.md`. Import twice, smoke, GUT, the Python tool suites, `openspec validate`.

# The fridge and the cake

## 2. Two more businesses

- [ ] 2.1 Rows `refrigerador` and `cake` at the end of `heavy_loads.tres`, weight 0. `HeavyRow.pair_factor` (0: the table's 1.0), read where two carry (`heavy_loads.gd`, the speed of a pair). 1,000 reefs roll what they rolled.
- [ ] 2.2 `FeloDeck`: the two ids, each with its roll; of 20,000 numbers, those that had one of the six and still do have the same one, and the rest went to the two.
- [ ] 2.3 Their signs, lines, names, losses and roles, from `lines.md`.
- [ ] 2.4 The drawings of `docs/v2/art/el-frio-y-el-merengue.md` as they are: Felo's four sheets again, over the ones that are there, and their rows of `structure_sheets.json` with the new cells (`tareco.png` 19, `tareco_soga.png` 8, `tareco_flota.png` 22, `cartel_felo.png` 8; `loose` as it is), so no number of a frame moves; `docs/v2/art/data/tareco_frames_ocho.tres` over `tareco_frames.tres`; the two signs in `sign_looks`, from `docs/v2/art/data/cartel_felo_dos.txt`; the new cells in the two `License.txt`. What the code has to give for them: `TarecoLook` picks the cake's cell by the lowest of its flags that holds, ties its four cells with one rope, and sends overboard the one with the tiers it had; the prompt's height and the place of "¡Sin amarrar!" go by the cell that shows; `picture_rect` of both for `SeeThrough`.
- [ ] 2.5 Import, smoke and GUT pass.

## 3. The fridge

- [ ] 3.1 `Crossing._squall`, beside `stove.douse`: after the loose thing is lost and before `hit_every_vessel`, two `rain_cup` in the bag of each living rider aboard. `inventory.add` returns how many fitted; for each that did not, the effects of the cup's first use on that rider with `EffectApplier.apply(effect, body, body)` (`ItemUser.use` asks for a slot). `CrossingResult.tareco` with "it filled".
- [ ] 3.2 `CrossingTareco`: `filled_at_s`, `tier_at_s` and `pecked_at_s` in `to_array` and `read`, with bounds, as `CrossingStove.doused_at_s`; `line_for` asks the first two. `_squall` runs on the host alone, and without them no client reads a word. On every peer `TarecoLook` shows `refrigerador_lleno` on the deck from `filled_at_s` until the raft lands.
- [ ] 3.3 `CrossingTuning`: what a landing leaves with the fridge aboard, from what it would leave without it (`L`, the floor and the Experiencia counted): `L` under 30 stays, else the greater of 30 and `L` less 10. Asked in `IslandTravel.arrival_integrity` of the result; `_tow_raft`'s result says "in tow", so it takes none. The page, from the result, at the head of `RumboWords`' list or alone, once a run (`tareco:aflojo`, in `kept_flags`).
- [ ] 3.4 Import, smoke and GUT pass.

## 4. The cake

- [ ] 4.1 `SwoopSteal._find_target` and the reach branch of `_swoop`: the cake first, by its row's `gull_sight_tiles` from the nest, asked of `HeavyLoads.of(CoopSession.of(creature))`; the bite takes nothing and ends as a theft does. The swoop ends beside the cake, as the page says, so that the gull is seen before it. The first of a run told to all (a run flag, `tareco:probao`, cleared where the thing's others are).
- [ ] 4.2 `PerchRide._roll_theft`: with the cake aboard and a tier left, the roll that comes up takes from nobody, leaves `theft_serial` and `theft_peer` alone (each theft counted has a victim) and writes `CrossingTareco.pecked_at_s`. `PerchWatch`, on every peer, shows the bubble over `perch_peer` when that moment is new, 1.4 s after it, with the gull back on the head: until then the galleguito's picture, and nothing else of it, goes to the cake, pecks twice and looks at us (`creature_look.gd`, the table "The galleguito's bite" of the page). Words over a head with a gull on it hang 16 px higher.
- [ ] 4.3 `WildlifeView` gives the three drawn gulls their places on the cake, by day and while it has a tier left, from the page's table for three tiers, two and one, the third one only with no galleguito aboard; `WildlifeCritter` learns to sit at sea: the idle frame, no lift, glide or shadow on the water, drawn over the cake and its rope and under the drops of the leaks (z −20, absolute). They leave it when they bolt today.
- [ ] 4.4 The tiers: `tareco:pisos:2`, `tareco:pisos:1` and `tareco:gastado`, set one after another in `Crossing._squall`, on the host. They pile up and none is cleared before Felo lays a new one, because a run that is gone on with only adds flags: the lowest that holds is what is left. They, `tareco:probao` and `tareco:aflojo` in `kept_flags`. The ending's picture asks for the cake's frame by them.
- [ ] 4.5 Import, smoke and GUT pass.

## 5. Tests, measure and documents of the second

- [ ] 5.1 `test_el_frio_solo.gd`, exactly 1 player, offline, through the shell: Felo, the drag, a squall tied and loose, a full bag, leaving under a squall, an untied rider, a squall that breaks the raft, five landings with it, one that would end under 30 and one that already did, in tow, told once, sold on the way, the libreta, the last page. `test_las_amarras*.gd` and `test_los_restos*.gd` stay as they are.
- [ ] 5.2 `test_el_merengue_solo.gd`, 1 player, offline: gulls on both drawings of island 1, on the lighthouse and on a colony of the rocky cay, with the cake lying, dragged, far and with no tier; dragged by whoever has the feather; the night; the galleguito, with and without the feather; three squalls; a run put down with two tiers, and one closed at sea after the second went; both lines of the last page. `test_las_gaviotas*.gd`, `test_gull_counters_solo.gd`, `test_perch_ride.gd`, `test_el_galleguito*.gd` and `test_wildlife.gd` stay as they are.
- [ ] 5.3 `test_el_frio_y_el_merengue_net.gd`: cups for each rider on their own screen, one in the water; two carry the fridge; the same tiers on a joiner; a gull at the cake on two screens; the rows of the fridge and of the tiers, and the bubble of the galleguito, on a client.
- [ ] 5.4 `test_lo_pesao.gd` (three finds that roll and eight that do not), the readers of texts and voices with the new ones, and the lists of the first part.
- [ ] 5.5 The bot: `--tareco=cake` lays it by Felo and counts what gulls take on island 1 (2.3 coconuts today; 40 numbers); `--tareco=refrigerador`: the raft at each landing, mends, thirst, kept to the end, sold on 3 and sold on 5. Alone and with four, against none. The table goes in the pull request and to the Duet chat with design D12.
- [ ] 5.6 Captures looked at one by one: both beside Felo on the two drawings of island 1, on the deck with four, beside a reef's old fridge, the fridge full of rain, the three tiers and the lump, the gulls on each, the bite; both sizes of letters. Each beside its board of the page.
- [ ] 5.7 `docs/GAME_DESIGN.md`, `docs/CHARACTERS.md`, `docs/ISLANDS.md` (island 1's gulls), `docs/v2/new-content.md` (built), `tasks/el-frio-y-el-merengue-2.md`.
- [ ] 5.8 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
