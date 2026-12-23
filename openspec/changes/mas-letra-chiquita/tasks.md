Four pull requests (design D21), in this order or with 3 and 4 exchanged. Each deals only the prints that are built: the files in `resources/precios/` are the deck.

# The plane and the company

## 1. What the paper sells

- [ ] 1.1 `SeaPrice`: `families` (the chains a print may lead to, empty for any) and `stands` (the ids of the set pieces it promises), beside the stops it is dealt on. `RumboDeck.price_of` deals the headings in order (stops 2, 3 and 4, the first offer and then the second), asks the family of each offer and `RaftDeck.dealt(run_seed)`, and leaves out a print with `stands` that an earlier heading of the run has. `RumboDeck.sold(run_seed, piece_id) -> Dictionary` (the island's number and its family, or empty), once a run and kept, because every keeper asks as an island is furnished.
- [ ] 1.2 `SetPieceSites.rolled(piece, run_seed, journey_index, family := -1)`: after the pins and the hold, if the run sells `piece`, whether this is the island and the family it sells it on; else its dice as today. `AvionetaKeeper.furnish`, `Humareda.stands`, `Chalupa.stands` and `LoQueTrae.of_island` give the family; the 25 calls in the tests stay as they are.
- [ ] 1.3 The words of a print that has come: one question, `IslandTravel.print_words(run_seed, stop, offer)`, by the run's marks (`avioneta_vino`, `set_piece:others_fire:lit`), asked by the page, the prompt, the turn, the riders' row and El amarillo. The marks are on every peer already.
- [ ] 1.4 `resources/precios/avioneta.tres` and `visita.tres`; the lines of `lines.md` for both, the man's and the libreta's. In `AmarilloKeeper`: the opening before and after, and his word on island 2 from the second talk; none for a heading whose print had already come when that crossing left (its result carries no print then). In `LibretaKeeper`: as the plane leaves (`AvionetaKeeper.over`) and as the dinghy is left alone with the fire lit: `Chalupa.leave_alone` sets a mark of the run (`set_piece:patrol_dinghy:alone`), because a run put down on that island has only its marks, and both his opening and the libreta go by it; for each living player on the island.
- [ ] 1.5 Import, smoke and GUT pass.

## 2. Tests and documents of the first

- [ ] 2.1 `test_la_letra_chiquita.gd`: the new shares for the prints built so far; 2,000 numbers with every island behind both headings (the piece stands where it is sold and nowhere else, a piece not on sale stands by its dice, no print of the two twice in a run, never the raft's island); number 0; the prints held off.
- [ ] 2.2 `test_mas_letra_solo.gd`, exactly 1 player, offline, through the shell: land by `avioneta` by day and at night, seen and hidden, and find the American cutter on the next crossing; land by `visita`, leave the fire and take the dinghy; put the fire out; take the other road; be caught and read the arrow again; get there swimming. Copy `test_la_avioneta_solo.gd`, `test_la_humareda_solo.gd` and `test_la_chalupa_solo.gd`, with the print where the pin was.
- [ ] 2.3 Over the net: a joiner on the island that was sold, two languages.
- [ ] 2.4 The bot's `--rumbo=visita` and `--rumbo=avioneta`: 40 numbers, careful and novice, against none. It never takes the dinghy, so its runs count what the guard costs and how long the boat stays alone.
- [ ] 2.5 `docs/GAME_DESIGN.md`, `docs/v2/new-content.md`, `tasks/mas-letra-chiquita.md`; import twice, smoke, GUT, the Python tool suites, `openspec validate`.

# The current

## 3. The sea that slides

- [ ] 3.1 `resources/precios/corriente.tres` (length 0.75 and a new `length_floor` of 30 s; `slides`). `CrossingSteer.slide` in tiles/s with its sign, set by the host as the crossing is set up from dice of its own (`SeaDice.part(crossing.sea_seed, &"corriente")`, so no beat moves): added to the paddles in `step`, in the place of the pull back; a broken vessel has the pull back and not the push. The sign and how many launched are put on the plan after the last pass, because every pass makes a new `CrossingPlan`: a fourth and a fifth entry of `to_array` (`appended` then always goes, also when 0), checked by `from_array`, so the clients have them for the look, the words, the fog and `CrossingCourse`; the place and the speed already travel. On the host, in the plan too: a neighbour and the other balseros' raft go to the other side.
- [ ] 3.2 The toll: 2 a second while the middle is within 1 tile of the limit on that side, times `hazard_factor()`, straight to `integrity.hit` as a leak's and not through `hit_vessel`, which would give part of it to the ropes and to the Experiencia; the sound of a knock once a second; the numbers in `crossing_tuning.tres`.
- [ ] 3.3 `CrossingCourse.hits` and `way_round`: where the vessel will be with the push, counted in real seconds (the time left over `sail.pace(crossing)`: the clock of the beats runs faster under a sail and the paddles do not), and a limit a tile nearer on that side. `sea_signs.gd` asks the same. The man who knows asks `CrossingCourse` and needs nothing.
- [ ] 3.4 `crossing_hud.gd`: the page about the current first, from second 0 (the heading is on the notice row by `RumboWords`), and the 6 s of the cutter's opening page counted from its end; the breakers' call, landing when the push alone would take the vessel to them, and only from 1 tile of the limit while a cutter called, sweeping or chasing is on the other side (`crossing_hud.gd`, `_calls`: the cutter's land at INF and would lose to it). The other side for what passes far off (`sea_sights`): its own dice as today, and then turned round.
- [ ] 3.5 The breakers as `docs/v2/art/mas-letra-chiquita.md` shows them: its sheet (`rompientes.png`), its row of `mood_fx.json`, its cells, seconds, depths and laying rule are taken as they are, and its "What the code has to give" is the whole list. `crossing_breakers_look.gd` (z -37): the ten rows from the crossing's clock and `TerrainArt.mix32`, out to the view's edge and not only over `sea_rect()`; its `modulate` by the night's share and with flashes reduced; two children of its own, the water at the hull (z -17) while the toll runs and round a swimmer (z 1). The lines of `docs/v2/art/data/crossing_rompientes.txt` in `crossing.tscn`, which names the sheet; the `License.txt` of the two folders, `docs/ART_RULES.md`, the list of `tools/art/test_mood.py`, and a test that the rule gives the same rows on two peers and never leaves the first column empty.
- [ ] 3.6 Import, smoke and GUT pass.

## 4. Tests, measure and documents of the second

- [ ] 4.1 `test_mas_letra.gd` for this print: 400 plans with 1 and with 4 riders; the course with the push, to both sides; no way named into the breakers while the other is free. Copy `test_crossing_paddle.gd`.
- [ ] 4.2 In `test_mas_letra_solo.gd`: let go for 12 s; against it and with it; tied down from the far side; the dark on the breakers' side with the cutter sweeping; the order of the first three pages; the raft broken and afloat again; with the groom aboard; with a compass; under a set sail (what is called hits, and what is not does not). Over the net, a client's screen with delay (`test_crossing_paddle_net.gd`), and a joiner half way.
- [ ] 4.3 The rig of `v2-specs/rig-prices` again on the main of that day (`--check=1` first: the copy that measured design D19 had no ropes), 80 seas with 1 and with 4, and once with the breakers' toll off. The table goes in the pull request and to the Duet chat.
- [ ] 4.4 Two people play it, alone and as a pair, and are asked whether the current nagged.
- [ ] 4.5 Captures to each side, by day, at night and in a blow, and one with the cutter on the breakers' side, looked at beside the boards of `docs/v2/art/mas-letra-chiquita.md`; the documents of 2.5 and `tasks/mas-letra-chiquita-2.md`; import twice, smoke, GUT, the Python tool suites, `openspec validate`.

# The fog

## 5. Through the fog

- [ ] 5.1 `resources/precios/neblina.tres`. In `Crossing.launch`, before the roll: `weather.start_weather(&"neblina")`, which drops what was warned and starts its seconds again if there was fog; it also has to lower the forecast (`apply_forecast(false)`: `_start` does it only for a squall or a storm, and `SquallForecast` would go on announcing one), and to send the sky at once also when it was fog already. A hold on the pressure and on the forecast until it ends (`WeatherCycle`, one more condition in `_advance_pressure`), which `Crossing._fire(SQUALL_WARN)` of any other crossing respects. `CrossingSail.pace` answers 1 on this crossing (`neblina.tres` already says `sails_work = false`, and only the look reads it). Right after the roll, before the tow and the cutter: out go the swell, the squall, its warning and the waterspout.
- [ ] 5.2 `Crossing.sight_tiles()`: 5 for one at the launch, 4 for more (`crossing_tuning.tres`; the number is the host's at `launch`, travels with the plan and is never read from `peers()`, where a joiner already counts), nothing by any other print; from it `late_call_s()`, the tiles over the speed at which the sea comes down. `hazard_lead_s` stays as it is: it is that speed. Read by `crossing_hud.gd` (the course's call, the swimmer's, and the two places that read `vigia_lead_s`), `Crossing._watch_bow`, `Crossing.early_beats` and `early_lead_s`, whose usual moment is `late_call_s()` there and whose lookout gives `vigia_fog_lead_s` (1), `sea_signs.gd`, and `FogOverlay` for a body whose crossing says so. The lookout's marks (`CrossingHazards.early_marks`) go to a node of their own over the fog (z 11), at the edge of that round, by the line of `docs/v2/art/mas-letra-chiquita.md` and drawn as it says there (four rows, lighter at night): at their z of today the fog covers them.
- [ ] 5.3 What is heard: `sea_signs.gd` asks for every rock and not for the ones on the course only, the one that lands first (it has one loop and one place for it); `crossing_hud.gd` says it from 5 s before in a place just under the dangers, with the side from the vessel as it is now; the page of the fog from second 0, by how many launched, and the Stream's after it, both giving way to a rock that is heard (`_hold_opening` waits for it as it does for `danger_line`); the riders' own words about the fog (`weather_watch.gd`) not said as that crossing opens. No sea sight on that crossing.
- [ ] 5.4 Import, smoke and GUT pass.

## 6. Tests, measure and documents of the third

- [ ] 6.1 In `test_mas_letra.gd`: 400 plans leaving 3 and 4 with 1 and 4 riders, in the calm, with a squall warned, with one blowing and in fog (no swell, squall, waterspout nor a word about them; rocks, debris and pieces as without it, compared right after the roll, before the tow, the bale and the cutter find their places). When a rock is heard, seen and called, with and without a lookout, on the course and off it, for a rider in the water. Copy `test_la_neblina.gd` and `test_piedra_al_frente_solo.gd`.
- [ ] 6.2 In `test_mas_letra_solo.gd`: cross by it and land in what is left of the fog; with a cutter that was called by a report; with a fish on the line; with a set sail; with a board already at sea with a squall of its own. Over the net: one ashore and one at sea, a joiner, a client at the bow.
- [ ] 6.3 The bot answers a rock in this fog from when it is called. 40 numbers, careful and novice, alone, with two and with four, and the pieces taken, noticed only inside the round. If two do worse than one, the closer round starts at three who launched; if every hand still comes out ahead, half of the plain pieces go. To the Duet chat with design D19.
- [ ] 6.4 A person plays it, with sound and with none, because the bot has no reaction time. If the rocks come too fast alone, 6 tiles before anything else.
- [ ] 6.5 Captures at 5 and 4 tiles, by day and at night, beside the page's `rompientes_neblina`; the documents of 2.5 and `tasks/mas-letra-chiquita-3.md`; import twice, smoke, GUT, the Python tool suites, `openspec validate`.

# The squall

## 7. With a squall

- [ ] 7.1 `resources/precios/turbonada.tres`. In `Crossing.launch`, before the roll: with no squall warned or blowing, one new `WeatherCycle.warn_in(id, seconds)`, which sets `pending_in_s` before it emits (warning it and then shortening it would leave the clients 20 s late): `clampf(shortest - reef_before_end_s - squall_blow_s - 6, 10, 40)` seconds, where `shortest` is the least that this route can last at this stage after a tow or an outboard (`motor_min_left_s`); one warned for later is brought to the same by the same call; one that hits sooner stays. The roll takes it as it takes any that was on its way.
- [ ] 7.2 As the blow ends (`Crossing.advance` on the host, once a crossing, before it asks whether the crossing is over): `rain_cup` to each living rider aboard, 3 or 2 (`crossing_tuning.tres`), what the inventory gives back drunk at its own thirst; who got how many goes with the crossing's state, and each peer's row says its own, or that the rain fell without them. Felo's fridge fills as in any squall.
- [ ] 7.3 Import, smoke and GUT pass.

## 8. Tests, measure and documents of the fourth

- [ ] 8.1 In `test_mas_letra.gd`: 400 plans leaving 3 and 4 with 1 and 4 riders, and on the shortest route with a tow (always one squall, blown over before the reef line). Copy `test_crossing_squall.gd`.
- [ ] 8.2 In `test_mas_letra_solo.gd`: three cups, room for one, room for none, in the water as the blow ends, the raft broken by it, a squall that was already warned for sooner and for later, leaving in fog. Over the net: two crossings of two sizes, a client with no room.
- [ ] 8.3 Whole runs with the bot, which drinks what it carries: 40 numbers with `--rumbo=turbonada` and none, careful and novice, and how many die of thirst on 5 and 6. To the Duet chat.
- [ ] 8.4 The documents of 2.5 and `tasks/mas-letra-chiquita-4.md`; import twice, smoke, GUT, the Python tool suites, `openspec validate`.
