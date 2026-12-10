# Design: tuning-pass-1

## Method

Every call was measured with the whole-run bot of `run-bot` (`game/tests/manual/run_bot_table.tscn`), run seeds 1–20, three rows: a careful lone player (`attentive`, 1), four careful players (`attentive`, 4) and a lone rusher (`rusher`, 1). Linux, Godot 4.7.2, 2026-12-10. A number was tried with the table's new `--set=<resource>:<property>=<value>` before it was written to a file, so several variants ran side by side on the same seeds. Columns: wins of 20; median length of a won run; median mends of a won run; islands of a won run on which someone went under 40 thirst (median); the lowest thirst of a run (median over all runs). 20 seeds give a win rate to about ±10 points.

The bot's drink threshold stays 50 for the careful policy.

## Before and after

| | Wins | Length, min | Mends per win | Islands under 40 thirst | Lowest thirst | Deaths |
|---|---|---|---|---|---|---|
| Careful, 1, before | 17/20 (85%) | 45.0 (36.0–60.0) | 13 (9–16) | 0 | 46 | thirst 2, land crab 1 |
| Careful, 1, after | 20/20 (100%); seeds 21–40: 15/20 (75%) | 39.3 (33.0–59.8) | 8 (5–11) | 2 | 21 | none; seeds 21–40: thirst 3, drowning 1, raid crab 1 |
| Careful, 4, before | 14/20 (70%) | 40.1 (33.0–59.9) | 11.5 (5–15) | 3 | 0 | thirst 4, reef shark 1, drowning 1 |
| Careful, 4, after | 17/20 (85%) | 40.2 (33.1–57.0) | 6 (3–10) | 3 | 28.5 | thirst 2, land crab 1 |
| Rusher, 1, before | 0/20 | – | – | 3 (all runs) | 0 | thirst 13, drowning 7 |
| Rusher, 1, after | 5/20 (25%) | 26.6 (23.1–33.0) | 7 (6–7) | 5 | 0 | thirst 13, drowning 2 |

"Before" is this checkout at HEAD 1d5d230, re-run on 2026-12-10; it matches `run-bot`'s "After" table.

The reef's collect-everything tour (`test_harvest_holds.gd`, first reef of run seeds 1–20): 73–102 s of walking before (median 93); 131–164 s with the holds after (median 150).

Per island, careful lone player, after (median): ashore 485, 570, 266, 224, 181, 266 s; lowest thirst 22, 21, 64, 68, 63, 58; raft on arrival –, 48, 40, 35, 35, 22; mends 0, 1.5, 2, 2, 1.5, 2.

### Against the targets

| Target | Careful, 1 | Careful, 4 | Rusher, 1 |
|---|---|---|---|
| 5–8 mends in a lone win | 8 (7 on seeds 21–40) | 6 | 7 |
| Under 40 thirst on 2–3 islands | 2 (the first two) | 3 | 5 |
| Lone wins not under about 60% | 100% and 75%: 35 of 40 (30 of 40 before) | 85% | – |
| A rusher who mends wins 10–25% | – | – | 25% |
| Tour about 150 s | 131–164, median 150 | – | – |
| Run 40–60 min | 39.3 and 42.4: at the low edge | 40.2 | 26.6 |

Not met, and said plainly: a careful lone bot won every one of seeds 1–20. Over 40 seeds it is 87%, above the review's "most, not all" (60–85%). The mend and the crab fix each removed deaths (drownings behind a loose raft, one land crab); the sandbar's cut is what was meant to take wins back and it took none on these seeds. The next pass has room to squeeze, and the place is not the reefs' water (call 2).

Seen on the way: with 20 coconuts to stock on the sandbar instead of 28, four careful players are ready at 145 s in 3 of 20 seeds and launch by day before the first patrol reaches the island (`LaunchSight` counts only a boat that is there). The rule is `guardacostas`'s and is unchanged; `test_run_bot.gd`'s 4-body case now pins "no launch tried in a patrol's sight" instead of "waited for the night".

## The calls

### 1. Mends: +35 a mend

| Mend | Careful 1: wins | Mends per win | Rusher 1: wins |
|---|---|---|---|
| +20 (before) | 85% | 13 (9–16) | 0% (never mends) |
| +35, sandbar 10 | 95% | 8 (5–11) | 25% |
| +40, sandbar 10 | 90% | 7 (4–9) | 5% |
| **+35, sandbar 7 (shipped)** | 100% (75% on seeds 21–40) | 8 (5–11) | 25% |
| +40, sandbar 7 | 90% | 7 (4–9) | 5% |

The lever is the mend's size, not the wear: the wear (30 on arrival, 5 more per stage) and the refusal under 30 are what make a stop necessary, and they are untouched, so a raft sailed twice without a mend is still lost. +35 takes a careful lone run from 13 mends to 8: two on most reefs, one where the crossing was clean. +40 gave 7 but cost the rusher its wins, by arithmetic and not by design: a raft that arrives at 10 to 14 takes two mends of 35 to clear the warning (and leaves at 80), but one of 40 (and leaves at 50 to 54, which the next arrival's 40 to 50 of wear takes under the refusal again). +35 is also the figure the lead asked for. The launch is still refused under 30 and warns under 50.

Open for the owner: the warning at a fixed 50 is too low on the late reefs, where the wear is 45 and 50. A warning that reads the next arrival ("under 30 plus this crossing's wear") would be the honest line; it is a rule of `la-travesia` and was left alone.

### 2. Water for one player: the sandbar holds 7 coconuts

A careful player who drinks at 50 with a drink in hand only goes under 40 where water is truly short for a while. Measured (careful, 1, seeds 1–20; every row also has the mend at +40 unless said):

| Variant | Wins | Islands under 40 | Lowest thirst by island (median) | Deaths |
|---|---|---|---|---|
| Sandbar 10, coast 10 (before, mend +20) | 85% | 0 | 49, 56, 57, 66, 57, 50 | thirst 2, land crab 1 |
| Sandbar 8, coast 6 (12 seeds) | 83% | 0 | 49, 49, 70, 69, 68, 50 | thirst 2 |
| Sandbar 7, coast 5 | 85% | 2 | 22, 21, 62, 68, 63, 61 | drowning 1, thirst 1, raid crab 1 |
| **Sandbar 7, coast 10** | 90% | 2 | 22, 21, 67, 69, 62, 56 | thirst 2 |
| Sandbar 6, coast 5, reefs thinned from the first, 25% a stage | 30% | 2 | 0, 0, 66, 72, 68, 54 | thirst 10, raid crab 3, drowning 1 |
| the same with a 4-coconut grove and the lagoon's salt at −8 | 30% | 2 | 0, 0, 48, 70, 66, 50 | thirst 10, land crab 3, drowning 1 |
| Sandbar 8, coast 5, reefs thinned as the row above (12 seeds) | 67% | 0 | 49, 49, 67, 71, 65, 49 | thirst 4 |

What the rows say:

- **The sandbar is where a cut bites.** A run spends a whole day there in the sun (thirst ×2) waiting for the night, and builds a raft that costs thirst. 8 coconuts change nothing, 7 put the end of that day at 22, 6 put it at 0 and the run is usually lost on the next island. 7 is one coconut from the cliff for the bot's exact habits; a person who wastes one lands on the coast cay at 0 with the lagoon 7 s away, where the bot instead hides from the searchlight until it dies. That is a known rigidity of the bot (run-bot "What the bot does not model"), and the reason the cut stops at 7.
- **The coast cay's coconuts do not matter to the target.** With the sandbar at 7 the second island is under 40 on arrival whatever it holds; the lagoon then fills the player. The coast cay keeps its 10.
- **The reefs cannot be squeezed into thirst, only into death.** Nights are cheap (thirst ×0.5), a reef stay is short and the bot arrives with spares, so a thinner reef shows nothing until the reserve is gone and then kills: 67% wins and still no island under 40. The reefs, the seep (2 cups, refilled at dawn) and the lagoon (+10, then −5) are unchanged.

So the two thirsty islands of a lone careful run are the first two: the long first day, and the landing after it. The target said "at least 2–3"; this is 2. A third would have to come from a rule the bot does not exercise (a player who does not know where the seep is), not from less water.

This replaces a sentence the owner approved on 2026-11-05 (survival-meters "Solo play"): "one player gets through 3 days on the sandbar on 9 of its 10 coconuts". It is 2 days on 4 of its 7 now (a third day would take 9) (`test_survival_solo.gd`). Since `la-travesia` a run leaves the sandbar on the first night, so the third day was never played.

Parties get their share by the per-head rule: 11, 15 and 20 coconuts on the sandbar for 2, 3 and 4 players (they were 16, 22 and 28). `consumable_per_extra_player` 0.6 → 0.75 was measured for four (16 of 18 wins, lowest thirst 28, against 16 of 20 and 10 with the coast cay also cut) and not shipped: with the coast cay back at 10 four players are inside the band without it (table above).

### 3. The knife: a slower way without one

What needs a blade: opening a coconut (`OPEN_COCONUT`, one of the knife's four capabilities; the machete has it too). Nothing else in a run's water. With four players every coconut passed through one pair of hands, and the bot's hand-over (0.4 s, 1 tile) made the knife walk between them: lowest thirst 0 in most 4-player runs with 2.8 times one player's coconuts.

Chosen: a coconut has a third use with no condition, "crack it": 6 s (the knife: 2 s), thirst +10 (the knife: +15), no hunger and so no meal's energy, on oneself only, and it spends no tool. `UsePlan.choose` sends it when the first use's condition fails and the crack would go through now; otherwise the first use stays the plan and the refusal names the blade as before.

Rejected: one more knife per 2 extra players. It needs a per-head rule for a unique tool (the rule today scales food, water and the raft's inputs only), it puts a second weapon on the sandbar, and it still leaves 2 players of 4 waiting. The slow way is one rule for 1 to 4 players, and a run whose knife wore out (40 uses) or was left behind is no longer over. `docs/ITEMS.md` already read "Needs a knife or a rock".

The knife is not pointless: three times as fast, half as much again of the water, the only way a coconut feeds (hunger +5, energy +10: the raft build's fuel), and still the weapon and the tool for nets and crafts.

Effect on four careful players, measured with the mend at +35 and before the sandbar's cut: wins 70% → 80%, lowest thirst of a run 0 → 36, islands under 40 thirst 3 → 1. Two of those 20 runs lost a player to hunger: a player who only cracks gets no food from a coconut. The bot fetches the knife when its holder is within 8 tiles and cracks otherwise.

### 4. The lone rusher

The game was not changed for this call. The bot's rusher mended never; it left the coast cay at 44 and lost the raft on the first reef's arrival in every run. That is a player who ignores the orange warning the raft chip and the launch prompt show under 50. The rusher now heeds it: it mends a raft under 50 until it is not, and nothing more (no top-up, no spares, drinks at 30). With +35 a mend that is 5 of 20 seeds, 25% (target 10–25%), in 27 minutes and under 40 thirst on five islands of six. "Stopping pays" is intact: the careful player wins 35 of 40.

### 5. Harvest holds

Already held before this change: a palm climb (2 s a coconut, 5 energy), the seep's and the lagoon's drink (2 s), a concealed pick-up (1.5 s). Everything else was a press.

Added, in `crafting_tuning.tres` `harvest_hold_s`, keyed by the pick-up's set or "set/item":

| Pick-up | Hold | Why it is work |
|---|---|---|
| Lobster in a trap (`traps/lobster`) | 5 s | the trap is opened under water |
| Rope on a trap (`traps/rope`) | 3 s | cut off the trap |
| Plank at the empty raft (`wreck/driftwood`) | 3 s | pulled off a jammed raft |
| Rope at the empty raft (`wreck/rope`) | 4 s | cut off its lashings |
| Driftwood on the far rocks (`rocks`) | 3 s | dragged off the rock shore, 30 tiles apart |
| Sea grapes in the thicket (`uvero`) | 1.5 s | picked |

No hold: the beach's 3 driftwood (within a few seconds of the landing), the flotsam line, the seep's cups, the dry grass, every pick-up of the sandbar and the coast cay. A first raft's materials by the landing stay a press; the far and the fiddly cost time.

The hold is the host's: the island reads it when it lays or refills a pick-up and passes it in the spawn message (bounded at 30 s on the receiving side), so the HUD's ring shows it on every peer. The layout, its text and its hash do not carry it: no reef hash was re-recorded.

Measured on the first reef of run seeds 1–20: walking 73–102 s (median 93), holds 57–63 s (47 s of pick-ups and 10 s of climbing; 6 s more on a reef with a thicket), together 131–164 s, median 150. `test_harvest_holds.gd` pins 120–175 s per island and a median of 140–160 s.

### 6. Bugs

- **Captives and held players.** `CreatureWorld.prey()` is `players()` without a body whose `captive` or `taken` is set. `NightThief` pinches only prey; `NightRaid` picks its quarry and its nearest player from prey, so a raider dealt to a captive goes for a free teammate. The patrol, the gulls and the sharks still read `players()`.
- **A land crab's pinches.** `ThreatTuning.thief_bites` (3): at the third pinch the crab runs off for its 10 s flee and never pinches again (it is gone at dawn). 3 × 5 × the 6 crabs of a beach is 90 health, so a full-health player who never moves survives a whole beach of them; it was 5 a second until dead, about 20 s. A raid crab already stopped at `bites_per_raider`.
- **The manual scene's leak.** The sea loop was still playing when the scene called `quit`: it now calls `AudioManager.stop_loops()` and waits two frames. The scene exits clean.
- **Profiling leftovers.** `profile`, `_prof*` and their timers are out of `run_bot.gd` and the table.
- **`test_run_bot.gd.uid`** exists (the import was run; `test_harvest_holds.gd.uid` came with it).

### 7. The fogatica for the bot: not done

Not cheap. A ground craft is offered by a point that follows the body in `_physics_process`, which the bot's hand-stepped bodies never run; the bot would also have to gather tinder, keep 2 driftwood apart from its mend kit, choose between the fire and the shallows and stand inside the light. The shallows already keep the careful bot unbitten, and a raid crab killed one careful lone run in 40. Left for a change of its own.

## Files outside the tuning slice (each a few lines)

- `game/scripts/components/crafting_tuning.gd`: `harvest_hold_s` and `harvest_hold()`.
- `game/scenes/net/coop_session.gd`: `spawn_pickup` takes a hold and `_spawn_pickup` reads it.
- `game/scenes/items/world_item.gd`: `harvest_hold_s`.
- `game/scenes/levels/sandbar_island.gd`: passes the hold when it lays and refills.
- `game/scripts/crafting/use_plan.gd`: `first_open_use`.
- `game/resources/islands/sandbar.tres`: `coconut_total`.
- `game/tests/helpers/reef_samples.gd`: `tour_hold_seconds`.
- Spec deltas of other changes edited in place: `island-stop` `specs/escape-routes/spec.md` (a mend's +35, 83 and 100), `la-travesia` `specs/crossing/spec.md` (the same, one mend to 40).
- Docs: `docs/GAME_DESIGN.md`, `docs/ISLANDS.md`, `docs/BESTIARY.md`, `docs/ITEMS.md`, `TASKS.md`.

## Reference games

`reference/` is not cloned in this checkout, so nothing here was read from the three roguelikes' sources or from the DST wiki. What is used is what the project's own documents record:

- **`la-travesia` design, "Reference games".** *Boats and Sail* (DST, a vessel that wears by sailing) is the lashings: kept whole, which is why the mend grew and the wear did not. Brogue CE's "the deeper, the fewer free heals" is the ramp: the reefs were not thinned further because the bot showed it kills without warning (call 2), which is the opposite of what that note wants from scarcity. DCSS's removal of the hunger clock because it only punished slow play is the argument against thinning late water until stopping itself is the risk.
- **`island-threats` design, "Reference games".** *Splumonkey*, *Frog*, *Krampus* (DST: thieves with a limit, not killers) and the raid crab's own `bites_per_raider`: borrowed for the land crab's 3 pinches. Rejected again: heavy hits on a player who cannot answer, which is also why a captive is nobody's prey.
- **`docs/BESTIARY.md`, land crabs** ("SPD sewer crabs; the theft is from Brogue monkeys"): the crab's job is theft; a pinch is a nudge to move, so it is capped.
- **`docs/ITEMS.md`** already listed the coconut as "needs a knife or a rock": the rock is this change's third use.
- **`island-pressure` (archived), design D9, and `run-bot` design**: write the policy down before tuning, report the lowest meters, bands and not values in the GUT test. The rusher's new rule is written in `run_bot.gd`'s header before its row was measured.
- **`island-zones` design, decision 4** ("count harvest time"): the option it left open is the one taken for the tour.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`): nothing new borrowed. Its notes record no harvest or action times, so the holds are our own numbers.

No code, data table or text comes from any of them.

## Risks

- The sandbar at 7 is one coconut from a first island that kills the bot. A person is not the bot, but a first-time player wastes more than one coconut; the owner's played run decides.
- A cracked coconut gives no food. A party that leaves the knife with one player feeds only that player from coconuts.
- The bands in `test_run_bot.gd` read seed 1 alone; the table over 20 seeds is the manual scene.
- The rusher's row moves by 20 points on a 5-point change of the mend (call 1). It is a thin margin, not a tuned one.
