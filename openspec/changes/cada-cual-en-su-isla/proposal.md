## Why

A review reproduced three faults with people and patrols:

- On the secret cay the people, the domino box and the slogans of the island just left stood again, at that island's cells: in the sea or off the map. Three keepers knew an island by its number alone, and the cay keeps the number of the island it was reached from.
- Tito took the pay for "Te tiro un cabo", used up the only one in stock and lent nothing to a player who already knew the lashing.
- A second patrol boat went on chasing a swimmer another boat had hauled aboard, and hauled the captive again.

## What Changes

- **An island is its number and its layout** for the people, the domino box and the slogans; the cay gets no box or slogans of its own.
- **A favour that would give nothing is refused before anything is taken**, with a line from Tito, and its row is dimmed.
- **A captive is no swimmer to chase** for any boat.
- **Solo:** all three the same for one player offline. Co-op: the host decides; the three `place` messages also carry the layout.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `npcs-dialogue`: added "Nobody follows the party to another island" and "A favour that would give nothing".
- `island-generation`: added "The cay has no box and no slogans".
- `guardacostas-stealth`: added "A captive is not chased".

## Impact

- `scripts/npc/{npc_keeper,domino_keeper,consigna_keeper,trade_keeper,trade_rules}.gd`, `scripts/crafting/oficio.gd`, `scripts/ai/patrol_route.gd`, `scenes/npc/trade_panel.gd`, `resources/dialogue/tito_talk.tres`.
- Tests: `tests/unit/test_cada_cual_en_su_isla.gd`, `test_cada_cual_en_su_isla_net.gd`.
