# Proposal: los-cuatro

## Why

The water thread's run-bot measurements (main plus agua-dulce) had careful four-player runs winning 6 in 20, with 6 to 26 captures in every loss, while lone careful players were caught 0 to 2 times a run. Seed 12 in four showed a loop: island 1, the coast cay, a squad about 150 s after landing, all four captured one by one, back to island 1, four times over, until thirst. Four players should not face a different game from one player at the same table.

Reading the patrol trace over 20 seeds on main (`run_bot --trace`, careful = attentive `--sight=11`) found two causes, one in the rules and one in the bot:

- **The sweep scaled with the party.** Patrol count gives a bigger party one more boat per 2 players, so four players have 3 boats on the sandbar and 3 or 4 on the coast cay. la-vigilancia's sweep is once *per boat*, and a sweep lands only when no squad is ashore, so those boats swept one after the other: four 300 s sweeps back to back from 300 s on the coast cay, where one player meets one or two. 78 of the 106 squads that landed on four-player runs were sweeps (lone players: 27 in 20 runs). The 60 s capture grace held a squad on the island only once in 100 departures and no squad came for smoke, so neither is a cause.
- **The bot froze when part of the party was taken.** When the squad took some players and the rest launched, the bot never steered the crossing (it waited for everyone to have left), so the cutter rammed the raft and sent the whole party back: 11 of the coast-cay send-backs. And the bot went on gathering in the open while a squad combed the island; a careful player lies low.

## What Changes

- **Only the island's own boats sweep.** The boats an island's roll gives (sandbar 1, coast cay 1 or 2) sweep once each at the vigilance's sweep level, as before. The extra boats a bigger party brings patrol, watch and alert like any other but never sweep. A party of four now meets the sweeps one player meets on the same island. `PatrolRoute.sweeps`, set by `CreatureSpawner` from the island's own roll. No new data field, node, signal or autoload; nothing changes for one player.
- **The run bot plays a raid like a careful player** (test tool, no game change): it rides a crossing when part of the party sits captured or taken; it lies low in cover when soldiers come within sight of it, choosing cover out of reach of the points the squad will still search (their landing while they row in, where it was last seen with the soldiers' track reach, lit fires), sneaking from bush to bush when its own is about to be searched and staying put when nothing better is near; it does not stand up to eat while hidden, and gives up hiding when thirst or hunger turns red. `--trace` now prints the patrol's alerts, squads, spots and captures, and a final crossing caught reads `devuelto`.

## Solo

Everything works with exactly 1 player, offline. With 1 player Patrol count gives no extra boats, so every boat is the island's own and sweeps once, exactly as before: the sandbar's one boat and both of a two-boat coast cay sweep. 1-player tests: `test_creature_spawner.gd` "solo every boat is the island's own and sweeps" (sandbar and a two-boat coast cay). The four-player test runs the real sandbar and checks that only its own boat ever sweeps.

## Capabilities

- Modified: `guardacostas-stealth` (MODIFIED "The sweep").

## Impact

- `scripts/ai/creature_spawner.gd` (`_rolled_count` split from `_count`; marks the rolled boats), `scripts/ai/patrol_route.gd` (`sweeps`; `_watch_vigilance` checks it).
- Tests: `test_creature_spawner.gd` (three cases: solo sweepers on the sandbar and a two-boat coast cay; a bigger party's extra boats never sweep; four players on the sandbar meet one sweep, run on the real island).
- Test tool: `tests/helpers/run_bot.gd` (split-party crossings, lying low, patrol trace, `devuelto`).
- Measured over seeds 1-20 in design.md; four-player difficulty against the la-medida targets is then the water thread's (agua-dulce's per-player share).
