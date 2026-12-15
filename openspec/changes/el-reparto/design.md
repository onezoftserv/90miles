# Design: el-reparto

## Context

The proposal quotes the two follow-ups in `TASKS.md`: "a mangrove on island 4 once a pool can skip a visited chain" (`el-manglar`) and "a rocky key on island 3 once a pool can skip a visited chain" (`la-piedra`). Both wait on one rule. If two stops could hold the same chain with no rule, a run could meet it twice in a row.

What exists:
- **The deal** (`los-rumbos` D1): `Journey.offers(index, run_seed)` draws a stop's `offered` options by weight, in thousandths, without replacement. It draws from a dice stream of the stop's own (`IslandSeeds.rng_for(seed, index, &"journey", 0, &"rumbos")`). It reads nothing but the seed and the index. Run seed 0 deals the main line first, then the pool in order.
- **The deal's readers**, all asking `Journey.offers` with nothing sent:
  - `IslandTravel`: `next_offers`, `heading_for`, `offers_ahead`.
  - The arrow post (`RumboPost`).
  - The libreta's route (`la-ruta-marcada`: the known forks, and what a lookout showed).
  - The lighthouse's view ahead (`el-faro`).
  - The run bot's headings.
  - A joiner's headings (`_follow_headings` keeps an id when its stop's pool holds it).
- **Pool membership** (`Journey.pool`, `Journey.holds`):
  - `IslandTravel.on_journey` reads it, so a chain its stop's pool holds is on the journey.
  - `IslandShapes.row` reads it too, but only `reef_traps` has shape cards, so the guests take none.
- **The shipped forks**:
  - Island 3: the reef or the mangrove, both offered.
  - Island 4: two of the reef, the lighthouse and the rocky key.
  - Island 5: the reef or the storm key, both offered.
  - Islands 1, 2 and 6 hold their main line alone.
- **Who stands where by index**:
  - Ramón stands on island 3 when it is the reef (beside the lobster traps) or the mangrove (beside the hardwood hammock). His *Las nasas* favour is laid round him (`FavourLays`).
  - On any other island 3 nobody of his stands, and his last-island rule is for the last island only.
  - El Loco stands wherever the rocky key's radio cave is, at any index.
  - Garrido, Mirta and the reef's other people have reef-only rules, and runs that take the mangrove at island 3 already go without them.
- **The generators** take the index as a ramp stage (island 3 is stage 1, island 4 stage 2). Every chain is generated from the run seed and its index, at any index (`IslandSource.reef_island`).

## Goals / Non-Goals

**Goals:**
- The mangrove may come at island 4 and the rocky key at island 3, and no run meets either twice.
- Most runs still meet the mangrove at island 3 and the rocky key at island 4.
- The lighthouse (Caridad and her quests) is offered no less often than before.
- The deal keeps every reader as it is: the seed and the index alone, nothing sent, seed 0 as drawn.
- Ramón stays on island 3, whichever island 3 is.
- Solo works unchanged: the lone player turns the post.

**Non-Goals:**
- A pool that remembers what the party took. D1 says why.
- New chains in the pools, or the storm key or the shipwreck elsewhere than island 5.
- The reef's people (Garrido, Mirta, the rescued) on the guest islands.
- Ramón on island 4. He is island 3's, and his other favours (the cove at island 2, the last island) are unchanged.
- Re-tuning the guests for a later stage. The ramp already reads the index.

## Reference games

- **Dungeon Crawl (DCSS)**, `ng-init-branches.cc` `create_brentry()` and `branch.cc` `random_choose_disabled_branches()`.
  - At a game's start, each branch's entry depth is dealt once, from its range `mindepth` to `maxdepth`. One branch of each swap pair (Shoals or Swamp, Spider or Snake) is disabled for the game.
  - **Borrowed:** a chain two stops hold is dealt to one of them at most per run, by the seed and before anyone chooses.
  - **Changed:** DCSS puts the entry on a level for the player to find. Ours is an offer at a fork. A chain the party passes is gone for the run, as the disabled branch of a pair is.
- **Shattered Pixel Dungeon**, `actors/mobs/npcs/Ghost.java` `Ghost.Quest.spawn()`.
  - The sad ghost's quest is placed once, on one sewer depth (from depth 2, by depth 4 at the latest), whatever that level's rooms are.
  - **Borrowed:** Ramón's favour belongs to island 3 whatever island 3 is, laid round him there.
  - **Changed:** his island is fixed, not rolled. He is the first-voices design's "Ramón on the first reef", and the cove and the last island are his other places.
- **Brogue CE**, `RogueMain.c` `startLevel()`: one level per depth, a straight line, no pools. **Rejected**, as in `los-rumbos`.
- **Don't Starve Together**, wiki "World Generation".
  - A world takes every mandatory task and a few random optional ones, and each task is laid once.
  - **Borrowed:** an optional chain comes once a run at most.
  - **Rejected:** DST lays every task on one map. Our run is a path through six stops, and the order of the stops is the difficulty ramp.

## Decisions

**D1. A shared chain is offered at one stop a run, not "skip a visited chain".** The follow-ups' wording asked for a pool that skips a visited chain. Read literally, that is a deal that reads the party's history, and it breaks what every reader relies on.
- **The deal would depend on the history.** The libreta's route, the lighthouse's view ahead, a joiner's headings, the run bot and the post all deal with nothing sent (`los-rumbos` D1). A history-read deal would have to send the history, or each reader would have to rebuild it the same way.
- **Restarts would move it.** A capture sends the party back and replays islands (`devuelto`, a restart replays the previous island). History-read offers would change between the first pass and the replay.
- **The rule keeps both.** The stops are dealt in order from the first. A stop's deal leaves out every chain an earlier stop's deal offered, unless that chain is the stop's own main line. `Journey.offers(index, seed)` deals stops 1 to `index` in turn, from each stop's own dice stream as before, and returns the last deal. That is at most six small deals.
- **What it costs:** a chain offered at island 3 and passed is not offered at island 4. That is DCSS's swap pair: a game gets one of the two.
- **What it buys:** nothing new is sent, nothing moves on a restart or a replay, and every stop's offers can be shown ahead (the libreta's route, a lookout's view) without waiting for the party's choice.

**D2. The main line is never left out.** `reef_traps` is the main line of islands 3, 4 and 5, and every reader's fallback. It must stay offerable at every stop, so a reef taken at island 3 does not take the reef from island 4.
- A stop left with fewer options than it offers offers what it has, at least its main line. With the shipped pools island 4 always has two options left, and in the worst case it offers the reef and the lighthouse.

**D3. The weights.** Measured on the change's tree over run seeds 1 to 2,000 (`test_el_reparto.gd` prints them):

| Stop | Pool and weights | Offered on |
|---|---|---|
| Island 3 | reef 1, mangrove 1, rocky key 0.25 | reef 1,715, mangrove 1,710, rocky key 575 |
| Island 4 | reef 1, lighthouse 1, rocky key 1, mangrove 1 | reef 1,417, lighthouse 1,420, rocky key 958, mangrove 205 |

- The rocky key is a guest at island 3 at a quarter weight, because island 3 is dealt first. At full weight it would come at island 3 on two runs in three and leave island 4 to the mangrove and the lighthouse.
- The mangrove can only be offered at island 4 when island 3 did not offer it, about one run in seven, so it carries full weight there. It comes on about one run in ten.
- Before this change the lighthouse was offered on two runs in three (1,333 of 2,000). Now it is 71%, because island 3's guests leave island 4's pool smaller.
- A run meets the rocky key's offer somewhere on 77% of seeds (it was 67%) and the mangrove's on 96% (it was every run).

**D4. Seed 0 deals as before.** The guests go last in each pool. Seed 0 then deals the reef and the mangrove at island 3, which leaves the mangrove out at island 4, and the reef and the lighthouse at island 4. Every test and dev scene on seed 0 keeps its islands.

**D5. Ramón on the rocky key at island 3.** He is "Ramón on the first reef" (first-voices), and the mangrove change gave him a rule there too (`ramon-manglar`). Without a third rule, a run whose island 3 is the rocky key never meets him there, and his *Las nasas* favour and La Esperanza II's ride are lost.
- **Where he stands.** The new rule, `Rule_first_rock`, stands him beside the flotsam line, the stony beach's drift line, which every rocky key has (`guaranteed_poi_ids`). The cave is El Loco's.
- **His traps.** They are laid by the reef rule's own rows: shallows beside deep water, the reef flat or coral, within 14 tiles, 4 apart, and two morays two tiles from two traps. The rocky key's lee beach shelves into shallows and its sea is deep, so the reef's rows fit. Eight sampled seeds fit all four traps (`test_ramon_piedra.gd`).
- **His lines** name no reef (`ramon-manglar` made them so).
- **Its place in the list.** The rule goes last in his list, so his other rules keep their places.
- **Island 4.** Neither guest at island 4 gets him. His mangrove rule says island 3 only, and the new rule says the same.

**D6. Everyone else stays as they are.**
- The reef-only people do not stand on a guest island, as on a mangrove island 3 today.
- The companions' lot keeps its rule: the one that came nearest stands anyway.
- El Loco and the radio contest (`el-concurso`) come wherever the rocky key does.
- The mangrove's river mouth, crocodiles and skiff, and the rocky key's quarry, iguanas and pools, are all chain content and come at either index.

**D7. Generation at the guest index.** Both guests generate from the run seed and their guest index like any chain. They are bigger and harder by the ramp's stage: the mangrove at stage 2, the rocky key at stage 1. A unit test generates each at its guest index on twelve seeds and checks it is never the fallback island and keeps its places.

**D8. Tests that read the shipped deal.** Seven older tests read the shipped forks or Ramón's rules. Each is updated with a dated comment: the pools and what each island holds (`test_los_rumbos`, `test_el_manglar`, `test_la_piedra`, whose island-4 shares now also count the rocky key at island 3), Ramón's rule count (`test_first_voices`, `test_trade`; the full suite found the second) and which of his rules lay the traps (`test_las_nasas`). The two-player journey (`test_la_travesia_net`) keeps run seed 20, because its island-3 reef draws the cave and the seep's cups. Seed 20 now deals the mangrove first there, so the host turns the post to the reef, as a party would. A re-pinned seed would have to draw the cave too, and of the reef-first seeds tried (9, 12, 18, 22, 23, 24, 28) none gives the two cups. The run bot's seed 21 still meets every band of its file: its island 4 is now the reef instead of the lighthouse (6 islands in 3,011 game s, 5 long stays of 250 s or more, 9 mends, lowest thirst 44). Fixture journeys (most fork tests) and seed 0 do not move.

**D9. The run bot.** No new rule. `--heading=<chain>` already takes a chain wherever it is offered, so the guests are measured as they come. `--heading=first` takes each stop's first offer.

**D10. Bands.** The shipped journey before (main with the radio contest, 545d6bdb) and after this change, the same seeds on both. Paths move, so runs are compared by win rate; a seed whose path stays the same is compared as a pair.

| Lane | Seeds | Before | After |
| --- | --- | --- | --- |
| Careful, first offer | 1-20 | 11/20 | 12/20 |
| Careful, random heading | 1-20 | 10/20 | 12/20 |
| Careful, heading the rocky key (the seeds that deal it at island 3) | 20 | 14/20 | 12/20 |
| Careful, heading the mangrove (the seeds that deal it at island 4) | 20 | 9/20 | 8/20 |
| Veteran, first offer | 1-10 | 6/10 | 7/10 |
| Four players, first offer | 1-10 | 4/10 | 6/10 |
| Four players, random heading | 1-10 | 4/10 | 4/10 |
| Novice, first offer | 1-10 | 0/10 | 0/10 |

Careful in all: 44/80 before and 44/80 after (55%). Each lane moved by one or two wins at most, inside the noise of twenty runs, and the rocky key at island 3 and the mangrove at island 4 lose as often as they did at their old stops. All 36 seeds whose path did not change played the same run on both sides. Losses are still mostly thirst (39 before, 37 after) and drowning (14, 17). The veteran lane (7/10) and the four-player first-offer lane (6/10) end one run above their targets (65%, 55%). With ten runs a lane one run is ten points, and these lanes ran above their targets before this change on other measures (`el-concurso`: the veteran 8/10 on both sides; `el-faro`: the veteran four-player lane on the reef path). Nothing was tuned; the next rebalance should measure those two lanes on more seeds.

**D11. Solo.** Nothing needs a teammate. The lone player turns the post as before. `test_el_reparto_solo.gd` sails the lone player to the rocky key as island 3, where Ramón and El Loco stand and island 4 no longer offers the rocky key. It also sails them to the mangrove as island 4, at mile 35 and stage 2, where Ramón does not stand.
