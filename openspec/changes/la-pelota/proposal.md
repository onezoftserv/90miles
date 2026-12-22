## Why

`docs/ITEMS.md` lists a baseball among the wreck oddities ("thrown weapon, returns if you fetch it; morale to play catch"). It was never built, and no weapon in the game leaves the hand.

## What Changes

- **An old baseball** (`pelota`): the attack button throws it up to 6 tiles for 8 damage. It lies by what it hit until somebody fetches it.
- **It is never lost at sea**: thrown at something over deep water, it lands on the last ground a player can stand on. With nothing in reach it is not thrown.
- **Tossed up** ("Tirar", 3 s), it gives +5 Ánimo to everyone within 5 tiles, once a day.
- It lies by the reef's empty raft and by the blue raft beside the freighter, on dice of its own, so no other find moves.
- **Solo:** all of it works with exactly 1 player, offline: one player throws, fetches, and is lifted by tossing it up alone.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `creatures-ai`: ADDED "A weapon that is thrown".
- `crafting-inventory`: ADDED "The old baseball".

## Impact

`Pelea` (`is_thrown`, `landing_spot`, `thrown_factor`), `CoopSession.attack_for`, one item with its icon, two loot rows, one noise cue. No message is added: the pick-up spawner and the bag's own sync show it to every peer.
