# Design: los-cuatro

## How it was measured

`tests/manual/run_bot_table.tscn`, seeds 1 to 20, four processes in parallel (`--seeds=5 --from=1,6,11,16`), Linux, Godot 4.7.2. "Careful" is `attentive --sight=11` (la-medida D1). Wins out of 20; one standard deviation is about 2 wins, so a difference under 4 wins is noise. `--trace` now prints the patrol's story (alerts, squads landing and leaving, soldiers' spots, captures with what the player was doing); counting those lines over the 20 runs gave the tables here.

## What the trace showed (main fc5a384, careful, nothing carried)

| | Solo | Four |
| --- | --- | --- |
| wins | 16 | 7 |
| captures (all runs; most in one run) | 7; 1 | 187; 26 |
| squads that landed (sweeps) | 27 sweeps | 106 (78 sweeps, 27 by sight, 1 by water, none by smoke) |
| visits to island 1 (20 are the starts) | 23 | 67 |

- **Sweeps.** Patrol count adds one boat per 2 players: three on the sandbar for four players, three or four on the coast cay. la-vigilancia's sweep is once per boat and lands only while no squad is ashore, so the boats swept one after another: on a four-player coast cay a squad was ashore almost without a break from the sweep level (300–420 s) to the end of the stay (468–868 s on island 2), where one player meets one or two sweeps and then a free island. 75 of the 78 sweeps came on islands 1 and 2.
- **Not the capture grace.** A squad stays 60 s after its latest capture; that held a squad past its search time once in 100 departures.
- **Not fires.** No squad came for smoke; the bot's fires are lit only to cook.
- **The bot froze on a split party.** When the squad had taken some players and the rest launched, the bot waited for everyone to have left before steering the crossing. Nobody steered, and on the coast exit the cutter rammed the raft and sent the whole party back.
- **The bot did not hide from a squad.** It hid from boats by rule and slipped away once chased (el-salvavidas's la-huida), but went on gathering, waiting at the raft or climbing palms in the open while soldiers walked the island: of 226 spots, 46 came while launching the raft, 41 on the way to cover, 36 while waiting, 15 up a palm.

## The rule (D1)

**Only the island's own boats sweep.** `CreatureSpawner` rolls a rule's count as before and now keeps the rolled part apart from the party's extra boats (`_rolled_count`, then `_count` adds the party scaling and the fire-shy halving). Members `0 .. rolled-1` get `PatrolRoute.sweeps = true`; the extra boats get `false`. `PatrolRoute._watch_vigilance` arms the sweep only on a boat that `sweeps`. Everything else an extra boat does is unchanged: its lap, its cones and searchlight, its horizon warning, its alerts and the squads they land, its vigilance level, the shortened loop and longer reach.

So the stay-too-long clock (la-vigilancia) belongs to the island, and the party's size shows as more eyes on the water, which is what Patrol count was written for. One player has no extra boats and plays exactly as before.

## Decisions

- **D2. Not one sweep per island.** That would also take the second sweep from a lone player on a two-boat coast cay, and solo's numbers are the ones the la-medida targets were set on. The rule touches only what a bigger party adds.
- **D3. Not fewer extra boats.** One boat per 3 players would also thin the detection a bigger party is meant to face (more bodies to hide, more raft to launch unseen). The eyes are fair; the repeated sweeps were the accident.
- **D4. Capture grace and fires stay as they are.** Measured above: neither caused the loop.
- **D5. The bot is a test tool, so its fixes are where a careful human plays differently**, not a softer game:
  - It rides the crossing when part of the party sits captured or taken and the rest have launched (`_split_at_sea`).
  - It lies low (`_lie_low`) when a squad is out and a soldier, or while they row in their landing, is within the soldiers' day sight plus 4 tiles (twice that margin once hiding): it walks to cover the squad will not search soon and crouches until they leave. "Soon" is read from what a player sees: the landing, where they were last seen (with the soldiers' 10-tile track reach), lit fires, and the hiding places nearest the landing that the squad walks to. The bot reads those from the squad's plan; a human reads them from where the boat put in, which overstates a human a little, in the same direction as la-medida's all-knowing bot.
  - Already in cover that is about to be searched, an attentive bot sneaks (crouched) through cover to a clear bush (`_nearest_through_cover`); a novice stays where it is. In the open it picks the nearest clear cover unless plain cover is 6 or more steps nearer (`_cover_ahead`).
  - It does not stand up to eat or drink while hidden, does not cut la-huida's own hide short, and stops hiding when thirst falls under 20 or hunger under 15.
  - A final crossing caught reads `devuelto` in the summary line (it was an empty cause).

## Measured

Careful, nothing carried, main fc5a384:

| | Solo | Four | Captures in four (all runs; most in one) | Squads in four (sweeps) | Island 1 visits in four |
| --- | --- | --- | --- | --- | --- |
| main | 16 | 7 | 187; 26 | 106 (78) | 67 |
| new bot, old rule (A/B) | – | 10 | 59; 9 | 62 (57) | 25 |
| **this change** | **17** | **13** | **55; 8** | **49 (37)** | **25** |

- The bot's raid play took most of the captures away (187 to 59); the rule then took a third of the four-player sweeps away (57 to 37), and the wins moved 10 to 13 (noise-sized on its own).
- Four-player losses now carry 1 to 8 captures (main: 4 to 26) and die of hunger (4) and thirst (3) on the late reefs, like solo's. A lone player is captured 5 times in 20 runs (main 7).
- Island 2 is still where four players are caught (39 of 55 captures): four bodies are found in a sweep's point searches more often than one, and a found player is usually caught in the chase (la-huida). That is the stealth game working, not a loop: trips back to island 1 (visits past the 20 starts) fell from 47 to 5.

On main + agua-dulce (PR 195 at 86284ad) with this change, careful: solo 15, four 6. Islands 1 and 2 play out as on main with this change, run for run (the same stays); the four-player losses come later, on the reefs, where the water bot's stays grow (seed 3: 3,141 s on island 5 against 171 s without agua-dulce; seed 4: 1,326 s on island 3 against 63 s) and its still bookkeeping raises errors (`RunBot._own_still` reading a freed still, which held the launch), both reported to the water thread and fixed on its branch at 70604fa. That thread re-measures four-player play and sets the per-player share on top of this change.

On main e53b3f3 (after los-parajes dressed islands 1 and 2 from the run seed), careful: four 8/20 without this change (152 captures, up to 25 in one run, 4 runs stalled at the 2 h deadline, 39 trips back to island 1) and 9/20 with it (71 captures, at most 9, no stall, 8 trips back); solo with it 13/20. The dressed islands made solo and four both about four wins harder; the loop is gone either way.

The other players with this change on main (wins/20, solo and four): a novice with nothing 1 and 2 (la-medida's target, at most 15%: inside); a veteran (Experiencia 0, everything else) 17 and 14 (target at most 65%: above, as careful solo already was on main since #185 took El Tigre's hidden launch ram away; after la-medida they were 10 and 12). Bringing careful and veteran play back into their bands is the late game's job (agua-dulce's late thinning and per-player share), measured on top of this change.

## Reference games

- **Brogue CE** `src/brogue/Time.c` (the `monsterSpawnFuse` block at the end of `playerTurnEnded`) and `src/brogue/Monsters.c` `spawnPeriodicHorde`: the longer you stay on a level, the more wandering hordes arrive, one fuse for the level, each horde one event. Borrowed: the stay-too-long pressure is one clock for the place, and each tick of it is one arrival.
- **DCSS** `crawl-ref/source/zot.cc` `_zot_clock_for` and `incr_zot_clock`: one Zot clock per branch, kept in `you.props["ZOT_AUTS"]` by branch name; lingering fills it, nothing else multiplies it. Borrowed the same way: the island owns the clock. (DCSS's alarm trap, `traps.cc` case `DNGN_TRAP_ALARM`, makes one noise and is spent, the shape of "once" a sweep keeps.)
- **Shattered Pixel Dungeon** `levels/traps/AlarmTrap.java` `activate`: an alarm beckons every mob on the level once; it does not repeat per mob. Borrowed as a check on our once-per-boat rule: the repeat should not grow with the number of watchers.
- **Don't Starve Together** ([Hound/DST](https://dontstarve.wiki.gg/wiki/Hound/DST), [Guides/Hound Wave Survival Guide](https://dontstarve.wiki.gg/wiki/Guides/Hound_Wave_Survival_Guide); our notes in `docs/REFERENCE_DST.md` "Hound waves"): in multiplayer a wave's timing follows one server clock while each player draws their own share of hounds, with a smaller total for a tight group. Borrowed: when the pressure comes is the island's (the sweep), how much watches you scales with the party (the extra boats). Rejected: a per-player sweep, which is what the old rule amounted to.
- The three roguelikes are single-player, so none of them scales a threat by party size; the borrowing is only about keeping a place's time pressure single.

## Fairness

- A lone player meets exactly the patrol they met before; the four-player game keeps its extra boats, so launching unseen and getting off the coast cay is still harder with more rafters, and a sweep still has four bodies to find.
- If four-player play turns too easy on the coast cay, the lever is data that already exists: `party_extra_count_every_n_players` (more eyes), or `vigil_after_s` (an earlier sweep), not more sweeps.
- The four-player difficulty against la-medida's targets is set where the late game is set: agua-dulce's per-player share and late thinning, re-measured on top of this change.
