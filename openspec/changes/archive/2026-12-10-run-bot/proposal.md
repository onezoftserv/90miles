# Proposal: run-bot

## Why

The 2026-12-07 design review set targets for a whole run: 40–60 minutes of game time, a stay over 3 minutes on at least 4 islands, thirst under 40 at some point on at least 3 islands, a competent lone player who wins most runs but not all, four players who are not better off per head than one, and a careless player who dies. Nothing measured a whole run: `island-pressure` measured one island with a scripted bot and `crossing-gameplay` one crossing. `la-travesia` and `island-zones` both list "re-measure with a bot over six islands" as open. The owner asked on 2026-12-08 for the redesign to keep being built without waiting for answers, so the calls below were made by the builder and are listed for review.

## What Changes

**A whole-run bot** (test code only: `game/tests/helpers/run_bot.gd`, `run_bot_table.gd`)
- Plays the real rules headless from the title screen's solo start to the landing or a death, stepping the game's own `advance` functions by hand (0.2 s ashore, 0.1 s at sea), so a 45-minute run takes about 15 s.
- Three policies: `attentive` (drinks at 50, eats at 40, tops up before leaving, mends to 80, hides from the searchlight, answers 85% of the crossing's events), `rusher` (drinks at 30, eats at 20, stocks nothing, never mends, leaves the moment it may) and `idle` (drinks at 15 from what it carries or finds beside it, hides from nothing, launches into the patrol's sight).
- Party sizes 1 and 4. Four are four bodies on the offline host, each with its own agent; the thirstiest is served first and the one knife is handed round.
- A report per run: win or death and its cause, game seconds, and per island the seconds ashore, the lowest thirst, hunger and health, the raft's integrity on arrival and on leaving, mends, builds, raids and captures; what is carried at the landing.
- A manual table (`game/tests/manual/run_bot_table.tscn`) over N seeds, and a GUT test (`game/tests/unit/test_run_bot.gd`, about 40 s) that pins bands.

**One number changed** (data only)
- `party_tuning.tres` `thin_per_stage` 0.1 → 0.2: a lone player's reef grove holds 5, 4, 3 and 2 coconuts on islands 3 to 6 (it was 5, 5, 4, 4) and the seep 2, 2, 1 and 1 cups (2, 2, 2, 1); for four on the last reef, 6 coconuts and 2 cups (10 and 4).

**Measured, not changed**
- The reef's size: a 128×128 grid with 3,000–3,600 land cells gives a collect-everything tour of 71–118 s (median 96, from 90) at 381 ms per island; a longer, more curled spine gives 78–127 s (median 103) at 446 ms. 150 s of walking is not reachable inside the 128×128 parser limit and about 400 ms per island. The bot's stays on a reef are already 280–290 s (median), because a stay is walking plus climbing, mending and waiting for the night.

## Solo

Solo is the first case measured and tested: four of the five GUT cases are exactly 1 player, offline (no hosting, no port, no second peer). The thinning applies to one player as to four. An attentive lone bot wins 75% of 40 seeds on the new number (90% of 20 before).

## Calls for the owner

1. **Thirst under 40 on 3 islands is not met for a lone attentive player** (median 0 islands, lowest thirst of a run 45). A player who drinks at 50 with a drink in hand only goes under 40 when water runs out, and then usually dies of it. It is met by four players (median 3 islands) and by the rusher. Either the target is about a less careful player, or reef water has to be short enough that most lone runs are lost.
2. **Four players run dry on the last reefs** (lowest thirst 0 in most runs) and still win 72%. The one knife is the bottleneck as much as the coconuts. A second knife on the coast cay, or coconuts a rock can open, would ease it; `consumable_per_extra_player` 0.6 → 0.7 is the data-only alternative.
3. **A rusher alone never wins** (0 of 20): leaving the coast cay at once with a raft at 44 loses the raft on the first reef. That is "clearly worse", and may be harsher than wanted.
4. **13 mends in a lone winning run**, 3 on every reef. The wear per arrival (30, then 35 to 50) is what fills a reef stay. Left as it is.
5. **The reef stays 128×96.** The tour is 90 s (median), not 150 s.
