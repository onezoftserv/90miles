# Design: la-medida

## How it was measured

`tests/manual/run_bot_table.tscn`, run seeds 1 to 20, four processes in parallel (`--seeds=5 --from=1,6,11,16`), Linux, Godot 4.7.2, about 30 s of wall time per solo run. Logs are in the project files under `rebalance/` (baseline, explorer, perk and final logs). Wins out of 20; with 20 runs one standard deviation is about 2 wins, so a difference under 4 wins is noise.

Policies: `attentive` is the careful bot (tops up, carries spares, mends to 80, answers 85% of sea events); `novice` reacts only when the HUD shouts, misses 40% at sea and knows only what has been within 11 tiles. `--sight=11` gives the careful bot the novice's knowledge of the island.

## Before (main 9afd38a)

| Who | Carried | Solo | Four |
| --- | --- | --- | --- |
| careful, knows the whole island | nothing | 15 | 12 |
| careful, knows the whole island | top Experiencia and everything | 15 | 12 (5 runs stuck in capture loops) |
| careful explorer (`--sight=11`) | nothing | 9 | 8 |
| careful explorer | top Experiencia and everything | 20 | 16 |
| careful explorer | Experiencia 0, everything else (a veteran) | 14 | 15 |
| novice | nothing | 1 | 1 |
| novice | top Experiencia and everything | 7 | 17 |

What each permanent part gives a careful explorer at Experiencia 0, alone: keepsakes 12 and 7, skill carry 5 and 10, boosts 7 and 13. Each alone is near noise; together they took a veteran from about 40–45% to 70–75%.

## After (this change and el-rastro)

| Who | Carried | Solo | Four |
| --- | --- | --- | --- |
| careful explorer | nothing | 11 | 9 |
| careful explorer | veteran (Experiencia 0, everything else) | 10 | 12 |
| novice | nothing | 1 | 0 |
| novice | top Experiencia and everything | 7 | 9 |

Causes of loss after: careful runs die of thirst on the late reefs (9 of 9 solo losses, 7 of 11 four-player); the novice of thirst and drowning; the novice at top Experiencia mostly drowns (11 of 13 solo losses), so the sea is what it still has to learn.

## Decisions

- **D1. The careful player explores.** The all-knowing attentive bot walks straight to every pick-up it has never seen. A human first sees an island a screen at a time, so `--sight=11` (the novice's) is the honest careful player. It won 9 and 8 where the all-knowing bot won 15 and 12. All targets are read from the explorer.
- **D2. Targets.** With nothing carried, a careful player wins 35–55% (a real challenge, not hopeless); a veteran at Experiencia 0 with everything wins at most 65% (what was earned shows, the game stays hard); a novice with nothing wins at most 15% (a first run is mostly lost, as in Don't Starve Together). Measured after: 55/45, 50/60, 5/0.
- **D3. Experiencia levels are left alone.** A level is +1 per lost run and −2 per landing, so a player's level drifts until the expected change is zero: 1 − 3p = 0, p = 1/3. It is dynamic difficulty that settles everyone near one landing in three, if a level can reach it. The novice at level 8 wins 35% solo and 45% in four: level 8 is enough for the weakest player and nobody stays above where they land one in three. Trimming it would only slow how fast a struggler gets there.
- **D4. Trim the permanent parts, a little each.** Nothing was clearly the culprit alone, so each part gives up some:
  - carried skills stop at level 2 (30 XP), not 3 (60): a veteran still starts every skill at level 2 but the third level is earned in the run;
  - the knot takes 15% off rock and debris damage, not 25%;
  - Pomo de agua, Soga and Cuero curtido have one rank, not two. Every boost at its top rank now costs 15 points against a 12-point bank, so a veteran chooses and gives back to switch (Don't Starve Together's free respec on its skill tree). Aguante keeps its two ranks: it only matters when someone can reach you, or in a solo last stand.
  The veteran went from 14 and 15 to 10 and 12.
- **D5. Capture loops are a bot limit.** With top Experiencia a four-player careful bot sometimes ping-pongs between two islands on captures until the 2-hour deadline (5 of 20 before, 1 of 20 after). The bot hides only by rule, never by breaking sight and slipping away; a person caught that often moves on sooner. Not tuned.
- **D6. Island 6's tour.** The tour is set by the island's pieces and holds, not its size (islas-grandes B5, brazos-lejanos). Spreading the far arms alone reached 213 s: the far 50% of a 128×128 reef holds only so many cells 20–24 tiles apart. So island 6 lays 6 hicaco and 12 dry grass at 80% of the walk out, 12 and 11 tiles apart, and the late reefs' far-arm pieces become a "monte" group with a short hold (1 s hicaco, 1.5 s dry grass), the same kind of hold the uvero thicket's sea grapes already take. Median 225 s on seeds 1–10 (204–236). The extra food and tinder sit on the last reef's far arms, where reaching them costs most of the night.

## Reference games

- **Shattered Pixel Dungeon** `Challenges.java` (`NO_FOOD`, `CHAMPION_ENEMIES`, ...) and `Badges.java`: nothing a run earns makes the next one stronger; badges unlock things to try and challenges make runs harder by choice. Borrowed: the idea that what carries over should widen options more than raise power, which is why the boosts now ask the player to choose. Rejected: no carry-over at all; the owner wants Experiencia.
- **DCSS** `crawl-ref/source/newgame.cc`: every game starts from the species and background alone; no meta progression. Rejected for the same reason; it confirms the base game (nothing carried) is what must be a real challenge, which is how D2 is set.
- **Brogue CE** (`src/brogue/RogueMain.c`, `initializeRogue`): seeds and no meta; a seeded run is the same for everyone. Borrowed: measuring over fixed seeds 1–20 so a change is compared run for run.
- **Don't Starve Together** (wiki pages "Skill Tree", "World Settings"): skill points are few, earned slowly and refundable, so a veteran picks a direction rather than getting everything; world settings tune difficulty openly. Borrowed: the refundable choice (D4) and stating the target band openly in data and tests. Rejected: difficulty presets, for now.

## What is left

- A played run by the owner, and host and client by hand.
- The novice at top Experiencia drowns: crossing advice or a softer first swim is a later change, if playtests agree.
