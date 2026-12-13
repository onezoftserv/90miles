# Design: la-sequia

## Context

See proposal.md for why. The state this change starts from (main + `agua-dulce`, PR #195):

- Ramp (`DifficultyScaling.thin`, `party_tuning.tres`): consumables and water thin 20% for each stage past stage 1, never below 1 unit of a kind; stage = island index − 2. A lone player's grove of 5 holds 5, 4, 3 and 2 coconuts on islands 3 to 6, its seep 2, 2, 1 and 1 cups (refilled at dawn). Per head: ×(1 + 0.8 per extra player) for consumables, +1 cup per extra player for the seep.
- Water on the reefs (`agua-dulce`): the solar still (a jug and a reef nailon: a still cup per 150 s of sun, 2 waiting), distilling in the pot over a fire, the rain catcher through a squall. A nailon lies by every reef's landing, one per player.
- The careful bot (`--policies=attentive --sight=11`, la-medida's measure) carries 4 spare drinks and 2 spare foods between islands and, since `agua-dulce`, sets a still on every reef it has the parts for.

Measured on main + agua-dulce with the la-medida method (run seeds 1-20; logs in the project files under `la-sequia/`):

| Row | Wins | Losses |
|---|---|---|
| careful solo, knows the still | 17/20 | drowning 2, other 1 |
| careful solo, does not (`--water=0`) | 15/20 | drowning 2, thirst 2, land crab 1 |
| veteran solo (`--meta=0`) | 14/20 | thirst 4, moray 1, other 1 |
| novice solo | 0/20 | thirst 16, hunger 1, land crab 1, drowning 1, reef shark 1 |
| careful four | 6/20 | thirst 8, hunger 3, crab raid 1, drowning 1, stalled 1, after 6-26 captures each (a capture loop, fixed by PR #196) |

The targets (la-medida, `endings-progression`): careful 35-55% solo and four, veteran at most 65%, novice at most 15%.

## Goals / Non-Goals

**Goals:**

- The late reefs short enough that a player who does not make water runs dry on a long stay, and one who does gets through it: knowing the still is worth several wins in 20, not a cup a run.
- The same share for every party size on the last reefs.
- The careful bot plays the water as a careful person would, so the table measures the game and not the bot's slips.
- The table measured again with the result, against the la-medida targets, with the misses and their reasons written down.

**Non-Goals:**

- No change to islands 1 and 2 (the sandbar's and the coast cay's stock were set by tuning-pass-1 for the first day).
- No new drink, no spring, no drinking spot on the reefs.
- No change to thirst rates, the crossing, creatures or the raft.

## Decisions

**D1. The reefs thin 20% a stage from the first reef.** `thin_after_stage` 1 → 0, `thin_per_stage` stays 0.2: ×1 on islands 1-2, then ×0.8, ×0.6, ×0.4 and ×0.2 on islands 3 to 6, the old ramp moved one reef earlier. A lone player's grove of 5 holds 4, 3, 2 and 1 coconuts on islands 3 to 6 (it was 5, 4, 3, 2), the seep 2, 1, 1 and 1 cups (it was 2, 2, 1, 1).

Measured first on PR #195 at 86284ad (careful solo, seeds 1-20 unless noted): 0.3 a stage from stage 1 gave 15/20 and 13/20 on seeds 21-40 knowing the still, 9/20 and 11/20 not knowing it; 0.4 gave 16/20, 0.6 15/20 (6/20 not knowing it) and 0.8 15/20, with the same seeds lost in each. A careful player who knows the still is not held by the stock: its runs reach the reefs well watered from islands 1-2 (the lowest thirst on islands 3-6 has a median of 40 in its wins) and the still bridges the long stays. The stock only decides the runs of a player who does not make water. 0.3 was the first choice there: it kept that player in the band (50% over 40 seeds) where 0.6 put it under (30%).

Measured again on the merged code (Result), after `los-parajes` dressed islands 1 and 2: at 0.3 the careful player who does not make water fell to 13/40 (32.5%, under the band, 25 of its 27 losses thirst), while the one who does still won 28/40. At 0.2 the first wins 19/40 (47.5%; thirst 17, drowning 3, land crab 1) and the second the same 28/40, with the same twelve seeds lost. 0.2 is chosen: the player who has not learned the new water stays inside the band with losses that are not all thirst, learning the still is still worth 9 wins in 40, and thirst still ends most runs of a player who ignores it. Alternatives considered: 0.3 (the still worth 15 wins in 40, a toll more than a lever, and every loss without it thirst); thinning only islands 5-6 harder (the first reefs are where the habit of making water is learned, so they thin too).

**D2. Never under a fifth of the party's share.** A new `thin_floor_share` 0.2: `thin(stage)` is `max(1 − 0.2 × stage, 0.2)`. At 0.2 a stage the ramp reaches the fifth exactly on island 6 (stage 4), the last stage of the journey, so today the share only says what the ramp already gives; it is there so a steeper ramp cannot leave a party with the unit floor, the single coconut a lone player keeps (a fifth of a grove of 5 for one, a twentieth for four). At the 0.3 first measured it held four players at 4 coconuts of a grove of 5 on islands 5 and 6 instead of 2 and 1. Four players keep 4 coconuts and 1 seep cup on island 6, a fifth of their share as one player keeps a fifth of theirs. One player's numbers do not change (the unit floor already holds them). Alternative considered: no floor (nothing changes at 0.2 on islands 3 to 6, but every later ramp change would have to re-check a party's last reef).

**D3. Coconuts do not spoil.** Measured with coconuts going pasado after 1440 s (two days): careful solo 17/20, the same as without; the thirst coconuts gave per run moved by 1 (261 to 262). A careful player drinks the coconuts of a stop within the next stop or two, so a timer long enough to be fair never runs out, and a short one only adds chores. DCSS took food and its rot out for that reason (D6).

**D4. The still stays as `agua-dulce` built it (150 s a cup, 2 waiting).** Measured at the 0.3 ramp: a still at 210 s a cup gives careful solo 16/20 and 14/20 on seeds 21-40 (30/40, against 28/40 at 150 s), one that holds a single cup 15/20 (the same as two); at the 0.6 ramp a one-cup still gave 13/20 and a one-cup still at 210 s 14/20. The careful player's still makes 1.5 to 2.75 cups a run, enough to bridge the long stays either way: what decides a run is whether the player makes water at all, not how fast. A slower or smaller still would only make tending it more of a chore for the same outcome, and it would shrink the gap that rewards learning it. Alternative considered: a slower still to pull the careful player into the band (rejected on the numbers above).

**D5. The careful bot plays the water as a careful person would.** Changes to `tests/helpers/run_bot.gd`, each found in a measured run:

- It reads what a stack's name says (salpreso): it never eats or drinks a podrido stack (its gain comes with harm), and a careful player uses a pasado stack before a fresh one, since it only gets worse.
- Before a launch, an owner short of water (fewer drinks than it carries spare) whose still will give its next cup in the sun before night keeps the still up, and the party waits for that cup; otherwise the still comes down as before.
- A still holding cups its owner's bag has no room for is left standing rather than holding the launch (it deadlocked a run that had a full bag).
- A still goes up in daylight only: it counts no night, and the launch comes in the dark, so one set at night came down before its first cup with its nailon torn.
- Once a still came down for the launch, none goes up again on that island: a spare nailon went into a new still that came straight down again, torn each time.
- A still stands 3.5 tiles from the raft, its site and every other structure but a still, and two reaches from anything else a press goes to (a pick-up, a palm, a pot), and a cell another agent is headed for is taken: a still's take-down point outranks a raft or a pick-up within reach (priority 1 against 0), so a teammate's deposit at the raft site, or the owner's own pick-up beside it, took the still down (with the jug going to whoever held), and two teammates planned the same cell.
- (In PR #195.) A still that vanished is read without a typed assignment: a freed still in the typed dictionary was a script error that aborted the launch every frame in four-player runs.

Without these the careful bot wins 8/20 at the same 0.3 ramp (it wasted nailons on night stills and the take-down loop, and never waited for a cup), so the table would have measured the bot.

**D6. Reference games** (ideas only, nothing copied):

- Brogue CE `src/brogue/Items.c` `populateItems`: food is metered against a curve by depth (`rogue.foodSpawned` against `POW_FOOD[rogue.depthLevel-1]`), with more on deeper levels "since they generally take more turns". Kept the idea of a supply measured against the time a level takes; rejected matching it: our late reefs give less while they take longer, and the gap is what the still and the pot are for.
- Shattered Pixel Dungeon `levels/Level.java` `create()`: one food item on every regular floor and one more on a large floor (`Feeling.LARGE`), against the fixed clock of `actors/buffs/Hunger.java` (`HUNGRY`, `STARVING`). Borrowed: the fixed stock per island stays small and predictable (a lone player can count on one coconut and one cup on a late reef), so the difference between runs comes from what the player does, not from the dice.
- DCSS: food and hunger were taken out of the game (there is no `food.cc` in `crawl-ref/source`; the per-branch Zot clock in `zot.cc` is the pressure against lingering), because managing rotting chunks was chores, not decisions. Why coconuts do not spoil here (D3).
- DST wiki: "Winter" (wild food stops regrowing, so a player lives on what they stored or farm) and "Spoilage" (food goes stale, then spoiled). Borrowed from Winter: a part of the run where the found stock runs short and a crafted, renewable source carries the player who learned it. Rejected from Spoilage: a timer on coconuts (D3).

**D7. A full food share for each extra player (`consumable_per_extra_player` 0.8 → 1.0).** With the reefs thinning from the first one, four careful players at 0.8 lost half their runs to hunger: 5/20 (hunger 10, thirst 4, crab raid 1; at 0.3 a stage, on PR #195 + PR #196 + this change). At 1.0, on the merged code, they win 10/20 at the chosen 0.2 (thirst 8, hunger 1, moray 1) and 8/20 at 0.3 (thirst 10, hunger 2), inside the band, and veteran four win 12/20 and 11/20, under the cap. Tuning-pass-2 set 0.8 against the old ramp, which left four players 7 coconuts of a grove of 5 on the last reef; the new ramp with 0.8 leaves them 3, a little over half a lone player's share a head. The rule becomes the plain one, a full share a head, so a party's late reefs are exactly as lean per head as a lone player's (a fifth of the share each on island 6) and no leaner. Water per head is unchanged (a seep cup and a nailon for each extra player), so the late pressure for a party is thirst, as for one player, and it shows: 8 of the 10 careful four losses are thirst. One player's numbers do not change. Alternative considered: keeping 0.8 with a gentler ramp for parties only (a second rule to learn and test, for the same outcome).

## Result

Measured on PR #195 merged with main 75723ea (los-parajes, la-red-fantasma, los-cuatro), with this change and PR #199's typed cover search for the run bot (the la-medida method; logs in the project files under `la-sequia/`, rows `Z*`). The chosen ramp is 0.2 a stage; 0.3 is the ramp first chosen on the older tree (D1):

| Row | 0.2 a stage (chosen) | 0.3 a stage |
|---|---|---|
| careful solo, knows the still | 28/40 (70%): thirst 6, drowning 3, hunger 2, moray 1 | 28/40, the same twelve seeds lost |
| careful solo, does not (`--water=0`) | 19/40 (47.5%): thirst 17, drowning 3, land crab 1 | 13/40 (32.5%): thirst 25, drowning 1, crab raid 1 |
| veteran solo (`--meta=0`) | 31/40 (77.5%): thirst 6, hunger 2, drowning 1 | 29/40 (72.5%): hunger 5, thirst 4, drowning 1, land crab 1 |
| veteran solo, does not know the still | 26/40 (65%): thirst 13, drowning 1 | 22/40 (55%): thirst 17, land crab 1 |
| novice solo | 0/20: thirst 17, drowning 2, reef shark 1 | 0/20: thirst 18, drowning 2 |
| careful four (1.0 a head) | 10/20 (50%): thirst 8, hunger 1, moray 1 | 8/20 (40%): thirst 10, hunger 2 |
| veteran four (1.0 a head) | 12/20 (60%): hunger 6, devuelto 1, crab raid 1 | 11/20 (55%): hunger 3, thirst 3, crab raid 1, devuelto 1, moray 1 |
| novice four (1.0 a head) | 0/20: thirst 13, drowning 4, hunger 2, other 1 | 0/20: thirst 13, drowning 5, crab raid 1, hunger 1 (on PR #195 + PR #196) |

Against la-medida's targets (careful 35-55% solo and four, veteran at most 65%, novice at most 15%): at 0.2 the careful player who has not learned the new water (47.5%), careful four (50%), veteran four (60%), the veteran who has not learned it (65%) and the novice (0%) are inside; the careful player who makes water is 15 points over the band and the veteran who does 12.5 over the cap, whatever the ramp (see Risks). Against the start (careful 17/20 and veteran 14/20 on main + agua-dulce, before los-parajes): thirst is again what ends the runs of a player who does not make water, and the losses of one who does are varied.

## Risks / Trade-offs

- [The careful player who makes water stays over the band: 70% solo, the veteran 77.5%] → Measured: the stock is not what holds a careful player who makes water any more (0.2, 0.3, 0.4, 0.6 and 0.8 a stage gave the same wins, with the same seeds lost), nor how fast the still works (D4), nor a spoilage timer (D3); the remaining losses are varied (thirst 6, drowning 3, hunger 2, moray 1 of 12). Water is not squeezed further to force the number: it only takes wins from the player who does not make water (0.3: 13/40, every loss but two thirst) and the novice. A careful player who learned the new water winning more than one who did not is the point of making it learnable. Recorded as the next step for the difficulty work, outside water: the threats of the late reefs and crossings, or Experiencia for the veteran.
- [A thin island 3 for players who arrive dry] → island 3 keeps 70% (4 coconuts of 5), the seep and a nailon by the landing; the spoken hint names the still at the first thirst.
- [Bot changes shift every seed] → test_run_bot is re-pinned on the merged main; the other threads measuring on main are told.
