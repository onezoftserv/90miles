# el-menu-en-la-lancha: the tour boat's menu lies by the tour boat

## Why

Found texts lie beside the place they tell of. On the mangrove cay played whole (2026-12-22) the tour boat's menu lay on a beach with nothing near it: 13, 11, 31, 2, 5, 16, 15, 3, 16, 5, 6, 16, 46, 14 and 23 tiles from the boat on run seeds 1 to 15. Pages are laid on dry ground only, and the boat went down among the roots, which are walked on but are not dry. All the other pages, on every cay, lie one or two tiles from their place.

## What Changes

- A page whose place has no dry ground within three tiles is laid on the nearest root cell instead. The menu lies by the boat, with its tarps and vests.
- No other page moves.

## Capabilities

### New Requirements

- `crafting-inventory`: "A page among the roots".

## Impact

- `game/scripts/crafting/found_pages.gd` (`page_cell`). Laid by the host after the island loads, as before.
