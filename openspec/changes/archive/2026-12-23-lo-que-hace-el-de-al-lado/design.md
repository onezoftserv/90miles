## Reference games

- **Shattered Pixel Dungeon** (`effects/EmoIcon.java`, `update`): the icon sits at the sprite's top right corner, so it covers the neighbour's tile and nothing is said there. Rejected: here the neighbour may be talking.
- **DCSS** (`tiledgnbuf.cc`, `draw_icons` and its `status_shift`): the icons of one tile are laid out one after another so that none covers the next. Borrowed: what is over people gives way to what is already there.
- **Brogue CE** (`IO.c`, the sidebar): who does what is told in rows of its own. Ours has it over the heads, because with four people on a raft the question is who.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, quick chat and bubbles): nothing over a friend's head tells that they are at work, so it has no such clash.

## Decisions

1. **The words move, not the ring.** The ring says who is at work and has to stay over that head; it lasts two or three seconds and the bubble is read all the same a few pixels higher.
2. **One mark's height (28 px: a ring over a name tag, with the gaps).** For somebody standing a tile or more up the picture the bubble would have to leave its own speaker; there it keeps its place.
3. **All the marks alike**, so an open eye over a friend is never lost under the words, nor on them.

## Solo

A lone player has no teammate and nothing changes for them. The test is played with one offline player and a ring set beside them.
