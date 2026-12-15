# Design: ramon-manglar

## Context

`las-nasas` tied Ramón's traps' favour to his island-3 rule on `reef_traps` (`NpcSpawnRuleData.lays`, laid by the `FavourLays` role at the ask). `el-manglar` (#240) made island 3 a fork: the journey's main line keeps the reef, and runs dealt the other way get `mangrove_maze`. `NpcPlacement.rule_for` takes the first ON_GENERATE rule whose range and chains hold, so a second chain-restricted island-3 rule is all the placement needs. The mangrove's own data: its shore is MANGROVE (roots, slow and not ground to stand on), shallows two tiles wide outside it and in the channels, a beach on the lee, and the guaranteed POIs `hamaca_dura`, `cangrejal`, `ostionera` and `palm_grove` (the hammock is HAMMOCK ground, the key's only dry high ground among the roots; `ostionera` anchors on MANGROVE beside SHALLOWS, oysters on the roots at the water line).

## Goals / Non-Goals

**Goals:**
- *Las nasas* and its ride are reachable on every run whose island 3 is the mangrove, with one offline player.
- No code: the rule, its lays and the lines are data.
- The reef run is unchanged: same rule index, same cells, same lines' ids.

**Non-Goals:**
- Reading the island's chain in a condition (`CHAIN_IS` stays uninterpreted).
- New art, items or creatures for the mangrove's traps.

## Decisions

1. **A fourth rule, appended.** `Rule_first_mangrove` comes after the trading, cove and last-island rules, so the indexes other tests and code read (`spawn_rules[0]` the first reef, `[1]` the cove, `[2]` the last island) hold. Alternative: adding `mangrove_maze` to the reef rule's `chain_ids` — rejected because that rule forces `lobster_traps` into the island, a reef POI the mangrove's table does not list, and its traps want the reef's edge.
2. **Beside the hardwood hammock.** `hamaca_dura` is guaranteed on every mangrove and is dry ground, so `NpcPlacement.cell_for` (which refuses MANGROVE ground since el-manglar) stands him right beside it: 1 cell off on twelve sampled seeds, and his four traps fit by the roots within 14 tiles of him on all twelve. It is where anyone camps on the key (it takes the fire, the still and the rain catcher), which suits an old fisherman whose back is gone. Tried first: the oyster roots (`ostionera`, where roots meet shallows): he ended 6 to 48 cells away on the same seeds, because the roots round the oysters are no ground and the nearest dry cell can be across the key. Also measured: the spit's palms (beside it, but its traps fell back off the roots on 3 of 12 seeds), the crab mounds (5 to 23 cells off) and the sunk tour boat (4 to 49).
3. **Traps by the roots, the reef's morays.** A trap row of its own (`Lay_traps_roots`: SHALLOWS beside MANGROVE, 14 tiles, 4 apart, the same group so the same 4 s hold) and the reef rule's moray row reused as is. FavourLays' fallbacks keep four traps down when the roots run short. Juvenile spiny lobsters shelter in mangrove roots and green morays hunt there, so nothing new is drawn.
4. **Neutral lines over a chain condition.** The three lines that said "the reef's edge" now say "in the shallows close by" (es "en el bajo, aquí cerquita"), which reads true on both islands and on the last island, where a party that skipped him on island 3 may hear the ask. A variant per chain would need `CHAIN_IS` in `ConditionCheck`, which would have to find the island through the session tree (the load-cycle trap that HUD and condition scripts already hit); not worth three lines.

### Reference games

- **Shattered Pixel Dungeon**, `Wandmaker.Quest.spawnRoom` and `Wandmaker.Quest.spawnWandmaker` (`actors/mobs/npcs/Wandmaker.java`): the quest-giver is tied to a depth range, not to one room; the quest picks one of three room types and he is placed on a valid cell of it, relaxing the distance after many tries. Borrowed: the favour follows the island number whatever the chain, and the lays relax their rules (side terrain, then spacing) rather than fail.
- **Brogue CE**, machine blueprints (`src/brogue/Architect.c`, `buildAMachine`): a blueprint lists the features it needs and fails over to another spot when they do not fit. Borrowed only as a check: every sampled mangrove must fit his four traps (the tests sample eight seeds), so no fallback to a different island is needed.
- **DCSS**: quest-like NPC encounters are vaults bound to branches and depths (`dat/des/`); nothing new borrowed.
- **Don't Starve Together**, wiki "Hermit Crab": her tasks live on her own island, which every world has. Rejected for us: a run that forks can skip a single island type, which is the bug this change fixes.

## Risks / Trade-offs

- **The hammock is the party's camp spot too.** He takes one free dry cell beside it, never its anchor, so the fire, the still and the catcher still fit there; the tests bound him to 2 cells from it on eight seeds.
- **The reef loses its named edge in three lines.** The reef's other lines (the morays at the traps, the knee-deep water) still place it.
