## Why

Over each player at the dominoes stood four letters, `[::]`, meant to look like a tile. They look like broken text, and the release page's pictures had to hide them. And while a player sits there, the HUD offers "[E] Recoger Dominó" beside "Cualquier tecla pa' levantarte": E does the second.

## What Changes

- A domino drawn like the ones in the box, the four over the five, stands over the head of whoever plays.
- Nothing is offered on E while a player rests or sits at the table.

## Capabilities

### New Capabilities

### Modified Capabilities
- `art-pass`: "The dominoes' icon", the mark over a seated player.
- `inventory-hud`: "No prompt for who rests" added.

## Impact

`RestKeeper._mark`, `RestTuning.table_mark` (a texture, in place of `table_mark_text`), `InteractPrompt._can_show`, and one picture more in `tools/art/ui_kit.json`. The release page's pictures show the tile (`vidriera.gd` hid the letters). Nothing new is sent and no rule changes. One offline player at the table with a companion sees the same.
