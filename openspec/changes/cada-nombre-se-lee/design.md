## Context

`NameTag` hangs from a `PlayerBody` and reads its health. It keeps names apart (`_raise_px`: whoever stands nearest the viewer keeps their place, the others go up a row at a time) and takes away what words or signs cover (`_give_way`). `CangrejoLook` draws its own label in the world, for it has no body and no health.

`TendMark` set its place in two functions: `_show` when its picture changes, eight times a second, and `step` in every frame.

## Goals / Non-Goals

**Goals:** every name on the screen can be read or is not there; the cross goes up from the shoulder.

**Non-Goals:** a name over the dark for the crab, as the hurt have: a crab is not somebody to be looked for. How the hurt friends' names are placed among themselves.

## Decisions

1. **The crab gives way to the living, never the other way round.** A name over a hurt friend is there because somebody must find them. So the tags stay as they are, and the crab asks where they stand.
2. **One rule, asked from two places.** What `NameTag` did inside itself (how far up a name goes, whether words or a sign cover it) is now asked with a rectangle, and the crab asks it with its own. A second copy of the rule would drift.
3. **Up and not down or to a side.** What a crab carries is under its name, and what it says goes over the name wherever that stands (`el-letrero-vacio`).
4. **Two crabs on one point.** The host brought a crab to the friend its player watches, always to the same side, so two dead players who watched one friend stood on one point, one crab hidden by the other. Now the next one takes the next side, three in all, for a party has at most three dead with one alive. With no room for that (a rock in the sea) they may still share a point; neither is nearer the viewer then, and the one drawn over the other keeps its name's place, as the eye has it.
5. **The cross has one place, worked out in one function**, every frame: its start, its rise and where the figure is drawn, a dragged one's too.

Reference games:
- Shattered Pixel Dungeon: `CharHealthIndicator` (`ui/CharHealthIndicator.java`) sets its place over the sprite in every `update`, from the sprite's own. Borrowed: one place, every frame. It lets two bars lie on each other, which with letters cannot be read: rejected.
- Brogue CE: names stand in a list at the side (`refreshSideBar`, `src/brogue/IO.c`), a row each. Borrowed: a row each. Rejected: the list, for the name says which of two crabs is whose.
- DCSS (tiles): `DungeonRegion::draw` (`crawl-ref/source/tilereg-dgn.cc`) draws its text tags kind by kind and leaves out one whose cell has one already. Borrowed: what cannot be read is not drawn.
- Don't Starve Together (wiki page "Ghost"): a dead player goes on among the living as somebody one still meets. Borrowed when the crab was made; so whose crab it is has to be read.

## Risks / Trade-offs

- With three hurt friends round a fire and a crab in the middle its name stands four rows up. That is as rare as it is short: they walk on.
