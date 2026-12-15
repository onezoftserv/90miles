# Tasks

## 1. The pair by the garden

- [x] 1.1 The posts row (D1): `seagull` after the lionfish's row in `creature_posts.tres`; verify: on lighthouse keys at island 4, seeds 1–40, standard and dark, two gulls within 3 tiles of the garden, clear of its fruit and of each other, and every older rule's posts unchanged; none on the other chains
- [x] 1.2 The tests that pin the end of the posts table gain `seagull`, each with a dated comment; verify: they pass
- [x] 1.3 The seagull's album description (D4); verify: the album line and description checks pass

## 2. Behaviour, the bot, the tests

- [x] 2.1 `test_las_gaviotas_solo.gd` (1 player, offline, through the shell): the pair at the garden, a mango taken by day and the gull home again 30 s later, nothing at night, a shoo; verify: passes
- [x] 2.2 `test_las_gaviotas_net.gd`: a client sees both gulls and the taken mango gone; a joiner sees the pair; verify: passes
- [x] 2.3 Run bot (D3): `_gull_safe` counts every `SwoopSteal` nest; verify: a unit case, and a lighthouse run with `--events` (careful seed 3 eats its coconut 3 tiles off on the lighthouse)
- [x] 2.4 Import twice, smoke run, the touched suites; verify: clean

## 3. Bands and docs

- [x] 3.1 Bands (D6): heading the lighthouse, the bed's tree against this one, the same seeds (careful 20, veteran 10, four players 10, novice 10), and the shipped journey (careful 20, four players 10); record in the design
- [x] 3.2 Docs: `docs/ISLANDS.md` §6 ("Built as", "Not yet"), `docs/BESTIARY.md` seagulls, `TASKS.md` (the follow-up struck, this change)
- [x] 3.3 Final checks: import twice clean, smoke 0 problems, `openspec validate las-gaviotas`, the full suite in CI's three shards (2103/2103, 2473/2473, 2077/2077)
