## 1. The sky

- [ ] 1.1 `resources/medidas/temporada.tres` with every text of `lines.md`, number 4, grade 2, clashes `operativo`, `fosforo`, `balsa` and `expediente`, rule `temporada`, values `squall_pressure.tres:rise_per_s` (six of 1.0, typed) and `raft_amarrar.tres:inputs/rope` 1 with its two descriptions; `on_saturdays` as task 5.1 finds.
- [ ] 1.2 The host counts the squalls as they are warned; the number goes with the sky's state (an optional key, as the forecast's), kept and given to a joiner; the player's line ashore by it. A felt squall is dropped as the hurricane is warned (`HurricaneKeeper`, `WeatherCycle.warn_weather`).
- [ ] 1.3 Import, smoke and GUT pass.

## 2. The rope

- [ ] 2.1 `Raft`: when it may be tied with the rule on (felt or warned, 2 s before it falls), what a squall takes from a loose one; a half-fed job closed and given back as the tie is chosen; the job's card; the drawing with the rope that the hurricane's tie already has.
- [ ] 2.2 `SandbarIsland` tells the raft, on the host, that a squall has begun; the rows to the party on that island (loose, tied, half built), and the libreta's line.
- [ ] 2.3 `Objective`: one step more with its two wordings (design D7); the launch prompt's hint.
- [ ] 2.4 A run put down with the raft tied and gone on with.
- [ ] 2.5 Import, smoke and GUT pass.

## 3. At sea

- [ ] 3.1 `WeatherCycle.breaks_in_s` over the `SquallPressure.breaks_in_s` there is, and `CrossingPlan`: the warning and the blow of a felt squall, both or neither, in place of the crossing's own, with the dice thrown all the same; a boat, a car and a board too.
- [ ] 3.2 What the sky does while the party is at sea and after: the squall that hit is the sky's own and not a second one ashore.
- [ ] 3.3 Import, smoke and GUT pass.

## 4. Tests

- [ ] 4.1 `test_temporada.gd`: 200 numbers of 40 minutes, how many and how far apart; the loss at 100, 45, 30 and 20, tied and loose; the plan with a squall felt at every second from 90 to 0 before its warning, for each length of crossing, with a fog warned and without; the length and the shark's presence unmoved.
- [ ] 4.2 `test_temporada_solo.gd` (exactly 1 player, offline, through the shell): the first night; tie and stay, two squalls; stay loose; go before, on time and late; the storm key with a squall felt on landing; the only rope in a half-fed mend; the goal by day with a patrol, at night and at 30; a raft that is not built; the last bar and its crossing; a kept run; a run without the medida, where the raft offers no rope on a reef.
- [ ] 4.3 `test_temporada_net.gd`: one brings the rope and the other works it; a joiner sees it tied and has the count; one who waits on the next shore.
- [ ] 4.4 `test_las_medidas_hablan.gd`, `test_mijo_y_mija.gd` and the readers of texts with the new ones.
- [ ] 4.5 Import, smoke and GUT pass.

## 5. Measure, documents and checks

- [ ] 5.1 The bot with `--medidas=temporada`, with its habits of D9: careful, middling and novice, 40 numbers alone and 20 with four, against none, and each pair with the medidas already built, 20 numbers alone; to the Duet chat. If the careful one lands less than half of the numbers it lands without it, it is not for Saturdays (`el-sabado-con-medida` D3).
- [ ] 5.2 Captures: the raft tied in the rain and loose in it, the goal row in both languages, the hint under the prompt.
- [ ] 5.3 `docs/GAME_DESIGN.md` §7 and §14, `docs/CONTENT_MANIFEST.md`, `docs/JOKES.md`, `tasks/temporada-ciclonica.md` with a box for the felt squall in every run (design D6).
- [ ] 5.4 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
