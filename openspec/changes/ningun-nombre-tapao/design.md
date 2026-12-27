## Context

Three things write a friend's name in the world: `NameTag` over their head, `CangrejoLook` over their crab, and `TeammatePointers` beside the arrow at the edge. The tags step aside for each other, for the edges and for the HUD's signs. The arrows ask `RunHud` what is in the way, and were told of windows, bubbles, the prompt and the other arrows.

## Reference games

- **Shattered Pixel Dungeon** (`ui/CharHealthIndicator.java`, `update()`): the bar over a figure follows it and is seen only while the figure is. Borrowed for the name past the edge. Rejected for the strip, which stays: it is as wide as the body, goes out with it, and is no text to be read.
- **Brogue CE** (`brogue/IO.c`, `printMonsterInfo()` in the side bar) and **DCSS** (`output.cc`, `print_stats()`): names are only in a panel of their own and never on the map, so none can cover another. We have that panel too (the friends' window), and still need the name on the figure, because four of them walk alike.
- **Don't Starve Together** (wiki, "Multiplayer"; `docs/REFERENCE_DST.md`): a friend off the screen has a mark at its edge, which says who they are. Borrowed since `por-donde-anda`: the name belongs to the mark from the moment the friend is off the picture, so the one over their head has nothing left to say.

## Decisions

- **D1. `TeammatePointers.over_heads`** is a list apart from `avoid`. What is in `avoid` takes the arrow's place away altogether; a name over a head only makes it step along the edge, and with no free place the arrow stays where it was, for an arrow that is lost costs more than a letter that is covered.
- **D2. Only the names that are drawn count** (`RunHud.name_rects(true)`): the friend an arrow points at has a tag just past the edge at the same height, and it would push their own arrow away. For the plate of what somebody points at the whole list stays (`shout_spare_rects`): a name that gave way to a plate has to keep its place there, or the plate comes back over it and both blink.
- **D3. `NameTag.whole_row` asks for the four sides.** The step aside (`aside_of`) is worth half a name, so a name is whole for as long as the middle of its body is in the picture and is cut from the next pixel on: the frame in which the arrow is already there.
- **D4. The calls' windows go into `InteractPrompt.plates`**, the list of what a name gives way to, and not into what a call keeps clear of. A call has few places, over people who move; it already keeps off their bodies.
- **Solo.** One player offline has no name over anybody, no arrow to a friend and nothing to give way.
