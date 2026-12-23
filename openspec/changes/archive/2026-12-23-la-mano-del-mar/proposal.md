## Why

The Experiencia levels exist for the player who keeps losing: each lost run eases the world a little, so somebody lands in the end. The run bot's novice with everything carried won 14 runs in 20 on 2026-12-12 and 0 in 20 ten days later (`docs/reviews/2026-12-22-play-again-review.md`, "The novice's fall"), and nobody saw it because that player had no target. The owner set one on 2026-12-22: 35 to 55%.

The same check found the four parties that play with no level (careful alone, careful in four, veteran, novice) inside their targets, so nothing changes for them.

## What Changes

- Each Experiencia level takes 5% off every hit on the party's shared raft and 10% off the wear of every landing.
- The run's last bar, which has wood but no rope to mend with, holds rope for a player the sea knows: a quarter of a rope per level and player, so one from level 2 and two from level 6.
- The Recuerdos page says what the raft gains.
- The novice with everything carried gets a written target, measured with the others.

At level 0 nothing changes, run for run.

## Impact

- Specs: `endings-progression`, `crossing`, `island-generation`.
- Code: `experiencia_tuning`, `experiencia.gd`, `crossing.gd`, `crossing_tuning.gd`, `island_travel.gd`, `sandbar_island.gd`, `recuerdos_screen.gd`.
- Docs: `GAME_DESIGN.md` §14.
