## Cause

Four careful bots, seed 9895, main e00985424: a run that ends at the two-hour limit on island 3 after 28 captures. Island 3 is the rocky key, which that seed deals without one cell of scrub or mangrove. The bot knew no other hiding, so its nearest cover was the cell it stood on: all four stood on the beach in the boat's light for a minute and a half, a squad landed beside them, and they did not run from it either. The whole party was taken back to island 2, built a new raft, crossed, landed at the same place and stood there again: four times back in one run.

## Can players be caught by it?

They can be caught there, as anywhere, and not in this way. The light reaches about six tiles inland and that key is some 25 tiles wide, so whoever walks inland is out of it. The game says so: the boat's hint names a roof or the brush, and the soldier's hint says to get out of sight, into the water or far away before hiding. Nothing in the game changes.

## Decisions

1. **The hints are the rule.** Shade hides a body in any posture (`GridTerrain.is_shaded`, as the player's own movement asks), so the nearest shade will do. Otherwise distance does it: out of the light's reach and its margin, or out of the soldiers' sight and the margin the bot already keeps while it hides.
2. **It moves on.** Open ground hides nobody. A bot waiting there looks again every second and goes farther when the light or the soldiers come near.
3. **Only without cover.** Where scrub or mangrove can be walked to, nothing changes.

## Reference games

A rule of the test bot, not of the game: nothing to compare.
