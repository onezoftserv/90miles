# lo-pasao-se-ve

## Why

Food that turns should show it on the strip. The icon's tint did that in the code, but the pass that dims a slot runs right after and painted over it, so nobody has ever seen it: a player had to pick each stack to read "(pasao)". And a tint alone says little to someone who does not tell green from brown. The same goes for a cure: its green frame looks like the yellow of the chosen slot to them.

## What Changes

- The tint stays, dimmed or not.
- Food that has turned carries a wisp of smell in the slot's corner: one for pasao, two for podrío.
- A slot that cures what the player has now carries a small cross besides its green frame.

## Impact

- Specs: `inventory-hud`.
- Drawing only, on this peer's own strip. The same with exactly 1 player, offline.
