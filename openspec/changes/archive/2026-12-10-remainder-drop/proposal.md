# Proposal: remainder-drop

## Why

An item that leaves something behind when it is used up (a can leaves a pot, a conch leaves a horn, a wet rag leaves a dry one) puts that remainder in the bag. When the bag has no room, the remainder was lost without a word: `Inventory.spend_use` ignored what `add` returned. A player who eats one of two stacked cans with eleven other slots full loses the pot. Logged in `TASKS.md` on 2026-11-14 and named again by the adversarial review of 2026-12-10.

## What Changes

- **A remainder with no room is laid at the player's feet** as an ordinary pick-up, on the host, for everyone to see.
- `Inventory` reports it (`overflowed`); the body decides where it goes. On a crossing there is no ground: there it still goes over the side.

## Solo

The same with exactly 1 player, offline; `test_remainder_drop.gd` has two 1-player cases on the real body.

## Capabilities

- Modified: `crafting-inventory` (ADDED "A remainder with no room").

## Impact

- Changed: `inventory.gd`, `player.gd`; new `test_remainder_drop.gd`, two cases in `test_inventory.gd`.
- Not here: the second half of the same TASKS line (a fast tool with no use counter), and a word on the HUD when it happens.
