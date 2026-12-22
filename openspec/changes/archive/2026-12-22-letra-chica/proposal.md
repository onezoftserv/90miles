## Why

The 2026-12-21 review (`docs/reviews/2026-12-21-harsh-review.md`, findings 12 to 15) found four small faults a player reads as carelessness:

- A swimmer killed by a waterspout is told they died on the rocks.
- The hurricane and the lightning are named in Spanish when the game is in English.
- The tiger's pass can come inside the coast guard cutter's window: hiding from one means being hit by the other, with no right answer.
- The clock's 5x5 crescent reads as a C: "Cen 14h".

## What Changes

- A cause of its own for the waterspout, with two death lines.
- English for the three storm causes, and a test over every cause.
- The tiger waits until the cutter is done, and still steps past a squall.
- The moon mark is a full disc.
- **Solo:** all four apply unchanged to 1 player offline.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `survival-meters`: ADDED the waterspout's harm.
- `escape-routes`: MODIFIED the tiger's pass at sea.
- `ui-shell`: ADDED English causes and the moon mark.

## Impact

`scripts/components/death_cause.gd`, `scenes/crossing/crossing.gd`, `scripts/crossing/tiger_pass.gd`, `resources/dialogue/death_one_liners.tres`, `tools/text/en_menus.json`, `tools/art/ui_kit.json`.
