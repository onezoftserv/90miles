## Why

The second pass of the 2026-12-21 review found eight faults around what a player holds, uses and pays with:

- After a drop and a rejoin, a trader already met never opens the trade window, and an informer or inspector takes the held item with no warning.
- Eating, trading or gifting takes the unit from another stack: eating the rotten fish used up a fresh one.
- A craft with a full bag runs its whole time, spends energy, makes nothing and says nothing.
- "Echar el cordel" shows on every step along a shore, and while swimming.
- "Cómo se juega" covers what the balsero says in the first minute.
- A trader's window and a trap name an unknown plant, the poisonous one included.
- Four descriptions promise what the rules do not do.
- Rotten food came back fresh from a trap or a dead fire, and a swig of rum as a full bottle.

## What Changes

- A talk always marks its NPC as met.
- Use and payment take from the hand.
- A craft with no room lies at the feet.
- The line is offered to someone standing still on the bottom, behind every other waiting point but the ground craft.
- The how-to page sits low.
- Unknown plants keep their look's name in both places.
- The medal, the atarraya, the noni and the fogón say what they do.
- Freshness and uses come back as they went in.
- **Solo:** all but the first are solo faults, and all are tested with 1 player offline.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `crafting-inventory`: ADDED three requirements; MODIFIED the line in hand and the unknown plant.
- `npcs-dialogue`: ADDED meeting again after a drop.
- `libreta`: MODIFIED the how-to page.

## Impact

`scripts/components/inventory.gd`, `scripts/crafting/{item_user,crafter,hand_work}.gd`, `scripts/npc/{npc,trade,informer,inspector}_keeper.gd`, `scenes/npc/trade_panel.gd`, `scenes/structures/{nasa,caldero,asador}.gd`, `scenes/ui/libreta_card.gd`, `scripts/run/libreta_keeper.gd`, four `.tres` texts.
