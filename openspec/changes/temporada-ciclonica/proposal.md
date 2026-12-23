> v2. The fourth of the ten changes of the challenges (`docs/v2/README.md` has the order). After `las-medidas`, which it is a file of. Written on 2026-12-23 against main at `7106203d`; check the file names again before starting.

## Why

A run has two squalls, and most people remember neither. Three times as many was the first idea, and by itself it is a present: each one sends the guard to port, fills the rain catcher, shakes coconuts loose and washes up driftwood again. The rain has always been on the player's side in this game.

What is missing is what every Cuban does when the sky goes dark: run and tie things down. The squall's own card has said "Amarra la balsa" since the first version, and outside one island there is no way to do it and no harm in not doing it. Now there is both. The knee aches, and there are two minutes: tie the raft with a rope and wait it out; or go now, with the guard still out by day, and take it at sea; or stand by the raft until the first drops, and leave with nobody watching.

## What Changes

- **A squall every seven or eight minutes**, the first one as the first night begins, where a run has one every fourteen.
- **An untied raft on the beach takes the blow:** 30, as much as one takes at sea, and never below the 30 that a launch asks for.
- **A raft can be tied on any island** from when somebody feels the squall coming: one rope, three seconds. It stays tied until it sails. On the storm key it is the same job, for one rope and not two.
- **A squall that is already felt as you launch goes with you.** It hits at the minute it was going to, at sea if you are still there. Today the one squall the sky has promised is the one that cannot touch you.
- **What the rain gives is what it gives:** water, wood, coconuts, a guard in port. More of it.
- **Each squall after the first is counted**, with a line of its own.
- **Solo:** one player ties the raft alone.

## Capabilities

### Modified Capabilities

- `medidas`: ADDED "Temporada ciclónica", "An untied raft", "A felt squall goes along".

## Impact

- New: `game/resources/medidas/temporada.tres`.
- Changed: `scenes/structures/raft.gd` (when it may be tied, a half-fed job closed for it, what a squall does to it), `scenes/levels/sandbar_island.gd` (tells it that one has begun), `scripts/crossing/crossing_plan.gd` (a felt squall in the plan), `scripts/world/weather_cycle.gd` (how long until it breaks; a felt squall dropped as the hurricane is warned), `scripts/world/world_sky.gd` (the count), `scenes/ui/weather_watch.gd` (the line by its number), `scripts/ui/objective.gd`, `scenes/ui/run_hud.gd` (the rows), `resources/hud_text.tres`, `tests/helpers/run_bot.gd`.
- Values over held files: `rise_per_s` of `resources/squall_pressure.tres`, `inputs/rope` and the two descriptions of `resources/recipes/raft_amarrar.tres`.
- A run without this medida changes in nothing.
- Two plans of v2 pay in rain at sea and get cheaper with it: the `turbonada` heading of `mas-letra-chiquita` and the Russian fridge of `el-frio-y-el-merengue`. Left as they are.
- Documents: `docs/GAME_DESIGN.md` §7 and §14, `docs/CONTENT_MANIFEST.md`, `docs/JOKES.md`.
- About 740 lines: 230 of code, 350 of tests, 160 of texts, data and documents. One pull request.
