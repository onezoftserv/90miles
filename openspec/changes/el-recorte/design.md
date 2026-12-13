# Design: el-recorte

## Context

See proposal.md for why. This change starts from main ed24a13 (the harsh review's last fixes, #209, with #206 and #207) plus `el-norte` (PR #210: on the reefs a stay clock with levels at 120, 240 and 360 s, four players' at 300, 600 and 900 s; from level 2 the grey sky stops the still and the drying rack; the crossing out is rolled 2, 4 or 6 stages rougher).

- Ramp (`DifficultyScaling.thin`, `party_tuning.tres`, `la-sequia`): consumables and water thin 20% a stage from stage 1 (island 3), never under a fifth of the party's share; per head, consumables are laid ×(1 + 1.0 per extra player) and the seep gives one more cup per extra player. A lone player's grove of 5 holds 4, 3, 2 and 1 coconuts on islands 3 to 6, and the seep 2, 1, 1 and 1 cups. The raft's materials never thin.
- `la-sequia` found that the stock decides the runs of a player who does not make water and hardly touches one who does. It measured 0.3 a stage and kept 0.2 because 0.3 put the first player under the band (13/40) while the second won 28/40.
- `el-norte` measured the rows it does not reach on the merged code and found both over the band, whether the norte is on or off: careful without the still 25/40 and careful four 16/20 (13/20 with the norte off). Its Result named the reefs' stock as their lever.

The la-medida method throughout: careful = `--policies=attentive --sight=11`, veteran = careful + `--meta=0`, novice = `--policies=novice`, seeds 1-40 solo and 1-20 for four players and the novice, the bot waiting for its still's cup until the grey sky (`el-norte` D6). Targets (`endings-progression`): careful 35-55% solo and four, veteran at most 65%, novice at most 15%. One standard deviation is about 3 wins in 40 and 2 in 20. Logs are in the project files under `el-norte/combined/` (rows `K1_*` at 0.2, `T3_*` at 0.3, both on the shipped norte clock).

## Goals / Non-Goals

**Goals:**

- Every row of la-medida's table inside its target on main with #209 and the norte, with one number changed.
- The player who has not learned the new water back where `la-sequia` left them (19/40), with the careful player who makes water and the veteran kept inside their targets.

**Non-Goals:**

- No change to the norte (its clock and party stretch are `el-norte`'s), the still, the per-head shares, thirst rates, islands 1 and 2, creatures or the between-runs layer.
- No change to the run bot: the stock is data, and the bot reads what lies on the island.

## Decisions

**D1. 0.3 a stage from stage 1, down to a fifth.** `thin_per_stage` 0.2 → 0.3; `thin_after_stage` stays 0 and `thin_floor_share` 0.2. The share an island keeps is ×1 on islands 1 and 2, then ×0.7, ×0.4, ×0.2 and ×0.2 on islands 3 to 6. Measured on the same tree and seeds:

| Row | 0.2 a stage (`K1_*`) | 0.3 a stage (`T3_*`) | Seeds that changed |
|---|---|---|---|
| careful solo, knows the still | 20/40 (50%); thirst 15, crab raid 2, drowning 2, El Tigre 1 | 17/40 (42.5%); thirst 17, drowning 4, crab raid 1, El Tigre 1 | 5 to a loss, 2 to a win |
| careful solo, does not (`--water=0`) | 25/40 (62.5%); thirst 14, drowning 1 | 18/40 (45%); thirst 20, drowning 1, reef shark 1 | 7 to a loss (6 of them thirst) |
| veteran solo (`--meta=0`) | 24/40 (60%); thirst 16 | 20/40 (50%); thirst 20 | 7 to a loss (all thirst), 3 to a win |
| careful four | 16/20 (80%); thirst 3, hunger 1 | 10/20 (50%); thirst 7, hunger 2, moray 1 | 6 to a loss (all thirst) |
| veteran four | 13/20 (65%); thirst 3, crab raid 2, hunger 2 | 13/20 (65%); thirst 4, hunger 2, reef shark 1 | 3 to a loss, 3 to a win |
| novice solo | 0/20; thirst 18, drowning 2 | 0/20; thirst 19, drowning 1 | none |

Every row is inside its target at 0.3, and the two rows that were over come down by more than two standard deviations, every seed they lost to thirst or the sea and none of them won back. Why `la-sequia`'s reason to reject 0.3 no longer holds: it rejected the step because the player who does not make water fell under the band. #209 lifted that player by 6 wins (19 to 25 of 40 at 0.2), and the same step now brings them to 18/40, one win from where `la-sequia` left them; the careful player who makes water no longer wins every long stay either, because the norte takes the still's sun from a party that lingers (`el-norte` D3).

Alternatives considered:

- 0.25 a stage. For a lone player it differs from 0.2 by one coconut, on island 5 (4, 3, 1 and 1; the seep stays 2, 1, 1 and 1), so it was not expected to move a row that sat three wins over the band, and it was not measured. 0.3 takes a coconut on islands 4 and 5 and the seep's second cup on island 3: the step `la-sequia` had already measured.
- Thinning only the last reefs harder. Rejected as `la-sequia` rejected it: the first reefs are where the habit of making water is learned.
- Fewer consumables per extra player for four players. `la-sequia` found four careful players at 0.8 a head dying of hunger in half their runs, and it would leave the solo row over the band.
- A shorter norte for four players. `el-norte` D2b measured the stretch: 15/20 at 0.25 and 9 of 15 runs with no stretch, never inside the band. The stretch is not the four-player lever. The stock is: 16 to 10 of 20.

**D2. The fifth now binds from island 5.** At 0.3 the ramp passes a fifth at stage 3 (1 − 0.9 is a tenth), so `la-sequia`'s floor share, which until now only said what the ramp already gave on island 6, holds islands 5 and 6 at a fifth. Four players keep 4 coconuts of a grove of 5 and 1 seep cup on both. Without the floor they would keep 2 coconuts on island 5 and the unit floor's 1 on island 6. A lone player keeps 1 coconut and 1 cup on both, which the unit floor already gave. This is the case `la-sequia` D2 built the floor for, so nothing in code changes.

**D3. The bot's pinned seed is checked, not re-picked.** `test_run_bot.gd` plays seed 14 on the new stock. The attentive player still wins, in 3,160 game s (3,433 at 0.2), with 6 long stays of 281 s or more, 10 mends and lowest thirst 43 (49 at 0.2), inside every band. The rusher, idle, four-player and novice cases keep their outcomes. The seed stays, and its comment records the check.

## Reference games

Ideas only, nothing copied:

- **Brogue CE** `src/brogue/Items.c` `populateItems`: food is metered against a curve by depth (`rogue.foodSpawned` against `POW_FOOD[rogue.depthLevel-1]`), with more food on deeper levels "since they generally take more turns". Kept, as in `la-sequia`: a supply measured against the time a stop takes. Rejected again: the curve rising with depth. Our late reefs give less while they take longer, and this change widens that gap on islands 3 to 5, because the gap is what the still, the pot and the catcher are for.
- **Shattered Pixel Dungeon** `levels/Level.java` `create()`: every regular floor adds one food item to its spawn list, and a floor with the LARGE feeling adds a second, against the steady drain of `actors/buffs/Hunger.java`. Rejected: a flat ration per stop would leave the late reefs as well stocked as the first ones, and a player would never need to learn the water.
- **DCSS** has no food (`crawl-ref/source` has no `food.cc`), and the per-level Zot clock (`zot.cc`) is its pressure against lingering. `el-norte` borrowed that clock for the reefs. This change is the other half: the stock decides the players the clock does not reach, those who never linger.
- **Don't Starve Together** wiki, "Winter": wild food stops regrowing, so a player lives on what they stored or on a renewable source they built. Borrowed, as in `la-sequia`: the late part of the run is where the found stock runs short. This change makes it shorter for a player who has not built anything.

## Risks / Trade-offs

- [Knowing the still is worth no wins in the bot's measure] → With the norte on, the careful player who makes water wins 17/40 and the one who does not 18/40 (20 and 25 at 0.2; with the norte off at 0.2 the still was worth 9 wins). The bot waits for its still's cup until the grey sky (`el-norte` D6), so a still set late on a visit buys a wait and no cup. Thinner reefs make the cup worth more: the gap closed from five wins against the still to one. A person who reads the norte's first line would not wait for a cup due after the sky closes. A bot that waits only for a cup due before level 2 is a measured follow-up (TASKS), not this change: it would raise the row that makes water, which sits 5 wins under the top of its band.
- [Almost every loss of a player who does not make water is thirst] → 20 of their 22 losses. At 0.2 it was already 14 of 15, so the step does not change what kills them, only how often. Thirst is meant to end most runs of a player who ignores the water.
- [Four veterans sit at their cap (13/20)] → The stock did not move them (3 seeds each way). They were at the cap before this change (`el-norte` Result). Their edge is the between-runs layer, which `el-norte` names as the next lever.
- [A player who learns the reefs from a run before this change finds them thinner] → Islands 3 and 4 lose a coconut or a cup for one player. The norte's lines and the water tools are how the late reefs are meant to be crossed.
