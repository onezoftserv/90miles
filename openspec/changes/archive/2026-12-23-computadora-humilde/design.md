## Context

`perf_probe` gives what each script costs with no window; `screen_probe`, held to chosen cores, how it feels on a slow computer. Both pointed at the same scene.

## Decisions

1. **Off the screen by the picture's own rect**, 48 px wider than the view, since the camera may still move after the look. A picture that comes into view looks again in that same frame. Rejected: `VisibleOnScreenNotifier2D`, one more node for each picture, and a frame late.
2. **The crossings keep their own list** of ids, filled as each is made; the freed ones are dropped as the next is made. Asking still checks the parent, so two sessions in one process (the tests) never see each other's. Rejected: a group, which needs the crossing to be in the tree; a list on the session, which every way of adding a crossing would have to remember; remembering `CreatureWorld.players()` for a step, since a bite can kill somebody in the middle of one.
3. **The engine's 8 catch-up steps a frame stay.** Fewer would soften the fall of a computer that can't keep up, but the night asleep runs time several times faster and needs them.

Solo: both savings hold with one player; the reef at night has 41 creatures then.

## Reference games

Shattered Pixel Dungeon, Brogue CE and DCSS move their creatures in turns, so none has this cost each frame. Borrowed as an idea from Don't Starve Together (wiki, "Entity sleep"): what is far from every player does less. Only for drawing here: a creature out of sight still lives, since the nights' raids start there.
