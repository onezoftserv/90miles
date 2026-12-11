# Design: el-chispazo

## References

- **Don't Starve Together** (the owner's ask for its animation patterns; the wiki has no page on hit effects, so this is [unverified] and from the game as played): a hit shows a short impact spark on the struck creature. Borrowed: a short star at the blow.
- **Shattered Pixel Dungeon** `effects/Splash.java` and `sprites/CharSprite.java` (`bloodBurstA` on damage): a short burst at the struck sprite. Borrowed: a burst that lives a fraction of a second. Rejected: blood, which is not our tone for crabs and dogs.
- **Brogue CE** (`flashMonster`) and **DCSS** (hit animations in tiles): a flash on the struck cell; we already flash, the spark is added.

## Decisions

- D1. HitFlash makes the spark, since it already watches `hit_serial` on every peer; no new sync. The spark is added beside the creature (in its parent) at its position: as a child it took the white flash's modulate, which washed its dark edge to lavender in the first capture.
- D2. Two sizes stepped at half life, drawn with rects at whole pixels.
- D3. A first-read count (a client joining mid-fight, a respawned look) is recorded without a spark.
