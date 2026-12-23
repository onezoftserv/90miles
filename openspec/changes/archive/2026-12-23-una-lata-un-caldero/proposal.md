## Why

A can of Russian meat put in the pot gave the player its empty can, which is another pot, at once. Taken back out before cooking, the can came back whole. So each round trip made a pot out of nothing, as many as one liked, for one use of a knife each. A conch did the same with its shell, the horn that stops the fishing boat for sure (one in the bag at a time, but it can be set down).

## What Changes

- **What the food leaves comes with the dish.** The empty can and the conch's shell are given to the cook when the pot is cooked, not when the food goes in. At sea they go to whoever eats first from the raft's stove, who is the one who cooks it.
- **Nothing is lost.** What does not fit the bag lies at the cook's feet, or floats beside the deck. A can taken back out is whole, as before.
- In the hand, and for a companion, a can leaves its tin at once, as before.
- Solo: the same with one player.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `crafting-inventory`: when the pot gives what its food leaves.

## Impact

- Code: `caldero.gd`, `caldero_table.gd`, `crossing_stove.gd`, `item_user.gd`, `inventory.gd`. No message between players and no saved value changes.
- A stew already in the pot of a kept run gives its empty can a second time, once.
