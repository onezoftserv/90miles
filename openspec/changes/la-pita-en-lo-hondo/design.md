## Context

`FishingLook` draws every body's fishing on every peer, from the timed press that peer already has: the press itself on the host and alone, the host's row (`WorkShown`: what, where, how far along) on a client. `HandWork.can_cast_line` lets nobody throw the line with deep water under their feet, but it is asked on the host, of the host's bodies. A client draws a teammate where they were about a tenth of a second ago, and its own player a little ahead of the host.

## Goals / Non-Goals

**Goals:** no cast can stop a peer's game; the float is on the same water for everybody.

**Non-Goals:** the net, the spear and the jug stay at the hands of the body as it is drawn; no rule of fishing changes; nothing new goes over the line.

## Decisions

1. **The place comes from the row, not from the drawing.** The row's second value is where the press was made. On the host and alone that is where the player stands, so nothing changes there; on a client it is what the host has.
2. **The cell thrown from is never the water it lands on.** The nearest deep water is looked for among the cells round it. A place in the row can still be deep on this peer (a tide that turned meanwhile, a player holding the key as they swim in), and drawing must not depend on it not being.
3. **No deep water in reach** keeps today's answer, a tile below the feet.
4. **The other loops were read** (265 `while` in `game/scripts` and `game/scenes`): this was the only one that goes on by a step that can be nothing.

Reference games:
- Shattered Pixel Dungeon: `Ballistica.build` (`mechanics/Ballistica.java`) steps by one cell at a time in a direction that is never zero and stops at the map's edge, so a throw at one's own feet ends too. Borrowed: the step is never nothing.
- Brogue CE: `getLineCoordinates` (`src/brogue/Items.c`) answers a line from a cell to itself with no cells, before it computes any step. Borrowed: that case is met first.
- DCSS: `bolt` (`crawl-ref/source/beam.cc`) knows `aimed_at_feet` apart from every other shot. Rejected as a case of its own: a line at one's feet is no cast here.
- Don't Starve Together (wiki page "Ocean Fishing Rod"): the bobber lies where the cast put it, for everybody. Borrowed: one float, one place.

## Risks / Trade-offs

- For a tenth of a second the line hangs from a hand that is still swimming in. It was so before for whoever was drawn over the shallows.
