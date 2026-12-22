## Why

A lit fire roasts what is in the player's hand and cooks what is put in a pot from the hand. With the fish in the bag and a knife in hand, the only thing the fire offers is to be put out. What is on the sticks can be taken off raw with nothing said, and the card of a raw thing never says that it roasts, because it was written before fires did.

## What Changes

- A lit fire's prompt adds one row when something could cook there: the raw thing or the pot of the bag to take in hand, that what is on the sticks is not done, what the pot still takes, or that the hand has to be empty.
- A raw thing's card says what the fire makes of it and in how long, and what the sun does.

## Impact

- Specs: `crafting-inventory`, `inventory-hud`.
- Code: new `candela.gd`, `interact_prompt.gd`, `item_card_text.gd`. No cook time, food value or risk changes.
