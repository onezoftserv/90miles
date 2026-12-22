# cada-cayo-su-nombre: a reef has a name and a word on landing

## Why

Played one after the other (2026-12-22), the reefs of a run have five shapes and one name. The map page says "El cayo del arrecife" on all of them. Every other island of the later run speaks on landing: the freighter, the lighthouse, the storm cay, the hole. The plain reef, the one a run lands on most, is the only one that says nothing, so the second is met as "the same again" while its ground is in fact another: a horseshoe, a hook, a snake.

One shape is never seen: the conch was kept back for the sixth island, from before the sixth became the last bar, and no run has a reef there.

The empty raft, every reef's best find for the raft (three planks, a rope, a lamp), lies 16 tiles or more away, out of the picture, and nothing tells a newcomer that it is there or which way.

## What Changes

- Each shape of the reef has a name, shown by the map page: the reef of the horseshoe, the hook, the snake, the hammock and the conch.
- On landing on a plain reef the player says one line: what the cay looks like, and which way the empty raft lies.
- The conch may be the fifth island's reef, beside the snake and the hammock.
- The blue hole keeps its name and its line. The fork's words keep calling it "El cayo del arrecife": from the last island nobody can see its shape.

## Capabilities

### New Requirements

- `island-generation`: "A reef's own name".

### Modified Requirements

- `island-generation`: "Shape families".
- `ui-shell`: "Telling a chain variant", "The way to the place".

## Impact

- `game/scripts/levels/generation/island_shape_row.gd`, `island_shapes.gd` (`name_island`, `family_of`), `island_source.gd`, `chain_variants.gd` (`landing_line`, `landing_poi`), `game/scenes/ui/variant_watch.gd`, `game/resources/island_shapes.tres`.
- An island's text and hash do not change for its name. The fifth island's reef has another shape on a third of the run seeds. Nothing is sent.
