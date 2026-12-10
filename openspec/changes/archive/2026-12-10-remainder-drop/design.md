# Design: remainder-drop

## Decisions

- **D1. The inventory reports, the body acts.** `Inventory` is a component with no world; it emits `overflowed(item_id, count)`. `PlayerBody` (host only) asks the session for a pick-up where it stands. Other owners of an inventory need do nothing.
- **D2. On the ground, not refused.** Refusing the use ("no room for the pot") would stop a starving player from eating. Laying it down costs nothing and the player sees it.
- **D3. At sea it is lost.** A crossing has no pick-ups. A deck slot for it is more than this fix; the case needs a full bag on a raft and is rare.

## Reference games

Read in `reference/` for this change? No: `reference/` is not cloned in this cloud checkout, so no file is named. The idea is the common roguelike one that an item with no room in the pack lands on the floor under the player instead of vanishing. Nothing is taken from Don't Starve Together.

## Risks

- A pick-up appears under the player with no message. It is drawn like any other, so it is seen; a HUD word is left for later.
