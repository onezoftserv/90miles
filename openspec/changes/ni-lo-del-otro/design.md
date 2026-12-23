## What was wrong

`RunHud.arrow_avoid_rects` and `pointer_avoid_rects` added `local_bubble_rect`, the bubble of this peer's own player. Found in a drawn run for two.

## Reference games

- **Shattered Pixel Dungeon** (`scenes/GameScene.java`, `layoutTags`): the tags at the side are laid out again around the log and the toolbar whenever one appears. Borrowed: the small marks give way to what is read.
- **Brogue CE** (`IO.c`, `printTextBox`): a box of text widens and moves to stay readable, and what is under it waits. Borrowed the order: text first.
- **DCSS** (`tilesdl.cc`): a tooltip waits until nothing moves. Nothing taken: a line said is not asked for.
- **Don't Starve Together** (wiki, "Characters"): what a character says floats over them and the map's marks are on another screen, so they never meet. Nothing taken.

## Decisions

1. **All bubbles of the session**, by their group, so a new speaker needs nothing.
2. **The same rules as for the player's own line**: the friends' arrows and the smoke slide along the edge, and where there is no room they wait; the arrow to the raft does not slide, it waits until the line is gone.

## Solo

The test has one offline player and somebody else on the island who speaks.
