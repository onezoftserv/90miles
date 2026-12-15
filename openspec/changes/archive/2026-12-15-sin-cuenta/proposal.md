# Proposal: sin-cuenta

## Why

`TASKS.md` (content-batch-4, logged 2026-11-14) found that a fast tool with no use counter, flint and steel, is left at −1 `uses_left` after a craft: `Crafter` spends a use of the fast tool, and `Inventory.spend_use` counts it down even though the item never wears. It is harmless today (the strip shows nothing under 2 uses), but any later reader of `uses_left` (a wear bar, a trade value, a save) would see a broken tool.

## What changes

- `Inventory.spend_use` leaves an item with no use counter (`durability` 0 or less) untouched: no use is counted off, no `changed` signal.
- 1-player test: a solo player's flint-and-steel fire leaves the flint's `uses_left` at 0 or more; a pure inventory test spends two uses of a counterless tool.

## Capabilities

### Modified
- `crafting-inventory`: "Flint and steel light a fire" says the flint's count never drops.

## Impact

`game/scripts/components/inventory.gd`, `test_inventory.gd`, `test_gear_items_solo.gd`. No data, no network message, no save format change.
