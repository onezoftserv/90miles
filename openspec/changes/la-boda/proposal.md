## Why

Set piece 15 of `docs/ISLANDS.md`, "The wedding": two NPC balseros marry on the beach before leaving; attend it and they are in the ending credits. NPC balseros exist now, and `la-cola` gave set pieces a choice that takes time.

## What Changes

- In one village out of five, once a run, two balseros are marrying on the beach with three guests.
- **Stay:** the wedding is 360 s (half a day) later on the island's clock; everybody within 10 tiles gains 30 Ánimo.
- **Bring a bottle of rum:** it is now, for the same 30.
- **Wish them well:** 5 Ánimo and no time.
- Whoever stayed or poured has the couple in the credits of every ending. A party that robbed the other balseros is not invited.

## Capabilities

### New Capabilities

### Modified Capabilities

- `island-generation`: the wedding.
- `endings-progression`: the couple in the credits.
- `art-pass`: the wedding party.

## Impact

- Data only, but for a mirrored stance in `set_piece_people.gd`: `set_pieces/the_wedding.tres`, its look, two looks for the couple, its cell in the village, a credits line and role on `otros_balseros`.
