# Design: la-etapa-que-espera

- **D1. The hold is not ended.** Ending it would ask for a second press after a friend drops the last plank in, and the raft's work has always gone on under a held key. The one at the raft is still the one at it, as `ni-una-palabra-a-medias` D5 decided for the Fogata: only what working costs and shows stops.
- **D2. By the site's own margin.** A stage's end can leave a crumb of a float, so what is left to work is compared with `BuildSite.STAGE_EPSILON`, as the site itself does.
- **D3. Whole pixels at the edge.** The picture snaps to whole pixels, so a name is measured by them: a fraction over the edge hides nothing, one whole pixel does. The two pixels of `TOUCH_PX` stay for signs of the HUD, whose plates have an empty rim.
- **Solo.** The raft's stage is the same with exactly one player, offline, and is tested so. Alone nobody has a name over their head.

## Reference games

- **Don't Starve Together** (wiki: *Hunger*): hunger falls at one pace whatever the hands do, and a recipe asks for all its parts before anything is built, so nobody waits at work. Ours has stages and a cost for working on purpose; what is taken is only that waiting costs nothing.
- **Shattered Pixel Dungeon**, **Brogue CE**, **DCSS**: nothing is built by stages.

From memory and our earlier notes; neither the wiki nor `reference/`, which is not in this checkout, was read again for this.
