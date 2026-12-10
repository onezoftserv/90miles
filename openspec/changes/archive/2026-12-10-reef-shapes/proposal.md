# Proposal: reef-shapes

## Why

Islands 3 to 6 of a run are all the reef cay, and the reef painter draws one thing: a single spine bent 150 to 320 degrees with its chord east to west. On any seed the four reefs come out as the same horseshoe, a little larger and a little more closed each time. The adversarial review of 2026-12-10 named it ("islands 3 to 6 differ by size and coconut count, not by kind") and the island renders show it. reef-growth made the reefs grow; it did not make them differ.

## What Changes

- **Shape families.** A table, `island_shapes.tres`, gives a generated chain its families. The reef has five: `herradura` (the horseshoe, small reefs), `anzuelo` (a straight cay that hooks back at one end), `ese` (an S), `barra` (a wide, gently bowed bar) and `caracol` (the long coil of the largest reefs). Each names the stages it is dealt at.
- **A run deals them like cards.** The run seed shuffles the families once. The run's reefs take cards in journey order, each a family the run has not had yet, so islands 3 to 6 of one run are four different families.
- **Facing.** Each reef is also dealt one of four facings (as painted, mirrored east to west, turned a quarter, or both), and two reefs in a row never face the same way. The quarter turn is kept only where the grid is near enough square.
- **The stage still sets the size.** A family keeps its stage's grid, land and zones. A family with its own spine fits it to that grid, makes the land wider to hold the same land, and shortens the walks it is checked against, because a wide island has less to walk.
- The lee stays west (owner decision of the island generator): the beach is on whatever coast of the new shape faces west.

## Solo

Generation does not know the party size: the same seed and index give the same island for 1 player and for 4, on the host and on a client. `test_reef_shapes.gd` has two 1-player cases (the four reefs of a run, generated as a solo run generates them).

## Capabilities

- Modified: `island-generation` (ADDED "Shape families", "Facing", "The same shaped reef on every peer").

## Impact

- New: `island_shape_row.gd`, `island_shape_data.gd`, `island_shapes.gd`, `resources/island_shapes.tres`, `test_reef_shapes.gd`.
- Changed: `chain_data.gd` (`shape_turns`, `shape_mirror`, `shape_transpose`, `shape_family_id`), `reef_ring_painter.gd` (hook and S turn patterns, facing), `island_generator.gd` (the shape is applied after the stage; the report names it).
- Every generated reef changes for every seed, so tests that pin a reef's hash or numbers are pinned again.
- Not here: a second chain (mangrove, rocky key), more set pieces, a moving lee. Those are new content, and the review asks for a person to play first.
