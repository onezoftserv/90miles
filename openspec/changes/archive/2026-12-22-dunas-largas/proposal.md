# Proposal

## Why

The 2026-11-14 design pass (`docs/art-pass/review-2026-11-14/DESIGN_PASS.md`, C5) found that the sandbar's dune meets the bay's beach in a ragged line of one-cell jogs, so its edge draws as a row of square bumps. The owner's answer to QD1 was "Ship, look again later" (a). `art-rampas` (merged 2026-12-15) added 45° slope pieces for stairs on the sand and the dune; the other half of the same line, "Longer dune steps on the sandbar", is a change to the island's content, so it is this change.

## What Changes

Content only: the sandbar's layout rows. No code, art, synced value or simulation number changes.

- **The bay's dune edge** runs in long straight lines joined by clean 45° diagonals: a 13-row diagonal on the north-west, one straight run down column 25 for rows 26 to 45, a 13-row diagonal on the south-west, and on the south-east the same 45° line the east arm's inner beach already follows. The north and south dune edges (rows 13 and 58) are already straight.
- Only dune (`:`) and beach (`.`) trade places: 45 dune cells of the old jogs become beach and 14 beach cells become dune. Land and water, every pick-up, palm, spawn, the hut, the tide pools and the raft site keep their cells.
- With the slope pieces, the diagonals draw as straight lines: square dune corners on bare dune drop from 39 to 1, and the view draws 114 dune slope pieces (80 before).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: ADDED "Sandbar dune edge runs long and straight".

## Impact

- Content: `game/resources/islands/sandbar.tres` (its `rows`).
- Play: the rows are the seed of the sandbar's own dice, so its rolled finds change (design D6): the old cast net now washes up there, and Matas' plants and the parajes fall elsewhere.
- Tests: new `test_dunas_largas.gd` (with a 1-player offline test); the sandbar's dune count and one palm's dune mask in `test_terrain_art.gd`; four tests that pinned the old rolls (design D6), each with its reason.
