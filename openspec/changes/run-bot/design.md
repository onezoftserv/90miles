# Design: run-bot

## Shape

- `RunBot` (`game/tests/helpers/run_bot.gd`, test code) plays one run and returns a report. It starts the real `GameShell` through the title screen's solo start, seeds the run, the weather and the crossing plans from the run seed, and adds bodies 2 to 4 through the session's own join for a party of four. Then it turns the bodies' own advancing off and steps the game by hand: the sky, each body's `advance` and (once a second) its meters and work, each creature's `advance`, the creature spawner's tick (fires, patrol watch, raid), the capture scene and the crossings. A paused engine frame is pumped only for what the game defers: an island load, a travel, a capture check.
- Each body has an `Agent` with one task at a time (pick up, climb a palm, drink at the seep, use an item, take the knife, revive, work the raft site, mend, wait, cover, shallows, launch). A task walks an A* path over the island's walkable cells (water costs 12 times land; no wading under 15 energy) and then presses or holds interact through the same `MoveIntent` a player sends. Nothing is written to a meter, an inventory or a raft from outside.
- Steps are 0.2 s ashore and 0.1 s at sea; a stride that would pass a waypoint lands on it. One solo run takes about 15 s of wall time, a 4-body run about 20 s.
- `RunBotTable` (`game/tests/helpers/run_bot_table.gd`) prints the lines and computes the medians. `game/tests/manual/run_bot_table.tscn` runs N seeds: `godot --headless --path game res://tests/manual/run_bot_table.tscn -- --seeds=20 --from=1 --policies=attentive,rusher,idle --party=1,4 [--verbose] [--events] [--trace]`.

## The policies (written before tuning)

| | attentive | rusher | idle |
|---|---|---|---|
| Drinks at / eats at | 50 / 40 | 30 / 20 | 15 / 5 |
| Tops up before leaving (thirst / hunger / energy) | 85 / 70 / 50 | no | no |
| Spare drinks / food carried | 4 / 2 | 0 | 0 |
| Mends until | 80 | never (builds again if the raft is lost) | never |
| Searchlight, land crabs, gulls | hides crouched in scrub or mangrove; steps away; eats out of the gulls' reach | the same | does nothing |
| Raid | stands in the shallows | the same | does nothing |
| Launch | waits until no boat sees it | the same | holds the launch whatever sees it |
| Crossing: answers an event | 85% | 85% | never |

All three know every pick-up, palm and seep of the island (as the island-pressure bot did). Four players: the neediest is served first; the knife is handed over (the real 0.4 s hold) to a player 10 needier than its holder.

## What the bot does not model

- A person: no exploring, no mistakes in pathing, no reading, no forgetting. `attentive` is a ceiling for care, not for speed (it never runs).
- Fire: no *fogatica*, no cooking, no fire against the raid or for company. Sleep and shelter: never. Morale and heat only as the meters apply them; it stands in no shade on purpose except at midday when it has nothing to do.
- Ramón and his favour, the libreta, bottle notes, the secret cay, the swim route, diving, fishing, traps of its own.
- Freeing a captive teammate. A captured body waits for the game to release or take it.
- The network: four bodies are simulated on the host with no clients, no latency and no prediction. It measures the rules for four, not co-op play.
- Anything `fire-anywhere` changed after 2026-12-08: that change was mid-edit in the same checkout while these runs were made.

## Measured

Linux, Godot 4.7.2, 2026-12-08. Run seeds 1–20 unless said. "Stay" is seconds ashore per island (median over all islands of all runs); "long stays" is islands with 180 s or more; "thirsty islands" is islands where someone went under 40; both are medians per run. Lengths are of won runs.

### Before (the numbers of 2026-12-08)

| Policy | Party | Wins | Run length, min | Stay, s (reefs) | Long stays | Thirsty islands | Lowest thirst | Deaths |
|---|---|---|---|---|---|---|---|---|
| attentive | 1 | 18/20 (90%) | 45.0 (36.6–51.7) | 340 (286) | 5.5 | 0 | 46 (0–49) | thirst 1, reef shark 1 |
| attentive | 4 | 15/20 (75%) | 39.6 (32.0–60.8) | 285 (208) | 4 | 3 | 0 (0–35) | thirst 3, reef shark 1, drowning 1 |
| rusher | 1 | 0/20 | – | 421 (768) | 2 | 3 | 0 (0–37) | thirst 13, drowning 7 |
| rusher | 4 | 6/20 (30%) | 40.5 (33.2–47.4) | 283 (265) | 3 | 5 | 0 (0–22) | thirst 6, drowning 6, hunger 2 |
| idle | 1 | 0/20 | – | 1181 | 1 | 1 | 0 | thirst 16, drowning 4 |
| idle | 4 | 0/20 | – | 259 | 2 | 2 | 0 | land crab 9, drowning 7, thirst 4 |

Per island, attentive, 1 player (median): ashore 496, 562, 276, 286, 299, 288 s; lowest thirst 49, 56, 57, 68, 62, 53; raft on arrival –, 48, 30, 19, 25, 24; mends 0, 2, 3, 3, 3, 3 (13 a run). Four players: ashore 421, 644, 210, 200, 180, 264 s; lowest thirst 63, 48, 46, 14, 6, 12; 11 captures in 20 runs, 9 of them on the coast cay.

### After (`thin_per_stage` 0.2)

| Policy | Party | Seeds | Wins | Run length, min | Stay, s (reefs) | Long stays | Thirsty islands | Lowest thirst | Deaths |
|---|---|---|---|---|---|---|---|---|---|
| attentive | 1 | 1–20 | 17/20 (85%) | 45.0 (36.0–60.0) | 319 (280) | 5 | 0 | 46 (0–49) | thirst 2, land crab 1 |
| attentive | 1 | 1–40 | 30/40 (75%) | 45.0 (36.0–60.5) | 405 (292) | 5 | 0 | 45 (0–49) | thirst 6, drowning 1, land crab 1, raid crab 1, hunger 1 |
| attentive | 4 | 1–20 | 14/20 (70%) | 40.1 (33.0–59.9) | 326 (223) | 5 | 3 | 0 (0–32) | thirst 4, reef shark 1, drowning 1 |
| attentive | 4 | 1–40 | 29/40 (72%) | 39.9 (32.2–59.9) | 325 (219) | 5 | 3 | 0 (0–32) | thirst 7, drowning 3, reef shark 1 |
| rusher | 1 | 1–20 | 0/20 | – | 421 (764) | 2 | 3 | 0 (0–37) | thirst 13, drowning 7 |
| rusher | 4 | 1–20 | 3/20 (15%) | 37.0 (27.1–45.1) | 287 (260) | 3 | 5 | 0 (0–22) | thirst 8, drowning 8, raid crab 1 |
| idle | 1 and 4 | – | not re-run: an idle party never reaches a thinned reef (1 of 40 baseline runs reached island 3) | | | | | | |

Seeds 21–40 have no baseline, so the like-for-like effect of the step is 90% → 85% alone and 75% → 70% for four, both inside the noise of 20 seeds. The 40-seed rows are the better estimate of where the game stands.

### Against the targets

| Target | Lone attentive | Four attentive |
|---|---|---|
| Run 40–60 min | 45.0 median, 36.0–60.5 | 39.9 median, 32.2–59.9: at the low edge |
| Over 3 min on 4 islands | 5 | 5 |
| Thirst under 40 on 3 islands | **0: not met** | 3 |
| Wins most, not all (60–85%) | 75% of 40 | 72% of 40 |
| Four not easier per head | – | harder: lower thirst on every reef, a little under on wins |
| Careless dies | idle 0/20, rusher 0/20 | idle 0/20, rusher 15% |

## Decisions

1. **The reef keeps its size.** Measured with `test_island_zones.gd` on 40 islands (run seeds 1–20, islands 3 and 6):

   | Variant | Tour, s (median) | Generation, ms per island (worst) | Attempts |
   |---|---|---|---|
   | Shipped: 128×96, 2,000–2,600 cells, spine 130–170, bend 150–210° | 73–102 (90) | 325 (552) | 1.55 |
   | 128×128, 3,000–3,600 cells, spine 180–230 | 71–118 (96) | 381 (774) | 1.27 |
   | 128×128, 2,600–3,200 cells, spine 240–300, bend 240–300° | 78–127 (103) | 446 (966) | 2.25 |

   Half as much land again buys 6 s of tour; a longer curl buys 13 s and breaks the 400 ms budget. The ceiling is about 100–105 s of walking inside 128×128 and 400 ms, because the tour follows where the zones sit, not how much land lies between them, and the zones are already spread end to end. 150 s would need a third more zones or a spine the grid cannot hold. The stay the tour was meant to buy is already there: 280–290 s on a reef for a lone attentive bot. `reef_traps.tres` is unchanged and no reef hash was re-recorded.
2. **`thin_per_stage` 0.1 → 0.2.** The lone attentive bot won 90% and ended runs with coconuts to spare; the water of the late reefs was the cheapest thing to take away without touching the reef's layout or its hash (thinning is applied when the island is laid). It leaves the first reef as it was and squeezes the last two. Effect: above.
3. **Nothing else was changed.** One step moved the lone win rate into the band on 40 seeds; a second squeeze would take four players, who already run dry on islands 4 to 6, under it.
4. **Bands in the GUT test, not values.** `test_run_bot.gd` pins: seed 1 attentive alone wins in 30–70 minutes with 4 long stays; the rusher goes under 40 thirst and never mends; idle dies before 40 minutes; the same seed gives the same run; four bodies build one raft, wait for the night and all reach island 2. A tuning change inside the targets should not break it.
5. **Cover is a rule of the two careful policies.** Without it every 4-body run lost the party to the coast cay's searchlight at night. The bot goes to the nearest scrub or mangrove and crouches while a lit boat is within its light's reach plus 4 tiles.

## Findings (not fixed: none is a small, clear bug)

- A captive can be pinched to death by land crabs while the squad holds them: seen in traces of 4-body runs; land crabs are 9 of the 20 idle 4-body deaths, how many of them on captives was not counted.
- A player who stands still beside one land crab at night dies in about 20 s (5 health a second); nothing but walking away stops it.
- Four players and one knife: every coconut passes through one pair of hands. Whether the 4-body thirst deaths had unopened coconuts in the party was not counted; the lowest thirst of four is far under one player's on the same reefs with 2.8 times the coconuts.
- A raft the arrival wear takes to 0 is lost, and a lone rusher who then has to build again on the first reef dies of thirst there (17 of 20 reached island 3, median stay 1,146 s).
- `PlayerBody._tick_meters` costs about 0.2 ms per body per call here, which is why the bot ticks meters once a second.
- The manual scene exits with "1 resources still in use at exit". Not chased.

## Not done

- Levers read and not moved: pick-up counts and harvest holds, wear per arrival (30 + 5 per stage), flotsam weights, the seep's cups, the raid's numbers, `consumable_per_extra_player`. Each needs its own 10-minute measurement.
- No host-and-client run: the four bodies are offline.
- The bot does not free captives, light fires or sleep.
- The whole test suite was not run (shared checkout).

## Reference games

`reference/` is not cloned in this checkout, so nothing here was read from the three roguelikes' sources or from the DST wiki. What is used is what the project's own documents record:

- **`island-pressure` (archived 2026-11-28), design D9 "The measured bot" and "Measured run".** Borrowed: write the policy down before tuning; let the bot know every pick-up; top up before the launch; report the lowest meters, not the averages. Its note that "the bot's lowest thirst is only just under 50, a first-time player will dip lower" is the same finding as call 1 here. Rejected: its single island and its calm-weather-only run; this bot rolls the weather from the seed.
- **`crossing-gameplay` design ("Second by second", the balance test's attentive rider).** Borrowed: the rider's look-ahead of 4 s, the tie 2 s before a squall and the answer window, with a per-event success roll in place of a rider who never misses. Rejected: the idle rider as the baseline for a whole run; it is one of three policies here.
- **`la-travesia` design.** `Journey.stage` (recorded there as borrowed from Shattered Pixel Dungeon's depth) is the dial this change turns: thinning by stage.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`): nothing new borrowed.

No code, data table or text comes from any of them.

## Risks

- The bot is one reading of "attentive". Its thresholds decide the lowest thirst more than the data does (call 1).
- 20 seeds give a win rate to about ±10 points. The lone rows on seeds 1–20 and 21–40 differ by 20 points (85% and 65%).
- The bot calls private functions of the game (`_tick_meters`, `_add_player`, `_on_party_check`, the spawner's `_physics_process`). A rename breaks it loudly, not silently: `test_run_bot.gd` fails.


## The novice (added 2026-12-10)

The adversarial review of 2026-12-10 said the tuning chased the careful bot, which knows every island's layout, while `GAME_DESIGN.md` §14 says "Most first runs end on island 2 or 3". The careful bot is an expert; it cannot say where a first run ends. A fourth policy, `novice`, is a guess at a first run. It changes the bot only.

What it assumes, each a knob in `run_bot.gd`:

- **It knows only what it has seen.** A pick-up, a palm or a drink spot does not exist for it until a player has been within 11 tiles of it (about a screen). When it wants something it knows no source of (water, the raft's wood, a mend), it walks to the nearest dry ground in a 10-tile block nobody has walked.
- **It reacts when the HUD shouts.** It drinks at 35 and eats at 25, mends only under the raft's orange warning (50), and carries no spare water, food or mend kit.
- **It misses more at sea**: it answers 60% of events (the careful bot 85%).
- It is not careless: it hides from a patrol and waits out a raid, and it leaves as soon as the raft may.

What it does not model: learning within the run, reading a prompt, lighting a fire, or giving up.

### Measured (seeds 1 to 20, main 320f9ab plus this bot)

| | wins | where the run ends (islands reached) | causes |
| --- | --- | --- | --- |
| novice solo | 0 of 20 | island 2: 1, island 3: 9, island 4: 5, island 5: 3, island 6 or later: 2 | thirst 16, drowning 4 |
| novice four | 1 of 20 | island 4: 5, island 5: 5, island 6: 10 | thirst 10, drowning 9 |
| careful solo | 17 of 20 | | |
| careful four | 18 of 20 | | |
| lone rusher | 3 of 20 | | |

Read with the design's target: a first solo run ends on island 3 or 4 in 14 of 20 seeds, one island later than "2 or 3", and never wins. A player who knows the game wins most runs. That is the shape a roguelite wants (knowledge is the progression), so the safety nets of el-respiro, landing-grace and tuning-pass-2 did not make a first run easy; they made an expert's run reliable. Whether an expert should win 17 of 20 is a separate owner call.

Four first-timers get further (island 5 or 6) because four pairs of eyes find water sooner and one of four answering at sea is enough. The party is easier than solo for novices, which the design does not ask for.

The novice's typical death is the first reef: it lands with a raft at 0 to 35, has to find wood and rope it cannot see on a horseshoe 130 tiles long, and runs dry while looking (stays of 600 to 900 s).
