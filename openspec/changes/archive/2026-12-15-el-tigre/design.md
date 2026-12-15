# Design: el-tigre

## Shape

- `TigerHunt extends PatrolCircleStrike` (`scripts/ai/tiger_hunt.gd`), behavior `TIGER_HUNT` (appended, 18). It adds state 7, DRIVEN_OFF. Its `on_struck` reads `creature.windup > 0` as "the opening". `hunting()`, `enraged()`, `drive_off()`, and the static `ram_for(session)`.
- `IslandRoutes.start_for`: after the launch is accepted, a raft route subtracts `TigerHunt.ram_for` from `departure_integrity` (which `GameShell` hands the crossing) and emits `launch_rammed`.
- `CreatureSpawnRuleData.island_indices` and one line in `CreatureSpawner._matches`.
- `BossBar` (`scenes/ui/boss_bar.gd`): a CanvasLayer that a creature with `boss_kind == CREATURE` adds as its child on every peer. It draws from the synced `health_left` (added to the synchronizer for bosses only) and the synced state.
- `reef_traps.tres`: `boss_id = el_tigre`, `boss_stage = ISLAND`. `creature_art.tres`: the shark's entry.

## Reference games

`reference/` cloned. Ideas only.

- **Don't Starve Together** (script mirror; wiki pages *Malbatross*, *Boss*, *Epic Health Bar* via the in-game widget): the Malbatross hunts boats at sea and the Crab King guards its island (`prefabs/crabking.lua`). Bosses telegraph and have openings, and a bar names them. Borrowed: a sea boss that threatens the boat, a named bar near it, and an opening that a hit punishes. Rejected: summoned minions and multi-phase arenas, too big for one island.
- **Shattered Pixel Dungeon** (`actors/mobs/Goo.java`, the "pumps itself up" telegraph before its big hit; boss floors are set pieces): borrowed: a long, readable windup before the hard hit, with a clear thing to do in it (for Goo, step away; for the tiger, hit it).
- **Brogue CE** (`src/brogue/Monsters.c`, `MA_AVOID_CORRIDORS` and the flee-at-low-health flags, `DF_` boss machines in `Architect.c`): borrowed: a boss that changes behaviour as it is hurt (ours is enraged under half). Rejected: fleeing to heal.
- **DCSS** (uniques per branch, `crawl-ref/source/dat/mons/*.yaml`): one named unique per area. Agrees with one boss per chain.

## Risks

- Island 5's launch now costs 25 integrity unless the party deals with the tiger. The run bot never fights it, so its four-player and solo win rates may drop. That is intended against "too easy", and the next run-bot measure will show by how much.
- Driving it off needs you in its reach while it circles you in the deep. From the raft or the shore margin it never circles you, so a pure land player can only wait or pay the ram.
