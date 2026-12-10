# Proposal: noisy-nests

## Why

The DST study (engagement review row "Que no se alboroten"; interactions row of the same name) found that our island hazards are either timed (the night raid) or chasing (crabs, the squad). Nothing on an island is a hazard the player can see sitting there and choose how to pass. The crab nest only matters at night and when kicked; by day you can sprint across it.

## What Changes

- **A stir meter on creatures, as data.** `CreatureData.stir` (a new `StirData` part) gives a creature a radius, a gain per second for walking, running and swimming inside it (scaled by how near the player is), a gain for a noise on the world's bus that reaches it, and a drain. A crouch, a crawl, a float, a dive or standing still adds nothing. The host keeps the meter (`Stir`); the step it stands at is synced (`Creature.stir_level`) and drawn on every peer (`CreatureMood`): **rustle** (marks shaking beside it), **alert** (a yellow mark over it), **swarm** (two red marks, blinking).
- **What a swarm does is data too.** At a full meter the creature calls `swarm_count` creatures of `swarm_creature_id` out at whoever stirred it and raises a noise of `swarm_noise_tiles` on the world's bus, which a patrol boat within that radius answers as it answers any noise.
  - *Crab nest* (`crab_nest.tres`): radius 3 tiles; two raid crabs come out at the stirrer by day, bite as raiders do, and go home when the swarm (12 s) is over. Only a quiet nest is stirred: during its raid, and once kicked in, it is past that.
  - *Gull colony* (new `gull_colony.tres`, "Gaviotero"): three gulls on a ring of twigs on the sand. Stirred, they go up screaming: a noise of 12 tiles, and two thieving gulls stay for the day.
  - *Fisherman's dog* (new `fisherman_dog.tres`, "Perro del pescador"): a dark dog tied to a stake. Stirred, it barks: a noise of 12 tiles. It calls nothing and never bites. A bite of food or laced bait puts it to sleep (sueno-acumulado).
- **Where they stand is rolled per island** by a new placer (`CreaturePosts`, `resources/creature_posts.tres`) from the run seed and the island, after the island is built: the colony on half the islands from the second, the tied dog on about a third from the third. The island generator is not touched.

## Movement noise

`StepNoise` (patrol-sounds) reports no reach for any move on land: the patrol only hears a player in the water. So on land the meter uses distance and how the player moves (the brief's fallback), read from where the host has the body, never from a client. In the water the same moves count that the patrol's rule counts, except a float, which is quiet here: a swim stirs, a float and a dive do not.

## Solo

Nothing here needs a teammate. One offline player sees the nest, the colony or the dog, crouches past or goes around, or runs and pays for it. Tests run with exactly 1 offline player (`test_noisy_nests.gd`).

## Numbers (provisional, all data)

| What | Nest | Colony | Tied dog |
| --- | --- | --- | --- |
| Radius (tiles) | 3 | 3 | 4 |
| Walk / run gain per s beside it | 0.2 / 0.9 | 0.35 / 1.2 | 0.5 / 1.5 |
| A noise that reaches it | +0.5 | +1 | +1 |
| Drain per s | 0.12 | 0.15 | 0.15 |
| Rustle / alert at | 0.25 / 0.6 | 0.25 / 0.6 | 0.25 / 0.6 |
| Swarm | 2 raid crabs, 12 s | noise 12 tiles, 2 gulls, 10 s | noise 12 tiles, 6 s |

A walk straight past the nest rustles it at most; about 2.5 s of running beside it brings the crabs out.

## Calls made without the owner (review after playing)

1. The stir is by how the player moves and how near, not by the patrol's `StepNoise` number, because that number is 0 on land.
2. The nest's swarm uses the raid crab, not the land crab: it already knows how to come out of a nest, go for one player and walk home.
3. The gulls a colony sends up stay until their own despawn phase; a second swarm only tops them up to two.
4. A swarm's own noise and a dog's bark never stir another creature, so two dogs cannot set each other off for ever.
5. The colony and both dogs are drawn from simple shapes until they have art. The rustle reuses the `compass_rattle` cue; a bark and a scream have no cue in the bank and are silent (drawn only).
6. Nothing stands at a post on the first island.
