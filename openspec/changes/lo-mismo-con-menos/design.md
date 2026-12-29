## Context

Godot's own profiler (`-d --profiling`) over `perf_probe`, headless, comparing frames with the same number of creatures.

## Decisions

1. **The crossings' own list** (`computadora-humilde`) answers whether a body's ground is the sea of a crossing. The question stays the one it was: a crossing counts before it has its plan. `ridden_by` asks another one.
2. **The fades keep a list** as the crossings do, and the nearest one is still the answer. Rejected: a group, which needs the fade to be in the tree; each asker remembering its fade, which every one would have to get right as shells come and go.
3. **A state's key is remembered by behavior and state name**, the two things it is made of. Rejected: by creature or state number, since two brains may name a number differently.
4. **The order of the cave's questions**: none of them changes anything, so the dearest goes last.

Solo: all of them are asked with one player too.

## Reference games

Shattered Pixel Dungeon, Brogue CE and DCSS move in turns and ask such things once a turn, not in every frame. Don't Starve Together (wiki, "Entity sleep") does less for what is far from every player; here nothing is skipped, only found sooner.
